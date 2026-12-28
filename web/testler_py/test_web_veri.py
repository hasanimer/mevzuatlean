"""scripts/web_veri_uret.py için değişmez denetimleri.

Çalıştırma (depo kökünden):
    uv run --no-project --with pytest python -m pytest web/testler_py -q
Betik geçici bir dizine üretim yapar; web/public/veri'ye dokunmaz. corpus/ yoksa külliyata bağlı denetimler atlanır.
"""
import csv
import json
import os
import re
import runpy
import sqlite3
import subprocess
import sys

import pytest

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KULLIYAT = os.path.isdir(os.path.join(KOK, 'corpus'))


@pytest.fixture(scope='module')
def cikti(tmp_path_factory):
    d = tmp_path_factory.mktemp('veri')
    r = subprocess.run([sys.executable, '-I', os.path.join(KOK, 'scripts', 'web_veri_uret.py'), '--cikti', str(d)],
                       capture_output=True, text=True, timeout=600)
    assert r.returncode == 0, r.stderr
    return str(d)


def oku(d, ad):
    with open(os.path.join(d, ad), encoding='utf-8') as f:
        return json.load(f)


def test_kimlik_bicimi_ve_sayilar(cikti):
    kayitlar = oku(cikti, 'kayitlar.json')
    dog = json.load(open(os.path.join(KOK, 'results', 'dogrulanan.json'), encoding='utf-8'))
    bul = json.load(open(os.path.join(KOK, 'results', 'bulgular.json'), encoding='utf-8'))
    assert all(re.fullmatch(r'ML-[AH]\d+', k['kimlik']) for k in kayitlar)
    assert len({k['kimlik'] for k in kayitlar}) == len(kayitlar)
    assert sum(k['kume'] == 'tarama' for k in kayitlar) == len(dog['kabul'])
    assert sum(k['kume'] == 'hat_oncesi' for k in kayitlar) == len(bul)
    assert {f'ML-A{x["id"]}' for x in dog['kabul']} <= {k['kimlik'] for k in kayitlar}


def test_insan_dogrulama_uydurulmaz(cikti):
    inceleme = os.path.join(KOK, 'inceleme', 'kayitlar.jsonl')
    kayitlar = oku(cikti, 'kayitlar.json')
    meta = oku(cikti, 'meta.json')
    if not os.path.exists(inceleme) or os.path.getsize(inceleme) == 0:
        assert all(k['insan'] == 'incelenmedi' for k in kayitlar)
        assert meta['sayaclar']['insan_incelemesi']['deger'] == 0
    # dil modeli okuması insan incelemesi alanına yazılmaz
    for k in kayitlar[:50]:
        a = oku(cikti, f'kayit/{k["kimlik"]}.json')
        assert a['insan_dogrulama']['durum'] != (a.get('yz_okumasi') or {}).get('karar')


def test_sayaclar_kaynaktan(cikti):
    meta = oku(cikti, 'meta.json')
    oz = json.load(open(os.path.join(KOK, 'results', 'tarama_ozeti.json'), encoding='utf-8'))
    s = meta['sayaclar']
    okunamayan = len(json.load(open(os.path.join(KOK, 'results', 'okunamayan_kanunlar.json'), encoding='utf-8'))['kanun'])
    assert s['taranan_duzenleme']['deger'] == oz['indirilen_kanun'] - okunamayan
    assert s['incelenen_atif']['deger'] == oz['cikarilan_atif']
    dog = json.load(open(os.path.join(KOK, 'results', 'dogrulanan.json'), encoding='utf-8'))
    assert s['yollamasiz']['deger'] == sum(x['karar'] == 'gercek_yollamasiz' for x in dog['kabul'])
    assert s['yollamali']['deger'] == sum(x['karar'] == 'gercek_yollamali' for x in dog['kabul'])
    for v in s.values():
        assert v['tanim'] and v['kaynak']
    # Sayaç adı yanıltmasın: Lean sayacı "doğrulanan" değil, sorunlu adaylardan önerme bağlanan kayıt sayısıdır.
    assert 'lean_onerme' not in s
    assert s['lean_kayit']['payda'] == s['sorunlu_aday']['deger']
    assert 0 <= s['lean_kayit']['deger'] <= s['lean_kayit']['payda']


def test_dagilimlar_ana_sayacla_ayni_kumeden(cikti):
    meta = oku(cikti, 'meta.json')
    n = meta['sayaclar']['sorunlu_aday']['deger']
    assert meta['dagilim_kumesi']['toplam'] == n
    for ad in ('alan', 'sorun_turu'):
        assert sum(x['sayi'] for x in meta['dagilim'][ad]) == n, ad
    kayitlar = oku(cikti, 'kayitlar.json')
    disarida = {x['kimlik'] for x in meta['dagilim_kumesi']['disarida']}
    assert len(kayitlar) - len(disarida) == n
    assert all(k['kume'] == 'hat_oncesi' and k['hat_oncesi_durum'] != 'bulgu'
               for k in kayitlar if k['kimlik'] in disarida)


def test_kanun_sayilari_tek_zincir(cikti):
    meta = oku(cikti, 'meta.json')
    k = meta['kapsam']
    oz = json.load(open(os.path.join(KOK, 'results', 'tarama_ozeti.json'), encoding='utf-8'))
    assert k['indirilen'] == oz['indirilen_kanun']
    assert k['taranan'] == meta['sayaclar']['taranan_duzenleme']['deger']
    if k['listede'] is not None:
        assert k['listede'] - k['indirilemeyen'] == k['indirilen']
        assert k['farkli_numara'] + k['ayni_numarali_eski'] == k['listede']
    assert k['indirilen'] - k['okunamayan'] == k['taranan']
    # Nedeni veriyle tutmayan fark "bilinmiyor" kalır; uydurulmaz.
    assert k['indirilemeyen'] == 0 or k['indirilemeyen_nedeni']


@pytest.mark.skipif(not KULLIYAT, reason='corpus/ yok')
def test_harita_dugum_dokumu(cikti):
    meta = oku(cikti, 'meta.json')
    ag = oku(cikti, 'ag.json')
    d = meta['ag_ozeti']['dugum_durum']
    assert d['listede'] + d['mulga'] + d['bilinmiyor'] == meta['ag_ozeti']['dugum'] == len(ag['dugumler'])
    assert d['listede'] + meta['ag_ozeti']['listede_baglantisiz'] == sum(
        1 for x in oku(cikti, 'kanunlar.json') if x['durum'] == 'yururlukte')


def test_ornek_bulgu_kurala_uyar(cikti):
    o = oku(cikti, 'meta.json').get('ornek_bulgu')
    if o is None:
        return
    k = oku(cikti, f'kayit/{o["kimlik"]}.json')
    assert k['kume'] == 'tarama' and k['yollama_var'] is False
    assert k['oncelik'] in ('Kritik', 'Yüksek')
    assert any(t['tur'] == 'hukuk:bulgu' for t in k['teoremler'])
    assert o['mulga_eden'] == k['mulga_eden'] and o['insan'] == k['insan_dogrulama']['durum']


def test_kaynak_durumu_henuz(cikti):
    meta = oku(cikti, 'meta.json')
    for ad, v in meta['kaynak_durumu'].items():
        assert v['durum'] in ('mevcut', 'henuz_uretilmedi'), ad
    assert not os.path.exists(os.path.join(cikti, 'karsilastirma.json'))


@pytest.mark.skipif(not KULLIYAT, reason='corpus/ yok')
def test_ag_tutarli_ve_bilinmeyen_mulga_sayilmaz(cikti):
    ag = oku(cikti, 'ag.json')
    kimlikler = {d['id'] for d in ag['dugumler']}
    for s, t, n, p in ag['kenarlar']:
        assert s in kimlikler and t in kimlikler and s != t
        assert n >= 0 and p >= 0 and n + p > 0
    meta = oku(cikti, 'meta.json')
    assert sum(n for _, _, n, _ in ag['kenarlar']) == meta['ag_ozeti']['kanunlar_arasi_atif']
    mul = {str(m['no']) for m in json.load(open(os.path.join(KOK, 'corpus', '_mulga.json'), encoding='utf-8'))}
    for k in oku(cikti, 'kanunlar.json'):
        if k['durum'] == 'mulga':
            d = oku(cikti, f'kanun/{k["id"]}.json')
            assert d.get('durum_kaynagi'), k['id']
        if k['durum'] == 'bilinmiyor':
            assert k['id'] not in mul


@pytest.mark.skipif(not KULLIYAT, reason='corpus/ yok')
def test_madde_metni_657_210(cikti):
    m = oku(cikti, 'metin/657.json')
    md = {x['m']: x for x in m['maddeler']}
    assert '210' in md and not md['210']['mulga']
    assert md['209']['mulga']
    assert any('cenaze' in p.lower() for p in md['210']['p'])


def test_kanun_adi():
    f = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['kanun_adi']
    ek = ' YÜRÜRLÜKTEN KALDIRILMIŞ HÜKÜMLERİ'
    for ham, beklenen in [
        ('TÜRK CEZA KANUNUNUN', 'TÜRK CEZA KANUNU'),
        ('CEZALARIN İNFAZI HAKKINDA KANUNUN', 'CEZALARIN İNFAZI HAKKINDA KANUN'),
        ('TÜRK KANUNU MEDENİSİNİN', 'TÜRK KANUNU MEDENİSİ'),
        ("TÜRKİYE CUMHURİYETİ ANAYASASI´NIN", 'TÜRKİYE CUMHURİYETİ ANAYASASI'),
    ]:
        assert f(ham + ek) == beklenen
    # Adında "kaldırılması" geçen öteki kanunlara dokunulmaz.
    ad = 'UYGULANMA İMKANI KALMAMIŞ OLAN KANUNLARIN YÜRÜRLÜKTEN KALDIRILMASI HAKKINDA KANUN'
    assert f(ad) == ad


def test_baslik_dipnotsuz():
    f = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['baslik_dipnotsuz']
    for ham, beklenen in [
        ('  II. Belirlenmesi   2       [3]          [4]      ', 'II. Belirlenmesi'),
        ('   F)\nYürürlük tarihi:    10    12   ', 'F) Yürürlük tarihi'),
        ('   Baro keseneği:       [22]      ', 'Baro keseneği'),
        ('III. Hakimler ve Savcılar (…)   [102]   Kurulu', 'III. Hakimler ve Savcılar (…) Kurulu'),
        ('   Ceza\nhükümleri  (1)   ', 'Ceza hükümleri'),
        # Asıl metindeki sayılar kalır
        ('    % 45  ', '% 45'),
        ('1086 sayılı kanunun değiştirilen hükmü', '1086 sayılı kanunun değiştirilen hükmü'),
        ('30 ve 31 inci maddeler hükmüne\nmuhalefet edenlerin cezası', '30 ve 31 inci maddeler hükmüne muhalefet edenlerin cezası'),
    ]:
        assert f(ham) == beklenen


SAYFA_SONU = '\n\n  \n \n\n  {}  \n\n  \xa0  \n\n '


def test_harfsiz_satir_baslik_sayilmaz():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']

    def dene(ara, once='fazlası'):
        return ayikla(f'\nMadde 1 – Birinci hüküm.\n\n {once}{ara}Madde 2 – İkinci hüküm.\n')

    for deger in ('% 45', '3600'):  # tablo satırı önceki maddede kalır
        bir, iki = dene(f'\n  \n   {deger}  \n  \n \n\n  \xa0  \n\n ')
        assert bir['p'][-1] == deger and iki['b'] is None
    for sayfa in ('38', '7490'):  # sayfa numarası atılır
        sayfa = f'{SAYFA_SONU.format(sayfa)}{SAYFA_SONU.format(int(sayfa) + 1)}'
        bir, iki = dene(sayfa, 'Son cümle.')
        assert bir['p'][-1] == 'Son cümle.' and iki['b'] is None
        bir, iki = dene(sayfa, 'Cenaze giderleri:')  # başlık sayfa sonundan önce kalmışsa tanınır
        assert bir['p'] == ['Birinci hüküm.'] and iki['b'] == 'Cenaze giderleri'
    bir, iki = dene('\n\n ', 'mahkûm edilir. (1)')  # dipnot işaretiyle biten cümle başlık değildir
    assert bir['p'][-1] == 'mahkûm edilir. (1)' and iki['b'] is None
    bir, iki = dene('\n\n Cenaze giderleri: \n\n ')
    assert bir['p'][-1] == 'fazlası' and iki['b'] == 'Cenaze giderleri'


def test_sayfa_numarasi_metinden_atilir():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']

    def dene(govde):
        return ayikla(f'\nMadde 1 – {govde}\n\nMadde 2 – Son hüküm.\n')[0]['p']

    # Düzeni bozulmuş 13, izleyen sayfa numarası 14 olduğu için atılır; ilgisiz 60 ve tablo hücreleri kalır.
    sayfa14, sayfa15 = SAYFA_SONU.format(14), SAYFA_SONU.format(15)
    assert dene('A.\n\n  13  \n\n B.' + sayfa14 + 'C.\n\n 60 \n\n D.\n \n  15  \n \n E.' + sayfa15 + 'F.') == ['A.', 'B.', 'C.', '60', 'D.', '15', 'E.', 'F.']
    # Eklenen yaprak: 15-1 ve 15-2 (ardından 16) atılır, sayfası bilinmeyen 40-2 kalır.
    assert dene('A.' + sayfa14 + 'B.' + sayfa15 + 'C.\n\n 15-1 \n\n D.\n\n 15-2 \n 16 \n\n E.\n\n 40-2 \n\n F.') == ['A.', 'B.', 'C.', 'D.', 'E.', '40-2', 'F.']
    # Tek aday sayfa numarası sayılmaz.
    assert dene('A.' + SAYFA_SONU.format(3600) + 'B.') == ['A.', '3600', 'B.']
    # Sayfa sonu düzeni hiç yoksa ardışık sayılar da metindir.
    assert dene('A.\n\n 1 \n\n 2 \n\n 3 \n\n B.') == ['A.', '1', '2', '3', 'B.']


def test_eski_hukumler_bolumu_asil_metnin_yerine_gecmez():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']
    eski = ('\nTÜRK CEZA KANUNUNUN YÜRÜRLÜKTEN\nKALDIRILMIŞ HÜKÜMLERİ\n\n'
            'Madde 2 – (1/3/1926 tarih ve 765 sayılı Kanunun hükmüdür.)\n\nİlk hâli.\n\n'
            'Madde 9 – (1/3/1926 tarih ve 765 sayılı Kanunun hükmüdür.)\n\nİlk dokuz.\n\n'
            'Madde 9 – (8/6/1933 tarih ve 2275 sayılı Kanunun Hükmüdür.)\n\nSon dokuz.\n\nTÜRK CEZA KANUNU\n')
    esas = '\nMadde 1 – Bir.\n\nMadde 2 – (Değişik: 9/7/1953 - 6123/1 md.)\n\nSon hâli.\n\nMadde 3 – Üç.\n'
    m = {x['m']: x['p'] for x in ayikla(eski + esas)}
    assert list(m) == ['1', '2', '3']  # asıl metinde bulunmayan madde için eski hâli gösterilmez
    assert m['2'][-1] == 'Son hâli.'
    # Eski hükümler sondaysa ya da başlık yoksa ilk görülen geçerlidir.
    assert {x['m']: x['p'] for x in ayikla(esas + eski)}['2'][-1] == 'Son hâli.'
    assert {x['m']: x['p'] for x in ayikla(esas + '\nMadde 2 – İşlenemeyen hüküm.\n')}['2'][-1] == 'Son hâli.'


def test_sayfa_alti_dipnotlari_ayrilir():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']
    s14, s15 = SAYFA_SONU.format(14), SAYFA_SONU.format(15)

    def dene(govde):
        return ayikla(f'\nMadde 1 – {govde}\n\nMadde 2 – Son hüküm.\n')[0]

    m = dene('Cümlenin başı\n\n ———————— \n\n (1) Birinci not.\n\n ( 2) İkinci not.' + s14 + 'cümlenin sonu.' + s15 + 'C.')
    assert m['p'] == ['Cümlenin başı', 'cümlenin sonu.', 'C.'] and m['d_belirsiz'] == ['(1) Birinci not.', '( 2) İkinci not.']
    # Notun ardından madde bendi sürüyorsa hiçbiri ayrılmaz.
    m = dene('A:\n\n ———————— \n\n (1) Not.\n\n d) Bent.' + s14 + 'e) Bent.' + s15 + 'C.')
    assert m['p'] == ['A:', '————————', '(1) Not.', 'd) Bent.', 'e) Bent.', 'C.'] and not {'d', 'd_belirsiz'} & set(m)
    # Çizgi altındaki çizelge ve sayfa sonuna bağlanmayan not metinde kalır.
    m = dene('A.\n\n ———————— \n\n Kanun Tarihi' + s14 + 'B.' + s15 + 'C.\n\n ———————— \n\n (1) Not.')
    assert m['p'] == ['A.', '————————', 'Kanun Tarihi', 'B.', 'C.', '————————', '(1) Not.'] and not {'d', 'd_belirsiz'} & set(m)


def test_dipnot_isaretinin_gectigi_maddeye_baglanir():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']
    s14, s15 = SAYFA_SONU.format(14), SAYFA_SONU.format(15)

    def dene(govde, notlar):
        return {x['m']: x for x in ayikla(f'{govde}\n\n ———————— \n\n {notlar}{s14}Sürer.{s15}\nMadde 9 – Son.\n')}

    # İşaret m. 434'te; not sayfanın sonundaki m. 436'ya değil ona bağlanır, devam satırı notla birlikte gider.
    m = dene('\nMadde 434 – Dava tecil olunur. (1)\n\nMadde 436 – Fuhuş hükmü.', '(1) Bu fıkranın\n\niptaline karar verilmiştir.')
    assert m['434']['d'] == ['(1) Bu fıkranın', 'iptaline karar verilmiştir.'] and not {'d', 'd_belirsiz'} & set(m['436'])
    assert m['434']['p'] == ['Dava tecil olunur. (1)'] and m['436']['p'] == ['Fuhuş hükmü.', 'Sürer.']
    # Başlıktaki işaret başlığın altındaki maddeye aittir.
    m = dene('\nMadde 1 – Bir.\n\nCeza hükümleri (1)\n\nMadde 2 – İki.\n\nMadde 3 – Üç.', '(1) Not.')
    assert m['2']['b'] == 'Ceza hükümleri' and m['2']['d'] == ['(1) Not.'] and 'd' not in m['1']
    m = dene('\nMadde 1 – Bir.\n\nSAĞ KALAN EŞ: (1)\n\nI. Hakkı :\n\nMadde 2 – İki.\n\nMadde 3 – Üç.', '(1) Not.')
    assert m['2']['d'] == ['(1) Not.'] and 'd' not in m['1']
    # Aynı numarayı iki not taşıyorsa hangisinin bu maddeye ait olduğu belli değildir.
    m = dene('\nMadde 1 – Bir. (1)\n\nMadde 2 – İki.', '(1) Not.\n\n(1) Öteki not.')
    assert m['1']['d_belirsiz'] == ['(1) Not.', '(1) Öteki not.'] and 'd' not in m['1']
    # Kanunun adındaki işaret hiçbir maddeye ait değildir; not kaybolmaz.
    m = dene('ÖRNEK KANUN (1)\n\nKanun Numarası : 1\n\nMadde 1 – Bir.\n\nMadde 2 – İki.', '(1) Bu Kanunun adı değişmiştir.')
    assert m['2']['d_belirsiz'] == ['(1) Bu Kanunun adı değişmiştir.'] and 'd' not in m['1']
    # İşaret iki maddede geçiyorsa, yalnız fıkra numarasıysa ya da hiç yoksa yeri belirsizdir.
    for govde, birinci in (('\nMadde 1 – Bir. (1)\n\nMadde 2 – İki. (1)', ['(1) Not.']),
                           ('\nMadde 1 – Bir.\n\n (1) Fıkra.\n\nMadde 2 – İki.', None)):
        m = dene(govde, '(1) Not.')
        assert m['2']['d_belirsiz'] == ['(1) Not.'] and m['1'].get('d_belirsiz') == birinci
        assert 'd' not in m['1'] and 'd' not in m['2']


def test_her_madde_kendi_basligiyla_ayrilir():
    betik = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))
    ayikla = betik['madde_ayikla']

    def anahtarlar(metin):
        return [x['m'] for x in ayikla(metin)]

    m = ayikla('\nMadde 298 – Bir.\n\n Yeniden değerleme:\n\n Mükerrer\nMadde 298 – (Mülga: 1/1/2001-1/1 md.)\n\nMadde 299 – İki.\n')
    assert [x['m'] for x in m] == ['298', 'MÜKERRER 298', '299']
    assert m[0]['p'] == ['Bir.'] and m[1]['b'] == 'Yeniden değerleme'
    assert anahtarlar('\nMadde 1 – A.\n\n Ek\nGeçici Madde 1 – B.\n\nGecici Madde 5- C.\n\n Muvakkat Madde 1 – D.\n\n G    eçici Madde 6 - E.\n'
                      '\nGEÇİCİ MADDE l8 – F.\n\nMadde 4l7 – G.\n') == ['1', 'EK GEÇİCİ 1', 'GEÇİCİ 5', 'MUVAKKAT 1', 'GEÇİCİ 6', 'GEÇİCİ 18', '417']
    assert anahtarlar('\nMadde 308/ç   -  A.\n\nMadde 309/ı- B.\n\nMADDE 792/AA- C.\n\nMADDE 16A- D.\n\nMadde 3 [2] [4] – E.\n\nMADDE 5 ‒ F.\n'
                      ) == ['308/Ç', '309/I', '792/AA', '16/A', '3', '5']
    assert anahtarlar('\nMadde l   -  A.\n\nMADDE l/A - B.\n\nMadda 2 – C.\n\nM    adde\n3 – D.\n\nGeçici Maddde 1- E.\n\nMadde – 635 :  F.\n'
                      ) == ['1', '1/A', '2', '3', 'GEÇİCİ 1', '635']
    # Kenar başlığıyla aynı satırdaki madde.
    m = ayikla('\nMADDE 131- Bir.     \xa0      Karşı dava      MADDE 132-    (1)   Karşı dava açılabilir.    (2) Süre.\nMADDE 133- Üç.\n')
    assert [(x['m'], x['b'], x['p']) for x in m][1] == ('132', 'Karşı dava', ['(1) Karşı dava açılabilir.', '(2) Süre.'])
    # Cümle içindeki madde anması ve tırnaklı değişiklik metni başlık değildir.
    assert anahtarlar('\nMadde 1 – A.\n\n“MADDE 5- (1) Yeni metin.”\n\n suçlar (madde 12) ve\nmadde 13 uygulanır.\n\nMadde 2 – B.\n') == ['1', '2']


def test_ortak_ve_cizgisiz_basliklar():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']

    def dene(baslik, sonra='Madde 9 – Son.'):
        return {x['m']: x for x in ayikla(f'\nMadde 1 – Bir.\n\n {baslik}\n\n{sonra}\n')}

    for baslik, beklenen in [('Madde 2 ila 4 - (Mülga: 1/1/2001-1/1 md.)', ['2', '3', '4']), ('Madde 2, 3 ve 5 – (Mülga.)', ['2', '3', '5']),
                             ('Madde\n2 – 4 – (Mülga: 1/1/2001-1/1 md.)', ['2', '3', '4']), ('Ek Madde 5 – 7 (Mülga: 1/1/2001)', ['EK 5', 'EK 6', 'EK 7']),
                             ('MADDE 2- 3- 4- (Mülga: 1/1/2001)', ['2', '3', '4']), ('Madde (3 - 5) – (Mülga.)', ['3', '4', '5']),
                             ('MADDE 2 ilâ4 – (Mülga.)', ['2', '3', '4']), ('Madde 5 -– 6 – (Mülga: 1/1/2001)', ['5', '6'])]:
        m = dene(baslik)
        assert list(m) == ['1', *beklenen, '9'], baslik
        assert all(m[x]['p'][0].startswith('(Mülga') and m[x]['ortak'] for x in beklenen)
    # Kendi başlığı olan madde ortak metni almaz; '8 – 1 -' ve '3 – 2003 - 2004 yılında' aralık değildir.
    m = dene('Madde 2 – 4 – (Mülga: 1/1/2001-1/1 md.)', 'Madde 3 – (Yeniden düzenleme) Üç.')
    assert m['3']['p'] == ['(Yeniden düzenleme) Üç.'] and 'ortak' not in m['3'] and 'ortak' in m['2']
    assert list(dene('Madde 8 – 1 - Sefer hâli.')) == ['1', '8', '9']
    m = dene('Madde 72 – 1 - (Mülga: 1/1/2001-1/1 md.)\n\n2 - İkinci fıkra.')
    assert m['72']['p'] == ['1 - (Mülga: 1/1/2001-1/1 md.)', '2 - İkinci fıkra.'] and 'ortak' not in m['72']
    m = dene('Geçici Madde 3- 2003-2004 öğretim yılında.')
    assert m['GEÇİCİ 3']['p'] == ['2003-2004 öğretim yılında.']
    # Çizgisi unutulmuş başlık yalnız numara boşluğunu tam dolduruyorsa ya da mülga notu izliyorsa tanınır.
    assert dene('MADDE 2  İşyerinin tamamı.', 'Madde 3 – Son.')['2']['p'] == ['İşyerinin tamamı.']
    assert dene('Madde 2 (Mülga: 1/1/2001-1/1 md.)')['2']['p'] == ['(Mülga: 1/1/2001-1/1 md.)']
    assert '2' not in dene('MADDE 2  İşyerinin tamamı.') and '7' not in dene('MADDE 7  İşyerinin tamamı.', 'Madde 8 – Son.')


def test_ayni_numara_ve_islenemeyen_hukumler():
    ayikla = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['madde_ayikla']
    metin = ('\nMadde 1 – Bir.\n\nGEÇİCİ MADDE 79- (Ek: 5/12/2019) A.\n\nMadde 2 – İki.\n\nGEÇİCİ MADDE 79- (Ek: 6/12/2019) B.\n\nMadde 3 – Üç.\n\n')
    m = {x['m']: x for x in ayikla(metin)}
    assert list(m) == ['1', 'GEÇİCİ 79', '2', '3'] and m['GEÇİCİ 79']['p'] == ['(Ek: 5/12/2019) A.']
    assert m['GEÇİCİ 79']['ayni'] == [{'sonra': '2', 'yer': '2', 'b': None, 'p': ['(Ek: 6/12/2019) B.']}]
    kuyruk = ' 23/6/1965 TARİHLİ VE 634 SAYILI ANA KANUNA\nİŞLENEMEYEN GEÇİCİ MADDELER:\n\n1) 2814 sayılı Kanun:\n\nGeçici Madde 3 – Başka kanun.\n'
    m = {x['m']: x for x in ayikla(metin + kuyruk)}
    assert 'GEÇİCİ 3' not in m and m['3']['p'] == ['Üç.']
    assert m['İŞLENEMEYEN']['p'][-1] == 'Geçici Madde 3 – Başka kanun.'
    # Bölümden cümle içinde söz edilmesi bölümü başlatmaz.
    assert 'İŞLENEMEYEN' not in {x['m'] for x in ayikla('\nMadde 1 – Bir.\n\n(5 sayılı Kanuna işlenemeyen hükümler bölümünde korunmaktadır.)\n\nMadde 2 – İki.\n')}


def test_yeni_maddede_mulga_isareti():
    mulga = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['mulga_madde_mi']
    for p, beklenen in [
        (['(Ek: 1/1/1965-538/15 md.) (Mülga:24/11/2021-7343/32 md.)', 'Taşınmaz tahliye ve teslimi:', '1 – Borçlunun elinde ise:'], True),
        (['(20/2/1979 - 2182/1 md. ile gelen Ek Geçici 1 inci md. hükmü olup madde numarası teselsül ettirilmiştir.; Mülga: 13/2/2011-6111/117 md.)'], True),
        (['(Bu Kanuna göre kurulan mahkemelerin göreve başladıkları tarihten itibaren mülgadır.)'], True),
        (['(Mülga: 1/1/1980-1/1 md.; Yeniden düzenleme: 1/1/2016-6728/22 md.)', 'Vergi incelemesine başlanmadan önce'], False),
        (['(Ek: 1/1/2001-1/1 md.)', '(1) (Mülga: 1/1/2005-1/1 md.)', '(2) Yürürlükteki fıkra.'], False),
        (['(Mülga: 31/7/1970 – 1323/19 md.).', 'İKİNCİ BÖLÜM', 'Cihazlar', '(Ek: 2/7/2005-5392/2 md.)'], True),
        (['(Ek: 1/1/1970 - 1327/90 md.; Mülga; 15/5/1975 - 1897/2 md.)'], True), (['(Ek: 1/1/1989 – 3593/7 md.; mülga: 6/5/1993 – 3909/2 md.) 2'], True),
        (['(Mülga: 1/1/2001-1/1 md.)', '(2) Yürürlükteki fıkra.'], False), (['Metin.'], False), ([], False)]:
        assert mulga({'p': p}) is beklenen, p


def test_madde_anahtari_onekleri():
    betik = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))
    for ham, anahtar, gosterim in [('Mükerrer 298', 'MÜKERRER 298', 'Mükerrer 298'), ('EK GEÇİCİ 7', 'EK GEÇİCİ 7', 'Ek Geçici 7'),
                                   ('Geçici 2', 'GEÇİCİ 2', 'Geçici 2'), ('EK 5', 'EK 5', 'Ek 5'), ('14 / A', '14/A', '14 / A')]:
        assert (betik['madde_anahtari'](ham), betik['madde_gosterim'](ham)) == (anahtar, gosterim)


@pytest.mark.skipif(not KULLIYAT, reason='corpus/ yok')
def test_basliklarda_dipnot_isareti_kalmaz(cikti):
    isaret = re.compile(r'\[\s*\d+\s*\]|\(\d+\)$')
    metin = os.path.join(cikti, 'metin')
    for ad in os.listdir(metin):
        for m in oku(metin, ad)['maddeler']:
            assert not isaret.search(m['b'] or ''), (ad, m['m'], m['b'])
    for k in oku(cikti, 'kayitlar.json'):
        a = oku(cikti, f'kayit/{k["kimlik"]}.json')
        for alan in ('kaynak_hukum', 'hedef_hukum'):
            b = (a.get(alan) or {}).get('baslik') or ''
            assert not isaret.search(b), (k['kimlik'], b)


def test_lean_dizini_surume_bagli():
    betik = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))
    commit = 'a' * 40
    dizin = betik['lean_dizini'](commit)
    assert dizin
    for t in dizin.values():
        assert t['url'] == f"https://github.com/hasanimer/mevzuatlean/blob/{commit}/{t['dosya']}#L{t['satir']}"
    assert betik['lean_baglantisi'](None, 'Ornek.lean', 7) is None


def test_lean_baglantilari(cikti):
    commit = oku(cikti, 'meta.json')['commit']
    if commit:
        assert re.fullmatch(r'[a-f0-9]{40}', commit)
    for k in oku(cikti, 'kayitlar.json'):
        if not k['teorem_sayisi']:
            continue
        a = oku(cikti, f'kayit/{k["kimlik"]}.json')
        for t in a['teoremler']:
            if commit and t.get('dosya') and t.get('satir'):
                assert t['url'] == f"https://github.com/hasanimer/mevzuatlean/blob/{commit}/{t['dosya']}#L{t['satir']}"
                dosya = os.path.join(KOK, t['dosya'])
                satirlar = open(dosya, encoding='utf-8').read().split('\n')
                assert t['ad'].split('.')[-1] in satirlar[t['satir'] - 1]
            else:
                assert not t.get('url')


def test_sqlite(cikti):
    db = sqlite3.connect(os.path.join(cikti, 'indir', 'mevzuatlean.sqlite'))
    n = db.execute('select count(*) from kayit').fetchone()[0]
    assert n == len(oku(cikti, 'kayitlar.json'))
    assert db.execute("select count(*) from kayit where insan_dogrulama is null").fetchone()[0] == 0


@pytest.mark.skipif(not os.path.exists(os.path.join(KOK, 'results/yonetmelik/envanter.json')), reason='Envanter yok')
def test_yonetmelik_parcalari(cikti):
    import gzip
    yol = os.path.join(cikti, 'yonetmelik')
    dizin = {x['kimlik']: x for x in oku(yol, 'dizin.json')}
    ozet = oku(yol, 'ozet.json')
    assert len(dizin) == ozet['listede']
    assert {'kky-223577', 'kky-223751'} <= dizin.keys()
    bulgular = []
    aday = 0
    for son in {k[-2:] for k in dizin}:
        with gzip.open(os.path.join(yol, son + '.json.gz'), 'rt', encoding='utf-8') as f:
            detay = json.load(f)
        ag = oku(yol, son + '.json')
        assert ag.keys() == detay.keys() == {k for k in dizin if k.endswith(son)}
        for k, d in detay.items():
            assert all(e['hedef'] in dizin for e in ag[k]['giden_yonetmelik'])
            assert all(e['kaynak'] in dizin for e in ag[k]['gelen_yonetmelik'])
            assert len(d['adaylar']) == dizin[k]['aday']
            assert [b['kimlik'] for b in d['bulgular']] == dizin[k]['bulgular']
            bulgular.extend(d['bulgular'])
            aday += len(d['adaylar'])
    assert aday == ozet['aday']
    assert len(bulgular) == ozet['bulgu']
    assert sum(bool(x['teorem']) for x in bulgular) == ozet['teorem']
    assert all(not x['teorem'] for x in bulgular if x['okuma_durumu'] == 'gorus_ayriligi')
    assert all(x['id'] in dizin for v in oku(yol, 'ilgili.json').values() for x in v)


@pytest.mark.skipif(not os.path.exists(os.path.join(KOK, 'kulliyat_genis/CB_KARARNAME/_liste.json')), reason='CBK dizini yok')
def test_cbk_dizini(cikti):
    import gzip
    liste = oku(cikti, 'cbk/dizin.json')
    assert len({x['no'] for x in liste}) == len(oku(KOK, 'kulliyat_genis/CB_KARARNAME/_liste.json')['liste'])
    for x in liste:
        with gzip.open(os.path.join(cikti, 'cbk', x['no'] + '.json.gz'), 'rt', encoding='utf-8') as f:
            veri = json.load(f)
        assert len({m['m'] for m in veri['maddeler']} - {'İŞLENEMEYEN'}) == x['adet']
        assert len(veri['ilgili']) == x['ilgili']
        if x['no'] == '1':
            assert '254' in veri['ilgili']['kky-352545']['dayanak']
            assert any(m['m'] == '254' for m in veri['maddeler'])


@pytest.mark.skipif(not os.path.exists(os.path.join(KOK, 'kulliyat_genis/CB_KARARNAME/_liste.json')), reason='CBK dizini yok')
def test_cbk_ek_alanlar(cikti):
    """Dizindeki teorem sayısı, ilgili yönetmelik adı, doğrulanmış Lean bağlantısı, dışarıda kalan sayı ve başlık dosyası."""
    import gzip
    lean = json.load(open(os.path.join(KOK, 'results', 'cbk', 'lean_teoremleri.json'), encoding='utf-8'))
    liste = oku(cikti, 'cbk/dizin.json')
    assert sum(x['teorem'] for x in liste) == len(lean['teoremler'])
    disarida = 0
    baglantili = 0
    for x in liste:
        with gzip.open(os.path.join(cikti, 'cbk', x['no'] + '.json.gz'), 'rt', encoding='utf-8') as f:
            veri = json.load(f)
        assert len(veri['teoremler']) == x['teorem']
        assert all(r['ad'] for r in veri['ilgili'].values())
        for t in veri['teoremler']:
            assert t['url'] is None or re.fullmatch(r'https://github\.com/.+/blob/[^/]+/MevzuatLean/.+\.lean#L\d+', t['url'])
            if t['url']:
                assert t['url'].endswith(f"#L{t['satir']}")
                baglantili += 1
        assert veri['veri_gunu'] == lean['veri_gunu']
        disarida += veri['disarida_sayi']
    assert disarida == len(lean['disarida'])
    # url=None tek tek kabul edilir; ama Lean dosyaları varken bağlantıların tamamen kaybolması
    # (teorem adı eşleşmesinin bozulması ya da lean_dizini hatasının yutulması) yakalanmalı.
    import glob
    if glob.glob(os.path.join(KOK, 'MevzuatLean', '**', '*.lean'), recursive=True):
        assert baglantili == len(lean['teoremler'])
    basliklar = oku(cikti, 'cbk/basliklar.json')
    assert basliklar and all(len(b) == 3 and b[2] and not re.search(r'\[\d+\]', b[2]) for b in basliklar)
    assert {b[0] for b in basliklar} <= {x['no'] for x in liste}


@pytest.mark.parametrize('beklenen, p', [
    # 213 m. 370, 7086 m. 4: kaldırıldıktan sonra yeniden düzenlenmiş
    (False, ['(Mülga: 30/12/1980-2365/89 md.; Yeniden düzenleme: 15/7/2016-6728/22 md.) (Değişik:5/12/2019-7194/25 md.)', 'a ) İzaha davet edilebilir.']),
    (False, ['(İptal madde: Anayasa Mahkemesinin 24/6/2021 tarihli Kararı ile.) (Yeniden Düzenleme:16/11/2022-7421/23 md.)', '(1) Dava açılabilir.']),
    # 6102 geçici m. 13, 5737 m. 36, 6569 m. 12: yalnız bir cümlesi ya da fıkrası kaldırılmış
    (False, ['(Ek:16/4/2020-7244/12 md.)', '(1) (İptal cümle: Anayasa Mahkemesinin 1/6/2023 tarihli Kararı ile.) Bu hüküm uygulanmaz.']),
    (False, ['(Mülga: 2/7/2018/KHK/703/102 md.)', '(Mülga birinci cümle: 2/7/2018/KHK/703/102 md.) Genel Müdürlük hizmet satın alabilir.']),
    (False, ['(1) (Mülga: 2/7/2018/KHK/703/101 md.)', '(2) (Mülga: 2/7/2018/KHK/703/101 md.)', '(3) Personel istihdam edilebilir.']),
    (False, ['Kadrolar şunlardır:', 'a) Başkanlık,', 'b) (Mülga: 29/5/2009-5902/25 md.)']),
    (False, ['Ceza, fiili yapmış olan hakkında hükmolunur', '(İkinci fıkra mülga: 29/6/1956-6763/42 md.)']),
    # Başka kanunu kaldıran hüküm ve yerine işlenmiş madde
    (False, ['(1) 29/6/1956 tarihli ve 6762 sayılı Türk Ticaret Kanunu yürürlükten kaldırılmıştır.']),
    (False, ['(1) (14/7/1965 tarihli ve 657 sayılı Kanun ile ilgili olup yerine işlenmiştir.)', '(2) (Mülga:1/7/2022-7417/21 md.)']),
    # Ekleme ya da değişiklik notundan sonra kaldırılmış (506 ek m. 24, 5434 ek m. 54, 5510 ek m. 20, 5902 m. 7/A)
    (True, ['(6/3/1981 - 2422/17 md. ile gelen Ek 5 inci md. hükmü olup, madde numarası teselsül ettirilmiştir.; Mülga: 31/5/2006-5510/106 md. )']),
    (True, ['(7/5/1986 – 3284/18 md.ile gelen Ek 5 inci madde hükmü olup madde numarası teselsül ettirilmiştir; iptal: An. Mah. 2/12/1986)']),
    (True, ['(Ek:21/12/2021-7346/24 md.) (İptal Madde: Anayasa Mahkemesinin 14/3/2024 Tarihli Kararı ile.)']),
    (True, ['(Ek:24/10/2011-KHK-661/86 md.; (Mülga: 2/7/2018 – KHK-703/62 md.)']),
    # Bütün fıkraları kaldırılmış
    (True, ['(1) (Mülga: 2/7/2018-KHK-702/8 md.)', '(2) (Mülga:5/3/2022-7381/27 md.)']),
    # Ardından yalnız başlık geliyor (6102 m. 469, 6458 m. 105, 926 m. 95, 4059 m. 6)
    (True, ['(Mülga: 26/6/2012-6335/43 md.)', 'c) Esas sözleşmenin uygun duruma getirilmesi']),
    (True, ['(Mülga: 2/7/2018-KHK-703/71 md.)', 'ÜÇÜNCÜ BÖLÜM', 'Merkez, Taşra ve Yurt Dışı Teşkilatı,', 'Hizmet Birimleri']),
    (True, ['(Mülga: 7/7/1971 – 1424/34 md.)', 'YEDİNCİ BÖLÜM', '1 – Savaş takdirnamesi alanlar:']),
    (True, ['(Mülga: 2/7/2018-KHK-703/16 md.)', 'Yurt Dışı Teşkilatına Atanma, (…) [11]']),
    # 4566 m. 14: madde bütünüyle kaldırılmış, eski cümle metinde kalmış
    (True, ['(Mülga: 15/8/2017-KHK-694/203 md.; Aynen kabul: 1/2/2018-7078/189 md.)', 'Seçilen asıl üyeler bu Kurula başkanlık eder.']),
    # Noktasız biten yürürlükteki hüküm başlık sanılmaz
    (False, ['(Mülga birinci fıkra: 2/7/2018-KHK-703/64 md.)', 'Yönetim Kurulu beş üyeden oluşur']),
    # Yazım: ayraç kapanmamış, açılmamış (2876 m. 5) ya da hiç yok; '... mülgadır.)'
    (True, ['(Değişik: 26/8/1993 - KHK - 519/2 md.) İptal: Anayasa Mahkemesinin 25/11/1993 tarihli Kararı ile.)']),
    (True, ['Mülga: 1/1/2001-1/1 md.']),
    (True, ['(Mülga: 16/1/1939 - 3560/9 md.']),
    (True, ['(2577 sayılı Kanunun 63 üncü maddesi gereğince vergi mahkemelerinin göreve başladıkları tarihten itibaren mülgadır.)']),
])
def test_mulga_isareti_metinden_okunur(beklenen, p):
    assert runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))['mulga_madde_mi']({'p': p}) is beklenen


def test_mulga_listesi_ayni_numara_ve_eksik_harf():
    betik = runpy.run_path(os.path.join(KOK, 'scripts', 'web_veri_uret.py'))
    mulga, yururlukte = {'p': ['(Mülga: 1/1/2001-1/1 md.)']}, {'p': ['Yürürlükteki hüküm.']}
    assert betik['mulga_listesi']([
        {'m': '1', **mulga}, {'m': '2', **yururlukte},
        {'m': 'GEÇİCİ 13', **mulga, 'ayni': [yururlukte]},  # 2942 geçici m. 13
        {'m': 'GEÇİCİ 14', **mulga, 'ayni': [mulga]},
    ]) == ['1', 'GEÇİCİ 14']
    # 3146 m. 34: kaynakta 'Madde' sözcüğünün ilk harfi düşmüş
    ayrilan = betik['madde_ayikla']('Madde 33 – (Mülga: 2/7/2018-KHK-703/4 md.)\n\nBakanlığın yetkisi\n\nadde 34 – (Mülga: 2/7/2018-KHK-703/4 md.)\n\nMadde 35 – Metin.\n')
    assert [(x['m'], x['b']) for x in ayrilan] == [('33', None), ('34', 'Bakanlığın yetkisi'), ('35', None)]


def test_madde_yok_denen_mulga_hedefler(cikti):
    kayit = {k: json.load(open(os.path.join(cikti, 'kayit', k + '.json'), encoding='utf-8')) for k in
             ('ML-A151', 'ML-A183', 'ML-A1029', 'ML-A1089', 'ML-A1090', 'ML-A1096', 'ML-A219', 'ML-A226')}
    for k in ('ML-A151', 'ML-A183', 'ML-A1029', 'ML-A1089', 'ML-A1090', 'ML-A1096'):
        assert kayit[k]['tur'] == 'hedef madde yok' and kayit[k]['tur_ad'] == 'Mülga maddeye atıf', k
    # 5434 ek m. 73'ün notu metinde değil, kaldıran hükümdedir (düz m. 73 ise mülgadır; karıştırılmamalı).
    assert {k for k, x in kayit.items() if x['mulga_notu_yeri'] == 'metin'} == {'ML-A151', 'ML-A183', 'ML-A1029', 'ML-A1089', 'ML-A1096'}
    assert kayit['ML-A1090']['mulga_notu_yeri'] == 'kaldiran'
    # Kayıttaki değer hedef maddenin kendi metniyle uyuşur (külliyat varsa).
    for k, x in kayit.items():
        kanun = json.load(open(os.path.join(cikti, 'kanun', x['hedef']['id'] + '.json'), encoding='utf-8'))
        if x['mulga_notu_yeri'] and kanun['mulga_maddeler']:
            assert (x['mulga_notu_yeri'] == 'metin') == set(x['hedef']['maddeler']).issubset(kanun['mulga_maddeler']), k
    for k in ('ML-A219', 'ML-A226'):  # hedef kanunu yanlış çözülmüş kayıt; gerçekten olmayan madde
        assert kayit[k]['tur_ad'] == 'Var olmayan maddeye atıf' and kayit[k]['mulga_notu_yeri'] is None, k
    with open(os.path.join(cikti, 'indir', 'mevzuatlean-kayitlar.csv'), encoding='utf-8-sig', newline='') as f:
        satir = {r['kimlik']: r for r in csv.DictReader(f)}
    with sqlite3.connect(os.path.join(cikti, 'indir', 'mevzuatlean.sqlite')) as db:
        sql = dict(db.execute('SELECT kimlik, tur_ad FROM kayit'))
    for k, x in kayit.items():
        assert satir[k]['tur_ad'] == sql[k] == x['tur_ad'] and satir[k]['tur'] == x['tur'], k
