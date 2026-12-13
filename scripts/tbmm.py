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
"""
import concurrent.futures as cf
import html
import json
import os
import re
import subprocess
import sys
import unicodedata
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIR = os.path.join(ROOT, 'corpus', 'tbmm')
BASE = ('https://www5.tbmm.gov.tr/tutanaklar/KANUNLAR_KARARLAR/kanuntbmmc{c:03d}/kanuntbmmc{c:03d}/'
        'kanuntbmmc{c:03d}{n:05d}.pdf')
CILT = range(1, 141)
# Elle bulunan/verilen kaynaklar (GUID'li adresler numaradan türetilemez): numara -> {url, nereden}
_KAYNAK = os.path.join(ROOT, 'scripts', 'tbmm_kaynaklar.json')
ELLE = {n: v['url'] for n, v in json.load(open(_KAYNAK)).items()} if os.path.exists(_KAYNAK) else {}
UA = {'User-Agent': 'Mozilla/5.0'}


def _ocr_dil():
    try:
        diller = subprocess.run(['tesseract', '--list-langs'], capture_output=True, text=True).stdout.split()
    except FileNotFoundError:
        return 'eng'
    return 'tur' if 'tur' in diller else 'eng'  # Türkçe veri yoksa İngilizce: yalnızca sayı ve anahtar sözcük için yeter


OCR_DIL = _ocr_dil()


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


def ocr(pdf):
    """Metin katmanı yoksa (ya da bozuksa) tesseract ile oku."""
    stem = pdf[:-4]
    subprocess.run(['pdftoppm', '-r', '200', '-png', pdf, stem], capture_output=True)
    out = []
    import glob
    for p in sorted(glob.glob(stem + '-*.png')):
        r = subprocess.run(['tesseract', p, '-', '-l', OCR_DIL], capture_output=True, text=True)
        out.append(r.stdout)
        os.remove(p)
    return '\n'.join(out)


def pdf_metin(n, c):
    os.makedirs(DIR, exist_ok=True)
    pdf = os.path.join(DIR, f'{n}_c{c:03d}.pdf')
    if not os.path.exists(pdf):
        b = urllib.request.urlopen(urllib.request.Request(pdf_url(n, c), headers=UA), timeout=90).read()
        open(pdf, 'wb').write(b)
    t = subprocess.run(['pdftotext', '-layout', pdf, '-'], capture_output=True, text=True).stdout
    if len(re.sub(r'\s+', '', t)) < 200:
        t = ocr(pdf)
    return t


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
        t = pdf_metin(n, c)
        adaylar.append(dict(c=c, t=t, benz=benzerlik(ad or '', t), **kunye(t)))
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
                kabul=s['kabul'], yil=s['yil'], madde_sayisi=s['madde_sayisi'], benzerlik=round(s['benz'], 2), metin=s['t'])


def yenile():
    """Ağ kullanmadan: indirilmiş metinlerden künyeyi (kabul tarihi, madde sayısı) yeniden hesaplar."""
    cikti = os.path.join(ROOT, 'results', 'tbmm_kanunlar.json')
    veri = json.load(open(cikti))
    for n, r in veri.items():
        p = os.path.join(DIR, f'{n}.txt')
        if os.path.exists(p):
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
