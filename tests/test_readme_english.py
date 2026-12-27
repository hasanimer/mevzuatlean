"""İngilizce README şablonu (docs/README.en.sablon.md) üreticiyle eksiksiz dolar mı? Dosya yazmaz."""
import json
import re

import pytest

import grafik_uret as G


@pytest.fixture(scope='module')
def uretim():
    # veri(), results/adaylar_ham.json varsa tarama_ozeti.json'u yeniden yazar; test hiçbir dosyaya yazmamalı.
    mp = pytest.MonkeyPatch()
    mp.setattr(G.json, 'dump', lambda *a, **k: None)
    try:
        S = G.veri()
        metin = G.readme(S, 'README.en')
    finally:
        mp.undo()
    return S, metin


def test_yer_tutucu_kalmadi(uretim):
    _, metin = uretim
    assert not re.findall(r'\{\{\w+\}\}', metin)
    assert metin.startswith('<!-- Generated from docs/README.en.sablon.md')


def test_baglantilar_ve_bolumler(uretim):
    _, metin = uretim
    for parca in ('https://mevzuat.hasanimer.com/', '(README.md)', 'https://mevzuat.hasanimer.com/#/indir',
                  '(REPRODUCE.md)', 'actions/workflows/lean.yml/badge.svg', '## How it works',
                  '## What Lean proves, and what it does not', 'WHAT_LEAN_PROVES.md', 'LIMITATIONS.md',
                  'METHODOLOGY.md', 'AUDIT.md', 'DATA_DICTIONARY.md', 'ARCHITECTURE.md', 'CITATION.cff',
                  'https://mevzuat.hasanimer.com/#/bulgu/ML-A257', f'Lean_4-v{G.lean_surum()}'):
        assert parca in metin, parca


def test_ml_a257_teoremleri(uretim):
    _, metin = uretim
    assert 'Mevzuat.Hukuk.Teorem.ml_a257' in metin
    assert 'Mevzuat.Tarama.Teoremler.a257_1219_1219_64' in metin
    # Alıntılar kayıttaki metinle birebir aynı olmalı.
    kayit = json.load(open(f'{G.ROOT}/web/public/veri/kayit/ML-A257.json', encoding='utf-8'))
    assert kayit['alinti_atif'] in metin
    assert kayit['alinti_mulga'] in metin


def test_ingilizce_sayi_bicimi(uretim):
    S, metin = uretim
    for anahtar in ('okunabilen', 'atif', 'bulgu', 'teorem', 'yollamasiz', 'yollamali'):
        assert f'{S[anahtar]:,}' in metin, anahtar
    if S['atif'] >= 1000:
        assert G.tr_say(S['atif']) not in metin
