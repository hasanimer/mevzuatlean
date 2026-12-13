#!/usr/bin/env python3
"""Resmî kaynaklardan (Resmî Gazete arşivi, bakanlık siteleri) kanun ve KHK metni indirir.

Neden: Anayasa değişiklik kanunları (ör. 6771) ve bazı KHK'ler (ör. 696, 560) mevzuat.gov.tr ile TBMM'de makine okunur
biçimde bulunmadığında, yayımlanmış metin kaldıran/yollama kanıtı olarak başka bir resmî kaynaktan alınır.
Kaynaklar: resmigazete.gov.tr/eskiler (696, 6771), resmigazete.gov.tr/arsiv/<sayı>.pdf (2595; taranmış arşiv PDF'i) ve
T.C. Sağlık Bakanlığı sitesi (560; adres elle bulunup eklendi).
Metin, yayımlandığı hâliyle (özgün) metindir; sonradan yapılan değişiklikleri içermez. Bir kurum sitesindeki sayfa Resmî
Gazetenin kendisi değildir: bu yüzden metin, mümkün olan yerde bağımsız bir kaynakla (külliyat) çapraz sınanır ('capraz').

Doğrulama: indirilen sayfada beklenen imza dizgilerinin hepsi bulunmalıdır (yanlış gün/sayfa kabul edilmez). 'bas' ve 'son'
varsa sayfa kabuğu (menü, alt bilgi) atılıp yalnız metin saklanır. Mevcut bir çıktı dosyası ezilmez (--zorla ile yeniden
yazılır); indirilen metin onunla boşluk-duyarsız karşılaştırılır ve durum kaydedilir.

Taranmış arşiv PDF'i (tur='pdf'): 1982 sayılı gibi eski Resmî Gazete sayıları görüntü olarak yayımlanmıştır. Metin iki yoldan
okunur: RG'nin kendi metin katmanı (2010'da ABBYY FineReader ile üretilmiş; justifiye baskı yüzünden harfler arasında boşluk
kalır, rakamlarda hata vardır) ve scripts/ocr.py (Vision ya da tesseract). Rakamlar iki motorda da güvenilmez; bu yüzden
otomatik sınamalar boşluğa duyarsız kalıplarla çalışır, belirleyici ifadeler ise sayfa görüntüsünden elle doğrulanıp
'elle_dogrulama' alanına yazılır (bu alan betikle üretilmez). İndirilen PDF'in sha256'sı sabitlenmiştir; değişirse yazılmaz.

Çıktı: corpus/<anahtar>.txt (git dışı; ilk satır kurumu, tarihi ve adresi belirtir),
       results/resmi_kaynak.json (kurum, url, indirme tarihi, bayt, sha256, metin_sha256, durum, varsa çapraz sınama)
'sha256' indirilen ham baytların özetidir; dinamik sayfalarda (KHK 560: ASP.NET __VIEWSTATE jetonu) her indirmede değişir,
kararlı özet 'metin_sha256'dır (çıkarılan metnin, boşlukları tek boşluğa indirilmiş hâlinin SHA-256 özeti; betiğin 'metin aynı'
ölçütü de budur, corpus dosyasının ilk satırı hariç gövdesiyle karşılaştırılır). Metin değişmediyse betik ilk indirmenin kaydını
(indirme_tarihi, sha256, bayt) korur; sonuç dosyası yalnız gerçek değişiklikte değişir.
Çalıştırma: python3 scripts/resmi_kaynak.py            (tüm kaynaklar)
            python3 scripts/resmi_kaynak.py khk/560 [--zorla]
"""
import hashlib
import html
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.request
from typing import Any

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import ocr  # noqa: E402  (taranmış PDF kaynakları için)
UA = {'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Safari/605.1.15',
      'Accept-Language': 'tr-TR,tr;q=0.9'}


def norm(s):
    return re.sub(r'\s+', ' ', s).strip()


def notlar_4250():
    """Külliyattaki 4250 sayılı Kanunda 'KHK-560/21' mülga notu taşıyan madde numaraları (None: corpus/4250.txt yok)."""
    yol = os.path.join(ROOT, 'corpus', '4250.txt')
    if not os.path.exists(yol):
        return None
    k = norm(re.sub(r'\[\d+\]', ' ', open(yol, encoding='utf-8', errors='ignore').read()))
    return sorted({int(x) for x in re.findall(r'Madde\s+(\d+)\s*[-–—]\s*\(Mülga:[^)]*KHK\s*-?\s*560\s*/\s*21', k)})


def capraz_560(t):
    """KHK 560 m. 21'in 4250 satırındaki madde numaralarını, külliyattaki 4250 sayılı Kanun metninde 'KHK-560/21' mülga
    notu taşıyan maddelerle (mevzuat.gov.tr) karşılaştırır. Biri öbürünün bağımsız kanıtıdır."""
    m = re.search(r'4250 sayılı[^.]*?(?:fıkrası ile|ile)\s+([\d, ]+(?:ve \d+)?)\s*(?:üncü|ıncı|inci|uncu)\s+maddeleri yürürlükten kaldırılmıştır', norm(t))
    sayfa = sorted({int(x) for x in re.findall(r'\d+', m.group(1))}) if m else None
    kulliyat = notlar_4250()
    if kulliyat is None:
        return dict(sonuc='atlandi', neden='corpus/4250.txt yok (git dışıdır)', sayfa_4250_maddeleri=sayfa)
    return dict(sonuc='ayni' if sayfa == kulliyat and sayfa else 'FARKLI', sayfa_4250_maddeleri=sayfa,
                kulliyat_4250_mulga_notlari=kulliyat,
                aciklama='sayfadaki m. 21 listesi (1 inci maddenin 4 üncü fıkrası hariç, fıkra notu madde başlığında görünmez) '
                         "ile külliyattaki 4250 'KHK-560/21' notlu madde başlıkları karşılaştırıldı")


def kat(s):
    """Boşluksuz, küçük harfli, yalnız harf ve rakamdan oluşan karşılaştırma dizgisi: justifiye baskının harf aralığını, satır sonu
    tirelerini ve OCR boşluk hatalarını yok sayar (Türkçe İ ve I doğru küçülür)."""
    s = s.replace('İ', 'i').replace('I', 'ı').lower()
    return re.sub(r'[^a-zçğıöşü0-9]', '', s)


def notlar_657():
    """Külliyattaki 657 sayılı Kanunda '2595/19-a' notu taşıyan tam maddeler: (madde numaraları, ek geçici madde numaraları)."""
    yol = os.path.join(ROOT, 'corpus', '657.txt')
    if not os.path.exists(yol):
        return None
    c = norm(open(yol, encoding='utf-8', errors='ignore').read())
    tam = sorted({int(x) for x in re.findall(r'(?<!Geçici )Madde (\d+) [–—-] \(Mülga: [^)]*2595/19-a', c)})
    ek = sorted({int(x) for x in re.findall(r'Ek Geçici Madde (\d+) [–—-] \([^)]*Mülga:[^)]*2595/19-a', c)})
    return tam, ek


# Kaldırılan hükme yönlendiren (yollama) cümlelerin anahtar sözcükleri; boşluksuz küçük harfli metinde aranır.
YOLLAMA_KALIPLARI = {'atıf': r'at[ıi]f', 'yapılmış sayılır/olur': r'yap[ıi]lm[ıi][şs](?:say[ıi]l[ıi]r|olur)',
                     'yerine': r'yerine', 'yollama': r'yollama'}


def capraz_2595(t, kk):
    """RG 17606'daki 2595 sayılı Kanun metnini iki yönden sınar. t: Vision/tesseract metni, kk: RG metin katmanının kat() hâli.
    (1) Madde 19(a): 657 sayılı Kanunun tam madde olarak kaldırılanları (190 ve Ek Geçici 20), külliyattaki 657 metninde
        '2595/19-a' notu taşıyan maddelerle karşılaştırılır (RG'nin metin katmanı ile mevzuat.gov.tr birbirinin bağımsız kanıtıdır).
    (2) Yollama kalıpları iki ayrı OCR'da (RG'nin kendi katmanı, Vision/tesseract) aranır; ikisinde de bulunmamalıdır."""
    sonuc = dict(aciklama="RG m. 19(a) listesindeki tam madde kaldırmaları (kenar ibareler hariç) külliyattaki 657 sayılı Kanun "
                          "'2595/19-a' notlarıyla karşılaştırıldı; yollama kalıpları RG'nin metin katmanında ve OCR metninde "
                          "boşluğa duyarsız arandı")
    seg = re.search(r'madde19a(.*?)b1765say', kk)
    if not seg:
        return dict(sonuc='FARKLI', neden='RG metin katmanında madde 19(a) bendi bulunamadı', **sonuc)
    govde = re.sub(r'ekgeçici\d+nc[ıiüu]maddesi', 'EKG', seg.group(1))
    rg_tam = sorted({int(x) for x in re.findall(r'(?<!\d)(\d+)nc[ıiüu]maddesi(?=ve|EKG|$)', govde)})
    rg_ek = sorted({int(x) for x in re.findall(r'ekgeçici(\d+)nc[ıiüu]maddesi', seg.group(1))})
    k657 = notlar_657()
    sonuc.update(rg_m19a_tam_madde=rg_tam, rg_m19a_ek_gecici_madde=rg_ek)
    if k657 is None:
        sonuc.update(sonuc='atlandi', neden='corpus/657.txt yok (git dışıdır)')
    else:
        sonuc.update(kulliyat_657_2595_19a_notlari=dict(madde=k657[0], ek_gecici_madde=k657[1]),
                     sonuc='ayni' if (rg_tam, rg_ek) == k657 and rg_tam and rg_ek else 'FARKLI')
    ocr_kat = kat(t)
    sayac = {ad: dict(rg_katmani=len(re.findall(rx, kk)), ocr=len(re.findall(rx, ocr_kat))) for ad, rx in YOLLAMA_KALIPLARI.items()}
    sonuc.update(yollama_kalibi=sayac, yollama_kalibi_sonuc='yok' if all(
        v['rg_katmani'] == 0 and v['ocr'] == 0 for v in sayac.values()) else 'VAR: elle bakılmalı')
    return sonuc


# anahtar -> kaynak. Anahtar corpus altındaki yolu belirler. 'imza': sayfada bulunması gereken dizgiler.
# İsteğe bağlı: 'kurum' (varsayılan Resmî Gazete), 'bas'/'son' (sayfa kabuğunu atan düzenli ifadeler; 'son' dahil), 'capraz',
# 'madde_birlestir' (sayfa 'Madde 9' ile '- gövde'yi ayrı öğelere bölmüşse başlık ve gövdeyi tek satırda birleştirir).
KAYNAK: dict[str, dict[str, Any]] = {
    'khk/560': dict(
        kurum='T.C. Sağlık Bakanlığı (saglik.gov.tr)',
        url='https://www.saglik.gov.tr/TR-10393/sayisi560--rg-tarihi28061995--rg-sayisi22327-gidalarin-uretimi-tuketimi-ve-denetlenmesine-dair-kanun-hukmunde-kararname.html',
        tarih='28/6/1995', sayi='22327', ad='560 sayılı KHK (Gıdaların Üretimi, Tüketimi ve Denetlenmesine Dair KHK)',
        imza=['Sayısı:560', 'R.G. Sayısı:22327', 'Madde 21 -', 'Geçici Madde 1 -',
              'Bu Kanun Hükmünde Kararname hükümlerini Bakanlar Kurulu yürütür.'],
        bas=r'Sayısı:560 R\.G\. Tarihi:28\.06\.1995 R\.G\. Sayısı:22327\s+BİRİNCİ BÖLÜM',
        son=r'Bu Kanun Hükmünde Kararname hükümlerini Bakanlar Kurulu yürütür\.',
        capraz=capraz_560, madde_birlestir=True,
        sha256_notu="Sayfa her indirmede farklı bir __VIEWSTATE jetonu taşır (315 bayt değişir); ham sayfanın sha256'sı yeniden "
                    "üretilemez, kararlı özet metin_sha256'dır."),
    'khk/696': dict(
        url='https://resmigazete.gov.tr/eskiler/2017/12/20171224-22.htm', tarih='24/12/2017', sayi='30280',
        ad='696 sayılı KHK (Olağanüstü hal kapsamında bazı düzenlemeler)', imza=['KHK/696', 'Sayı : 30280']),
    'kaldiran/6455': dict(
        url='https://www.resmigazete.gov.tr/eskiler/2013/04/20130411-1.htm', tarih='11/4/2013', sayi='28615',
        ad='6455 sayılı Gümrük Kanunu ile Bazı Kanun ve Kanun Hükmünde Kararnamelerde Değişiklik Yapılmasına Dair Kanun',
        imza=['Kanun No. 6455', 'Sayı : 28615',
              'MADDE 89 – 24/4/1930 tarihli ve 1593 sayılı Umumi Hıfzıssıhha', 'Kanununun 183 üncü maddesi yürürlükten kaldırılmıştır']),
    'kaldiran/6771': dict(
        url='https://www.resmigazete.gov.tr/eskiler/2017/02/20170211-1.htm', tarih='11/2/2017', sayi='29976',
        ad='6771 sayılı Türkiye Cumhuriyeti Anayasasında Değişiklik Yapılmasına Dair Kanun',
        imza=['No. 6771', 'ANAYASASINDA DEĞİŞİKLİK YAPILMASINA DAİR KANUN', 'yürürlükten kaldırılmıştır', 'Sayı : 29976']),
    # Taranmış arşiv PDF'i. 'imza': Vision/tesseract metninde (rakamsız, sözcük); 'imza_katman': RG metin katmanının kat() hâlinde.
    'kaldiran/2595': dict(
        tur='pdf', url='https://www.resmigazete.gov.tr/arsiv/17606.pdf', tarih='15/2/1982', sayi='17606',
        ad='2595 sayılı 657 sayılı Devlet Memurları Kanunu, 1765 sayılı Üniversite Personel Kanunu ile 5434 sayılı T.C. Emekli '
           'Sandığı Kanununun Bazı Maddelerinin Değiştirilmesi, Bazı Maddelerinin Kaldırılması Hakkında Kanun',
        sha256='1ac41839c27beb681724725650879d1797d21b920babf52d2de1c25c3d94b2f3', sayfa=(1, 10),
        bas=r'YASAMA\s+B[ÖO]L[ÜU]M[ÜU]\s*\n\s*KANUN', son=r'MADDE\s*21\.[^\n]*?Bakanlar\s+Kurulu\s+y[üu]r[üu]t[üu]r\.',
        katman_bas='yasamabölümü', katman_son='madde21bukanunhükümlerinibakanlarkuruluyürütür',
        imza=['Bu Kanun 1 Mart 1982 tarihinde yürürlüğe girer', 'Bakanlar Kurulu yürütür'],
        imza_katman=['madde19a', 'yürürlüktenkaldırılmıştır', 'geçicimadde9', 'madde20bukanun1mart1982tarihindeyürürlüğegirer'],
        capraz=capraz_2595,
        # Bu alan betikle üretilmez: sayfa görüntülerinden (300 ppi, tam çözünürlüklü kırpım) gözle okunanları kaydeder.
        elle_dogrulama=dict(
            tarih='2026-12-11', yontem='Belirleyici ifadeler RG sayfa görüntülerinden gözle okundu (OCR rakamları güvenilmez); '
                                       'Madde 13-21 ve Geçici Madde 1-9 RG metin katmanından, Madde 1-16 ayrıca lexpera.com.tr '
                                       'dijital metninden okundu.',
            sayfa_8='MADDE 19: a) 657 sayılı Devlet Memurları Kanununun; 4 ncü maddesinin (B) bendinin üçüncü fıkrasındaki ibare; '
                    '154 ncü maddesinin üçüncü fıkrasındaki ibare; 190 ncı maddesi ve Ek Geçici 20 nci maddesi; b) 1765 sayılı '
                    'Üniversite Personel Kanununun değişik 16 ncı maddesinin ikinci fıkrası; c) 5434 sayılı T.C. Emekli Sandığı '
                    'Kanununa 24.12.1980 tarih ve 2363 sayılı Kanun ile eklenen Ek 3 ncü maddenin yedinci fıkrasının (a) ve (b) '
                    'bendleri; d) 31.12.1980 tarih ve 2368 sayılı Kanunun 5 ncı maddesi; yürürlükten kaldırılmıştır.',
            sayfa_9='GEÇİCİ MADDE 4: bu Kanunla kaldırılan 190 ve Ek Geçici 20 nci maddeleri uyarınca T.C. Merkez Bankasındaki özel '
                    'hesapta toplanmış Memur Yardımlaşma Kurumu kesenekleri, 1.3.1982 tarihinden sonraki süreler için faiziyle '
                    'birlikte iade edilir (iade hükmüdür; kaldırılan maddeye yapılan atıfları başka bir hükme yönlendirmez).',
            sayfa_10='MADDE 20: Bu Kanun 1 Mart 1982 tarihinde yürürlüğe girer. MADDE 21: Bu Kanun hükümlerini Bakanlar Kurulu yürütür.',
            sonuc='Madde 1-21 ve Geçici Madde 1-9 içinde, kaldırılan 190 ve Ek Geçici 20 nci maddeye ya da başka bir hükme atıf '
                  'aktaran (yollama) cümle yok.'),
        ),
}


def temizle(b):
    """HTML baytlarından düz metin: önce UTF-8, olmazsa windows-1254; script/style ve etiketler atılır, blok sonları
    satır sonu olur, satır başı/sonu boşlukları kırpılır."""
    t = ''
    for enc in ('utf-8', 'windows-1254'):
        try:
            t = b.decode(enc)
            break
        except UnicodeDecodeError:
            continue
    t = re.sub(r'(?s)<!--.*?-->', ' ', t)  # Word'ün koşullu yorumları (belge özellikleri sayıları) metne karışmasın
    t = re.sub(r'(?is)<(script|style|head|xml|noscript).*?</\1>', ' ', t)
    t = re.sub(r'(?i)<br\s*/?>|</(?:p|div|li|tr|h\d)>', '\n', t)
    t = html.unescape(re.sub(r'<[^>]+>', ' ', t))
    t = re.sub(r'[ \t\r\f\v\xa0]+', ' ', t)
    t = '\n'.join(s.strip() for s in t.split('\n'))
    return re.sub(r'\n\s*\n+', '\n', t).strip()


def govdeyi_kes(t, bas, son):
    """Sayfa kabuğunu atar: 'bas' eşleşmesinin başından 'son' eşleşmesinin sonuna kadar. Bulunamazsa None."""
    b = re.search(bas, t)
    if not b:
        return None
    s = re.search(son, t[b.start():])
    return t[b.start():b.start() + s.end()] if s else None


def indir(anahtar, zorla=False):
    k = KAYNAK[anahtar]
    ham = urllib.request.urlopen(urllib.request.Request(k['url'], headers=UA), timeout=90).read()
    t = temizle(ham)
    kayit = dict(kurum=k.get('kurum', 'Resmî Gazete'), url=k['url'], ad=k['ad'], resmi_gazete_tarihi=k['tarih'],
                 resmi_gazete_sayisi=k['sayi'], indirme_tarihi=time.strftime('%Y-%m-%d'), bayt=len(ham),
                 sha256=hashlib.sha256(ham).hexdigest())
    if k.get('bas'):
        kes = govdeyi_kes(t, k['bas'], k['son'])
        if kes is None:
            kayit.update(durum='govde_bulunamadi', karakter=len(t))
            return kayit, None
        t = kes
    if k.get('madde_birlestir'):
        t = re.sub(r'((?:Geçici )?Madde \d+)\s*\n\s*-\s*', r'\1 - ', t)
        t = re.sub(r'((?:Geçici )?Madde \d+ -)\s*\n', r'\1 ', t)
    kayit['karakter'] = len(t)
    kayit['metin_sha256'] = hashlib.sha256(norm(t).encode('utf-8')).hexdigest()
    if k.get('sha256_notu'):
        kayit['sha256_notu'] = k['sha256_notu']
    eksik = [i for i in k['imza'] if i not in t]
    if eksik:
        kayit.update(durum='imza_eksik', eksik_imza=eksik)
        return kayit, None
    if k.get('capraz'):
        kayit['capraz_sinama'] = k['capraz'](t)
        if kayit['capraz_sinama'].get('sonuc') == 'FARKLI':
            kayit['durum'] = 'capraz_sinama_farkli'
            return kayit, None
    baslik = f"{kayit['kurum']} - R.G. {k['tarih']} sayı {k['sayi']} (kaynak: {k['url'].split('://')[1]})\n"
    return yaz(anahtar, kayit, baslik, t, zorla)


def yaz(anahtar, kayit, baslik, t, zorla):
    """Metni corpus/<anahtar>.txt olarak yazar; dosya varsa ezmez (--zorla ile ezer), onunla karşılaştırıp durumu kaydeder."""
    yol = os.path.join(ROOT, 'corpus', anahtar + '.txt')
    if os.path.exists(yol) and not zorla:
        mevcut = norm(open(yol, encoding='utf-8', errors='ignore').read().split('\n', 1)[1])
        kayit['durum'] = 'mevcut_dosyayla_ayni' if mevcut == norm(t) else (
            'baslangic_ayni_govde_farkli' if norm(t)[:2000] in mevcut or mevcut[:2000] in norm(t) else 'mevcut_dosyadan_farkli')
        return kayit, None
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    open(yol, 'w', encoding='utf-8').write(baslik + t + '\n')
    kayit['durum'] = 'yazildi'
    return kayit, yol


def pdfinfo(pdf):
    b = subprocess.run(['pdfinfo', pdf], capture_output=True, text=True).stdout
    al = lambda ad: next((m.group(1).strip() for m in [re.search(rf'^{ad}:\s*(.*)$', b, re.M)] if m), None)  # noqa: E731
    return dict(sayfa_sayisi=int(al('Pages') or 0), metin_katmani_ureticisi=al('Producer'))


def indir_pdf(anahtar, zorla=False):
    """Taranmış arşiv PDF'i: indirir, sha256'yı sabitlenmiş değerle karşılaştırır, RG'nin metin katmanını ve OCR metnini çıkarır,
    imza ve çapraz sınamalardan geçerse corpus/<anahtar>.txt olarak (OCR metni) yazar."""
    k = KAYNAK[anahtar]
    ham = urllib.request.urlopen(urllib.request.Request(k['url'], headers=UA), timeout=180).read()
    kayit = dict(kurum=k.get('kurum', 'Resmî Gazete'), url=k['url'], ad=k['ad'], resmi_gazete_tarihi=k['tarih'],
                 resmi_gazete_sayisi=k['sayi'], indirme_tarihi=time.strftime('%Y-%m-%d'), bayt=len(ham),
                 sha256=hashlib.sha256(ham).hexdigest(), bicim='taranmış arşiv PDF', sayfa=list(k['sayfa']), karakter=0)
    if k.get('sha256') and kayit['sha256'] != k['sha256']:
        kayit.update(durum='sha256_farkli', beklenen_sha256=k['sha256'])
        return kayit, None
    ilk, son = k['sayfa']
    with tempfile.TemporaryDirectory() as d:
        pdf = os.path.join(d, 'kaynak.pdf')
        open(pdf, 'wb').write(ham)
        kayit['pdf'] = pdfinfo(pdf)
        katman = subprocess.run(['pdftotext', '-layout', '-f', str(ilk), '-l', str(son), pdf, '-'],
                                capture_output=True, text=True).stdout
        sayfalar, kayit['ocr'] = ocr.sayfalari_oku(pdf, ilk, son)
    t = govdeyi_kes('\n'.join(s.strip() for s in sayfalar), k['bas'], k['son'])
    kk = kat(katman)
    b = kk.find(k['katman_bas'])
    s = re.search(k['katman_son'], kk[b:]) if b >= 0 else None
    if t is None or s is None:
        kayit['durum'] = 'govde_bulunamadi'
        return kayit, None
    kk = kk[b:b + s.end()]
    kayit['karakter'] = len(t)
    kayit['metin_sha256'] = hashlib.sha256(norm(t).encode('utf-8')).hexdigest()
    kayit['metin_katmani_karakter'] = len(kk)
    eksik = [i for i in k['imza'] if i not in t] + ['katman:' + i for i in k['imza_katman'] if i not in kk]
    if eksik:
        kayit.update(durum='imza_eksik', eksik_imza=eksik)
        return kayit, None
    kayit['capraz_sinama'] = k['capraz'](t, kk)
    if kayit['capraz_sinama'].get('sonuc') == 'FARKLI':
        kayit['durum'] = 'capraz_sinama_farkli'
        return kayit, None
    if k.get('elle_dogrulama'):
        kayit['elle_dogrulama'] = k['elle_dogrulama']
    baslik = (f"{kayit['kurum']} - R.G. {k['tarih']} sayı {k['sayi']} (kaynak: {k['url'].split('://')[1]}; taranmış arşiv PDF, "
              f"s. {ilk}-{son}; OCR: {kayit['ocr']['motor']}; rakam ve sözcüklerde hata içerir)\n")
    return yaz(anahtar, kayit, baslik, t, zorla)


def main():
    zorla = '--zorla' in sys.argv
    secim = [a for a in sys.argv[1:] if a != '--zorla'] or list(KAYNAK)
    yol_json = os.path.join(ROOT, 'results', 'resmi_kaynak.json')
    kayitlar = json.load(open(yol_json)) if os.path.exists(yol_json) else {}
    for a in secim:
        if a not in KAYNAK:
            raise SystemExit(f'bilinmeyen anahtar: {a} (kullanılabilir: {", ".join(KAYNAK)})')
        kayit, yol = (indir_pdf if KAYNAK[a].get('tur') == 'pdf' else indir)(a, zorla)
        eski = kayitlar.get(a)
        if eski and kayit.get('durum') == 'mevcut_dosyayla_ayni' and eski.get('metin_sha256') in (None, kayit.get('metin_sha256')):
            for alan in ('indirme_tarihi', 'sha256', 'bayt'):  # metin aynı: ilk indirmenin kaydı korunur
                if alan in eski:
                    kayit[alan] = eski[alan]
        kayitlar[a] = kayit
        print(f'{a}: {kayit["durum"]} ({kayit["bayt"]} bayt, {kayit["karakter"]} karakter)' + (f' -> {yol}' if yol else ''))
        if kayit.get('capraz_sinama'):
            print('   çapraz sınama:', json.dumps(kayit['capraz_sinama'], ensure_ascii=False))
    json.dump(kayitlar, open(yol_json, 'w'), ensure_ascii=False, indent=1, sort_keys=True)


if __name__ == '__main__':
    main()
