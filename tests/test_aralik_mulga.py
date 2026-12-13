"""Aralık-mülga başlıkları ("Madde 98 ilâ 140 - (Mülga ...)") ve tam madde dizini kuralı.

Külliyatsız testler elle yazılmış başlıklarla çalışır; 506 örneği külliyat yoksa atlanır.
"""
import os
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import dogrulanan_uret as D  # noqa: E402
import gen_hukuk as G  # noqa: E402


def araliklar(metin):
    return [(m.group(1), int(m.group(2)), int(m.group(3))) for m in D.ARALIK_MULGA.finditer(metin)]


@pytest.mark.parametrize('metin, beklenen', [
    ('\n   Madde 98 ilâ 140 - (Mülga: 31/5/2006-5510/106 md.)\n', [(None, 98, 140)]),
    ('\nMadde 5 – 9 – (Mülga: 1/1/2000 - 1234/5 md.)\n', [(None, 5, 9)]),
    ('\nMadde 5 — 9 — (İptal: Anayasa Mahkemesinin ... Kararı ile.)\n', [(None, 5, 9)]),
    ('\nMadde 12 ila 14 – (Değişik: 1/1/2000 - 1234/5 md.) (1) Yürürlükte.\n', []),  # mülga değil
])
def test_aralik_basliklari(metin, beklenen):
    assert araliklar(metin) == beklenen


def test_gecici_madde_araligi_duz_madde_sayilmaz():
    # "Geçici\nMadde 2 ilâ 5" geçici maddelerin aralığıdır; düz madde 2-5'i mülga yapmamalı.
    assert [x[0] is not None for x in araliklar('\nGeçici\nMadde 2 ilâ 5 – (Mülga: 1/1/2000 - 1234/5 md.)\n')] == [True]


def test_dizin_kesintisiz():
    assert G.dizin_kesintisiz({('madde', 1, 0), ('madde', 2, 0), ('ek', 1, 0)})
    assert not G.dizin_kesintisiz({('madde', 1, 0), ('madde', 3, 0)})
    assert not G.dizin_kesintisiz(set())


@pytest.mark.skipif(not os.path.exists(os.path.join(ROOT, 'corpus', '506.txt')), reason='corpus/ yok (git dışıdır)')
def test_506_madde_140_aralik_basligiyla_mulga():
    m = D.hedef_maddeleri('506')
    assert m[14000] is True and m[9800] is True
