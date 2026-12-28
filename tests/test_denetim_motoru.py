"""scripts/denetim_motoru.py için altın örnekler ve ayrım testleri.

Çalıştırma: uv run --no-project --with pytest python -m pytest tests/
Külliyat gerektirmez: kanun metinleri sözlükle verilir (Kulliyat(metinler=...)).
"""
import json
import os
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import denetim_motoru as D  # noqa: E402

# Uydurma bir kanun metni (gerçek kanun değildir); biçim külliyat dosyalarını taklit eder.
KANUN_9001 = """
  Kanun Numarası : 9001
  Kabul Tarihi : 1/2/2010

  MADDE 1 – (1) Bu Kanunun amacı deneme yapmaktır.
  (2) İkinci fıkra burada durur.

  MADDE 2 – (1) Birinci fıkra yürürlüktedir.
  (2) (Mülga: 3/4/2015-9100/5 md.)
  (3) Üçüncü fıkra şu bentleri içerir:
  a) Birinci bent.
  b) (Mülga: 3/4/2015-9100/5 md.)
  c) Üçüncü bent.

  MADDE 3 – (Mülga: 3/4/2015-9100/6 md.)

  İKİNCİ BÖLÜM Son hükümler

  MADDE 9 – (1) Dokuzuncu madde.
  (2) Yürürlük.

  MADDE 10 – (Değişik: 5/6/2016-9200/1 md.) (1) Bu Kanun yayımı tarihinde yürürlüğe girer.
  (2) Yürütme.

  Ek Madde 32 – (1/6/1976 – 2013/3 md. İle gelen Ek 1 nci madde hükmü olup madde numarası teselsül ettirilmiştir.)
"""

KAYNAK_9002 = """
  Kanun Numarası : 9002
  Kabul Tarihi : 1/1/2012

  MADDE 1 – (1) 9001 sayılı Deneme Kanununun 2 nci maddesinin ikinci fıkrası uyarınca işlem yapılır.
  (2) İkinci fıkra.

  MADDE 2 – (Değişik: 1/1/2020-9300/1 md.) (1) Aynı Kanunun 3 üncü maddesi uyarınca hapis cezası verilir.
  (2) İkinci fıkra.
"""


def kulliyat(**ek):
    m = {'9001.txt': KANUN_9001, '9002.txt': KAYNAK_9002}
    m.update(ek)
    return D.Kulliyat(kok='/yok', metinler=m)


def kayit(**alan):
    r = {'kimlik': 'ML-A9', 'kume': 'tarama_kabul', 'id': 9, 'kaynak_dosya': 'x', 'kaynak_anahtar': 'x',
         'karar': 'gercek_yollamasiz', 'tur': 'hedef mülga', 'sonuc': None, 'teorem': None,
         'teorem_yok_nedeni': None, 'kaynak_kanun': '9002', 'kaynak_madde': '1', 'hedef_kanun': '9001',
         'hedef_madde': '2', 'hedef_tur': None, 'atif_bicimi': 'sayılı',
         'alinti_atif': '9001 sayılı Deneme Kanununun 2 nci maddesinin ikinci fıkrası uyarınca işlem yapılır',
         'alinti_mulga': None, 'alinti_mulga_kanun': None, 'alintilar_kodla_dogrulandi': True,
         'mulga_eden': '9100/5', 'yollama': None, 'model_gerekcesi': '', 'yollama_taramasi': None,
         'yollama_notu': None}
    r.update(alan)
    return r


def baglam(kul=None, mulga=None, **ek):
    k = kul or kulliyat()
    return D.Baglam([], k, mulga_liste=mulga or [], **ek)


# ---------------------------------------------------------------- ayrıştırıcı altın örnekleri

@pytest.mark.parametrize('metin, madde, beklenen', [
    ('3984 sayılı Radyo ve Televizyonların Kuruluş ve Yayınları Hakkında Kanunun 4 üncü maddesinin birinci '
     'fıkrasının (p) bendi gereğince', '4', {'fikra': 1, 'bent': 'p', 'madde_bulundu': True}),
    ('1005 sayılı Kanunun 2 nci maddesinin birinci fıkrası ile ek 1 inci maddesinde', '2',
     {'fikra': 1, 'bent': None, 'madde_bulundu': True}),
    ('Kanunun 12 nci maddesinin on ikinci fıkrası', '12', {'fikra': 12, 'bent': None, 'madde_bulundu': True}),
    ('Kanunun 7 nci maddesinin son fıkrası', '7', {'fikra': 'son', 'bent': None, 'madde_bulundu': True}),
    ('Kanunun 28 inci maddesi uyarınca', '28', {'fikra': None, 'bent': None, 'madde_bulundu': True}),
    ('Kanunun 28 inci maddesi uyarınca', '29', {'fikra': None, 'bent': None, 'madde_bulundu': False}),
])
def test_fikra_bent_ayikla(metin, madde, beklenen):
    assert D.fikra_bent_ayikla(metin, madde) == beklenen


@pytest.mark.parametrize('girdi, islem, no, madde', [
    ('6495/102', 'kanun', '6495', '102'),
    ('5252 m. 12', 'kanun', '5252', '12'),
    ('KHK-703/85', 'khk', '703', '85'),
    ('KHK 681/5 (7073/5 ile aynen kabul)', 'khk', '681', '5'),
    ('AYM E.2020/76 K.2023/172', 'aym_iptali', None, None),
    ('', None, None, None),
])
def test_mulga_eden_ayristir(girdi, islem, no, madde):
    s = D.mulga_eden_ayristir(girdi)
    assert (s['islem'], s['no'], s['madde']) == (islem, no, madde)


def test_mulga_eden_aym_kunyesi():
    s = D.mulga_eden_ayristir('AYM 23/1/2002 E.2001/382 K.2002/21')
    assert (s['esas'], s['karar'], s['tarih']) == ('2001/382', '2002/21', '23/1/2002')
    s = D.mulga_eden_ayristir('703 m. 125 (AYM E.2021/125 K.2023/213 ile iptal)')
    assert s['islem'] == 'kanun' and s['esas'] == '2021/125'


def test_not_tarihi_ve_sira_sayi():
    assert D.not_tarihi('Madde 2 – (Mülga: 12/7/2013-6495/102 md.)') == (2013, 7, 12)
    assert D.not_tarihi('MADDE 9- (İptal: Anayasa Mahkemesinin 11/10/2023 tarihli ...)') == (2023, 10, 11)
    assert D.sira_sayi('on ikinci') == 12 and D.sira_sayi('yirminci') == 20 and D.sira_sayi('son') == 'son'


@pytest.mark.parametrize('govde, beklenen', [
    ('(Mülga: 26/6/2012-6335/43 md.) VI - Ayni sermaye 1. Ayni sermaye konulabilecek malvarlığı unsurları', True),
    ('(Yeniden düzenleme : 2/5/2001 - 4667/20 md.; Mülga: 28/11/2006-5558/1 md.) 13', True),
    ('(Mülga: 3/4/2015-9100/5 md.) (1) Ancak bu hüküm yeni bir cümleyle devam eder ve uygulanır.', False),
    ('(Değişik: 5/6/2016-9200/1 md.) (1) Bu Kanun yayımı tarihinde yürürlüğe girer.', False),
    ('(1) Hiç not yok.', False),
])
def test_govde_mulga_mi(govde, beklenen):
    assert D.govde_mulga_mi(govde) is beklenen


def test_madde_fikra_bent_ayristirma():
    m = D.maddeler(KANUN_9001)
    assert {'1', '2', '3', '9', '10', 'EK 32'} <= set(m)
    fk = D.fikralar(m['2'])
    assert sorted(fk) == [1, 2, 3] and D.mulga_baslar(fk[2]) and not D.mulga_baslar(fk[1])
    bt = D.bentler(fk[3])
    assert sorted(bt) == ['a', 'b', 'c'] and D.mulga_baslar(bt['b'])
    assert D.fikralar('Tek bir (1) işaretli eski metin.') == {}   # tek işaret numaralı yapı sayılmaz


def test_teselsul_ek_madde_duz_maddeyle_karistirilmaz():
    t = D.norm(KANUN_9001)
    assert not D.teselsul_anar(t, '32')       # 'Ek Madde 32' düz m. 32 değildir
    assert D.teselsul_anar(t, 'EK 32')


# ---------------------------------------------------------------- kategori kuralları

def test_mulga_fikra_aday_ve_olmayan_fikra():
    b = baglam()
    r = kayit(sonuc=None, tur='hedef mülga')     # teoremsiz kayıt: külliyatla sınanır
    assert D.k_mulga_fikra(r, b)['durum'] == 'aday'
    r4 = kayit(alinti_atif='9001 sayılı Deneme Kanununun 2 nci maddesinin dördüncü fıkrası uyarınca')
    assert D.k_olmayan_fikra_bent(r4, b)['durum'] == 'aday'
    assert D.k_mulga_fikra(r4, b)['durum'] == 'isaret_bulunmadi'
    rb = kayit(alinti_atif='9001 sayılı Kanunun 2 nci maddesinin üçüncü fıkrasının (b) bendi uyarınca')
    assert D.k_mulga_bent(rb, b)['durum'] == 'aday'
    rc = kayit(alinti_atif='9001 sayılı Kanunun 2 nci maddesinin üçüncü fıkrasının (c) bendi uyarınca')
    assert D.k_mulga_bent(rc, b)['durum'] == 'isaret_bulunmadi'


def test_madde_duzeyi_mulgada_fikra_kategorisi_yok():
    b = baglam()
    r = kayit(sonuc='maddeMulga')
    s = D.k_mulga_fikra(r, b)
    assert s['durum'] == 'yok' and s['kesinlik'] == 'veriden'


def test_kulliyat_yoksa_tespit_edilemedi_yok_degil():
    bos = D.Kulliyat(kok='/var/olmayan/dizin')
    assert not bos.var
    b = D.Baglam([], bos)
    r = kayit(sonuc=None)
    for kural in (D.k_mulga_fikra, D.k_mulga_bent, D.k_olmayan_fikra_bent, D.k_madde_numarasi_degismis):
        assert kural(r, b)['durum'] == 'tespit_edilemedi'
    assert D.k_kaldirma_sonradan_iptal(r, b)['durum'] == 'tespit_edilemedi'


def test_bilinmeyen_hedef_mulga_sayilmaz():
    b = baglam()
    # Belirsiz karar: tarayıcının türü 'hedef mülga' olsa da 'var' sayılmaz.
    r = kayit(kume='tarama_belirsiz', karar='belirsiz', alintilar_kodla_dogrulandi=False)
    assert D.k_mulga_madde(r, b)['durum'] == 'aday'
    # Mülga kümesinde olmayan kanuna adla atıf: eski kanun adı adayı DEĞİL; küme eksik olduğu için 'yok' da değil.
    r = kayit(atif_bicimi='ad', hedef_kanun='9001', hedef_madde=['2'], sonuc=None)
    assert D.k_eski_kanun_adi(r, b)['durum'] == 'isaret_bulunmadi'
    # _mulga.json'daki 'YÜRÜRLÜKTEN KALDIRILAN HÜKÜMLERİ' girdisi kanunun kendisinin mülga olduğunu göstermez.
    b3 = baglam(mulga=[{'no': 9001, 'ad': 'DENEME KANUNUN YÜRÜRLÜKTEN KALDIRILAN HÜKÜMLERİ'}])
    assert '9001' not in b3.mulga_kanun and D.k_eski_kanun_adi(r, b3)['durum'] == 'isaret_bulunmadi'
    # Numarası yürürlükteki listede de geçen girdi mülga sayılmaz (numara tek başına kanunu belirlemez).
    b4 = D.Baglam([], kulliyat(), mulga_liste=[{'no': 9001, 'ad': 'DENEME KANUNU'}], yururlukteki_nolar={'9001'})
    assert '9001' not in b4.mulga_kanun
    # Aynı kanun mülga kümesindeyse aday.
    b2 = baglam(mulga=[{'no': 9001, 'ad': 'DENEME KANUNU'}])
    assert D.k_eski_kanun_adi(r, b2)['durum'] == 'aday'
    # Kaldıran kanunun mülgalığı bilinmiyorsa zincir adayı üretilmez.
    r = kayit(mulga_eden='9100/5')
    assert D.k_yollama_zinciri(r, b)['durum'] == 'isaret_bulunmadi'
    assert D.k_yollama_zinciri(r, baglam(mulga=[{'no': 9100, 'ad': 'X KANUNU'}]))['durum'] == 'aday'
    # Kaldıran işlem ayrıştırılamıyorsa: tespit edilemedi.
    assert D.k_yollama_zinciri(kayit(mulga_eden='belirsiz metin'), b)['durum'] == 'tespit_edilemedi'


def test_yollama_tespit_edilemedi_ile_yok_ayrimi():
    b = baglam()
    r = kayit(yollama_taramasi={'durum': 'okundu_atif_yok', 'okunan': ['9100']})
    s = D.k_yollamali_eski_kanun(r, b)
    assert s['durum'] == 'isaret_bulunmadi'        # 'yok' değil: okunan metinde yok, kanıt değil
    c = D.s5(r, b, {'yollamali_eski_kanun': s})
    assert 'tespit edilemedi' in c['cevap'] and 'kanıtı değildir' in c['cevap']
    r = kayit(yollama_taramasi={'durum': 'aym_iptali'})
    assert D.k_yollamali_eski_kanun(r, b)['durum'] == 'tespit_edilemedi'
    r = kayit(karar='gercek_yollamali', yollama={'hukum': '9100 m.7', 'alinti': '...'})
    assert D.k_yollamali_eski_kanun(r, b)['durum'] == 'var'


def test_aym_iptal_ve_kaldirma_iptali():
    b = baglam()
    r = kayit(alinti_mulga='MADDE 9- (İptal: Anayasa Mahkemesinin 11/10/2023 tarihli ve E.: 2020/76; K.: 2023/172 '
                           'sayılı Kararı ile )', mulga_eden='AYM E.2020/76 K.2023/172')
    assert D.k_aym_iptal_hukum(r, b)['durum'] == 'var'
    ok = {'kayitlar': [{'kume': 'tarama', 'id': 9, 'karar': 'kapsam_disi', 'gerekce': 'başka hüküm',
                        'ikinci_okuma': {'karar': 'iptal_kapsaminda'}}]}
    b2 = baglam(aym_okuma=ok)
    assert D.k_kaldirma_sonradan_iptal(kayit(), b2)['durum'] == 'aday'   # okumalar uyuşmuyor: aday
    ok['kayitlar'][0]['ikinci_okuma'] = {'karar': 'kapsam_disi'}
    s = D.k_kaldirma_sonradan_iptal(kayit(), baglam(aym_okuma=ok))
    assert s['durum'] == 'yok' and s['kesinlik'] == 'model_okumasi'
    s = D.k_kaldirma_sonradan_iptal(kayit(), b)          # sinyal yok: kanıtlanmış yokluk değil
    assert s['durum'] == 'isaret_bulunmadi'


def test_ayni_kanun_kurum_ve_gecis():
    b = baglam(kul=kulliyat(**{'khk/703.txt': 'Mevzuatta, Başbakanlığa yapılan atıflar Cumhurbaşkanlığına veya ...'}))
    r = kayit(alinti_atif='Aynı Kanunun 3 üncü maddesi uyarınca Başbakanlık onayı ile')
    assert D.k_belirsiz_ayni_kanun(r, b)['durum'] == 'aday'
    assert D.k_degisen_kurum_adi(r, b)['durum'] == 'aday'
    assert 'Başbakanlık' in [g['ad'] for g in b.kurumlar]
    # Dayanak cümlesi külliyatta yoksa kurum girdisi kullanılmaz.
    assert 'Başbakanlık' in baglam().kurum_dogrulanamayan
    assert D.k_gecis_hukmu(kayit(kaynak_madde='GEÇICI 3'), b)['durum'] == 'aday'
    assert D.k_gecis_hukmu(kayit(), b)['durum'] == 'isaret_bulunmadi'


def test_ad_numara_uyusmazligi():
    b = baglam(kanun_adlari={'9001': 'ENERJİ PİYASASI DÜZENLEME KURUMUNUN TEŞKİLAT VE GÖREVLERİ HAKKINDA KANUN'})
    r = kayit(alinti_atif='9001 sayılı Elektrik Piyasası Kanununun 2 nci maddesi')
    assert D.k_ad_numara_uyusmazligi(r, b)['durum'] == 'aday'
    b = baglam(kanun_adlari={'9001': 'ELEKTRİK PİYASASI KANUNU'})
    assert D.k_ad_numara_uyusmazligi(r, b)['durum'] == 'yok'
    r = kayit(alinti_atif='9001 sayılı Kanunun 2 nci maddesi')        # ad yok: işaret yok
    assert D.k_ad_numara_uyusmazligi(r, b)['durum'] == 'isaret_bulunmadi'


def test_madde_boslugu_ve_olmayan_madde():
    metin = 'MADDE 1 – (1) a.\nMADDE 2 – (1) b.\nMADDE 9 – (1) c.\n'
    b = baglam(kul=kulliyat(**{'9003.txt': metin}))
    r = kayit(hedef_kanun='9003', hedef_madde='5', sonuc='maddeYok', tur='hedef madde yok')
    assert D.k_olmayan_madde(r, b)['durum'] == 'aday'                # boşlukta: kısmi metin şüphesi
    r = kayit(hedef_kanun='9001', hedef_madde='11', sonuc='maddeYok', tur='hedef madde yok')
    assert D.k_olmayan_madde(r, b)['durum'] == 'var'


# ---------------------------------------------------------------- sorular ve öncelik

def test_s1_tarih_karsilastirmasi():
    b = baglam()
    r = kayit(alinti_mulga='(Mülga: 3/4/2015-9100/5 md.)')
    k = D.kaldirma_bilgisi(r, b)
    assert k[0] == (2015, 4, 3) and k[2] == 'veriden'
    c = D.s1(r, b, k)
    assert c['cevap'].startswith('Büyük olasılıkla evet') and c['kesinlik'] == 'kural'
    r2 = kayit(kaynak_madde='2', alinti_mulga='(Mülga: 3/4/2015-9100/6 md.)', mulga_eden='9100/6')
    c2 = D.s1(r2, b, D.kaldirma_bilgisi(r2, b))
    assert c2['cevap'].startswith('Belirsiz')            # kaynak maddede 2020 tarihli değişiklik notu
    r3 = kayit(sonuc='maddeYok')
    assert D.s1(r3, b, D.kaldirma_bilgisi(r3, b))['kesinlik'] == 'bilinmiyor'


def _kat(r, b):
    return {kod: D.KATEGORI_KURALLARI[kod](r, b) for kod, _ in D.KATEGORILER}


def test_oncelik_kurallari():
    b = baglam()
    r = kayit(alinti_atif='9001 sayılı Kanunun 2 nci maddesi uyarınca hapis cezası verilir')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Kritik'
    r = kayit(alinti_atif='9001 sayılı Kanunun 2 nci maddesinde yazılı cezaların infazında uygulanır')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Kritik'     # çekimli biçim: 'cezaların'
    r = kayit(alinti_atif='Ceza infaz kurumlarında kurulan sandıklarda bu Kanunun 2 nci maddesi uygulanmaz')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Yüksek'     # kurum adı yaptırım sayılmaz
    r = kayit(alinti_atif='Meşhut Suçların Muhakeme Usulü Kanununun 2 nci maddesi uyarınca verilen karar')
    o = D.oncelik_belirle(r, _kat(r, b), None)
    assert o['duzey'] == 'Yüksek' and not any('suç' in g for g in o['gerekce'])   # kanun adı sayılmaz
    r = kayit(alinti_atif='9001 sayılı Türk Ceza Kanununun 2 nci maddesi uyarınca işlem yapılır')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Yüksek'     # kanun adındaki 'Ceza' sayılmaz
    r = kayit(alinti_atif='9001 sayılı Yayın Yoluyla İşlenen Suçlarla Mücadele Hakkında Kanunun 2 nci maddesi '
                          'uyarınca içerik çıkarılır')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Yüksek'     # 'N sayılı <ad> Kanun' içi sayılmaz
    r = kayit(karar='gercek_yollamali', yollama={'hukum': '9100 m.7', 'alinti': '.'},
              model_gerekcesi='karşılık gelen hüküm tespit edilemedi')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Orta'
    r = kayit(karar='gercek_yollamali', yollama={'hukum': '9100 m.7', 'alinti': '.'})
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Düşük'
    r = kayit(kume='tarama_belirsiz', karar='belirsiz', alintilar_kodla_dogrulandi=False)
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Belirsiz'
    r = kayit(kaynak_madde='GEÇİCİ 1')
    assert D.oncelik_belirle(r, _kat(r, b), None)['duzey'] == 'Tarihsel/geçiş hükmü'


def test_oncelik_yanlis_pozitif_yalniz_insandan():
    b = baglam()
    r = kayit()
    kat = _kat(r, b)
    yz = {'son_durum': 'İncelenmedi', 'gorus_ayriligi': False, 'yz_son_durum': 'Yanlış pozitif'}
    assert D.oncelik_belirle(r, kat, yz)['duzey'] != 'Yanlış pozitif'
    insan = {'son_durum': 'Yanlış pozitif', 'gorus_ayriligi': False}
    assert D.oncelik_belirle(r, kat, insan)['duzey'] == 'Yanlış pozitif'
    ayrilik = {'son_durum': 'Yanlış pozitif', 'gorus_ayriligi': True}
    assert D.oncelik_belirle(r, kat, ayrilik)['duzey'] != 'Yanlış pozitif'


def test_insan_yollama_bulursa_oncelik_ve_s5_degisir():
    """ML-A1208: karar "Yollama bulundu" iken öncelik "Yüksek", s5 "tespit edilemedi" kalıyordu."""
    b = baglam()
    buldu = {'son_durum': 'Yollama bulundu', 'gorus_ayriligi': False}
    yaptirimli = 'Bu Kanunun 2 nci maddesine aykırı davrananlar hapis cezası ile cezalandırılır'
    for r, once in ((kayit(), 'Yüksek'), (kayit(alinti_atif=yaptirimli), 'Kritik')):
        kat = _kat(r, b)
        assert D.oncelik_belirle(r, kat, None)['duzey'] == once
        o = D.oncelik_belirle(r, kat, buldu)
        assert (o['duzey'], o['kural']) == ('Düşük', 'O7')
        s = D.s5(r, b, kat, buldu)
        assert s['cevap'].startswith('Var:') and s['kesinlik'] == 'insan_incelemesi'
        # yapay zekâ kararı ve görüş ayrılığı hiçbir şeyi değiştirmez
        for baska in ({'son_durum': 'İncelenmedi', 'gorus_ayriligi': False, 'yz_son_durum': 'Yollama bulundu'},
                      {'son_durum': 'Yollama bulundu', 'gorus_ayriligi': True}):
            assert D.oncelik_belirle(r, kat, baska)['duzey'] == once
            assert D.s5(r, b, kat, baska) == D.s5(r, b, kat)
    # tarama yollamayı zaten bulduysa eski kural geçerli kalır
    r = kayit(karar='gercek_yollamali', yollama={'hukum': '9100 m.7', 'alinti': '.'})
    kat = _kat(r, b)
    assert D.oncelik_belirle(r, kat, buldu)['kural'] == 'O6'
    assert D.s5(r, b, kat, buldu) == D.s5(r, b, kat)


def test_hat_oncesi_kritik_olamaz():
    b = baglam()
    r = kayit(kume='hat_oncesi', kimlik='ML-H4', id=4, karar='bulgu', tur='Mülga kanuna atıf (yollama yok)',
              alinti_atif=None, alintilar_kodla_dogrulandi=False, hedef_kanun='3005', hedef_madde=None,
              atif_ciftleri=[{'kaynak_kanun': '5271', 'kaynak_madde': '331', 'hedef_kanun': '3005',
                              'hedef_madde': None, 'hedef_fikra': None, 'hedef_bent': None}],
              yollama_metni='5320 m. 3 yalnızca 1412 sayılı CMUK yollamalarını karşılıyor')
    o = D.oncelik_belirle(r, _kat(r, b), None)
    assert o['duzey'] == 'Yüksek'


# ---------------------------------------------------------------- gerçek veriyle bütünlük

GERCEK = os.path.exists(os.path.join(ROOT, 'results', 'dogrulanan.json'))


@pytest.mark.skipif(not GERCEK, reason='proje sonuç dosyaları yok')
def test_gercek_veri_butunlugu(tmp_path):
    bos_inceleme = tmp_path / 'kayitlar.jsonl'
    bos_inceleme.write_text('')
    out = D.denetle(ROOT, inceleme_yolu=str(bos_inceleme))
    k = out['kayitlar']
    assert len(k) == 277 + 21 + 29
    assert len({x['kimlik'] for x in k}) == len(k)
    assert out['ozet']['yollamasiz_tarama'] == sum(1 for x in json.load(open(
        os.path.join(ROOT, 'results', 'dogrulanan.json')))['kabul'] if x['karar'] == 'gercek_yollamasiz')
    for x in k:
        assert set(x['kategoriler']) == {kod for kod, _ in D.KATEGORILER}
        for s in x['kategoriler'].values():
            assert s['durum'] in D.DURUMLAR and s['kesinlik'] in D.KESINLIKLER and s['dayanak']
        for s in x['sorular'].values():
            assert s['kesinlik'] in D.KESINLIKLER
        assert x['oncelik']['duzey'] in D.ONCELIKLER and x['oncelik']['gerekce'] and x['oncelik']['sinirlilik']
        assert x['insan_dogrulama']['son_durum'] == 'İncelenmedi'
        assert x['oncelik']['duzey'] != 'Yanlış pozitif'     # insan kararı yokken yanlış pozitif yok
        if x['kume'] != 'tarama_kabul':                     # kodla doğrulanmamış kayıt 'var' alamaz (yollama hariç)
            assert all(s['durum'] != 'var' or s['kesinlik'] == 'veriden'
                       for s in x['kategoriler'].values())
    # Ana kategoriler proje sayılarıyla tutarlı: kabulde maddeMulga 88, kanunMulga 113.
    kabul = [x for x in k if x['kume'] == 'tarama_kabul']
    assert sum(x['kategoriler']['mulga_kanun']['durum'] == 'var' for x in kabul) >= 113
    assert sum(x['kategoriler']['yollamali_eski_kanun']['durum'] == 'var' for x in kabul) == 165


def test_madde_yok_denen_mulga_ek_madde():
    """506 ek m. 24 gibi: tarama 'ek 24'ü düz 24 diye arayıp bulamamış, ama hedef kanundaki mülga notu bulunmuş."""
    b = baglam()
    ek = dict(hedef_kanun='9003', hedef_madde='5', sonuc=None, tur='hedef madde yok', teorem_yok_nedeni='ek madde',
              alinti_mulga='Ek Madde 5 – (Mülga: 1/1/2001-1/1 md.)')
    r = kayit(**ek, alinti_mulga_kanun='9003')
    assert D.k_mulga_madde(r, b)['durum'] == 'var' and D.k_olmayan_madde(r, b)['durum'] == 'yok'
    # Alıntı başka kanunla ilgiliyse hedef kanun yanlış çözülmüştür: tür değişmez.
    r = kayit(**ek, alinti_mulga_kanun='9001')
    assert D.k_mulga_madde(r, b)['durum'] == 'yok' and D.k_olmayan_madde(r, b)['durum'] in ('var', 'aday')
    # Lean sonucu maddeYok ise madde gerçekten yoktur.
    r = kayit(**{**ek, 'sonuc': 'maddeYok'}, alinti_mulga_kanun='9003')
    assert not D.etiketi_mulga(r) and D.k_olmayan_madde(r, b)['durum'] in ('var', 'aday')


def test_madde_yok_denen_mulga_kayitlar_belli():
    import json
    import os
    kabul = json.load(open(os.path.join(D.ROOT, 'results', 'dogrulanan.json'), encoding='utf-8'))['kabul']
    assert sorted(r['id'] for r in kabul if D.etiketi_mulga(r)) == [151, 183, 1029, 1089, 1090, 1096]
