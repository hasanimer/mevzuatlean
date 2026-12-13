"""Ana hat (dogrulanan_uret), ek okuma ve kanit_kontrol aynı mülgalık kanıtı kuralını kullanır (külliyat gerekmez)."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import dogrulanan_uret as D  # noqa: E402
import ek_okuma as E  # noqa: E402

FIILSIZ = '1.3.1926 tarihli ve 765 sayılı Türk Ceza Kanunu bütün ek ve değişiklikleri ile birlikte,'
FIILLI = '1.3.1926 tarihli ve 765 sayılı Türk Ceza Kanunu bütün ek ve değişiklikleri ile birlikte yürürlükten kaldırılmıştır.'


def test_mulga_ifadesi_var():
    assert not D.mulga_ifadesi_var(FIILSIZ)
    assert D.mulga_ifadesi_var(FIILLI)
    assert D.mulga_ifadesi_var('Madde 98 ilâ 140 - (Mülga: 31/5/2006-5510/106 md.)')


def test_ek_okuma_fiilsiz_mulga_alintisini_reddeder(monkeypatch):
    # Alıntılar metinde "bulunur"; yalnız kaldırma ifadesi kuralı sınanır.
    monkeypatch.setattr(E, 'kaynak_metni', lambda a: 'x' * 10 + D.norm('Bu husustaki şikayetin Türk Ceza Kanununun 490 ıncı maddesindeki süre içinde yapılması gerekir.'))
    monkeypatch.setattr(E, 'herhangi_metinde', lambda q: 'var')
    a = dict(tur='hedef mülga', hedef_tur='kanun', hedef_kanun='765')
    r = dict(karar='gercek_yollamasiz', neden='n',
             alinti_atif='Bu husustaki şikayetin Türk Ceza Kanununun 490 ıncı maddesindeki süre içinde yapılması gerekir.')
    assert 'alinti_mulga mülgalık/kaldırma ifadesi içermiyor' in E.denetle(dict(r, alinti_mulga=FIILSIZ), a)
    assert E.denetle(dict(r, alinti_mulga=FIILLI), a) == []
