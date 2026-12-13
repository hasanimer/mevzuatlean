"""Yönetmelik Lean 4 formalizasyonu, negatif testler ve aksiyom denetimi testleri.

Çalıştırma: uv run --with pytest pytest tests/test_yonetmelik_lean.py -v
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))

YONETMELIK_MODUL = os.path.join(ROOT, 'MevzuatLean', 'Hukuk', 'Yonetmelik.lean')
YONETMELIK_TEOREM = os.path.join(ROOT, 'MevzuatLean', 'Gen', 'YonetmelikTeoremleri.lean')
YONETMELIK_JSON = os.path.join(ROOT, 'results', 'yonetmelik', 'lean_teoremleri.json')
DOGRULANAN_JSON = os.path.join(ROOT, 'results', 'yonetmelik', 'dogrulanan.json')
AKSIYOM_BETIK = os.path.join(ROOT, 'scripts', 'AksiyomDenetimiYonetmelik.lean')


def lake():
    yol = shutil.which('lake') or os.path.expanduser('~/.elan/bin/lake')
    return yol if os.path.exists(yol) else None


LAKE_YOK = pytest.mark.skipif(lake() is None, reason='lake bulunamadı (elan kurulu değil)')
KULLIYAT_YOK = pytest.mark.skipif(
    not (os.path.isdir(os.path.join(ROOT, 'corpus')) and os.path.isdir(os.path.join(ROOT, 'kulliyat_genis'))),
    reason='corpus/ veya kulliyat_genis/ yok',
)


def lean_derle(metin):
    env = os.environ.copy()
    elan_bin = os.path.expanduser('~/.elan/bin')
    if elan_bin not in env.get('PATH', ''):
        env['PATH'] = elan_bin + os.pathsep + env.get('PATH', '')
    with tempfile.TemporaryDirectory(prefix='mevzuat_yon_test_') as d:
        yol = os.path.join(d, 'NegatifTest.lean')
        open(yol, 'w', encoding='utf-8').write(metin)
        p = subprocess.run(
            [lake(), 'env', 'lean', '-DmaxErrors=100000', yol],
            cwd=ROOT,
            env=env,
            capture_output=True,
            text=True,
        )
        return p.returncode, p.stdout + p.stderr


def test_yasak_sozcuk_yok():
    for yol in (YONETMELIK_MODUL, YONETMELIK_TEOREM, AKSIYOM_BETIK):
        metin = open(yol, encoding='utf-8').read()
        assert not re.search(r'\b(sorry|admit|native_decide)\b|\+native', metin), yol
        assert not re.search(r'(?m)^\s*axiom\s', metin), yol


def test_lean_teoremleri_json_tutarli():
    d = json.load(open(YONETMELIK_JSON, encoding='utf-8'))
    satirlar = open(YONETMELIK_TEOREM, encoding='utf-8').read().split('\n')

    assert d.get('uretim_zamani')
    assert d.get('kanit_sinirlari') and 'kanıt dışı' in d['kanit_sinirlari'].lower()
    ozet = d['ozet']
    teoremler = d['teoremler']

    assert ozet['toplam_kayit'] == len(teoremler) == 55
    teoremli = [r for r in teoremler if r['teorem_adi'] is not None]
    teoremsiz = [r for r in teoremler if r['teorem_adi'] is None]
    assert len(teoremli) == ozet['teoremli_bulgu'] == 53
    assert len(teoremsiz) == ozet['teoremsiz_bulgu'] == 2

    # Kimlik benzersizliği ve biçimi
    kimlikler = [r['kimlik'] for r in teoremler]
    assert len(set(kimlikler)) == len(kimlikler)
    assert all(re.fullmatch(r'ML-Y\d+', k) for k in kimlikler)

    # Her teorem adı ve satır numarası gerçek .lean dosyasıyla eşleşmeli
    for r in teoremli:
        assert r['dosya'] == 'MevzuatLean/Gen/YonetmelikTeoremleri.lean'
        assert isinstance(r['satir'], int) and 1 <= r['satir'] <= len(satirlar)
        kisa_ad = r['teorem_adi'].split('.')[-1]
        assert satirlar[r['satir'] - 1].startswith(f'theorem {kisa_ad} :'), r['kimlik']
        assert r['onerme_tr']
        assert r['sonuc'] in ('kanunMulga', 'belgeMulga', 'maddeMulga', 'maddeIptal', 'maddeYok')
        assert r['kaynak'] and r['hedef']
        assert r['varsayimlar'] and r['kanit_disi']

    # Sonuç dağılımı toplamı teoremli bulgu sayısına eşit olmalı
    assert sum(ozet['sonuc_dagilimi'].values()) == ozet['teoremli_bulgu']

    # Benzersiz önerme sayısı dosyadan yeniden sayılınca tutarlı olmalı
    metin = '\n'.join(satirlar)
    govdeler = re.findall(r'(?ms)^theorem (ml_y\d+) :\n(.*?):= by decide \+kernel', metin)
    assert len(govdeler) == ozet['teoremli_bulgu']
    assert len({re.sub(r'\s+', ' ', g) for _, g in govdeler}) == ozet['benzersiz_onerme']


def test_gorus_ayriligi_teoremsiz():
    dog = json.load(open(DOGRULANAN_JSON, encoding='utf-8'))
    d = json.load(open(YONETMELIK_JSON, encoding='utf-8'))
    metin = open(YONETMELIK_TEOREM, encoding='utf-8').read()

    gorus_ayriligi_kimlikleri = {
        r['kimlik'] for r in dog['kayitlar'] if r.get('okuma_durumu') != 'iki_okuma_uyusuyor'
    }
    assert gorus_ayriligi_kimlikleri == {'ML-Y10', 'ML-Y52'}

    by_id = {r['kimlik']: r for r in d['teoremler']}
    for kimlik in gorus_ayriligi_kimlikleri:
        rec = by_id[kimlik]
        assert rec['teorem_adi'] is None, kimlik
        assert rec['dosya'] is None, kimlik
        assert rec['satir'] is None, kimlik
        assert rec.get('teorem_yok_nedeni') == 'ikinci_okumada_gorus_ayriligi', kimlik
        no = kimlik[4:]
        assert not re.search(rf'(?m)^theorem ml_y{no}\b', metin), kimlik

    assert d['ozet']['teorem_yok_nedenleri'].get('ikinci_okumada_gorus_ayriligi') == len(gorus_ayriligi_kimlikleri)


@KULLIYAT_YOK
def test_uretici_depodaki_dosyalarla_ayni(tmp_path):
    import gen_yonetmelik_lean as Y

    t = tmp_path / 'YonetmelikTeoremleri.lean'
    j = tmp_path / 'lean_teoremleri.json'
    ozet = Y.main(gen_teorem=str(t), json_cikti=str(j))
    assert t.read_text(encoding='utf-8') == open(YONETMELIK_TEOREM, encoding='utf-8').read()
    depo = json.load(open(YONETMELIK_JSON, encoding='utf-8'))
    assert depo['ozet'] == ozet
    assert json.loads(j.read_text(encoding='utf-8'))['teoremler'] == depo['teoremler']


@LAKE_YOK
def test_negatif_yanlis_iddialar_reddedilir():
    """Yanlış sonuç iddia eden yönetmelik teoremleri Lean derleyicisi tarafından reddedilmelidir."""
    # Önce doğru kontrol derlenmeli
    dogru_kod = """import MevzuatLean.Gen.YonetmelikTeoremleri
open Mevzuat.Hukuk Mevzuat.Hukuk.Yonetmelik Mevzuat.Hukuk.Yonetmelik.Teorem

theorem dogru_ml_y1_hedef_mulga :
    (degerlendir db kh_cbYonetmelik_1426_m2 ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 479, 0⟩, none, none⟩⟩ veriGunu).hedefDurum = .mulga := by
  decide +kernel

theorem dogru_ml_y55_madde_yok :
    (degerlendir db kh_bkYonetmelik_72775_m11 ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 516, 0⟩, none, none⟩⟩ veriGunu).hedefDurum = .yok := by
  decide +kernel
"""
    kod_ok, cikti_ok = lean_derle(dogru_kod)
    assert kod_ok == 0 and ' error' not in cikti_ok, cikti_ok[:2000]

    # Şimdi yanlış iddialar ayrı ayrı reddedilmeli
    yanlis_kod = """import MevzuatLean.Gen.YonetmelikTeoremleri
open Mevzuat.Hukuk Mevzuat.Hukuk.Yonetmelik Mevzuat.Hukuk.Yonetmelik.Teorem

-- Y1: Mülga hedef (1 sayılı CBK m. 479) yürürlükte iddia ediliyor -> reddedilmeli
theorem yanlis_y1_yururlukte :
    (degerlendir db kh_cbYonetmelik_1426_m2 ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 479, 0⟩, none, none⟩⟩ veriGunu).hedefDurum = .yururlukte := by
  decide +kernel

-- Y2: Tam dizinde olmayan madde (5237 m. 516) yürürlükte iddia ediliyor -> reddedilmeli
theorem yanlis_y55_yururlukte :
    (degerlendir db kh_bkYonetmelik_72775_m11 ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 516, 0⟩, none, none⟩⟩ veriGunu).hedefDurum = .yururlukte := by
  decide +kernel

-- Y3: yollamaListesiTam = false iken etkinKopukluk = .evet iddia ediliyor -> reddedilmeli
theorem yanlis_y1_etkin_kopuk :
    (degerlendir db kh_cbYonetmelik_1426_m2 ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 479, 0⟩, none, none⟩⟩ veriGunu).sonuc.etkinKopukluk = .evet := by
  decide +kernel

-- Y4: Tarihsiz ilga için veri gününden bir gün önce mülga iddia ediliyor -> reddedilmeli
theorem yanlis_y1_gecmis_gun :
    (degerlendir db kh_cbYonetmelik_1426_m2 ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 479, 0⟩, none, none⟩⟩ (veriGunu - 1)).hedefDurum = .mulga := by
  decide +kernel
"""
    kod_err, cikti_err = lean_derle(yanlis_kod)
    assert kod_err != 0, 'Yanlış yönetmelik teoremleri derlenmemeliydi!'
    hatalar = re.findall(r':\d+:\d+: error', cikti_err)
    assert len(hatalar) == 4, cikti_err[:3000]


@LAKE_YOK
def test_aksiyom_denetimi_yonetmelik():
    env = os.environ.copy()
    elan_bin = os.path.expanduser('~/.elan/bin')
    if elan_bin not in env.get('PATH', ''):
        env['PATH'] = elan_bin + os.pathsep + env.get('PATH', '')
    p = subprocess.run(
        [lake(), 'env', 'lean', AKSIYOM_BETIK],
        cwd=ROOT,
        env=env,
        capture_output=True,
        text=True,
    )
    assert p.returncode == 0, (p.stdout + p.stderr)[:2000]
    m = re.search(r'YONETMELIK_TEOREM (\d+) STANDART_AKSIYOMLU (\d+) AKSIYOMSUZ (\d+) YASAK (\d+)', p.stdout)
    assert m, (p.stdout + p.stderr)[:2000]
    assert int(m.group(4)) == 0
    assert 'YONETMELIK_YASAK' not in p.stdout

    ana = re.search(r'YONETMELIK_ANA_TEOREM (\d+)', p.stdout)
    ozet = json.load(open(YONETMELIK_JSON, encoding='utf-8'))['ozet']
    assert ana and int(ana.group(1)) == ozet['teoremli_bulgu'] + ozet['veri_butunlugu_teoremi'], p.stdout[:500]

    for ad, aks in re.findall(r'YONETMELIK_AKS (\S+): \[([^\]]*)\]', p.stdout):
        assert set(a.strip() for a in aks.split(',')) <= {'propext', 'Quot.sound', 'Classical.choice'}, ad
