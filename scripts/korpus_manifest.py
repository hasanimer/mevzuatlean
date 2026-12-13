#!/usr/bin/env python3
"""Külliyatın (corpus/) sha256 manifestini yazar ya da yerel külliyatı manifestle karşılaştırır.

Neden: Bu projenin bütün sayıları tek bir metin anlık görüntüsüne dayanır ve mevzuat değişir. Manifest, hangi dosyanın hangi
içerikle kullanıldığını sabitler; tek bir özet değerle (`ozet_sha256`) anılabilir. Külliyatın kendisi depoda yoktur (git dışı).

Kapsam: corpus/ altındaki bütün dosyalar; önbellek, günlük ve `.yok` işaretleri (_ayristirma.pkl*, _indir.log, *.yok,
.DS_Store) hariç. Özet: '<corpus'a göre yol>\\t<sha256>\\n' satırlarının yola göre sıralı birleşiminin sha256'sı.

Çıktı: results/korpus_manifest.json
Çalıştırma: python3 scripts/korpus_manifest.py             (manifesti yazar)
            python3 scripts/korpus_manifest.py --dogrula    (yerel külliyatı manifestle karşılaştırır; eksik ya da
                                                             değişmiş dosya varsa çıkış kodu 1, fazlalık yalnız uyarıdır)
"""
import hashlib
import json
import os
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS = os.path.join(ROOT, 'corpus')
YOL = os.path.join(ROOT, 'results', 'korpus_manifest.json')
VERI_TARIHI = '10-11 Aralık 2026'  # mevzuat.gov.tr indirme tarihi; külliyat yeniden indirilirse güncelleyin
HARIC = ('_ayristirma.pkl', '_indir.log', '.DS_Store')
DIZIN_ACIKLAMA = {
    '': 'mevzuat.gov.tr kanun metni (MevzuatFihristDetayIframe) ve indirme listeleri (_kanunlar.json, _mulga*.json)',
    'khk': 'KHK metinleri (mevzuat.gov.tr ya da Resmî Gazete)',
    'kaldiran': 'kaldıran kanun metinleri (mevzuat.gov.tr; 6771 için Resmî Gazete)',
    'mm': 'mevzuat.gov.tr MevzuatMetin Word/PDF dosyaları ve metne çevrilmiş hâlleri',
    'tbmm': 'TBMM Kanunlar Dergisi/KKBS özgün metinleri',
    'mulga': 'bütünüyle mülga kanunların metni (mevzuat.gov.tr)',
}


def sha256(yol):
    h = hashlib.sha256()
    with open(yol, 'rb') as f:
        for blok in iter(lambda: f.read(1 << 20), b''):
            h.update(blok)
    return h.hexdigest()


def dosyalar():
    out = {}
    for d, _, fs in os.walk(CORPUS):
        for f in fs:
            if f.startswith(HARIC) or f.endswith('.yok'):
                continue
            p = os.path.join(d, f)
            out[os.path.relpath(p, CORPUS).replace(os.sep, '/')] = dict(bayt=os.path.getsize(p), sha256=sha256(p))
    return dict(sorted(out.items()))


def ozet(d):
    return hashlib.sha256(''.join(f'{k}\t{v["sha256"]}\n' for k, v in sorted(d.items())).encode('utf-8')).hexdigest()


def yaz():
    d = dosyalar()
    dizin = {}
    for k in d:
        ust = k.split('/')[0] if '/' in k else ''
        dizin[ust] = dizin.get(ust, 0) + 1
    toplam, ozet_degeri = sum(v['bayt'] for v in d.values()), ozet(d)
    m = dict(veri_tarihi=VERI_TARIHI, uretim_zamani=time.strftime('%Y-%m-%d %H:%M'), dosya_sayisi=len(d),
             toplam_bayt=toplam, ozet_sha256=ozet_degeri,
             dizinler={(k or '(kök)'): dict(dosya=n, aciklama=DIZIN_ACIKLAMA.get(k, '')) for k, n in sorted(dizin.items())},
             dosyalar=d)
    json.dump(m, open(YOL, 'w'), ensure_ascii=False, indent=0)
    print(f'{len(d)} dosya, {toplam / 1e6:.0f} MB, özet {ozet_degeri[:16]}… -> {YOL}')


def dogrula():
    """(eksik, değişmiş, fazla) listeleri döndürür."""
    m = json.load(open(YOL))
    yerel = dosyalar()
    eksik = sorted(set(m['dosyalar']) - set(yerel))
    degisen = sorted(k for k in set(m['dosyalar']) & set(yerel) if m['dosyalar'][k]['sha256'] != yerel[k]['sha256'])
    fazla = sorted(set(yerel) - set(m['dosyalar']))
    return eksik, degisen, fazla


def main():
    if not os.path.isdir(CORPUS):
        sys.exit('corpus/ yok (git dışıdır; scripts/fetch.py ile indirilir)')
    if '--dogrula' not in sys.argv:
        return yaz()
    if not os.path.exists(YOL):
        sys.exit(f'manifest yok: {YOL}')
    eksik, degisen, fazla = dogrula()
    print(f'eksik {len(eksik)}, değişmiş {len(degisen)}, fazla {len(fazla)}')
    for ad, liste in (('EKSİK', eksik), ('DEĞİŞMİŞ', degisen), ('FAZLA (uyarı)', fazla)):
        for k in liste[:10]:
            print(f'  {ad}: {k}')
    sys.exit(1 if eksik or degisen else 0)


if __name__ == '__main__':
    main()
