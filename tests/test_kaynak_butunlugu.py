"""Kaynak bütünlüğü testleri.

1. results/kaynak_kaydi/<TUR>.json kayıtlarının alanları tam mı (scripts/kaynak_indir.py'nin belgelediği alanlar).
2. 'tamam' durumundaki her kaydın dosyası varsa sha256'sı ve bayt sayısı uyuşuyor mu (dosya yoksa o kayıt atlanır;
   hiçbir dosya yoksa test atlanır). kulliyat_genis/ git dışıdır; klonda bu test atlanır.
3. 'tamam' kayıtların hiçbiri mevzuat.gov.tr'nin "404 - Sayfa Bulunamadı" sayfası olmamalı (kaynak_indir.py 404'ü
   tanır ve metni Bedesten içerik ucundan alır).
4. results/korpus_manifest.json ile corpus/ uyuşuyor mu (corpus yoksa atlanır). korpus_manifest.py --dogrula ile aynı
   kural: eksik ya da değişmiş dosya hatadır, fazlalık yalnız uyarıdır.
5. scripts/degisiklik_kontrol.py karşılaştırma işlevleri (ağsız, sahte sayfalarla).
"""
import glob
import hashlib
import json
import os
import re
import sys
import warnings

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
KAYIT = os.path.join(ROOT, 'results', 'kaynak_kaydi')
GENIS = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))
CORPUS = os.path.join(ROOT, 'corpus')
MANIFEST = os.path.join(ROOT, 'results', 'korpus_manifest.json')

ORTAK = ('tur', 'tur_id', 'no', 'tertip', 'ad', 'mevzuat_id', 'rg_tarih', 'rg_sayi', 'guncelleme_tarihi', 'url',
         'erisim_zamani', 'durum', 'dosya', 'onceki_sha256')
OZET = ('bayt_html', 'sha256_html', 'bayt_metin', 'sha256_metin')
HEX64 = re.compile(r'^[0-9a-f]{64}$')
ZAMAN = re.compile(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$')


def kayit_dosyalari():
    return sorted(p for p in glob.glob(os.path.join(KAYIT, '*.json'))
                  if os.path.basename(p) not in ('ozet.json', 'eksikler.json'))


def tum_kayitlar():
    for p in kayit_dosyalari():
        d = json.load(open(p))
        for b in d['belgeler']:
            yield os.path.basename(p), d, b


@pytest.fixture(scope='module')
def kayitlar():
    if not kayit_dosyalari():
        pytest.skip('results/kaynak_kaydi altında kayıt yok')
    return list(tum_kayitlar())


def test_kayit_dosyasi_ust_alanlari():
    if not kayit_dosyalari():
        pytest.skip('kayıt yok')
    for p in kayit_dosyalari():
        d = json.load(open(p))
        for alan in ('tur', 'aciklama', 'metin_ucu', 'liste_ucu', 'klasor', 'belge_sayisi', 'belgeler'):
            assert alan in d, (p, alan)
        assert d['belge_sayisi'] == len(d['belgeler']), p
        assert os.path.basename(p) == f'{d["tur"]}.json'
        anahtarlar = [(b['no'], str(b['tertip'])) for b in d['belgeler']]
        assert len(anahtarlar) == len(set(anahtarlar)), f'{p}: yinelenen (no, tertip)'


def test_kayit_alanlari_tam(kayitlar):
    hatalar = []
    for ad, d, b in kayitlar:
        k = f'{ad}:{b.get("no")}_{b.get("tertip")}'
        eksik = [a for a in ORTAK if a not in b]
        if eksik:
            hatalar.append((k, 'eksik alan', eksik))
            continue
        if b['tur'] != d['tur']:
            hatalar.append((k, 'tür uyuşmuyor'))
        if b['durum'] not in ('tamam', 'bos', 'hata'):
            hatalar.append((k, 'bilinmeyen durum', b['durum']))
        if not ZAMAN.match(b['erisim_zamani'] or ''):
            hatalar.append((k, 'erişim zamanı biçimi', b['erisim_zamani']))
        if f'MevzuatTur={b["tur_id"]}&MevzuatNo={b["no"]}&MevzuatTertip={b["tertip"]}' not in (b['url'] or ''):
            hatalar.append((k, 'adres kayıtla uyuşmuyor', b['url']))
        if b['durum'] in ('tamam', 'bos'):
            for a in OZET:
                if a not in b:
                    hatalar.append((k, 'eksik özet alanı', a))
            for a in ('sha256_html', 'sha256_metin'):
                if a in b and not HEX64.match(b[a] or ''):
                    hatalar.append((k, 'sha256 biçimi', a))
        if b['durum'] == 'tamam' and b['dosya'] != f'{b["tur"]}/{b["no"]}_{b["tertip"]}.txt':
            hatalar.append((k, 'dosya yolu', b['dosya']))
        if b['durum'] == 'hata' and not b.get('hata'):
            hatalar.append((k, 'hata kaydında hata iletisi yok'))
    assert not hatalar, hatalar[:20]


def test_tamam_kayitlarin_sha256_dosyayla_uyusur(kayitlar):
    denetlenen, hatalar = 0, []
    for _, _, b in kayitlar:
        if b.get('durum') != 'tamam' or not b.get('dosya'):
            continue
        f = os.path.join(GENIS, b['dosya'])
        if not os.path.exists(f):
            continue
        veri = open(f, 'rb').read()
        denetlenen += 1
        if hashlib.sha256(veri).hexdigest() != b['sha256_metin'] or len(veri) != b['bayt_metin']:
            hatalar.append(b['dosya'])
    if denetlenen == 0:
        pytest.skip('kulliyat_genis/ altında kayıtlı dosya yok (git dışı)')
    assert not hatalar, f'{len(hatalar)}/{denetlenen} dosya kayıttaki sha256 ile uyuşmuyor: {hatalar[:20]}'


def test_tamam_kayitlar_404_sayfasi_degil(kayitlar):
    sayfa_yok = []
    for _, _, b in kayitlar:
        if b.get('durum') != 'tamam' or not b.get('dosya'):
            continue
        f = os.path.join(GENIS, b['dosya'])
        if os.path.exists(f) and '404 - Sayfa Bulunamad' in open(f, encoding='utf-8', errors='ignore').read():
            sayfa_yok.append(b['dosya'])
    assert not sayfa_yok, f'{len(sayfa_yok)} "tamam" kayıt 404 sayfası: {sayfa_yok[:10]}'


def test_korpus_manifest_uyusur():
    if not os.path.isdir(CORPUS):
        pytest.skip('corpus/ yok (git dışı)')
    import korpus_manifest as KM
    m = json.load(open(MANIFEST))
    yerel = KM.dosyalar()
    eksik = sorted(set(m['dosyalar']) - set(yerel))
    degisen = sorted(k for k in set(m['dosyalar']) & set(yerel) if m['dosyalar'][k]['sha256'] != yerel[k]['sha256'])
    fazla = sorted(set(yerel) - set(m['dosyalar']))
    if fazla:
        warnings.warn(f'manifestte olmayan {len(fazla)} külliyat dosyası: {fazla[:10]}')
    assert not eksik, f'eksik {len(eksik)}: {eksik[:10]}'
    assert not degisen, f'değişmiş {len(degisen)}: {degisen[:10]}'
    assert len(m['dosyalar']) == m['dosya_sayisi']
    assert KM.ozet(m['dosyalar']) == m['ozet_sha256']


# ------------------------------------------------------------------ degisiklik_kontrol (ağsız)

def test_degisiklik_karsilastir():
    import degisiklik_kontrol as D
    kulliyat = [{'no': 1, 'tertip': 5, 'ad': 'A KANUNU'}, {'no': 2, 'tertip': 5, 'ad': 'B  KANUNU'},
                {'no': 3, 'tertip': 3, 'ad': 'C KANUNU'}]
    guncel = [dict(no='1', tertip=5, ad='A KANUNU', guncelleme_tarihi=None),
              dict(no='2', tertip=5, ad='B KANUNU', guncelleme_tarihi='2026-12-01'),
              dict(no='4', tertip=5, ad='D KANUNU', guncelleme_tarihi=None)]
    s = D.karsilastir(kulliyat, guncel)
    assert [x['no'] for x in s['yeni_kanunlar']] == ['4']
    assert [str(x['no']) for x in s['listeden_cikanlar']] == ['3']
    assert s['ad_degisenler'] == []  # yalnız boşluk farkı değişiklik sayılmaz
    assert s['guncelleme_degisenler'] is None
    # Önceki listede alan bütünüyle boşsa "değişen yok" (0) değil, "karşılaştırılamadı" (None) çıkmalı.
    onceki = [dict(no='2', tertip=5, guncelleme_tarihi=None), dict(no='1', tertip=5, guncelleme_tarihi=None)]
    s2 = D.karsilastir(kulliyat, guncel, onceki)
    assert s2['guncelleme_degisenler'] is None and s2['sayilar']['guncelleme_degisen'] is None
    assert s2['guncelleme_karsilastirmasi'].startswith('yapılamadı')
    assert s2['sayilar']['guncelleme_tarihi_dolu'] == 1
    # İki listede de alan doluysa değişen yakalanır.
    onceki = [dict(no='2', tertip=5, guncelleme_tarihi='2026-11-01'), dict(no='1', tertip=5, guncelleme_tarihi=None)]
    s3 = D.karsilastir(kulliyat, guncel, onceki)
    assert [(x['no'], x['onceki'], x['guncel']) for x in s3['guncelleme_degisenler']] == [('2', '2026-11-01', '2026-12-01')]


def test_degisiklik_liste_ve_metin_ag_olmadan():
    import degisiklik_kontrol as D
    sayfalar = {1: [{'mevzuatNo': 10, 'mevzuatTertip': 5, 'mevzuatAdi': 'X  KANUNU'}],
                2: [{'mevzuatNo': 11, 'mevzuatTertip': 5, 'mevzuatAdi': 'Y KANUNU'}]}
    g = D.bedesten_liste(0, sayfa_isle=lambda s: {'total': 2, 'mevzuatList': sayfalar.get(s, [])})
    assert g['alinan'] == 2 and g['istek'] == 2 and g['liste'][0]['ad'] == 'X KANUNU'
    metin = 'm' * 2000
    manifest = {'dosyalar': {'10.txt': {'sha256': hashlib.sha256(metin.encode()).hexdigest()},
                             '11.txt': {'sha256': '0' * 64}}}
    r = D.metin_karsilastir([{'no': '10', 'tertip': 5}, {'no': '11', 'tertip': 5}, {'no': '12', 'tertip': 5}],
                            manifest, 0, getir=lambda no, ter: metin)
    assert [x['durum'] for x in r] == ['ayni', 'farkli', 'manifestte_yok']
    # 404 sayfası (1500 karakteri geçse de) metin değişikliği sayılmaz
    sayfa_yok = 'x' * 3000 + ' 404 - Sayfa Bulunamadı '
    r = D.metin_karsilastir([{'no': '10', 'tertip': 5}], manifest, 0, getir=lambda no, ter: sayfa_yok)
    assert r[0]['durum'] == 'sayfa_yok'
