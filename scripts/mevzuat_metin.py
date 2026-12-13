#!/usr/bin/env python3
"""mevzuat.gov.tr'nin ikinci metin adresi: /MevzuatMetin/<tür>.<tertip>.<no>.<pdf|doc>

Neden: `MevzuatFihristDetayIframe` bazı mevzuat için boş sayfa kabuğu döndürür (64.854 bayt, 'Mevzuat Bilgi Sistemi'),
oysa aynı mevzuatın Word/PDF dosyası bu adreste durabilir (ör. 2279 sayılı Kanun: 1.3.2279.doc, KHK 90: 4.5.90.doc).
Adres yanlış tür/tertip için de HTTP 200 ve aynı HTML kabuğunu döndürür; geçerlilik içerik imzasıyla anlaşılır
(Word: D0 CF 11 E0, PDF: %PDF) ve metinde en az bir 'Madde N' başlığı aranır.

Tür: 1 = Kanun, 4 = KHK (diğer türler denenmedi). Tertip: 5 (1960 sonrası), 3 (1960 öncesi), 4.
Metin birleştirilmiş (değişiklik ve mülga notları işlenmiş) hâlidir, ama dosya eski bir döküm olabilir
(90 sayılı KHK dosyasının üst bilgisinde oluşturma tarihi 3/10/2012). Üst bilgideki tarihi ve son değişiklik
notunu kontrol edin; güncellik garantisi yoktur.

Çıktı: corpus/mm/<tür>.<tertip>.<no>.txt (git dışı), results/mevzuat_metin.json
Çalıştırma: python3 scripts/mevzuat_metin.py 2279 90:khk 7073 ...   (numara[:khk])
            python3 scripts/mevzuat_metin.py --okunamayan            (okunamayan 24 kanun)
            python3 scripts/mevzuat_metin.py --kaldiran              (yollamasız bulguların okunamayan kaldıran metinleri)
"""
import json
import os
import re
import subprocess
import sys
import time
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIR = os.path.join(ROOT, 'corpus', 'mm')
BASE = 'https://www.mevzuat.gov.tr/MevzuatMetin/{tur}.{tertip}.{no}.{ext}'
UA = {'User-Agent': 'Mozilla/5.0'}
TERTIP = (5, 3, 4)


def indir(tur, tertip, no, ext):
    """Geçerli dosya baytları ya da None (boş sayfa kabuğu, 404, ağ hatası)."""
    time.sleep(0.7)
    try:
        b = urllib.request.urlopen(urllib.request.Request(BASE.format(tur=tur, tertip=tertip, no=no, ext=ext),
                                                           headers=UA), timeout=90).read()
    except Exception:
        return None
    if ext == 'doc' and b[:4] == b'\xd0\xcf\x11\xe0':
        return b
    if ext == 'pdf' and b[:4] == b'%PDF':
        return b
    return None


def metne_cevir(yol, ext):
    if ext == 'doc':
        cikti = yol[:-4] + '.txt'
        r = subprocess.run(['textutil', '-convert', 'txt', '-encoding', 'UTF-8', '-output', cikti, yol], capture_output=True)
        if r.returncode != 0:  # macOS dışı: antiword
            r = subprocess.run(['antiword', '-m', 'UTF-8.txt', yol], capture_output=True, text=True)
            return r.stdout
        return open(cikti, encoding='utf-8', errors='ignore').read()
    r = subprocess.run(['pdftotext', yol, '-'], capture_output=True, text=True)
    return r.stdout


def temizle(t):
    t = t.replace('\u00a0', ' ').replace('\f', '\n')
    t = re.sub(r'[ \t]+', ' ', t)
    return re.sub(r'\n\s*\n+', '\n', t)


def gecerli(t):
    return len(t) > 300 and re.search(r'(?im)^\s*(?:(?:geçici|ek|mükerrer)\s+)?madde\s+\d+', t) is not None


def uye(tur, no):
    """Bir mevzuat için tür/tertip/biçim kombinasyonlarını dener; ilk geçerli metni döndürür."""
    os.makedirs(DIR, exist_ok=True)
    for ter in TERTIP:
        for ext in ('doc', 'pdf'):
            kod = f'{tur}.{ter}.{no}'
            yol = os.path.join(DIR, f'{kod}.{ext}')
            b = open(yol, 'rb').read() if os.path.exists(yol) else indir(tur, ter, no, ext)
            if not b:
                continue
            open(yol, 'wb').write(b)
            t = temizle(metne_cevir(yol, ext))
            if gecerli(t):
                open(os.path.join(DIR, f'{kod}.txt'), 'w', encoding='utf-8').write(t)
                return dict(no=str(no), tur=tur, tertip=ter, bicim=ext, karakter=len(t),
                            madde=len(set(re.findall(r'(?im)^\s*(?:(?:geçici|ek|mükerrer)\s+)?madde\s+(\d+)', t))))
    return None


def istekler(argv):
    if argv[:1] == ['--okunamayan']:
        liste = json.load(open(os.path.join(ROOT, 'results', 'okunamayan_kanunlar.json')))['kanun']
        return [(1, str(k['no'])) for k in liste]
    if argv[:1] == ['--kaldiran']:
        yt = json.load(open(os.path.join(ROOT, 'results', 'yollama_taramasi.json')))
        d = {x['id']: x for x in json.load(open(os.path.join(ROOT, 'results', 'dogrulanan.json')))['kabul']}
        out = []
        for i, v in yt.items():
            if v['durum'] != 'okunamadi':
                continue
            eden = d[int(i)].get('mulga_eden') or ''
            for no in v['okunamayan']:
                khk = re.search(rf'KHK[ \-]*{no}\b', eden) is not None
                if (4 if khk else 1, no) not in out:
                    out.append((4 if khk else 1, no))
        return out
    out = []
    for a in argv:
        n, _, k = a.partition(':')
        out.append((4 if k == 'khk' else 1, n))
    return out


def main():
    sonuc_yol = os.path.join(ROOT, 'results', 'mevzuat_metin.json')
    kayit = json.load(open(sonuc_yol)) if os.path.exists(sonuc_yol) else {}
    for tur, no in istekler(sys.argv[1:]):
        anahtar = f'{tur}:{no}'
        r = uye(tur, no)
        kayit[anahtar] = r or dict(no=no, tur=tur, durum='bulunamadi')
        print(anahtar, 'bulundu' if r else 'bulunamadı', r or '', flush=True)
    json.dump(dict(sorted(kayit.items())), open(sonuc_yol, 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
