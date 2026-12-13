#!/usr/bin/env python3
"""TBMM'nin Geçmiş Dönem KHK kayıtlarını sorgular ve KHK'nin TBMM'ye sunulan taranmış metnini (PDF) sınar.

Neden: KHK 560 mevzuat.gov.tr'de makine okunur biçimde yoktur; metni T.C. Sağlık Bakanlığı sitesinden alındı
(scripts/resmi_kaynak.py), ama kurum sitesi Resmî Gazetenin kendisi değildir. TBMM, KHK'yi Anayasa m. 91 uyarınca Başbakanlıktan
aldığı nüshayla (Resmî Gazete sayısı ve gerekçesiyle) taranmış PDF olarak yayımlar. Bu betik o kaydı ve PDF'i alır, PDF'i okur ve
KHK 560 m. 21'in 4250 sayılı Kanun satırındaki madde numaralarını Sağlık Bakanlığı kopyası ile külliyattaki 4250 sayılı Kanunun
'KHK-560/21' notlarıyla karşılaştırır: üç kaynak birbirinin bağımsız kanıtıdır.

TBMM sitesi: https://www.tbmm.gov.tr/Yasama/Gecmis-Khklar (20-27. dönem; güncel dönem sayfası /Yasama/Khklar boş bir iskelettir,
liste sunucu taraflı DataTables ile /Yasama/Gecmis-Khklar-Sonuc-Sayfa uç noktasından gelir). Aynı KHK, dönem sonunda iade edilip
sonraki dönemde yeniden esas numarası aldığı için birden çok kayıt taşıyabilir (560: 21. dönem 1/245 'yeni döneme intikal',
22. dönem 1/238 'kanunlaştı', 5179 sayılı Kanun).

PDF taranmış görüntüdür (metin katmanı yok): okuma scripts/ocr.py ile yapılır (Vision ya da tesseract); rakamlar OCR'da hata
yapabilir. Bu yüzden betik, OCR listesi diğer iki kaynakla birebir aynı değilse sonucu 'FARKLI' yazar ve belirleyici cümle sayfa
görüntüsünden elle doğrulanıp 'elle_dogrulama' alanına yazılır (bu alan betikle üretilmez).

Çıktı: results/tbmm_khk.json
Çalıştırma: python3 scripts/tbmm_khk.py [KHK_NO ...]   (varsayılan 560; ağ gerekir)
"""
import hashlib
import html
import http.cookiejar
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request
from typing import Any

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import ocr  # noqa: E402
import resmi_kaynak  # noqa: E402

TBMM = 'https://www.tbmm.gov.tr'
LISTE = TBMM + '/Yasama/Gecmis-Khklar'
SAYFA = TBMM + '/Yasama/Gecmis-Khklar-Sonuc-Sayfa'
SIFIR = '00000000-0000-0000-0000-000000000000'
KOLON = ['donemiVeYasamaYili', 'esasNo', 'khkNo', 'baskanligaGelisTarihi', 'ozet']
CIKTI = os.path.join(ROOT, 'results', 'tbmm_khk.json')

# Bu alan betikle üretilmez: sayfa görüntülerinden gözle okunanları kaydeder.
ELLE_DOGRULAMA = {
    '560': dict(
        tarih='2026-12-11',
        yontem='PDF sayfa görüntüsü (300 ppi, tam çözünürlüklü kırpım) gözle okundu; OCR rakamlarına güvenilmedi.',
        sayfa_18='Madde 21: 8/6/1942 tarihli 4250 sayılı İspirto ve İspirtolu İçkiler İnhisarı Kanununun 1 inci maddesinin 4 üncü '
                 'fıkrası ile 12, 13, 29, 30, 31 ve 34 üncü maddeleri yürürlükten kaldırılmıştır (daktilo metni; rakamlar açık okundu).'),
}


def temiz(h):
    h = re.sub(r'(?s)<!--.*?-->', ' ', h)
    h = re.sub(r'(?is)<(script|style|noscript).*?</\1>', ' ', h)
    return re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', ' ', h))).strip()


def oturum():
    """Çerez alınır (liste uç noktası oturumsuz istekte boş döner)."""
    op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
    op.addheaders = list(resmi_kaynak.UA.items())
    op.open(LISTE, timeout=60).read()
    return op


def sorgula(op, khk_no):
    p: list[tuple[str, Any]] = [('draw', 1)]
    for i, k in enumerate(KOLON):
        p += [(f'columns[{i}][data]', k), (f'columns[{i}][name]', k), (f'columns[{i}][searchable]', 'true'),
              (f'columns[{i}][orderable]', 'false' if k == 'ozet' else 'true'),
              (f'columns[{i}][search][value]', ''), (f'columns[{i}][search][regex]', 'false')]
    p += [('start', 0), ('length', 100), ('search[value]', ''), ('search[regex]', 'false'),
          ('DonemYasamaYili', SIFIR), ('SonDurumu', SIFIR), ('EsasNumarasi', ''), ('KhkNumarasi', khk_no),
          ('BaslangicTarihi', ''), ('BitisTarihi', ''), ('Ozeti', ''), ('Icerik', '')]
    istek = urllib.request.Request(SAYFA + '?' + urllib.parse.urlencode(p), headers={
        'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json, text/javascript, */*; q=0.01', 'Referer': LISTE})
    return json.loads(op.open(istek, timeout=120).read().decode('utf-8'))


def satir_ayikla(s):
    href = re.search(r'href="(/Yasama/Khk/[0-9a-fA-F-]+)"', s['ozet'])
    return dict(donem_yasama_yili=s['donemiVeYasamaYili'], esas_no=s['esasNo'], khk_no=s['khkNo'],
                baskanliga_gelis=s['baskanligaGelisTarihi'], sayfa=TBMM + href.group(1) if href else None)


def ayrinti(op, url):
    h = op.open(url, timeout=90).read().decode('utf-8', 'ignore')
    d = temiz(h)

    def al(rx):
        m = re.search(rx, d)
        return m.group(1).strip() if m else None
    pdf = re.search(r'href="(https://cdn\.tbmm\.gov\.tr/KKBSPublicFile/[^"]+WebOnergeMetni[^"]+\.pdf)"', h)
    rapor = re.search(r'href="(https://cdn\.tbmm\.gov\.tr/KKBSPublicFile/[^"]+DosyaKomisyonRaporunuVerdi[^"]+)"[^>]*>\s*(\d+)\s*<', h)
    diger = re.findall(r'href="(/Yasama/Khk/[0-9a-fA-F-]+)"[^>]*>\s*(\d+)\s*\.Dönem - (\d+) Yasama Yılı - ([\d / ]+?) - KHK', h)
    return dict(baslik=al(r'Kanun Hükmünde Kararnamenin Başlığı (.*?) Kanun Hükmünde Kararnamenin Özeti'),
                son_durum=al(r'Kanun Hükmünde Kararnamenin Son Durumu (.*?) \d+ \.Dönem'),
                komisyon_raporu_sira_sayisi=rapor.group(2) if rapor else None,
                komisyon_raporu=rapor.group(1) if rapor else None,
                kanun_no=al(r'Kanun Numarası Kanun Numarası (\d+)'),
                metin_pdf=pdf.group(1) if pdf else None,
                diger_donem=[dict(sayfa=TBMM + u, donem=int(dn), yasama_yili=int(yy), esas_no=en.strip()) for u, dn, yy, en in diger])


def pdf_oku(op, url):
    """PDF'i indirir; (özet, OCR sayfa metinleri) döner."""
    ham = op.open(urllib.request.Request(url, headers=resmi_kaynak.UA), timeout=180).read()
    with tempfile.TemporaryDirectory() as d:
        pdf = os.path.join(d, 'khk.pdf')
        open(pdf, 'wb').write(ham)
        bilgi = resmi_kaynak.pdfinfo(pdf)
        katman = subprocess.run(['pdftotext', pdf, '-'], capture_output=True, text=True).stdout
        sayfalar, ocr_bilgi = ocr.sayfalari_oku(pdf, 1, bilgi['sayfa_sayisi'])
    return dict(bayt=len(ham), sha256=hashlib.sha256(ham).hexdigest(), **bilgi,
                metin_katmani_karakter=len(re.sub(r'\s', '', katman)), ocr=ocr_bilgi), sayfalar


def m21_4250(sayfalar):
    """KHK 560 m. 21'in 4250 sayılı Kanun satırı: '... 1 inci maddesinin 4 üncü fıkrası ile 12, 13, ... üncü maddeleri yürürlükten
    kaldırılmıştır'. Yalnız rakamlar okunur (Vision de tesseract de harfleri bozabilir): 4250'den sonraki ilk sayı madde, ikincisi
    fıkra, kalanı kaldırılan maddelerdir."""
    for i, s in enumerate(sayfalar, 1):
        m = re.search(r'4250[^\n]{0,20}?spirto.{0,300}?kald', s, re.S | re.I)
        if m:
            sayilar = [int(x) for x in re.findall(r'\d+', m.group(0)[4:])]
            if len(sayilar) >= 3:
                return dict(sayfa=i, madde=sayilar[0], fikra=sayilar[1], maddeler=sayilar[2:])
    return None


def sagliktan_4250():
    yol = os.path.join(ROOT, 'results', 'resmi_kaynak.json')
    if not os.path.exists(yol):
        return None
    return json.load(open(yol)).get('khk/560', {}).get('capraz_sinama', {}).get('sayfa_4250_maddeleri')


def incele(op, no, onbellek):
    govde = sorgula(op, no)
    kayitlar = []
    for s in govde.get('data', []):
        k = satir_ayikla(s)
        if k['khk_no'] != no or not k['sayfa']:
            continue
        k.update(ayrinti(op, k['sayfa']))
        if k['metin_pdf'] and k['metin_pdf'] not in onbellek:
            onbellek[k['metin_pdf']] = pdf_oku(op, k['metin_pdf'])
        if k['metin_pdf']:
            k['pdf_sha256'] = onbellek[k['metin_pdf']][0]['sha256']
        time.sleep(0.7)
        kayitlar.append(k)
    cikti: dict[str, Any] = dict(kaynak=LISTE, kayit_sayisi=len(kayitlar), kayitlar=kayitlar)
    if not kayitlar:
        return cikti
    pdfler = {k['pdf_sha256'] for k in kayitlar if k.get('pdf_sha256')}
    cikti['pdf_ayni'] = len(pdfler) == 1
    if len(pdfler) == 1:
        ozet, sayfalar = onbellek[kayitlar[0]['metin_pdf']]
        m21 = m21_4250(sayfalar) if no == '560' else None
        metin = dict(sha256=ozet['sha256'], bayt=ozet['bayt'], sayfa_sayisi=ozet['sayfa_sayisi'],
                     metin_katmani_karakter=ozet['metin_katmani_karakter'], ocr=ozet['ocr'])
        if m21:
            saglik, kulliyat = sagliktan_4250(), resmi_kaynak.notlar_4250()
            kaynaklar = {'tbmm_pdf_ocr': m21['maddeler'], 'saglik_bakanligi_sayfasi': saglik, 'kulliyat_4250_notlari': kulliyat}
            mevcut = [v for v in kaynaklar.values() if v is not None]
            metin.update(m21_4250=m21, m21_4250_kaynaklar=kaynaklar,
                         sonuc='ayni' if len(mevcut) >= 2 and all(v == mevcut[0] for v in mevcut) else 'FARKLI')
        if no in ELLE_DOGRULAMA:
            metin['elle_dogrulama'] = ELLE_DOGRULAMA[no]
        cikti['metin'] = metin
    return cikti


def main():
    nolar = sys.argv[1:] or ['560']
    op = oturum()
    onbellek = {}
    sonuc = json.load(open(CIKTI)) if os.path.exists(CIKTI) else {}
    for no in nolar:
        yeni = incele(op, no, onbellek)
        eski = sonuc.get(no)
        if eski and {k: v for k, v in eski.items() if k != 'sorgu_tarihi'} == yeni:
            yeni['sorgu_tarihi'] = eski['sorgu_tarihi']  # değişen bir şey yok: ilk sorgunun tarihi korunur
        else:
            yeni['sorgu_tarihi'] = time.strftime('%Y-%m-%d')
        sonuc[no] = yeni
        m = yeni.get('metin', {})
        print(f"KHK {no}: {yeni['kayit_sayisi']} kayıt | PDF aynı: {yeni.get('pdf_ayni')} | m. 21 / 4250: "
              f"{m.get('m21_4250', {}).get('maddeler')} | sonuç: {m.get('sonuc')} | OCR: {m.get('ocr', {}).get('motor')}")
        for k in yeni['kayitlar']:
            print(f"   {k['donem_yasama_yili']:>5}  esas {k['esas_no']:<10} {k['baskanliga_gelis']}  {k['son_durum']}  "
                  f"kanun {k['kanun_no']}  rapor {k['komisyon_raporu_sira_sayisi']}")
    json.dump(sonuc, open(CIKTI, 'w'), ensure_ascii=False, indent=1, sort_keys=True)
    print('yazıldı', CIKTI)


if __name__ == '__main__':
    main()
