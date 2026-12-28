#!/usr/bin/env python3
"""TBMM'den özgün kanun metni indirir (mevzuat.gov.tr boş sayfa döndürdüğünde ikinci kaynak).

Kaynaklar:
  1. Kanunlar Dergisi PDF:  https://www5.tbmm.gov.tr/tutanaklar/KANUNLAR_KARARLAR/kanuntbmmcCCC/kanuntbmmcCCC/kanuntbmmcCCCNNNNN.pdf
     CCC = cilt (3 hane), NNNNN = kanun numarası (5 hane). Cilt numarası kanun numarasından çıkarılamaz; 1960'ta
     numaralama yeniden başladığı için aynı numara iki ciltte iki ayrı kanun olabilir (1844: c10 = 1931, c58 = 1975).
  2. Güncel dönem (GUID'li, numaradan türetilemez): https://cdn.tbmm.gov.tr/KKBSPublicFile/D27/Y6/KanunMetni/<guid>.htm
     Sayfa UTF-8 değil (windows-1254).
Metin ÖZGÜN (kabul edildiği hâli) metindir; sonradan yapılan değişiklikleri ve mülga işaretlerini içermez. Bu yüzden
yalnızca (a) madde numarasının özgün metinde bulunup bulunmadığını ve (b) kaldıran kanunun kendi yollama
cümlelerini görmek için kullanılır; birleştirilmiş (güncel) metnin yerini tutmaz.

Çıktı: corpus/tbmm/<no>.txt (git dışı), results/tbmm_kanunlar.json
Çalıştırma: python3 scripts/tbmm.py            (okunamayan 24 kanun)
            python3 scripts/tbmm.py 7073 6385   (verilen numaralar; yıl ipucu için 7073:2018)
            python3 scripts/tbmm.py --yenile    (ağsız: künye ve sayfa denetimi; metin katmanı olmayan PDF'i Türkçe OCR ile okur)
"""
import concurrent.futures as cf
import hashlib
import html
import json
import os
import re
import shutil
import subprocess
import sys
import unicodedata
import urllib.request

import ocr  # scripts/ocr.py

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIR = os.path.join(ROOT, 'corpus', 'tbmm')
BASE = ('https://www5.tbmm.gov.tr/tutanaklar/KANUNLAR_KARARLAR/kanuntbmmc{c:03d}/kanuntbmmc{c:03d}/'
        'kanuntbmmc{c:03d}{n:05d}.pdf')
CILT = range(1, 141)
# Elle bulunan/verilen kaynaklar (GUID'li adresler numaradan türetilemez): numara -> {url, nereden}
_KAYNAK = os.path.join(ROOT, 'scripts', 'tbmm_kaynaklar.json')
ELLE = {n: v['url'] for n, v in json.load(open(_KAYNAK)).items()} if os.path.exists(_KAYNAK) else {}
UA = {'User-Agent': 'Mozilla/5.0'}


# OCR ile okunan belgede belirleyici ifadelerin sayfa görüntüsünden okunması (betikle üretilmez). PDF'in sha256'sı tutmazsa kayda girmez.
ELLE_DOGRULAMA = {'7397': dict(
    pdf_sha256='c3873d21158137220ffc284d64069118c0a96c62a81e915c0c2753246d0ccd27',
    tarih='2026-12-28', okuyan='Claude (dil modeli); insan doğrulaması değildir',
    yontem='PDF sayfa 14 ve 15 (Kanunlar Dergisi c. 42 s. 61-62; m. 60-66 ve Muvakkat Madde 1-4) görüntüden okundu; '
           'PDF sayfa 1-13 yalnız iki OCR motorunun metninde arandı.',
    sayfa_61='MADDE 64: 25 Haziran 1927 tarih ve 1149 sayılı Kanun, 20 Mayıs 1938 tarih ve 3392 sayılı Kanun, 26 Haziran 1927 tarih ve '
             '1173 sayılı Kanun hükümleri ile 29 Haziran 1956 tarih ve 6762 sayılı Türk Ticaret Kanununun 42 nci maddesinin son fıkrası '
             'meriyetten kaldırılmıştır.',
    sonuc='Mülga hükümler, intikal hükümleri ve meriyet hükümleri içinde, kaldırılan kanunlara yapılan atıfları başka bir hükme '
          'aktaran (yollama) cümle yok.')}


def pdf_yolu(n, c):
    return os.path.join(DIR, f'{n}_c{int(c):03d}.pdf')


def pdf_url(n, c):
    return BASE.format(c=c, n=int(n))


def var_mi(n, c):
    try:
        r = urllib.request.urlopen(urllib.request.Request(pdf_url(n, c), method='HEAD', headers=UA), timeout=25)
        return c if r.status == 200 and 'pdf' in (r.headers.get('Content-Type') or '') else None
    except Exception:
        return None


def ciltler(n, isci=8):
    with cf.ThreadPoolExecutor(isci) as ex:
        return sorted(c for c in ex.map(lambda c: var_mi(n, c), CILT) if c)


METINSIZ_SINIR = 40  # sayfada bundan az (boşluksuz) karakter varsa metin katmanı yok sayılır: yalnız sayfa başlığı ya da hiç


def metinsiz_sayfalar(katman):
    """pdftotext çıktısında ('\\f' ile ayrılmış sayfalar) metni olmayan sayfaların numaraları (1'den başlar)."""
    sayfalar = katman.split('\f')
    if sayfalar and not sayfalar[-1].strip():
        sayfalar.pop()  # pdftotext son sayfadan sonra da '\f' yazar
    return [i for i, s in enumerate(sayfalar, 1) if len(re.sub(r'\s+', '', s)) < METINSIZ_SINIR]


_SADE = str.maketrans('ıİiîşŞğĞüÜöÖçÇâÂûÛ', 'iiiissgguuooccaauu')
YOLLAMA_KALIPLARI = {'atıf': r'(?<!oper)atif', 'yapılmış sayılır/olur': r'yapilmis(?:sayil|olur)', 'yollama': r'yollama',
                     'yerine (bu kanun/uygulanır/geçer/kaim)': r'yerine(?:bu|isbu|uygulan|gecer|kaim)'}


def _kat(t):
    """Boşluksuz, küçük ve Türkçe harfleri sadeleştirilmiş metin: 'tur' verisi olmayan tesseract çıktısı da aranabilsin."""
    return re.sub(r'\s+', '', re.sub(r'[-\u00ad]\s*\n\s*', '', t)).translate(_SADE).lower()


def kaldirma_maddeleri(t):
    """'... kaldırılmıştır' diyen maddelerdeki dört haneli sayılar (kanun numarası ve yıl): {madde: [sayılar]}."""
    out = {}
    for m in re.finditer(r'MADDE\s+(\d+)\s*[.\s]*[-–—](.*?)(?=MADDE\s+\d+\s*[.\s]*[-–—]|\Z)', t, re.S):
        if 'kaldirilmis' in _kat(m.group(2)):
            govde = re.split(r'(?i)kald\S{0,6}lm\S{0,3}t\S?r', m.group(2))[0]
            out[m.group(1)] = re.findall(r'(?<!\d)\d{4}(?!\d)', govde)
    return out


def ocr_capraz(birinci, ikinci):
    """İki OCR motorunun metnini karşılaştırır: kaldırma maddelerindeki sayılar aynı mı, yollama kalıbı ikisinde de yok mu."""
    a, b = kaldirma_maddeleri(birinci), kaldirma_maddeleri(ikinci)
    ka, kb = _kat(birinci), _kat(ikinci)
    sayac = {ad: [len(re.findall(rx, ka)), len(re.findall(rx, kb))] for ad, rx in YOLLAMA_KALIPLARI.items()}
    return dict(aciklama='iki OCR motorunun metni karşılaştırıldı: kaldırma maddelerindeki dört haneli sayılar ve (boşluğa, Türkçe harfe '
                         'duyarsız) yollama kalıplarının sayısı [birinci, ikinci]',
                sonuc='ayni' if a and a == b else 'FARKLI', kaldirma_maddeleri=a if a == b else [a, b], yollama_kalibi=sayac,
                yollama_kalibi_sonuc='yok' if not any(map(any, sayac.values())) else 'VAR: elle bakılmalı')


def pdf_oku(pdf):
    """(metin, bilgi). Metin katmanı yoksa bütün belge scripts/ocr.py ile okunur (Türkçe: macOS Vision ya da tesseract 'tur') ve
    bilgi['ocr'] motoru yazar; yalnız kimi sayfalar görüntüyse o sayfalar bilgi['metinsiz_sayfa'] ile bildirilir (metne girmez)."""
    t = subprocess.run(['pdftotext', '-layout', pdf, '-'], capture_output=True, text=True).stdout
    if len(re.sub(r'\s+', '', t)) >= 200:
        eksik = metinsiz_sayfalar(t)
        if eksik:
            print(f'UYARI: {os.path.basename(pdf)}: metni alınamayan görüntü sayfa: {", ".join(map(str, eksik))}', file=sys.stderr)
        return t, (dict(metinsiz_sayfa=eksik) if eksik else {})
    b = subprocess.run(['pdfinfo', pdf], capture_output=True, text=True).stdout
    son = int(re.search(r'^Pages:\s+(\d+)', b, re.M).group(1))
    sayfalar, bilgi = ocr.sayfalari_oku(pdf, 1, son)
    metin, sonuc = '\n'.join(sayfalar), dict(ocr=bilgi)
    if bilgi.get('uyari'):
        print(f'UYARI: {os.path.basename(pdf)}: {bilgi["uyari"]}', file=sys.stderr)
    if bilgi['motor'].startswith('Apple Vision') and shutil.which('tesseract'):  # ikinci, bağımsız motor
        ikinci, b2 = ocr.sayfalari_oku(pdf, 1, son, motor='tesseract')
        sonuc['capraz_sinama'] = dict(ikinci_motor=b2['motor'], ikinci_surum=b2['surum'], **ocr_capraz(metin, '\n'.join(ikinci)))
    elle = ELLE_DOGRULAMA.get(os.path.basename(pdf).split('_')[0])
    if elle and hashlib.sha256(open(pdf, 'rb').read()).hexdigest() == elle['pdf_sha256']:
        sonuc['elle_dogrulama'] = elle
    return metin, sonuc


def pdf_metin(n, c):
    os.makedirs(DIR, exist_ok=True)
    pdf = pdf_yolu(n, c)
    if not os.path.exists(pdf):
        b = urllib.request.urlopen(urllib.request.Request(pdf_url(n, c), headers=UA), timeout=90).read()
        open(pdf, 'wb').write(b)
    return pdf_oku(pdf)


def htm_metin(url):
    b = urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60).read()
    try:
        s = b.decode('utf-8')
    except UnicodeDecodeError:
        s = b.decode('cp1254', 'replace')
    s = re.sub(r'(?s)<(script|style).*?</\1>', '', s)
    return re.sub(r'[ \t\r\f\v]+', ' ', html.unescape(re.sub(r'<[^>]+>', '\n', s)))


AY = {'I': 1, 'II': 2, 'III': 3, 'IV': 4, 'V': 5, 'VI': 6, 'VII': 7, 'VIII': 8, 'IX': 9, 'X': 10, 'XI': 11, 'XII': 12}


def kunye(t):
    """Kabul tarihi ve madde sayısı. Eski dökümlerde '19 - VII - 1931', yenilerde '13 . 2 . 1975' ya da '5/4/2023'."""
    ust = t[:1500]
    m = re.search(r'Kabul\s+[Tt]arihi[^0-9]{0,60}(?:\d{3,5}\s+)?(\d{1,2})\s*[-./]\s*([IVX]+|\d{1,2})\s*[-./]\s*(\d{4})', ust, re.S)
    yil = tarih = None
    if m:
        ay = AY.get(m.group(2).upper()) or (int(m.group(2)) if m.group(2).isdigit() else None)
        yil = int(m.group(3))
        if not 1920 <= yil <= 2035:  # OCR hatası (ör. 1233)
            yil = None
        tarih = f'{int(m.group(1))}/{ay}/{m.group(3)}' if yil else None
    if yil is None:  # eski dökümlerde kabul tarihi yok: 'Resmî Gazete ile yayımı : 8 . 6 . 1963' ya da 'neşir ve ilâm : 6/XII/1934'
        g = re.search(r'Resm[iî]\s+Gazete[^0-9]{0,40}?(\d{1,2})\s*[-./]\s*([IVX]+|\d{1,2})\s*[-./]\s*(\d{4})', ust, re.S)
        if g and 1920 <= int(g.group(3)) <= 2035:
            yil = int(g.group(3))  # yalnızca yıl ipucu; kabul tarihi bilinmiyor (RG tarihi kabul tarihinden sonradır)
    maddeler = len(set(re.findall(r'(?i)\bMADDE\s+(\d+)\s*[-–—.]', t))) or len(
        re.findall(r'(?i)\b\w+\s+MADDE\s*[-–—]', t))
    return dict(kabul=tarih, yil=yil, madde_sayisi=maddeler)


def sade(s):
    s = unicodedata.normalize('NFKD', s.replace('İ', 'i').replace('I', 'ı')).lower()
    return re.sub(r'[^a-zçğıöşü0-9 ]', ' ', ''.join(c for c in s if not unicodedata.combining(c)))


def benzerlik(ad, t):
    """Kanun adındaki 4+ harfli sözcüklerin kaçı özgün metnin ilk 600 karakterinde geçiyor."""
    sozc = [w for w in sade(ad).split() if len(w) >= 4][:8]
    if not sozc:
        return 0
    bas = sade(t[:600])
    return sum(1 for w in sozc if w[:5] in bas) / len(sozc)


def getir(n, ad=None, yil=None):
    """Bir numara için en uygun özgün metni bulur. yil: beklenen kabul yılı ipucu (±2)."""
    n = str(n)
    if n in ELLE:
        t = htm_metin(ELLE[n])
        dogru = re.search(rf'Kanun\s+No\.?\s*{n}\b', t) is not None  # adres başka bir kanunu göstermesin
        return dict(no=n, durum='bulundu' if dogru else 'belirsiz', kaynak=ELLE[n], tur='htm', **kunye(t),
                    benzerlik=round(benzerlik(ad or '', t), 2), numara_dogrulandi=dogru, metin=t)
    cs = ciltler(n)
    adaylar = []
    for c in cs:
        t, bilgi = pdf_metin(n, c)
        adaylar.append(dict(c=c, t=t, bilgi=bilgi, benz=benzerlik(ad or '', t), **kunye(t)))
    if not adaylar:
        return dict(no=n, durum='bulunamadi', ciltler=[])
    if yil:  # yıl ipucu varsa, kabul yılı doğrulanamayan belge (eski/yeni seri karışıklığı) kabul edilmez
        adaylar = [a for a in adaylar if a['yil'] and abs(a['yil'] - yil) <= 2]
        if not adaylar:
            return dict(no=n, durum='eslesmedi', ciltler=cs, neden=f'{yil} yılına uyan belge yok (numara başka seriye ait)')
    if ad:  # ad biliniyorsa başlığı eşleşmeyen belge başka kanundur (1960'ta numaralama yeniden başladı)
        uygun = [a for a in adaylar if a['benz'] >= 0.5]
        if not uygun:
            return dict(no=n, durum='eslesmedi', ciltler=cs,
                        neden='numara bu ciltlerde başka bir kanuna ait (başlık adla eşleşmiyor)')
        adaylar = uygun
    adaylar.sort(key=lambda a: -a['benz'])
    s = adaylar[0]
    belirsiz = len(adaylar) > 1 and adaylar[1]['benz'] >= s['benz'] and not yil
    return dict(no=n, durum='belirsiz' if belirsiz else 'bulundu', cilt=s['c'], ciltler=cs, kaynak=pdf_url(n, s['c']), tur='pdf',
                kabul=s['kabul'], yil=s['yil'], madde_sayisi=s['madde_sayisi'], benzerlik=round(s['benz'], 2), metin=s['t'], **s['bilgi'])


def yenile():
    """Ağ kullanmadan: indirilmiş metinlerden künyeyi (kabul tarihi, madde sayısı) ve PDF'lerin sayfa denetimini yeniden hesaplar.
    Metin katmanı olmayan PDF, Türkçe okunduğu kayıtlı değilse yeniden okunur ve metin dosyası yenilenir."""
    cikti = os.path.join(ROOT, 'results', 'tbmm_kanunlar.json')
    veri = json.load(open(cikti))
    for n, r in veri.items():
        p = os.path.join(DIR, f'{n}.txt')
        pdf = pdf_yolu(n, r['cilt']) if r.get('durum') == 'bulundu' and r.get('tur') == 'pdf' else None
        if pdf and os.path.exists(pdf) and ('ocr' not in r or r['ocr'].get('uyari')):
            metin, bilgi = pdf_oku(pdf)
            for a in ('ocr', 'metinsiz_sayfa', 'capraz_sinama', 'elle_dogrulama'):
                r.pop(a, None)
            r.update(bilgi)
            if 'ocr' in bilgi:
                open(p, 'w', encoding='utf-8').write(metin)
        if r.get('durum') == 'bulundu' and os.path.exists(p):  # 'eslesmedi' dosyası başka serinin belgesi olabilir
            r.update(kunye(open(p, encoding='utf-8', errors='ignore').read()))
    json.dump(veri, open(cikti, 'w'), ensure_ascii=False, indent=1)
    print(len(veri), 'kayıt yenilendi')


def main():
    if sys.argv[1:] == ['--yenile']:
        return yenile()
    os.makedirs(DIR, exist_ok=True)
    if len(sys.argv) > 1:
        istek = []
        yol = os.path.join(ROOT, 'results', 'okunamayan_kanunlar.json')
        adlar = {str(k['no']): k['ad'] for k in json.load(open(yol))['kanun']} if os.path.exists(yol) else {}
        for a in sys.argv[1:]:
            n, _, y = a.partition(':')
            istek.append((n, adlar.get(n), int(y) if y else None))
    else:
        liste = json.load(open(os.path.join(ROOT, 'results', 'okunamayan_kanunlar.json')))['kanun']
        istek = [(str(k['no']), k['ad'], None) for k in liste]
    sonuc = []
    for n, ad, yil in istek:
        try:
            r = getir(n, ad, yil)
        except Exception as e:  # ağ hatası bir kanunu düşürmesin
            r = dict(no=n, durum='hata', neden=str(e)[:120])
        if r.get('metin'):
            open(os.path.join(DIR, f'{n}.txt'), 'w', encoding='utf-8').write(r['metin'])
        r.pop('metin', None)
        r['ad'] = ad
        sonuc.append(r)
        print(n, r['durum'], r.get('cilt', ''), r.get('kabul', ''), r.get('madde_sayisi', ''), r.get('benzerlik', ''), flush=True)
    cikti = os.path.join(ROOT, 'results', 'tbmm_kanunlar.json')
    eski = json.load(open(cikti)) if os.path.exists(cikti) else {}
    eski.update({r['no']: r for r in sonuc})
    json.dump(eski, open(cikti, 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
