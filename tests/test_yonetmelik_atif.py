"""Yönetmelik atıf çıkarımı, dayanak incelemesi, bağlam etiketleri ve doğrulama katmanı testleri."""
import json
import os
import re
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import yonetmelik_atif as YA  # noqa: E402

YON_DIR = os.path.join(ROOT, 'results', 'yonetmelik')
ENVANTER_YOL = os.path.join(YON_DIR, 'envanter.json')
ATIFLAR_YOL = os.path.join(YON_DIR, 'atiflar.json')
DAYANAKLAR_YOL = os.path.join(YON_DIR, 'dayanaklar.json')
ADAYLAR_YOL = os.path.join(YON_DIR, 'adaylar.json')
DOGRULANAN_YON_YOL = os.path.join(YON_DIR, 'dogrulanan.json')
ANA_DOGRULANAN_YOL = os.path.join(ROOT, 'results', 'dogrulanan.json')


@pytest.fixture(scope='module')
def envanter():
    return json.load(open(ENVANTER_YOL, encoding='utf-8'))


@pytest.fixture(scope='module')
def atiflar():
    return json.load(open(ATIFLAR_YOL, encoding='utf-8'))


@pytest.fixture(scope='module')
def dayanaklar():
    return json.load(open(DAYANAKLAR_YOL, encoding='utf-8'))


@pytest.fixture(scope='module')
def adaylar():
    return json.load(open(ADAYLAR_YOL, encoding='utf-8'))


@pytest.fixture(scope='module')
def dogrulanan():
    return json.load(open(DOGRULANAN_YON_YOL, encoding='utf-8'))


def test_cikti_dosyalari_mevcut():
    for yol in (ATIFLAR_YOL, DAYANAKLAR_YOL, ADAYLAR_YOL, DOGRULANAN_YON_YOL):
        assert os.path.exists(yol), f'Çıktı dosyası eksik: {yol}'


def test_atiflar_alti_iliski_tutarliligi(envanter, atiflar):
    ozet = atiflar['ozet']
    beklenen_iliskiler = {
        'yonetmelik_kanun',
        'yonetmelik_yonetmelik',
        'yonetmelik_khk',
        'yonetmelik_cbk',
        'kanun_yonetmelik',
        'yonetmelik_ici',
    }
    assert set(ozet.keys()) == beklenen_iliskiler

    for ad in ('yonetmelik_kanun', 'yonetmelik_yonetmelik', 'yonetmelik_khk', 'yonetmelik_cbk', 'yonetmelik_ici'):
        s = ozet[ad]
        assert s['toplam'] == s['cozulen'] + s['cozulemeyen'], f'{ad} toplam tutarsız'
        alt_toplam = (
            s['yururlukte'] + s['mulga_belge'] + s['kaldirilmis_madde']
            + s['madde_yok'] + s['degismis_madde_no']
        )
        assert s['cozulen'] == alt_toplam, f'{ad} çözülen dağılımı tutarsız'

    ky = ozet['kanun_yonetmelik']
    assert 'dogrudan_atif_toplam' in ky and 'genel_yetki_gonderme' in ky
    assert ky['toplam'] == ky['dogrudan_atif_toplam'] + ky['genel_yetki_gonderme']
    assert ky['genel_yetki_gonderme'] > 0

    env_ids = {b['kimlik'] for b in envanter['belgeler']}
    assert set(atiflar['belge_ozetleri'].keys()) == env_ids

    k_ilgili = atiflar['kanun_ilgili_yonetmelikler']
    assert len(k_ilgili) > 0
    for kno, liste in k_ilgili.items():
        for item in liste:
            assert item['id'] in env_ids, f'Bilinmeyen yönetmelik kimliği: {item["id"]}'
            assert item['iliski'] in {'dayanak', 'atif', 'kanun_atfi'}
            assert item['sayi'] >= 1


def test_dayanaklar_hukuki_gecersizlik_iddiasi_yok_ve_ozet_tutarli(envanter, dayanaklar):
    ozet = dayanaklar['ozet']
    belge_d = dayanaklar['belge_dayanaklari']
    inceleme = dayanaklar['inceleme_gerekli_kayitlar']

    env_ids = {b['kimlik'] for b in envanter['belgeler']}
    assert set(belge_d.keys()) == env_ids
    assert ozet['toplam_yonetmelik'] == len(env_ids)
    assert ozet['dayanak_bulunan'] == ozet['tamam'] + ozet['inceleme_gerekli']
    assert (
        ozet['tamam'] + ozet['inceleme_gerekli'] + ozet['tespit_edilemedi'] + ozet['eksik_metin']
        == ozet['toplam_yonetmelik']
    )
    assert len(inceleme) == ozet['inceleme_gerekli']

    eksik_env = {b['kimlik'] for b in envanter['belgeler'] if b['metin_durumu'] != 'tamam'}
    eksik_day = {k for k, v in belge_d.items() if v['durum'] == 'eksik_metin'}
    assert eksik_day == eksik_env

    for rec in inceleme:
        assert rec['durum'] == 'inceleme_gerekli'
        assert rec['hukuki_gecersizlik_iddiasi'] is False
        assert rec.get('not_') and 'geçersiz' in rec['not_'].lower()
        assert rec['yonetmelik_kimlik'] in env_ids


def test_adaylar_dogrulanmamis_ve_baglam_etiketli(envanter, adaylar):
    env_ids = {b['kimlik'] for b in envanter['belgeler']}
    liste = adaylar['adaylar']
    ozet = adaylar['ozet']
    assert ozet['toplam_aday'] == len(liste)
    assert len(liste) > 0

    for a in liste:
        assert a['kaynak_kimlik'] in env_ids
        assert a['dogrulama_durumu'] == 'dogrulanmamis_aday'
        assert a['yz_okumasi'] is False
        assert a['insan_dogrulama'] == 'incelenmedi'
        assert isinstance(a['gecis_hukmu'], bool)
        assert isinstance(a['tarihsel_atif'], bool)
        assert a['yollama_bilgisi'] is None or isinstance(a['yollama_bilgisi'], dict)
        assert a['zamansal_baglam'] in {'once', 'sonra', 'bilinmiyor'}

    bd = ozet['baglam_dagilimi']
    assert bd['gecis_hukmu'] == sum(1 for a in liste if a['gecis_hukmu'])
    assert bd['tarihsel_atif'] == sum(1 for a in liste if a['tarihsel_atif'])
    assert bd['yollama_bilgisi_var'] == sum(1 for a in liste if a['yollama_bilgisi'] is not None)
    assert sum(bd['zamansal_baglam'].values()) == len(liste)


def test_dogrulanan_yonetmelikler_alinti_ve_kimlik_butunlugu(envanter, dogrulanan):
    env_ids = {b['kimlik'] for b in envanter['belgeler']}
    ozet = dogrulanan['ozet']
    kayitlar = dogrulanan['kayitlar']

    assert ozet['kabul_edilen'] == len(kayitlar)
    assert ozet['incelenen'] >= ozet['kabul_edilen']
    assert ozet['alinti_dogrulanan'] == sum(1 for k in kayitlar if k['alinti_dogrulandi'])
    assert ozet['alinti_dogrulanan'] == len(kayitlar), 'Tüm kabul edilen kayıtlarda alıntı doğrulanmalı'
    assert ozet['gorus_ayriligi'] == sum(1 for k in kayitlar if k['okuma_durumu'] == 'gorus_ayriligi')

    kimlikler = [k['kimlik'] for k in kayitlar]
    assert len(kimlikler) == len(set(kimlikler))
    for k in kayitlar:
        assert re.fullmatch(r'ML-Y\d+', k['kimlik'])
        assert k['ek_okuma_kimlik']
        assert k['yonetmelik_kimlik'] in env_ids
        assert k['yz_okumasi'] is True
        assert k['insan_dogrulama'] == 'incelenmedi'
        assert k['okuma_durumu'] in {'iki_okuma_uyusuyor', 'gorus_ayriligi', 'tek_okuma'}
        assert k['alinti_dogrulandi'] is True

    # Ana kanun bulgularına dokunulmadığını doğrula (yönetmelik katmanı ana kümeye karışmaz)
    ana = json.load(open(ANA_DOGRULANAN_YOL, encoding='utf-8'))
    assert len(ana['kabul']) == 277


def test_yardimci_dayanak_tespiti_bolum_basligina_aldanmaz():
    metin = (
        'BİRİNCİ BÖLÜM\nAmaç, Kapsam, Dayanak ve Tanımlar\n'
        'Amaç\nMADDE 1 – (1) Bu Yönetmeliğin amacı genel usulleri belirlemektir.\n'
        'Dayanak\nMADDE 2 – (1) Bu Yönetmelik, 5193 sayılı Optisyenlik Hakkında Kanunun '
        'ek 1 inci maddesine dayanılarak hazırlanmıştır.\n'
        'Tanımlar\nMADDE 3 – (1) Bakanlık Sağlık Bakanlığını ifade eder.\n'
    )
    maddeler, _ = YA.GT.ayristir(metin)
    m_no, gov = YA.dayanak_maddesi_bul(metin, maddeler)
    assert m_no == '2'
    assert '5193' in gov


def test_yardimci_zamansal_ve_teselsul_islevleri():
    assert YA.zamansal_karsilastir('2018-06-26T00:00:00', '2020-01-17') == 'once'
    assert YA.zamansal_karsilastir('2022-05-01', '2020-01-17') == 'sonra'
    assert YA.zamansal_karsilastir(None, '2020-01-17') == 'bilinmiyor'

    assert YA.madde_teselsul_var_mi('(Yeniden düzenleme: 12/3/2018 - 7101/4 md.) ...') is True
    assert YA.madde_teselsul_var_mi('(Değişik: 1/1/2019) Bu maddenin numarası teselsül ettirilmiştir.') is True
    assert YA.madde_teselsul_var_mi('(1) Normal bir madde metni.') is False

    assert YA.rg_sayi_temiz('30460 (Mükerrer)') == '30460'
    assert YA.ad_kok('Büyük Ölçekli Harita Yönetmeliğinin') == 'büyük ölçekli harita yönetmelik'


def test_cbk_numarasi_ek_ve_gazete_sayisindan_ayrilir(dayanaklar):
    for bas in ('17 numaralı Eki, ', '30474 sayılı Resmî Gazete’de yayımlanan '):
        metin = bas + '1 sayılı Cumhurbaşkanlığı Teşkilatı Hakkında Cumhurbaşkanlığı Kararnamesi'
        assert [m[1] for m in YA.DAYANAK_BELGE_RE.finditer(metin)] == ['1']
    hedefler = dayanaklar['belge_dayanaklari']['kky-352545']['hedefler']
    assert {h['hedef_no'] for h in hedefler if h['hedef_tur'] == 'cb_kararname'} == {'1', '4'}
