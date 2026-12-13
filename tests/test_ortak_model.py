"""scripts/ortak_model.py için altın (golden) testler: kimlik, hüküm yolu ve eşleştirme anahtarları."""
import os
import sys

import pytest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'scripts'))
import ortak_model as om  # noqa: E402

MADDE_ALTIN = [
    # (girdi, madde_tur, numara, harf, fikra, bent, gösterim)
    ('14', 'madde', '14', None, None, None, '14'),
    ('14/A', 'madde', '14', 'A', None, None, '14/A'),
    ('14 / a', 'madde', '14', 'A', None, None, '14/A'),
    ('Ek 5', 'ek', '5', None, None, None, 'Ek 5'),
    ('EK 5', 'ek', '5', None, None, None, 'Ek 5'),
    ('ek madde 31', 'ek', '31', None, None, None, 'Ek 31'),
    ('GEÇICI 3', 'gecici', '3', None, None, None, 'Geçici 3'),  # Python 'Geçici'.upper() noktasız I hatası
    ('GEÇİCİ 3', 'gecici', '3', None, None, None, 'Geçici 3'),
    ('Geçici 3', 'gecici', '3', None, None, None, 'Geçici 3'),
    ('geçici madde 3', 'gecici', '3', None, None, None, 'Geçici 3'),
    ('Mükerrer 298', 'mukerrer', '298', None, None, None, 'Mükerrer 298'),
    ('mükerrer madde 5', 'mukerrer', '5', None, None, None, 'Mükerrer 5'),
    ('Ek Geçici 7', 'ek_gecici', '7', None, None, None, 'Ek Geçici 7'),
    ('ek geçici madde 2', 'ek_gecici', '2', None, None, None, 'Ek Geçici 2'),
    ('41/İ', 'madde', '41', 'İ', None, None, '41/İ'),
    ('41/i', 'madde', '41', 'İ', None, None, '41/İ'),  # küçük i -> İ (ı değil)
    ('41/ı', 'madde', '41', 'I', None, None, '41/I'),
    ('4/Ç', 'madde', '4', 'Ç', None, None, '4/Ç'),
    ('8/ğ', 'madde', '8', 'Ğ', None, None, '8/Ğ'),
    ('53/ö', 'madde', '53', 'Ö', None, None, '53/Ö'),
    ('10/ş', 'madde', '10', 'Ş', None, None, '10/Ş'),
    ('309/ü', 'madde', '309', 'Ü', None, None, '309/Ü'),
    ('madde 6/A', 'madde', '6', 'A', None, None, '6/A'),
    ('geçici madde 10/1/a', 'gecici', '10', None, '1', 'a', 'Geçici 10'),
    ('madde 220/A/1', 'madde', '220', 'A', '1', None, '220/A'),
    ('Madde 05', 'madde', '5', None, None, None, '5'),
]


@pytest.mark.parametrize('girdi,tur,numara,harf,fikra,bent,gosterim', MADDE_ALTIN)
def test_madde_ayristir_altin(girdi, tur, numara, harf, fikra, bent, gosterim):
    h = om.madde_ayristir(girdi)
    assert (h.madde_tur, h.numara, h.harf, h.fikra, h.bent) == (tur, numara, harf, fikra, bent)
    assert h.gosterim() == gosterim


def test_geçici_ile_duz_madde_farkli():
    assert om.madde_ayristir('Geçici 3').madde_anahtari() != om.madde_ayristir('3').madde_anahtari()
    assert om.madde_ayristir('Ek 3').madde_anahtari() != om.madde_ayristir('Geçici 3').madde_anahtari()
    assert om.madde_ayristir('Ek Geçici 3').madde_anahtari() != om.madde_ayristir('Geçici 3').madde_anahtari()
    assert om.madde_ayristir('GEÇICI 3').madde_anahtari() == om.madde_ayristir('geçici madde 3').madde_anahtari()


def test_numarasiz_madde_eslesmez():
    a = om.madde_ayristir('Geçici 1 (numarasız)')
    assert a.numarasiz and a.madde_tur == 'gecici' and a.numara == '1'
    assert a.madde_anahtari() != om.madde_ayristir('Geçici 1').madde_anahtari()


def test_ayristirilamayan_ham_kalir():
    h = om.madde_ayristir('Dayanak')
    assert h.numara is None and h.ham == 'Dayanak' and h.gosterim() == 'Dayanak'
    assert om.madde_ayristir(None).numara is None
    k = om.madde_ayristir('Geçici 2/k6b12')
    assert k.numara == '2' and k.harf == 'k6b12' and 'bilinmeyen' in k.not_


def test_turkce_buyuk_harf():
    assert om.tr_buyuk('geçici') == 'GEÇİCİ'
    assert om.katla('GEÇICI') == om.katla('Geçici') == om.katla('GEÇİCİ') == 'GECICI'


@pytest.mark.parametrize('ham,beklenen', [
    ('K-5237-5', ('kanun', '5237', '5')),
    ('K-2709-5', ('anayasa', '2709', '5')),
    ('K 3056', ('kanun', '3056', None)),
    ('KHK-375-5', ('khk', '375', '5')),
    ('CBK-1-5', ('cbk', '1', '5')),
    ('KY-21337-5', ('yonetmelik', '21337', '5')),
    ('T-71564-5', ('tuzuk', '71564', '5')),
    ('t5-657', ('kanun', '657', '5')),
    ('t3-657', ('kanun', '657', '3')),
    ('khk-190', ('khk', '190', None)),
    ('cbk-4', ('cbk', '4', None)),
    ('2709', ('anayasa', '2709', '5')),
    ('5237', ('kanun', '5237', None)),
])
def test_kimlik_ayristir(ham, beklenen):
    k = om.kimlik_ayristir(ham)
    assert (k.tur, k.no, k.tertip) == beklenen


def test_kimlik_kurallari():
    assert om.kimlik('kanun', '3201t3') == om.MevzuatKimligi('kanun', '3201', '3')
    assert om.kimlik('kanun', '2709').tur == 'anayasa'
    # KHK ile aynı numaralı kanun ayrı kimliktir
    assert om.kimlik('kanun', '644').anahtar() != om.kimlik('khk', '644').anahtar()
    # aynı numaralı farklı kanunlar tertiple ayrılır
    assert om.kimlik('kanun', '657', '3').anahtar(True) != om.kimlik('kanun', '657', '5').anahtar(True)
    assert om.kimlik('kanun', '657', '3').anahtar(False) == om.kimlik('kanun', '657', '5').anahtar(False)


def test_eslestirme_anahtarlari():
    kk, hk = om.kimlik('kanun', '5774', '5'), om.kimlik('kanun', '1005', '5')
    km, hm = om.madde_ayristir('8', fikra='2'), om.madde_ayristir('2')
    assert om.atif_anahtari(kk, km, hk, hm, 'kanun') == ('kanun:5774', 'kanun:1005')
    assert om.atif_anahtari(kk, km, hk, hm, 'madde') == ('kanun:5774', 'madde:8', 'kanun:1005', 'madde:2')
    assert om.atif_anahtari(kk, km, hk, hm, 'madde', True) == ('kanun:5774:t5', 'madde:8', 'kanun:1005:t5', 'madde:2')
    f = om.atif_anahtari(kk, km, hk, hm, 'fikra')
    assert f == ('kanun:5774', 'madde:8', '2', 'kanun:1005', 'madde:2', '?')
    assert not om.anahtar_tam_mi(f)  # bilinmeyen hedef fıkra
    assert om.anahtar_tam_mi(om.atif_anahtari(kk, km, hk, hm, 'madde'))
    # tertip bilinmiyorsa tertipli anahtar tam değildir
    assert not om.anahtar_tam_mi(om.atif_anahtari(om.kimlik('kanun', '1'), km, hk, hm, 'madde', True))
    with pytest.raises(ValueError):
        om.atif_anahtari(kk, km, hk, hm, 'bent')


def test_kenar_coz_projeler_arasi_ayni_anahtar():
    """Farklı madde gösterimleri aynı atfı aynı anahtara indirger."""
    eon = om.bos_kenar(kaynak_tur='kanun', kaynak_no='3065', kaynak_tertip='5', kaynak_madde='Geçici 29',
                       hedef_tur='kanun', hedef_no='3359', hedef_tertip='5', hedef_madde='Ek 7')
    ml = om.bos_kenar(kaynak_tur='kanun', kaynak_no='3065', kaynak_tertip='5', kaynak_madde='GEÇICI 29',
                      hedef_tur='kanun', hedef_no='3359', hedef_tertip='5', hedef_madde='EK 7')
    a = om.atif_anahtari(*om.kenar_coz(eon))
    b = om.atif_anahtari(*om.kenar_coz(ml))
    assert a == b == ('kanun:3065', 'gecici:29', 'kanun:3359', 'ek:7')


def test_resmi_baglanti():
    assert om.resmi_baglanti(om.kimlik('kanun', '5237', '5')).endswith('MevzuatTur=1&MevzuatNo=5237&MevzuatTertip=5')
    assert 'MevzuatTur=5' in om.resmi_baglanti(om.kimlik('kanun', '765', '3'), mulga_kanun=True)
    assert om.resmi_baglanti(om.kimlik('kanun', '765')) is None  # tertip bilinmiyorsa tahmin edilmez
    assert om.resmi_baglanti(om.kimlik('yonetmelik', '1', '5')) is None
