"""scripts/inceleme.py için testler: güven aralıkları, yetersiz veri, yapay zekâ incelemesinin insan sayılmaması,
görüş ayrılığı ve tabakalı örneklemin tekrarlanabilirliği.

Çalıştırma: uv run --no-project --with pytest python -m pytest tests/
"""
import csv
import json
import os
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import inceleme as I  # noqa: E402


# ---------------------------------------------------------------- güven aralıkları (bilinen değerler)

def test_wilson_bilinen_degerler():
    alt, ust = I.wilson(8, 10)
    assert alt == pytest.approx(0.4902, abs=1e-4) and ust == pytest.approx(0.9433, abs=1e-4)
    alt, ust = I.wilson(0, 10)
    assert alt == pytest.approx(0.0, abs=1e-12) and ust == pytest.approx(0.2775, abs=1e-4)


def test_clopper_pearson_bilinen_degerler():
    # Kapalı biçimler: x=0 için üst = 1-(a/2)^(1/n); x=n için alt = (a/2)^(1/n).
    alt, ust = I.clopper_pearson(0, 10)
    assert alt == 0.0 and ust == pytest.approx(1 - 0.025 ** 0.1, abs=1e-9)
    alt, ust = I.clopper_pearson(10, 10)
    assert ust == 1.0 and alt == pytest.approx(0.025 ** 0.1, abs=1e-9)
    alt, ust = I.clopper_pearson(8, 10)
    assert alt == pytest.approx(0.4439, abs=1e-4) and ust == pytest.approx(0.9748, abs=1e-4)
    alt, ust = I.clopper_pearson(5, 10)
    assert alt == pytest.approx(0.1871, abs=1e-4) and ust == pytest.approx(0.8129, abs=1e-4)


def test_aralik_n_sifirda_sayi_uretmez():
    assert I.wilson(0, 0) is None
    assert I.clopper_pearson(0, 0) is None


def test_clopper_pearson_wilsondan_genis():
    for x, n in ((3, 20), (17, 20), (40, 50)):
        w, c = I.wilson(x, n), I.clopper_pearson(x, n)
        assert c[0] <= w[0] + 1e-9 and c[1] >= w[1] - 1e-9


# ---------------------------------------------------------------- kayıtlar ve son durum

def satir(kimlik, inceleyen, durum, rol='insan', tarih='2026-12-12T10:00:00+03:00', sira=0):
    return {'kimlik': kimlik, 'inceleyen': inceleyen, 'tarih': tarih, 'durum': durum, 'gerekce': 'g',
            'kaynak': 'RG', 'rol': rol, '_sira': sira}


def test_yz_incelemesi_insan_sayilmaz():
    d = I.son_durumlar([satir('ML-A1', 'claude-model', 'Doğrulandı', rol='yz')])
    assert d['ML-A1']['son_durum'] == 'İncelenmedi'
    assert d['ML-A1']['yz_son_durum'] == 'Doğrulandı' and d['ML-A1']['insan_inceleme_sayisi'] == 0
    o = {'tabaka': 'yok', 'tabakalar': {'hepsi': {'N': 10, 'n': 1, 'kimlikler': ['ML-A1']}}}
    s = I.olc(o, d, en_az=1)
    assert s['n'] == 0 and s['kesinlik'].startswith('yetersiz veri: n=0')


def test_gorus_ayriligi_ve_fikir_degistirme():
    d = I.son_durumlar([satir('ML-A1', 'hukukcu1', 'Doğrulandı', sira=0),
                        satir('ML-A1', 'hukukcu2', 'Yanlış pozitif', sira=1)])
    assert d['ML-A1']['son_durum'] == 'Görüş ayrılığı var' and d['ML-A1']['gorus_ayriligi']
    d = I.son_durumlar([satir('ML-A2', 'hukukcu1', 'Yanlış pozitif', tarih='2026-12-12T10:00:00+03:00'),
                        satir('ML-A2', 'hukukcu1', 'Doğrulandı', tarih='2026-12-13T10:00:00+03:00')])
    assert d['ML-A2']['son_durum'] == 'Doğrulandı' and not d['ML-A2']['gorus_ayriligi']
    d = I.son_durumlar([satir('ML-A3', 'hukukcu1', 'Doğrulandı'), satir('ML-A3', 'hukukcu2', 'Doğrulandı', sira=1)])
    assert d['ML-A3']['son_durum'] == 'Doğrulandı'


def test_kayit_dogrulama():
    gecerli = {'ML-A1'}
    k = I.kayit_olustur('ML-A1', 'hukukcu1', 'dogrulandi', 'metin okundu', 'RG 1/1/2020 sayı 1', 'insan',
                        gecerli_kimlikler=gecerli)
    assert k['durum'] == 'Doğrulandı' and k['rol'] == 'insan'
    with pytest.raises(ValueError):
        I.kayit_olustur('ML-A1', 'ad@ornek.com', 'Doğrulandı', 'g', 'k', 'insan', gecerli_kimlikler=gecerli)
    with pytest.raises(ValueError):
        I.kayit_olustur('ML-A1', 'Ad Soyad', 'Doğrulandı', 'g', 'k', 'insan', gecerli_kimlikler=gecerli)
    with pytest.raises(ValueError):
        I.kayit_olustur('ML-A999', 'hukukcu1', 'Doğrulandı', 'g', 'k', 'insan', gecerli_kimlikler=gecerli)
    with pytest.raises(ValueError):
        I.kayit_olustur('ML-A1', 'hukukcu1', 'İncelenmedi', 'g', 'k', 'insan', gecerli_kimlikler=gecerli)
    with pytest.raises(ValueError):
        I.kayit_olustur('ML-A1', 'hukukcu1', 'Doğrulandı', 'g', '', 'insan', gecerli_kimlikler=gecerli)
    with pytest.raises(ValueError):
        I.kayit_olustur('ML-A1', 'hukukcu1', 'Doğrulandı', 'g', 'k', 'robot', gecerli_kimlikler=gecerli)


def test_ekleme_yalniz_sona(tmp_path):
    yol = tmp_path / 'kayitlar.jsonl'
    yol.write_text('')
    a = I.kayit_olustur('ML-A1', 'h1', 'Doğrulandı', 'g', 'k', 'insan')
    b = I.kayit_olustur('ML-A1', 'h2', 'Yanlış pozitif', 'g', 'k', 'insan')
    I.kayit_ekle(a, str(yol))
    ilk = yol.read_text(encoding='utf-8')
    I.kayit_ekle(b, str(yol))
    assert yol.read_text(encoding='utf-8').startswith(ilk)
    assert len(I.kayitlari_oku(str(yol))) == 2


# ---------------------------------------------------------------- örneklem

def sahte_denetim(n_kabul=40, n_yollamasiz=15):
    kayitlar = []
    for i in range(1, n_kabul + 1):
        karar = 'gercek_yollamasiz' if i <= n_yollamasiz else 'gercek_yollamali'
        kayitlar.append({'kimlik': f'ML-A{i}', 'kume': 'tarama_kabul', 'proje_karari': karar,
                         'tur': 'hedef mülga' if i % 2 else 'mülga kanuna atıf',
                         'oncelik': {'duzey': 'Yüksek' if karar == 'gercek_yollamasiz' else 'Düşük', 'gerekce': ['g']},
                         'kaynak': {'kanun': '1', 'madde': '1'}, 'hedef': {'kanun': '2', 'madde': str(i)},
                         'atif_cumlesi': 'c', 'mulgalik_notu': 'm', 'mulga_eden': 'x',
                         'sorular': {'s5_yollama': {'cevap': 'y'}}, 'model_gerekcesi': {'metin': 'yz'}})
    for i in range(1, 4):
        kayitlar.append({'kimlik': f'ML-H{i}', 'kume': 'hat_oncesi', 'proje_karari': 'bulgu', 'tur': 't',
                         'oncelik': {'duzey': 'Orta', 'gerekce': ['g']}, 'kaynak': {'kanun': '3', 'madde': '1'},
                         'hedef': {'kanun': '4', 'madde': None}, 'atif_yapan': 'a', 'atif_yapilan': 'b',
                         'atif_cumlesi': None, 'mulgalik_notu': None, 'mulga_eden': None,
                         'sorular': {'s5_yollama': {'cevap': 'y'}}, 'model_gerekcesi': {'metin': None}})
    return {'kayitlar': kayitlar}


def test_tabakali_orneklem_tekrarlanabilir():
    den = sahte_denetim()
    a = I.orneklem_cek(den, 12, 'karar', tohum=7)
    b = I.orneklem_cek(den, 12, 'karar', tohum=7)
    assert a == b
    c = I.orneklem_cek(den, 12, 'karar', tohum=8)
    assert a['tabakalar'] != c['tabakalar']
    assert sum(t['n'] for t in a['tabakalar'].values()) == 12
    assert all(t['n'] >= 1 for t in a['tabakalar'].values())
    # Orantılı paylaştırma: 15/40 ve 25/40 -> 4,5 ve 7,5; en büyük kalan sırası adla bozulur.
    assert {h: t['n'] for h, t in a['tabakalar'].items()} in ({'gercek_yollamali': 7, 'gercek_yollamasiz': 5},
                                                               {'gercek_yollamali': 8, 'gercek_yollamasiz': 4})
    for t in a['tabakalar'].values():
        assert len(set(t['kimlikler'])) == t['n']
    assert all(k.startswith('ML-A') for t in a['tabakalar'].values() for k in t['kimlikler'])  # yalnız kabul kümesi


def test_paylastir():
    assert I.paylastir({'a': 50, 'b': 30, 'c': 20}, 10) == {'a': 5, 'b': 3, 'c': 2}
    assert sum(I.paylastir({'a': 97, 'b': 162}, 60).values()) == 60
    with pytest.raises(ValueError):
        I.paylastir({'a': 3}, 4)


def test_olc_yeterli_veri_ve_tabakali():
    den = sahte_denetim()
    o = I.orneklem_cek(den, 20, 'karar', tohum=1)
    durum = {}
    for h, t in o['tabakalar'].items():
        for j, kim in enumerate(t['kimlikler']):
            durum[kim] = {'son_durum': 'Yanlış pozitif' if j == 0 else 'Doğrulandı'}
    s = I.olc(o, durum, en_az=10)
    x = sum(t['n'] - 1 for t in o['tabakalar'].values())
    assert s['kesinlik']['x'] == x and s['kesinlik']['n'] == 20
    assert s['kesinlik']['wilson'] == I.wilson(x, 20) and s['kesinlik']['clopper_pearson'] == I.clopper_pearson(x, 20)
    beklenen = sum(t['N'] / 40 * (t['n'] - 1) / t['n'] for t in o['tabakalar'].values())
    assert s['tabakali']['nokta'] == pytest.approx(beklenen)
    # Cochran: v = sum W_h^2 (1 - n_h/N_h) p_h q_h / (n_h - 1)
    v = sum((t['N'] / 40) ** 2 * (1 - t['n'] / t['N']) * ((t['n'] - 1) / t['n']) * (1 / t['n']) / (t['n'] - 1)
            for t in o['tabakalar'].values())
    assert s['tabakali']['standart_hata'] == pytest.approx(v ** 0.5)


def test_olc_yetersiz_veride_sayi_yok():
    den = sahte_denetim()
    o = I.orneklem_cek(den, 20, 'karar', tohum=1)
    s = I.olc(o, {}, en_az=10)
    assert s['kesinlik'] == 'yetersiz veri: n=0'
    assert isinstance(s['tabakali'], str) and s['tabakali'].startswith('yetersiz veri')
    # Bir tabakada hiç karar yoksa tabakalı tahmin üretilmez.
    ilk = sorted(o['tabakalar'])[0]
    durum = {k: {'son_durum': 'Doğrulandı'} for k in o['tabakalar'][ilk]['kimlikler']}
    s = I.olc(o, durum, en_az=1)
    assert isinstance(s['tabakali'], str) and 'n=0' in s['tabakali']


def test_duyarlilik_listesiz_olculemez(tmp_path):
    den = sahte_denetim()
    assert I.duyarlilik(None, den, {}).startswith('ölçülemez')
    yol = tmp_path / 'bilinen.json'
    yol.write_text(json.dumps([{'kaynak_kanun': '1', 'kaynak_madde': '1', 'hedef_kanun': '2', 'hedef_madde': '3'},
                               {'kaynak_kanun': '9', 'kaynak_madde': '9', 'hedef_kanun': '9', 'hedef_madde': '9'}]))
    assert I.duyarlilik(str(yol), den, {}, en_az=10) == 'yetersiz veri: n=2'
    s = I.duyarlilik(str(yol), den, {}, en_az=2)
    assert s['x'] == 1 and s['n'] == 2


# ---------------------------------------------------------------- kuyruk ve form

def test_kuyruk_yollamasiz_once_ve_cozulen_disarida():
    den = sahte_denetim()
    kq = I.kuyruk_olustur(den, {'ML-A1': {'son_durum': 'Doğrulandı'},
                                'ML-A2': {'son_durum': 'Ek araştırma gerekli'}})
    kim = [k['kimlik'] for k, _, _ in kq]
    assert 'ML-A1' not in kim and 'ML-A2' in kim
    yollamasiz = [y for _, _, y in kq]
    assert yollamasiz == sorted(yollamasiz, reverse=True)      # önce bütün yollamasızlar
    assert sum(yollamasiz) == 14


def test_form_ve_formdan(tmp_path):
    den = sahte_denetim()
    form = tmp_path / 'form.csv'
    n = I.form_yaz(den, {}, str(form))
    assert n == 43
    with open(form, encoding='utf-8-sig', newline='') as f:
        satirlar = list(csv.DictReader(f))
    assert satirlar[0]['karar'] == '' and set(I.FORM_SUTUNLARI) == set(satirlar[0])
    assert all(s['karar'] == '' for s in satirlar)
