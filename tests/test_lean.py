"""Mevzuat.Hukuk Lean modeli ve scripts/gen_hukuk.py için testler.

Çalıştırma: uv run --no-project --with pytest --with openpyxl python -m pytest tests/test_lean.py
`lake` bulunamazsa Lean derlemesi gerektiren testler atlanır; corpus/ yoksa üretici testleri atlanır.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
ALTIN = os.path.join(ROOT, 'tests', 'lean')


def lake():
    yol = shutil.which('lake') or os.path.expanduser('~/.elan/bin/lake')
    return yol if os.path.exists(yol) else None


LAKE_YOK = pytest.mark.skipif(lake() is None, reason='lake bulunamadı (elan kurulu değil)')
KORPUS_YOK = pytest.mark.skipif(not os.path.exists(os.path.join(ROOT, 'corpus', '5237.txt')),
                                reason='corpus/ yok (git dışı külliyat)')


def lean_derle(metin):
    with tempfile.TemporaryDirectory(prefix='mevzuat_test_') as d:
        yol = os.path.join(d, 'Test.lean')
        open(yol, 'w', encoding='utf-8').write(metin)
        p = subprocess.run([lake(), 'env', 'lean', '-DmaxErrors=100000', yol], cwd=ROOT, capture_output=True, text=True)
        return p.returncode, p.stdout + p.stderr


@pytest.fixture(scope='module')
def G():
    import gen_hukuk
    return gen_hukuk


@pytest.fixture(scope='module')
def altin_cikarim():
    return json.load(open(os.path.join(ALTIN, 'altin_cikarim.json'), encoding='utf-8'))


# ---------------------------------------------------------------- Python çıkarım altın testleri (Lean gerekmez)

def test_anahtar_coz(G, altin_cikarim):
    for girdi, beklenen in altin_cikarim['anahtar']:
        assert G.anahtar_coz(girdi) == (tuple(beklenen) if beklenen else None), girdi


def test_atif_cikarimi(G, altin_cikarim):
    for v in altin_cikarim['atif']:
        bulunan = G.atiflari_cikar(v['kaynak'], v['metin'])
        beklenen = [(tuple(k), tuple(y) if y else None) for k, y in v['beklenen']]
        assert sorted(bulunan, key=str) == sorted(beklenen, key=str), v['ad']


def test_madde_durumu(G, altin_cikarim):
    from scan import isrep
    for govde, beklenen in altin_cikarim['madde_durumu']:
        assert G.madde_durumu(govde, isrep(govde)) == beklenen, govde[:40]


def test_aralik_basligi(G, altin_cikarim):
    for metin, beklenen in altin_cikarim['aralik']:
        m = G.ARALIK.search(metin)
        if beklenen is None:
            assert m is None, metin
        else:
            assert m is not None, metin
            onek = (m.group(1) or '').strip() or None
            assert [onek, int(m.group(2)), int(m.group(3))] == beklenen, metin


def test_dayanak_duzelt(G, altin_cikarim):
    for girdi, beklenen in altin_cikarim['dayanak']:
        assert G.dayanak_duzelt(girdi) == beklenen


def test_turk_alfabesi(G):
    assert len(G.ALFABE) == 29
    assert G.harf_sira('C') < G.harf_sira('Ç') < G.harf_sira('D')
    assert G.harf_sira('I') < G.harf_sira('İ') < G.harf_sira('J')


# ---------------------------------------------------------------- Lean modeli altın testleri

def olay_lean(o):
    tur, gun = o[0], o[1]
    g = 'none' if gun is None else f'(some {gun})'
    if tur == 'giris':
        return f'.yururlugeGiris {g}'
    if tur == 'ilga':
        return f'.ilga {g} "altın"'
    if tur == 'iptal':
        return f'.iptal (some ⟨"E.altın", "K.altın", none, some {o[2]}⟩) {g}'
    if tur == 'kaldirmaninIptali':
        return f'.kaldirmaninIptali none {g}'
    raise ValueError(tur)


def model_lean(veri):
    G = __import__('gen_hukuk')
    v = veri['veriGunu']
    satir = ['import MevzuatLean.Hukuk', 'open Mevzuat.Hukuk', '']
    adlar = []
    for ad, n in veri['normlar'].items():
        maddeler = sorted(((G.kod(tuple(m)), m, o) for m, o in n['maddeler']), key=lambda t: t[0])
        items = [(k, f'⟨{G.mno_lean(tuple(m))}, [{", ".join(olay_lean(x) for x in o)}], [], false⟩') for k, m, o in maddeler]
        satir.append(f'def n_{ad} : NormVerisi := ⟨⟨.kanun, {n["no"]}, none⟩, [{", ".join(olay_lean(x) for x in n["olaylar"])}], '
                     f'{G.agac(items)}, {"true" if n["tamListe"] else "false"}, {v}⟩')
        satir.append(f'example : n_{ad}.maddeler.sirali = true := by decide')
        adlar.append(f'n_{ad}')
    yol = ', '.join(f'⟨.genel, .norm ⟨.kanun, {y["kapsam_norm"]}, none⟩, none, "{y["dayanak"]}", some {y["gun"]}, {v}⟩'
                    for y in veri['yollamalar'])
    gec = ', '.join(f'⟨.norm ⟨.kanun, {g["kapsam_norm"]}, none⟩, "{g["dayanak"]}", some {g["bitis"]}⟩' for g in veri['gecis'])
    satir.append(f'def db : Veritabani := ⟨[{", ".join(adlar)}], false, [{yol}], false, [{gec}]⟩')
    yer = '⟨⟨.kanun, 1, none⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩'
    for i, c in enumerate(veri['vakalar']):
        hedef = f'⟨⟨.kanun, {c["norm"]}, none⟩, ' + ('none' if c['madde'] is None else f'some ⟨{G.mno_lean(tuple(c["madde"]))}, none, none⟩') + '⟩'
        satir.append(f'-- {c["ad"]}')
        satir.append(f'theorem vaka_{i} : atifSonucu db ⟨{yer}, {hedef}, {c["gun"]}⟩ = {c["beklenen"]} := by decide')
    return '\n'.join(satir) + '\n'


@LAKE_YOK
def test_lean_model_altin():
    veri = json.load(open(os.path.join(ALTIN, 'altin_model.json'), encoding='utf-8'))
    kod, cikti = lean_derle(model_lean(veri))
    assert kod == 0 and ' error' not in cikti, cikti[:3000]


@LAKE_YOK
def test_lean_model_altin_yanlis_beklenen_reddedilir():
    """Her vakanın beklenen değeri yanlış bir değerle değiştirilince derleme reddetmeli."""
    veri = json.load(open(os.path.join(ALTIN, 'altin_model.json'), encoding='utf-8'))
    for c in veri['vakalar']:
        c['beklenen'] = '.bilinmiyor' if c['beklenen'] != '.bilinmiyor' else '.tamam'
    kod, cikti = lean_derle(model_lean(veri))
    hatalar = len(re.findall(r': error', cikti))
    assert kod != 0
    assert hatalar == len(veri['vakalar']), cikti[:2000]


# ---------------------------------------------------------------- Üretici, derleme ve aksiyom denetimi

@KORPUS_YOK
def test_uretici_depodaki_dosyalarla_ayni(G, tmp_path):
    """gen_hukuk.py yeniden çalıştırılınca depodaki üretilmiş dosyalar değişmemeli."""
    G._kanun.clear()
    v, t, j = tmp_path / 'v.lean', tmp_path / 't.lean', tmp_path / 'j.json'
    sayilar = G.main(gen_veri=str(v), gen_teorem=str(t), json_cikti=str(j))
    assert v.read_text(encoding='utf-8') == open(G.GEN_VERI, encoding='utf-8').read()
    assert t.read_text(encoding='utf-8') == open(G.GEN_TEOREM, encoding='utf-8').read()
    depo = json.load(open(G.JSON_CIKTI, encoding='utf-8'))
    assert depo['sayilar'] == sayilar
    assert json.loads(j.read_text(encoding='utf-8'))['kayitlar'] == depo['kayitlar']


def test_lean_teoremleri_json_tutarli():
    d = json.load(open(os.path.join(ROOT, 'results', 'lean_teoremleri.json'), encoding='utf-8'))
    t = open(os.path.join(ROOT, 'MevzuatLean', 'Gen', 'HukukTeoremleri.lean'), encoding='utf-8').read().split('\n')
    bulgu = [k for k in d['kayitlar'] if k.get('teorem_turu') == 'bulgu']
    assert len(bulgu) == d['sayilar']['bulgu_teoremi']
    assert all(k['insan_dogrulamasi'] == 'incelenmedi' for k in d['kayitlar'])
    for k in d['kayitlar']:
        if k['teorem']:
            ad = k['teorem'].split('.')[-1]
            assert t[k['satir'] - 1].startswith(f'theorem {ad} :'), k['kimlik']
        else:
            assert k.get('teorem_yok_nedeni'), k['kimlik']
    assert len({k['kimlik'] for k in d['kayitlar']}) == len(d['kayitlar'])
    # Kimlik biçimi (ortak kural): ML-A<aday id>, ML-H<no>
    assert all(re.fullmatch(r'ML-[AH]\d+', k['kimlik']) for k in d['kayitlar'])


def test_yasak_sozcuk_yok():
    for kok, _, dosyalar in os.walk(os.path.join(ROOT, 'MevzuatLean')):
        for f in dosyalar:
            if f.endswith('.lean'):
                metin = open(os.path.join(kok, f), encoding='utf-8').read()
                assert not re.search(r'\b(sorry|admit|native_decide)\b|\+native', metin), f
                assert not re.search(r'(?m)^\s*axiom\s', metin), f


@LAKE_YOK
def test_aksiyom_denetimi():
    p = subprocess.run([lake(), 'env', 'lean', os.path.join(ROOT, 'scripts', 'AksiyomDenetimi.lean')], cwd=ROOT,
                       capture_output=True, text=True)
    m = re.search(r'HUKUK_TEOREM (\d+) STANDART_AKSIYOMLU (\d+) AKSIYOMSUZ (\d+) YASAK (\d+)', p.stdout)
    assert m, (p.stdout + p.stderr)[:2000]
    assert int(m.group(4)) == 0
    assert 'HUKUK_YASAK' not in p.stdout
    # Kaynakta yazılmış teorem sayısı results/lean_teoremleri.json sayılarıyla aynı olmalı.
    ana = re.search(r'HUKUK_ANA_TEOREM (\d+)', p.stdout)
    s = json.load(open(os.path.join(ROOT, 'results', 'lean_teoremleri.json'), encoding='utf-8'))['sayilar']
    assert ana and int(ana.group(1)) == (s['bulgu_teoremi'] + s['celiski_teoremi'] + s['veri_butunlugu_teoremi']
                                         + s['genel_teorem']), p.stdout[:500]
    for ad, aks in re.findall(r'HUKUK_AKS (\S+): \[([^\]]*)\]', p.stdout):
        assert set(a.strip() for a in aks.split(',')) <= {'propext', 'Quot.sound', 'Classical.choice'}, ad
    # Mevcut özet satırı (tutarlilik.py okur) ayrı kalmalı: yalnız injEq teoremleri propext'e dayanır.
    eski = re.findall(r'^.*?AKSIYON (\S+): \[([^\]]*)\]', p.stdout, re.M)
    assert all(n.endswith('.injEq') and a.strip() == 'propext' for n, a in eski)


@LAKE_YOK
@KORPUS_YOK
def test_negatif_kontroller():
    p = subprocess.run([sys.executable, '-I', os.path.join(ROOT, 'scripts', 'lean_negatif_kontrol.py')], cwd=ROOT,
                       capture_output=True, text=True, timeout=1200)
    assert p.returncode == 0, p.stdout[-3000:] + p.stderr[-2000:]
    assert re.search(r'(\d+)/\1 negatif kontrol geçti', p.stdout)


def test_benzersiz_onerme_sayisi_dosyadan():
    """JSON'daki benzersiz önerme sayısı, teorem dosyasındaki önermelerden yeniden sayılınca aynı çıkmalı."""
    d = json.load(open(os.path.join(ROOT, 'results', 'lean_teoremleri.json'), encoding='utf-8'))
    t = open(os.path.join(ROOT, 'MevzuatLean', 'Gen', 'HukukTeoremleri.lean'), encoding='utf-8').read()
    govdeler = re.findall(r'(?ms)^theorem (ml_\S+) :\n(.*?):= by decide \+kernel', t)
    assert len(govdeler) == d['sayilar']['bulgu_teoremi']
    assert len({re.sub(r'\s+', ' ', g) for _, g in govdeler}) == d['sayilar']['benzersiz_onerme']
