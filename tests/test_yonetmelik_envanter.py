"""Yönetmelik envanteri, eksikler ve mükerrer kayıtlar testleri.

Doğrulananlar:
1. Tüm kimlikler %100 benzersiz, URL-güvenli ([0-9a-z-]+) ve grup önekine (kky-/cby-/bky-) uygun.
2. KKY:40746_5 çakışması iki ayrı kimlikle (kky-223577 ve kky-223751) tespit ve belgelendi.
3. Eksik belgeler sıfır/sorunsuz sayılmıyor (metin_durumu eksik/bos, madde_sayisi None, raporla tutarlı).
4. mevzuat_gov_no alanı resmî yönetmelik numarası olarak etiketlenmiyor ve not_ alanında uyarılıyor.
5. Envanter özet sayıları (toplam ve grup bazında) belgeler listesiyle birebir tutarlı.
6. Tamam durumundaki belgelerin metinleri varsa sha256/bayt uyuşuyor ve 404/bakım sayfası içermiyor.
7. Yardımcı işlevler (kimlik_uret, kurum_cikar) beklenen kurallara uyuyor.
"""
import hashlib
import json
import os
import re
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import yonetmelik_envanter as YE  # noqa: E402

ENVANTER_YOL = os.path.join(ROOT, 'results', 'yonetmelik', 'envanter.json')
CAKISMA_YOL = os.path.join(ROOT, 'results', 'yonetmelik', 'eksikler_ve_cakismalar.json')
GENIS = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))

KIMLIK_RE = re.compile(r'^[0-9a-z-]+$')
HEX64_RE = re.compile(r'^[0-9a-f]{64}$')
GRUP_ONEK = {'KKY': 'kky-', 'CB_YONETMELIK': 'cby-', 'YONETMELIK': 'bky-'}


@pytest.fixture(scope='module')
def envanter():
    assert os.path.exists(ENVANTER_YOL), f'Envanter dosyası yok: {ENVANTER_YOL}'
    return json.load(open(ENVANTER_YOL, encoding='utf-8'))


@pytest.fixture(scope='module')
def cakismalar():
    assert os.path.exists(CAKISMA_YOL), f'Çakışma raporu yok: {CAKISMA_YOL}'
    return json.load(open(CAKISMA_YOL, encoding='utf-8'))


def test_kimlikler_benzersiz_ve_url_guvenli(envanter):
    belgeler = envanter['belgeler']
    assert len(belgeler) > 0
    kimlikler = [b['kimlik'] for b in belgeler]
    assert len(kimlikler) == len(set(kimlikler)), 'Yinelenen belge kimliği bulundu'

    for b in belgeler:
        k = b['kimlik']
        assert KIMLIK_RE.match(k), f'URL-güvenli olmayan kimlik: {k}'
        beklenen_onek = GRUP_ONEK[b['tur']]
        assert k.startswith(beklenen_onek), f'{k} kimliği {beklenen_onek} önekiyle başlamıyor'
        if b.get('mevzuat_id'):
            assert k == f"{beklenen_onek}{str(b['mevzuat_id']).lower()}"


def test_kky_40746_5_cakismasi_ayri_kimliklerle_tespit_edildi(envanter, cakismalar):
    by_id = {b['kimlik']: b for b in envanter['belgeler']}
    assert 'kky-223577' in by_id, 'kky-223577 envanterde yok'
    assert 'kky-223751' in by_id, 'kky-223751 envanterde yok'

    for cid in ('kky-223577', 'kky-223751'):
        b = by_id[cid]
        assert b['tur'] == 'KKY'
        assert b['mevzuat_gov_no'] == '40746'
        assert b['tertip'] == 5
        assert 'no_tertip_cakismasi' in b['cakisma_bayraklari']

    eslesen = [
        c for c in cakismalar['cakisan_no_tertip']
        if c['tur'] == 'KKY' and c['mevzuat_gov_no'] == '40746' and str(c['tertip']) == '5'
    ]
    assert len(eslesen) == 1, 'KKY:40746_5 çakışması raporda tek grup olarak bulunmalı'
    rapor = eslesen[0]
    rapor_kimlikleri = {k['kimlik'] for k in rapor['kayitlar']}
    assert rapor_kimlikleri == {'kky-223577', 'kky-223751'}
    assert 'ayrintili_inceleme' in rapor
    assert 'bedesten_karsilastirma' in rapor['ayrintili_inceleme']


def test_eksik_belgeler_sifir_veya_sorunsuz_sayilmaz(envanter, cakismalar):
    eksik_belgeler = [b for b in envanter['belgeler'] if b['metin_durumu'] != 'tamam']
    assert len(eksik_belgeler) == len(cakismalar['eksikler'])
    assert len(eksik_belgeler) == cakismalar['ozet']['kalan_eksik_sayisi']

    eksik_kimlikler = {b['kimlik'] for b in eksik_belgeler}
    rapor_eksik_kimlikler = {e['kimlik'] for e in cakismalar['eksikler']}
    assert eksik_kimlikler == rapor_eksik_kimlikler

    for b in eksik_belgeler:
        assert b['metin_durumu'] in ('eksik', 'bos')
        assert b['dosya'] is None
        assert b['sha256_metin'] is None
        assert b['madde_sayisi'] is None, f'Eksik belge madde_sayisi=0 değil None olmalı: {b["kimlik"]}'
        assert b['ayristirma_yontemi'] is None
        assert b['yururluk_durumu'] == 'bilinmiyor'


def test_mevzuat_gov_no_resmi_numara_olarak_etiketlenmez(envanter):
    not_metni = envanter.get('not_', '').lower()
    assert 'mevzuat_gov_no' in not_metni
    assert 'resmî yönetmelik numarası değildir' in not_metni or 'resmi yonetmelik numarasi degildir' in not_metni

    yasak_alanlar = {'resmi_no', 'yonetmelik_no', 'resmi_yonetmelik_no', 'no'}
    for b in envanter['belgeler']:
        assert 'mevzuat_gov_no' in b and b['mevzuat_gov_no']
        assert not (yasak_alanlar & set(b.keys())), f'Yasak alan bulundu: {yasak_alanlar & set(b.keys())}'


def test_ozet_sayilari_belgeler_listesiyle_birebir_tutarli(envanter):
    belgeler = envanter['belgeler']
    ozet = envanter['ozet']

    for tur in ('KKY', 'CB_YONETMELIK', 'YONETMELIK'):
        gb = [b for b in belgeler if b['tur'] == tur]
        go = ozet['gruplar'][tur]
        assert go['listede'] == len(gb)
        assert go['benzersiz_kimlik'] == len({b['kimlik'] for b in gb})
        assert go['metin_erisim'] == sum(1 for b in gb if b['metin_durumu'] == 'tamam')
        assert go['eksik'] == sum(1 for b in gb if b['metin_durumu'] != 'tamam')
        assert go['metin_erisim'] + go['eksik'] == go['listede']
        assert go['ayristirilan'] == sum(1 for b in gb if b['ayristirma_yontemi'] is not None)
        assert go['cakisan_no_tertip'] == sum(1 for b in gb if 'no_tertip_cakismasi' in b['cakisma_bayraklari'])
        assert go['mukerrer_icerik'] == sum(1 for b in gb if 'mukerrer_icerik' in b['cakisma_bayraklari'])
        assert go['kurum_tespit_edilen'] == sum(1 for b in gb if b['kurum'] is not None)

    toplam = ozet['toplam']
    assert toplam['listede'] == len(belgeler)
    assert toplam['benzersiz_kimlik'] == len({b['kimlik'] for b in belgeler})
    assert toplam['metin_erisim'] == sum(1 for b in belgeler if b['metin_durumu'] == 'tamam')
    assert toplam['eksik'] == sum(1 for b in belgeler if b['metin_durumu'] != 'tamam')
    assert toplam['metin_erisim'] + toplam['eksik'] == toplam['listede']
    assert toplam['ayristirilan'] == sum(1 for b in belgeler if b['ayristirma_yontemi'] is not None)
    assert toplam['cakisan_no_tertip'] == sum(1 for b in belgeler if 'no_tertip_cakismasi' in b['cakisma_bayraklari'])
    assert toplam['mukerrer_icerik'] == sum(1 for b in belgeler if 'mukerrer_icerik' in b['cakisma_bayraklari'])
    assert toplam['kurum_tespit_edilen'] == sum(1 for b in belgeler if b['kurum'] is not None)

    # Kurum dağılımı toplamı kurum_tespit_edilen ile eşleşmeli
    assert sum(k['sayi'] for k in envanter['kurumlar']) == toplam['kurum_tespit_edilen']


def test_tamam_belgeler_hata_sayfasi_degil_ve_sha256_uyusur(envanter):
    denetlenen = 0
    for b in envanter['belgeler']:
        if b['metin_durumu'] != 'tamam':
            continue
        assert HEX64_RE.match(b['sha256_metin'] or ''), f'Geçersiz sha256: {b["kimlik"]}'
        assert b['bayt_metin'] > 0
        assert b['dosya']
        yol = os.path.join(GENIS, b['dosya'])
        if not os.path.exists(yol):
            continue
        ham = open(yol, 'rb').read()
        denetlenen += 1
        assert hashlib.sha256(ham).hexdigest() == b['sha256_metin'], f'sha256 uyuşmuyor: {b["kimlik"]}'
        assert len(ham) == b['bayt_metin'], f'bayt uyuşmuyor: {b["kimlik"]}'
        metin = ham.decode('utf-8', 'ignore')
        assert YE.hata_sayfasi_mi(metin) is None, f'Hata/bakım sayfası tamam sayılmış: {b["kimlik"]}'
    if denetlenen == 0:
        pytest.skip('kulliyat_genis/ altında dosya yok (git dışı)')


def test_yardimci_kimlik_ve_kurum_cikar():
    assert YE.kimlik_uret('KKY', '223577', '40746', 5) == 'kky-223577'
    assert YE.kimlik_uret('CB_YONETMELIK', '104231', '358', 5) == 'cby-104231'
    assert YE.kimlik_uret('YONETMELIK', '101234', '12073', 3) == 'bky-101234'
    assert YE.kimlik_uret('KKY', None, '40746', 5) == 'kky-n40746-t5'

    # Yürütme maddesinde tek başına "Başkan" geçerse başlıktan gerçek kurum adı çıkarılmalı
    metin = (
        'KAMU İHALE KURUMU DİSİPLİN AMİRLERİ YÖNETMELİĞİ\n'
        'MADDE 1 - Amaç.\n'
        'MADDE 5 - Bu Yönetmelik hükümlerini Başkan yürütür.'
    )
    kurum, kaynak = YE.kurum_cikar('KAMU İHALE KURUMU DİSİPLİN AMİRLERİ YÖNETMELİĞİ', metin, 'KKY')
    assert kurum == 'Kamu İhale Kurumu'
    assert kaynak == 'baslik'

    # Üst satırdan kurum çıkarımı
    metin_ust = 'Sağlık Bakanlığından:\nÖZEL HASTANELER YÖNETMELİĞİ\nMADDE 1 - ...'
    kurum2, kaynak2 = YE.kurum_cikar('ÖZEL HASTANELER YÖNETMELİĞİ', metin_ust, 'KKY')
    assert kurum2 == 'Sağlık Bakanlığı'
    assert kaynak2 == 'ust_satir'
