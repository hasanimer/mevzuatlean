"""scripts/genis_tarama.py için elle yazılmış metin parçalarıyla golden testler (ağ yok, gerçek külliyat gerekmez).

Metin parçaları mevzuat.gov.tr iframe metninin biçimini taklit eder ("Madde\\n1 –", "MADDE 2 ‒ (1)", \\xa0 satırları);
içerikleri kurgusaldır, hiçbir bulgu iddiası taşımaz.
"""
import json
import os
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import genis_tarama as G  # noqa: E402


# ------------------------------------------------------------------ ayrıştırma

KHK_METNI = (
    "\n  ÖRNEK HAKKINDA \n KANUN HÜKMÜNDE KARARNAME \n\n"
    "   Madde\n1 – Bu Kanun Hükmünde Kararnamenin amacı örnektir. \n\n  \xa0  \n\n"
    "   MADDE 2     ‒        (1) İkinci madde metni. \n\n  \xa0  \n\n"
    "   EK MADDE 1 – Ek madde metni. \n\n"
    "   Ek Geçici Madde 3 – Ek geçici madde metni. \n\n"
    "   GEÇİCİ MADDE 1 – Geçici madde metni. \n\n"
    "   Geçici Madde 2 – İkinci geçici madde metni. \n\n"
    "   Madde 4/A – Harfli madde. \n\n"
    "   Madde 41/İ – Türkçe harfli madde. \n\n"
    "   Mükerrer Madde 5 – Mükerrer madde. \n\n"
    "   Madde 6 – (Mülga: 2/7/2018 - KHK-703/1 md.) \n\n"
)


def test_ayristirma_baslik_bicimleri():
    m, y = G.ayristir(KHK_METNI)
    assert y == 'baslik'
    assert set(m) == {'1', '2', 'EK 1', 'EK GEÇİCİ 3', 'GEÇİCİ 1', 'GEÇİCİ 2', '4/A', '41/İ', 'MÜKERRER 5', '6'}
    assert G.mulga_mi(m['6'])
    assert not G.mulga_mi(m['2'])


def test_ayristirma_yedek_madde_satiri():
    metin = ("BELEDİYE ÖRNEK NİZAMNAMESİ\r\n   Madde\r\n1   \r\n\r\n  Bu Tüzük birinci.\r\n"
             "   Madde\r\n2   \r\n\r\n  İkinci.\r\n   Madde\r\n3   \r\n\r\n  Üçüncü.\r\n")
    m, y = G.ayristir(metin)
    assert y == 'madde_satiri'
    assert list(m) == ['1', '2', '3']


def test_ayristirma_yedek_numara_tire_ve_duzensiz_ret():
    duzenli = "ÖRNEK TALİMATNAME\n  1 – Birinci hüküm.\n  2 – İkinci hüküm.\n  3 – Üçüncü hüküm.\n  4 - Dördüncü.\n"
    m, y = G.ayristir(duzenli)
    assert y == 'numara_tire' and list(m) == ['1', '2', '3', '4']
    # numaralı liste tekrar tekrar 1'den başlıyorsa madde sayılmaz
    duzensiz = "METİN\n  1 – a.\n  2 – b.\n  1 – c.\n  2 – d.\n  1 – e.\n"
    m, y = G.ayristir(duzensiz)
    assert m == {} and y is None


def test_ayristirma_basliksiz_metin():
    m, y = G.ayristir("Bu metinde hiç madde başlığı yoktur. Yalnızca düz yazı vardır.")
    assert m == {} and y is None


# ------------------------------------------------------------------ atıf çıkarma (hedef tanımı, listeye bakmadan)

def tek(govde, kaynak_tur='CB_YONETMELIK'):
    atiflar = G.atif_cikar({'7': govde}, kaynak_tur)
    assert len(atiflar) == 1, atiflar
    return atiflar[0]


@pytest.mark.parametrize('govde, tur, beklenen_tip, beklenen_no, beklenen_nums', [
    ("(1) Bu Yönetmelik, 14/7/1965 tarihli ve 657 sayılı Devlet Memurları Kanununun ek 43 üncü maddesine "
     "dayanılarak hazırlanmıştır.", 'CB_YONETMELIK', 'kanun', '657', ['EK 43']),
    ("(2) 375 sayılı Kanun Hükmünde Kararnamenin geçici 13 üncü ve 14 üncü maddeleri uygulanmaz.",
     'KHK', 'khk', '375', ['GEÇİCİ 13', 'GEÇİCİ 14']),
    ("(1) 1 sayılı Cumhurbaşkanlığı Teşkilatı Hakkında Cumhurbaşkanlığı Kararnamesinin 508 inci maddesine göre.",
     'CB_KARARNAME', 'cb_kararname', '1', ['508']),
    ("(1) 26/7/2014 tarihli ve 29072 sayılı Resmî Gazete’de yayımlanan Örnek Kurumları Yönetmeliğinin 5 inci maddesi.",
     'CB_YONETMELIK', 'rg', '29072', ['5']),
    ("(1) 17/7/2025 tarihli ve 10108 sayılı Cumhurbaşkanı Kararı ile yürürlüğe konulan Örnek Yönetmeliğin 3 üncü maddesi.",
     'YONETMELIK', 'cb_karar', '10108', ['3']),
    ("(1) 2018/11962 sayılı Bakanlar Kurulu Kararı ile yürürlüğe konulan Örnek Yönetmeliğin 3 üncü maddesi.",
     'YONETMELIK', 'bkk', '201811962', ['3']),
    ("Bu Yönetmelik, 7269 sayılı Kanuna 1051 sayılı Kanunla eklenen ek 4 üncü madde gereğince hazırlanmıştır.",
     'YONETMELIK', 'kanun', '7269', ['EK 4']),
    ("6749 sayılı Olağanüstü Hal Kapsamında Alınan Tedbirlere İlişkin Kanun Hükmünde Kararnamenin Değiştirilerek "
     "Kabul Edilmesine Dair Kanunun 7 nci maddesinde sayılan kişiler.", 'KKY', 'kanun', '6749', ['7']),
    ("3713 sayılı Terörle Mücadele Kanunu kapsamındaki suçlar, Türk Ceza Kanununun 404 üncü maddesinde yazılı suçlar.",
     'TUZUK', 'kanun', '5237', ['404']),
    ("657 sayılı Kanunun Ek Geçici 12, 13 ve 14 üncü maddeleri kapsamındaki personel.",
     'CB_YONETMELIK', 'kanun', '657', ['EK GEÇİCİ 12', 'EK GEÇİCİ 13', 'EK GEÇİCİ 14']),
    ("(3) Bu Yönetmeliğin 5 ila 9 uncu maddeleri uygulanmaz.", 'YONETMELIK', 'kendi', None, ['5', '9']),
    ("(2) Birinci fıkra hükümleri 12 nci maddeye göre uygulanır.", 'KHK', 'kendi', None, ['12']),
])
def test_atif_golden(govde, tur, beklenen_tip, beklenen_no, beklenen_nums):
    a = tek(govde, tur)
    assert a['hedef']['tip'] == beklenen_tip, a
    assert a['hedef'].get('no') == beklenen_no, a
    assert a['nums'] == beklenen_nums


@pytest.mark.parametrize('govde, tur, neden', [
    ("(1) Bakanlık, Kanunun 5 inci maddesine göre işlem yapar.", 'YONETMELIK', 'numarasiz_belge_adi'),
    ("(1) Ateşli Silahlar ve Bıçaklar ile Diğer Aletler Hakkında Yönetmeliğin 22 nci maddesindeki esaslar uygulanır.",
     'YONETMELIK', 'numarasiz_belge_adi'),
    ("(1) Bu Kanunun 3 üncü maddesi saklıdır.", 'YONETMELIK', 'bu_ifadesi_kaynak_turuyle_uyusmuyor'),
])
def test_atif_hedef_bilinmiyor(govde, tur, neden):
    a = tek(govde, tur)
    assert a['hedef'] == {**a['hedef'], 'tip': 'bilinmiyor', 'neden': neden}


def test_mulga_kaynak_madde_taranmaz():
    m, _ = G.ayristir(KHK_METNI.replace('(Mülga: 2/7/2018 - KHK-703/1 md.)',
                                        '(Mülga: 2/7/2018 - KHK-703/1 md.)'))
    assert G.atif_cikar({'6': m['6']}, 'KHK') == []


@pytest.mark.parametrize('govde, mulga', [
    # Başlık ile gövde arasındaki "\xa0" ayraç değildir (1632 m. 36 biçimi); gövde boş kalıp madde yürürlükte görünmemeli.
    ('\xa0(Mülga : 22/3/2000 - 4551/38 md.)   ', True),
    ('\xa0(Mülga: 22/3/2000 - 4551/38 md.)\n\n  \xa0  \nSonraki maddenin kenar başlığı', True),
    # Yıldan sonra uzun tire (4904 m. 3 biçimi), ardından sonraki maddenin kenar başlığı.
    ('(Mülga: 2/7/2018 – KHK-703/74 md.) Kurul toplantıları ve karar yeter sayısı', True),
    ('\xa0(Değişik: 1/1/2000 - 1234/5 md.) (1) Madde metni yürürlüktedir ve birden çok cümle içerir.', False),
])
def test_bastaki_xa0_ve_uzun_tire(govde, mulga):
    assert G.mulga_mi(govde) is mulga


def test_resmi_gazete_sayisi_kanun_sayilmaz():
    a = tek("(1) 26/7/2014 tarihli ve 29072 sayılı Resmî Gazete'de yayımlanan Örnek Yönetmeliğinin 5 inci maddesi.")
    assert a['hedef']['tip'] == 'rg'


# ------------------------------------------------------------------ listelerle çözüm ve aday üretimi (sahte dizin)

def _yaz(p, icerik):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'w', encoding='utf-8') as f:
        f.write(icerik if isinstance(icerik, str) else json.dumps(icerik, ensure_ascii=False))


@pytest.fixture
def ortam(tmp_path):
    genis, corpus = tmp_path / 'genis', tmp_path / 'corpus'
    # yürürlükteki kanun 8888 (madde 2 mülga), mülga kanun 8887, mülga KHK 999; 8886 ve KHK 998 hiçbir listede yok
    _yaz(str(corpus / '_kanunlar.json'), [{'no': 8888, 'tertip': 5, 'ad': 'ÖRNEK KANUN'}])
    _yaz(str(corpus / '_mulga.json'), [{'no': 8887, 'tertip': 5, 'ad': 'ESKİ ÖRNEK KANUN'},
                                       {'no': 999, 'tertip': 5, 'ad': 'ESKİ ÖRNEK HAKKINDA KANUN HÜKMÜNDE KARARNAME'}])
    _yaz(str(corpus / '8888.txt'), "ÖRNEK KANUN\n  MADDE 1 – Birinci. \n\n  \xa0  \n\n"
                                   "  MADDE 2 – (Mülga: 1/1/2020-7000/1 md.) \n\n  \xa0  \n\n  MADDE 3 – Üçüncü. \n")
    khk = ("ÖRNEK KHK\n   Madde\n1 – Bu Kanun Hükmünde Kararname 8888 sayılı Örnek Kanunun 2 nci maddesine ve 8888 sayılı "
           "Kanunun 9 uncu maddesine göre uygulanır. \n\n  \xa0  \n\n"
           "   Madde\n2 – 8887 sayılı Eski Örnek Kanunun 4 üncü maddesi ile 999 sayılı Kanun Hükmünde Kararnamenin 3 üncü "
           "maddesi saklıdır. \n\n  \xa0  \n\n"
           "   Madde\n3 – 8886 sayılı Kanunun 1 inci maddesi ve 998 sayılı Kanun Hükmünde Kararnamenin 2 nci maddesi. "
           "\n\n  \xa0  \n\n   Madde\n4 – Mülga 8887 sayılı Kanunun 5 inci maddesi uyarınca. \n")
    _yaz(str(genis / 'KHK' / '500_5.txt'), khk)
    _yaz(str(genis / 'KHK' / '_liste.json'), {'bildirilen_toplam': 2, 'alinan': 2, 'erisim_zamani': 'x', 'liste': [
        {'no': '500', 'tertip': 5, 'ad': 'ÖRNEK HAKKINDA KANUN HÜKMÜNDE KARARNAME', 'rg_tarih': '2011-01-01', 'rg_sayi': '1'},
        {'no': '501', 'tertip': 5, 'ad': 'İNDİRİLMEMİŞ KHK', 'rg_tarih': '2011-01-01', 'rg_sayi': '2'}]})
    dizin = G.Dizin(genis=str(genis), corpus=str(corpus), kanun_mulga_turet=False)
    return dizin, tmp_path


def test_siniflandirma_ve_bilinmeyen_hedef(ortam):
    dizin, tmp = ortam
    sonuc = G.calistir(['KHK'], cikti=str(tmp / 'cikti'), dizin=dizin, kayit=str(tmp / 'kayit_yok'))
    adaylar = json.load(open(tmp / 'cikti' / 'adaylar.json'))['aday']
    ozet = [(a['hedef_tur'], a['hedef_kanun'], a['hedef_madde'], a['tur']) for a in adaylar]
    assert ('kanun', '8888', '2', 'hedef mülga') in ozet
    assert ('kanun', '8888', '9', 'hedef madde yok') in ozet
    assert ('kanun', '8887', ['4'], 'mülga kanuna atıf') in ozet
    assert ('khk', '999', ['3'], 'mülga belgeye atıf') in ozet
    # listede de mülga listesinde de olmayan hedefler aday DEĞİL, ayrı sayılır
    assert not any(a['hedef_kanun'] in ('8886', '998') for a in adaylar)
    bil = json.load(open(tmp / 'cikti' / 'hedef_bilinmiyor.json'))
    assert bil['neden_sayilari'].get('kanun_yururluk_ve_mulga_listesinde_yok') == 1
    assert bil['neden_sayilari'].get('khk_yururluk_ve_mulga_listesinde_yok') == 1
    # bilinçli mülga ifadesi etiketlenir ve politika onu eler
    m4 = [a for a in adaylar if a['kaynak_madde'] == '4']
    assert m4 and all('bilincli_mulga_ifadesi' in a['etiketler'] for a in m4)
    kalan = set(json.load(open(tmp / 'cikti' / 'adaylar.json'))['politika_kalan_kimlikler'])
    assert not any(a['id'] in kalan for a in m4)
    # alanlar: v2 biçimi + kaynak alanları; insan doğrulaması "incelenmedi"
    for a in adaylar:
        for alan in ('id', 'kaynak_kanun', 'kaynak_madde', 'hedef_kanun', 'hedef_madde', 'tur', 'atif_biçimi', 'baglam',
                     'etiketler', 'kaynak_tur', 'kaynak_no', 'kaynak_tertip', 'kaynak_ad'):
            assert alan in a
        assert a['insan_dogrulama'] == 'incelenmedi' and a['dogrulama'] == 'doğrulanmadı'
        assert a['kimlik'] == f'ML-G{a["id"]}'
    t = sonuc['turler']['KHK']
    assert t['listede'] == 2 and t['indirilmemis'] == 1 and t['ayristirilan'] == 1
    assert t['aday_toplam'] == len(adaylar)


def test_kimlikler_kalici(ortam):
    dizin, tmp = ortam
    G.calistir(['KHK'], cikti=str(tmp / 'c'), dizin=dizin, kayit=str(tmp / 'yok'))
    ilk = {G.aday_anahtari(a): a['id'] for a in json.load(open(tmp / 'c' / 'adaylar.json'))['aday']}
    G.calistir(['KHK'], cikti=str(tmp / 'c'), dizin=dizin, kayit=str(tmp / 'yok'))
    ikinci = {G.aday_anahtari(a): a['id'] for a in json.load(open(tmp / 'c' / 'adaylar.json'))['aday']}
    assert ilk == ikinci


def test_404_sayfasi_taranmaz(ortam):
    dizin, tmp = ortam
    _yaz(str(tmp / 'genis' / 'KHK' / '500_5.txt'), 'x' * 2000 + ' 404 - Sayfa Bulunamadı ' + 'x' * 100)
    dizin._metin.clear()
    sonuc = G.calistir(['KHK'], cikti=str(tmp / 'c4'), dizin=dizin, kayit=str(tmp / 'yok'))
    assert sonuc['turler']['KHK']['sayfa_bulunamadi_404'] == 1
    assert sonuc['toplam']['aday'] == 0
    sorunlu = json.load(open(tmp / 'c4' / 'ayristirilamayan.json'))['belgeler']
    assert sorunlu[0]['neden'].startswith('sayfa_bulunamadi_404')


def test_kimlik_kismi_calistirmada_korunur_ve_yeniden_kullanilmaz(ortam):
    """Yalnız bazı türler taranınca öteki türlerin adayları taşınır; düşen bir kimlik başka adaya verilmez."""
    dizin, tmp = ortam
    c = tmp / 'ck'
    G.calistir(['KHK'], cikti=str(c), dizin=dizin, kayit=str(tmp / 'yok'))
    d = json.load(open(c / 'adaylar.json'))
    ilk = {G.aday_anahtari(a): a['id'] for a in d['aday']}
    # başka türden sahte bir önceki aday ekle: KHK-only çalıştırma onu silmemeli
    sahte = dict(d['aday'][0], id=900, kimlik='ML-G900', kaynak_tur='TUZUK', kaynak_no='1', kaynak_kanun='TUZUK:1_5')
    d['aday'].append(sahte)
    json.dump(d, open(c / 'adaylar.json', 'w'), ensure_ascii=False)
    G.calistir(['KHK'], cikti=str(c), dizin=dizin, kayit=str(tmp / 'yok'))
    d2 = json.load(open(c / 'adaylar.json'))
    assert any(a['id'] == 900 and a['kaynak_tur'] == 'TUZUK' for a in d2['aday'])
    assert d2['tasinan_turler'] == ['TUZUK'] and d2['en_buyuk_kimlik'] == 900
    assert {G.aday_anahtari(a): a['id'] for a in d2['aday'] if a['kaynak_tur'] == 'KHK'} == ilk
    # bir KHK adayı düşerse kimliği bir daha verilmez
    _yaz(str(tmp / 'genis' / 'KHK' / '500_5.txt'),
         open(tmp / 'genis' / 'KHK' / '500_5.txt').read().replace(
             "Kanunun 9 uncu maddesine", "Kanunun 3 üncü maddesine"))
    dizin._metin.clear()
    G.calistir(['KHK'], cikti=str(c), dizin=dizin, kayit=str(tmp / 'yok'))
    d3 = json.load(open(c / 'adaylar.json'))
    assert d3['onceki_calismadan_dusen_kimlikler']
    yeni = [a['id'] for a in d3['aday'] if G.aday_anahtari(a) not in ilk and a['kaynak_tur'] == 'KHK']
    assert all(i > 900 for i in yeni)


def test_kucuk_harfli_kanun_kendi_belge_sayilmaz():
    a = tek("(1) Ziraat Vekilliğinin tasdiki ile ve kanunun 31 inci maddesi sarahatine binaen.", 'YONETMELIK')
    assert a['hedef'] == {**a['hedef'], 'tip': 'bilinmiyor', 'neden': 'numarasiz_belge_adi'}


def test_kaldirma_cumlesi_kaldiran_kanunu_mulga_saymaz(tmp_path):
    _yaz(str(tmp_path / '100.txt'),
         "MADDE 1 – 2162 sayılı Kanunun 13 üncü maddesi ile yürürlükten kaldırılmıştır. "
         "1918 sayılı Kaçakçılığın Men ve Takibine Dair Kanunun 15 ve 16 ncı maddeleri, yürürlükten kaldırılmıştır. "
         "2924 sayılı Orman Köylüleri Hakkında Kanun ile 4070 sayılı Satış Hakkında Kanun yürürlükten kaldırılmıştır. "
         "6972 sayılı Kanun 24/5/1983 tarihli ve 2828 sayılı Kanunun 38/a maddesiyle yürürlükten kaldırılmıştır.")
    k = G.kaldirma_cumlesi_kanunlar(str(tmp_path), {'100'})
    assert set(k) == {'2924', '6972'}
    assert k['2924'].startswith('corpus/100.txt: 2924 sayılı')
