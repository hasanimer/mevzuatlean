"""scripts/web_veri_uret.py: ek katmanlar, insan/yapay zekâ ayrımı, kaynak veriye uygunluk ve paket boyutu.

Çalıştırma (depo kökünden):
    uv run --offline --no-project --with pytest python -m pytest web/testler_py -q -p no:cacheprovider
Betik geçici dizinlere üretim yapar; web/public/veri'ye ve results/ altına dokunmaz. Sentetik girdiler (inceleme
satırları, ek okuma kabulü) yalnız geçici dizinde yazılır; gerçek kayıt diye sunulmaz.
"""
import json
import os
import random
import subprocess
import sys

import pytest

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KULLIYAT = os.path.isdir(os.path.join(KOK, 'corpus'))
BETIK = os.path.join(KOK, 'scripts', 'web_veri_uret.py')


def uret(cikti, *ek):
    r = subprocess.run([sys.executable, '-I', BETIK, '--cikti', str(cikti), *ek],
                       capture_output=True, text=True, timeout=600)
    assert r.returncode == 0, r.stderr
    return str(cikti)


def oku(d, ad):
    with open(os.path.join(d, ad), encoding='utf-8') as f:
        return json.load(f)


@pytest.fixture(scope='module')
def varsayilan(tmp_path_factory):
    return uret(tmp_path_factory.mktemp('varsayilan'))


@pytest.fixture(scope='module')
def sentetik(tmp_path_factory):
    """Sentetik inceleme (bir yz, bir insan satırı) ve sentetik ek okuma kabulü; geniş aday dosyası yok."""
    d = tmp_path_factory.mktemp('sentetik')
    inc = d / 'kayitlar.jsonl'
    satirlar = [
        {'kimlik': 'ML-A1', 'inceleyen': 'yz-ajan', 'tarih': '2026-12-12T10:00:00+03:00', 'durum': 'Doğrulandı',
         'gerekce': 'sentetik', 'kaynak': 'x', 'rol': 'yz'},
        {'kimlik': 'ML-A2', 'inceleyen': 'deneme', 'tarih': '2026-12-12T11:00:00+03:00', 'durum': 'Doğrulandı',
         'gerekce': 'sentetik', 'kaynak': 'x', 'rol': 'insan'},
    ]
    inc.write_text('\n'.join(json.dumps(s, ensure_ascii=False) for s in satirlar) + '\n', encoding='utf-8')
    ek = d / 'ek'
    ek.mkdir()
    (ek / 'kabul.json').write_text(json.dumps({
        'ozet': {'aday': 1, 'okunan': 1, 'kabul': 1, 'red': 0, 'kaniti_tutmayan': 0, 'dagilim': {}},
        'kabul': [{'id': 'G1', 'kume': 'genis', 'kaynak_tur': 'KANUN', 'kaynak_kanun': '657',
                   'kaynak_madde': '1', 'hedef_tur': 'kanun', 'hedef_kanun': '6098', 'hedef_madde': '2',
                   'tur': 'hedef mülga', 'karar': 'gercek_yollamasiz', 'neden': 'sentetik', 'yz_okumasi': True,
                   'insan_dogrulama': 'incelenmedi'}],
        'reddedilen': [], 'kaniti_tutmayan': []}, ensure_ascii=False), encoding='utf-8')
    return uret(d / 'veri', '--inceleme', str(inc), '--ek-okuma', str(ek / 'kabul.json'),
                '--genis', str(d / 'olmayan.json'))


def test_ek_katman_dosya_yoksa_bos_durum(tmp_path):
    d = uret(tmp_path / 'v', '--ek-okuma', str(tmp_path / 'yok' / 'kabul.json'), '--genis', str(tmp_path / 'yok.json'),
             '--metin', 'yok')
    ek = oku(d, 'ek_okuma.json')
    assert ek['durum'] == 'henuz_uretilmedi' and ek['kayitlar'] == [] and ek['ozet'] is None
    assert oku(d, 'genis.json')['durum'] == 'henuz_uretilmedi'
    meta = oku(d, 'meta.json')
    assert meta['ek_katman']['ek_okuma']['durum'] == 'henuz_uretilmedi'
    assert meta['kaynak_durumu']['ek_okuma']['durum'] == 'henuz_uretilmedi'


def test_ek_okuma_ana_sayilara_karismaz(varsayilan, sentetik):
    a, b = oku(varsayilan, 'meta.json'), oku(sentetik, 'meta.json')
    # 'lean_onerme' sayacı 'lean_kayit' (Lean önermesi bağlanan kayıt / sorunlu aday) ile değiştirildi; 'yollamali' eklendi.
    for anahtar in ('taranan_duzenleme', 'incelenen_atif', 'sorunlu_aday', 'yollamali', 'yollamasiz', 'lean_kayit'):
        assert a['sayaclar'][anahtar]['deger'] == b['sayaclar'][anahtar]['deger'], anahtar
    ek = oku(sentetik, 'ek_okuma.json')
    assert ek['durum'] == 'mevcut' and [r['id'] for r in ek['kayitlar']] == ['G1']
    r = ek['kayitlar'][0]
    assert r['yz_okumasi'] is True and r['insan_dogrulama'] == 'incelenmedi'
    assert not any(k['kimlik'].startswith('ML-E') for k in oku(sentetik, 'kayitlar.json'))
    assert {'id': 'G1', 'rol': 'kaynak', 'karar': 'gercek_yollamasiz'} in oku(sentetik, 'kanun/657.json')['ek_okuma']


def test_yz_inceleme_satiri_insan_sayilmaz(sentetik):
    meta = oku(sentetik, 'meta.json')
    assert meta['sayaclar']['insan_incelemesi']['deger'] == 1  # yalnız rol=insan satırı
    a1 = oku(sentetik, 'kayit/ML-A1.json')['insan_dogrulama']
    assert a1['durum'] == 'incelenmedi' and a1['insan_inceleme_sayisi'] == 0
    assert a1['yz_inceleme']['son_durum'] == 'Doğrulandı'
    a3 = oku(sentetik, 'kayit/ML-A2.json')['insan_dogrulama']
    assert a3['durum'] == 'Doğrulandı' and a3['insan_inceleme_sayisi'] == 1


def test_bes_rastgele_kayit_kaynaga_uyar(varsayilan):
    """Bulgu sayfası alanları results/dogrulanan.json ve results/bulgular.json ile birebir (sabit tohum)."""
    dog = {f'ML-A{x["id"]}': x for x in json.load(open(os.path.join(KOK, 'results', 'dogrulanan.json'),
                                                         encoding='utf-8'))['kabul']}
    bul = {f'ML-H{x["no"]}': x for x in json.load(open(os.path.join(KOK, 'results', 'bulgular.json'), encoding='utf-8'))}
    rnd = random.Random(20261212)
    secilen = rnd.sample(sorted(dog), 4) + rnd.sample(sorted(bul), 1)
    for ki in secilen:
        k = oku(varsayilan, f'kayit/{ki}.json')
        if ki in dog:
            x = dog[ki]
            assert k['kaynak']['no'] == x['kaynak_kanun'] and k['hedef']['no'] == x['hedef_kanun'], ki
            assert k['tur'] == x['tur'] and k['sonuc'] == x.get('sonuc'), ki
            assert k['alinti_atif'] == x.get('alinti_atif') and k['alinti_mulga'] == x.get('alinti_mulga'), ki
            assert k['mulga_eden'] == x.get('mulga_eden'), ki
            assert k['yollama_var'] == (x['karar'] == 'gercek_yollamali'), ki
            assert k['yz_okumasi']['karar'] == x['karar'] and k['yz_okumasi']['gerekce'] == x.get('neden'), ki
            if x.get('teorem'):
                assert x['teorem'] in {t['ad'] for t in k['teoremler']}, ki
        else:
            x = bul[ki]
            assert k['ozet'] == x.get('tespit') and k['hat_oncesi_durum'] == x.get('durum'), ki
            assert k['kaynak']['serbest_metin'] == x.get('atif_yapan'), ki
            assert k['yz_okumasi'] is None, ki
        assert k['insan_dogrulama']['durum'] in ('incelenmedi',) or k['insan_dogrulama']['insan_inceleme_sayisi'] > 0


@pytest.mark.skipif(not KULLIYAT, reason='corpus/ yok')
def test_metin_politikasi_ve_boyut(varsayilan):
    kis = set(oku(varsayilan, 'meta.json')['kisaltmalar'].values())
    toplam = 0
    for f in os.listdir(os.path.join(varsayilan, 'metin')):
        m = oku(varsayilan, f'metin/{f}')
        toplam += os.path.getsize(os.path.join(varsayilan, 'metin', f))
        assert m['kismi'] == (m['id'] not in kis), m['id']
        if m['kismi']:
            assert 0 < len(m['maddeler']) <= m['toplam_madde']
    assert toplam < 12e6, f'madde metinleri {toplam / 1e6:.1f} MB'
    paket = sum(os.path.getsize(os.path.join(r, f)) for r, _, fs in os.walk(varsayilan) for f in fs)
    assert paket < 30e6, f'web paketi {paket / 1e6:.1f} MB'
    # her kaydın kaynak maddesi paketteki metin dosyasında bulunur (metin dosyası varsa)
    for k in oku(varsayilan, 'kayitlar.json'):
        a = oku(varsayilan, f'kayit/{k["kimlik"]}.json')
        sid, mad = a['kaynak'].get('id'), a['kaynak'].get('madde')
        p = os.path.join(varsayilan, 'metin', f'{sid}.json')
        if sid and mad and a.get('kaynak_hukum') and os.path.exists(p):
            assert mad in {x['m'] for x in oku(varsayilan, f'metin/{sid}.json')['maddeler']}, k['kimlik']


def test_hat_yollama_turden_okunur_bilinmeyen_korunur():
    """Hat öncesi yollama önce türdeki etiketten okunur (ML-H2: tür "(yollama var)", metin kalıba uymaz);
    hiçbir işaret yoksa None döner ve dışa aktarımda "hayır" diye yazılmaz."""
    sys.path.insert(0, os.path.join(KOK, 'scripts'))
    import web_veri_uret as W
    ml_h2 = "3713 Geçici m. 14: mevzuattaki mülga m. 250/1 atıflarını TCK'daki ilgili suç listesine yönlendiriyor."
    assert W.hat_yollama_var(ml_h2, 'Hedef madde mülga/karşılığı değişmiş (yollama var)') is True
    assert W.hat_yollama_var('5187 sayılı Kanunda genel yollama hükmü bulunamadı.', 'Mülga kanuna atıf (yollama yok)') is False
    assert W.hat_yollama_var('Yollama yok.', 'Hedef madde mülga') is False
    assert W.hat_yollama_var('Ayrıca bakılmalı.', 'Hedef madde mülga') is None
