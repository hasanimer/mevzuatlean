"""lean_negatif_kontrol.ret_nedeni: bir mutasyon yalnız hedef teorem `decide` ile yanlış bulunduğunda geçer
(sözdizimi ya da veri bölümündeki tür hatası "reddedildi" sayılmaz). Lean gerekmez; derleyici çıktısı elle yazılmıştır."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import lean_negatif_kontrol as N  # noqa: E402

METIN = '\n'.join([
    'import MevzuatLean.Hukuk',        # 1
    'def db : Veri := ⟨⟨1, 2⟩⟩',       # 2  veri bölümü
    'theorem ml_a1 : f db = .mulga := by decide +kernel',   # 3
    'theorem ml_a2 : f db = .yok := by decide +kernel',     # 4
])
DECIDE = 'f.lean:3:30: error: Tactic `decide` proved that the proposition\n  f db = .mulga\nis false\n'


def test_decide_reddi_dogru_neden():
    assert N.ret_nedeni(DECIDE, METIN, 'ml_a1') == (True, '')


def test_veri_bolumundeki_hata_reddedilmis_sayilmaz():
    cikti = 'f.lean:2:20: error: unexpected token; expected term\n' + 'f.lean:3:30: error: unknown identifier db\n'
    ok, neden = N.ret_nedeni(cikti, METIN, 'ml_a1')
    assert not ok and 'veri bölümünde' in neden


def test_hedefin_baska_nedenle_hatasi_gecmez():
    ok, neden = N.ret_nedeni('f.lean:3:20: error: type mismatch\n', METIN, 'ml_a1')
    assert not ok and 'decide' in neden


def test_baska_teoremin_decide_reddi_hedefe_sayilmaz():
    cikti = 'f.lean:4:30: error: Tactic `decide` proved that the proposition\n'
    assert not N.ret_nedeni(cikti, METIN, 'ml_a1')[0]
