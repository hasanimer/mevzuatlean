"""TBMM PDF'lerinin okunması (scripts/tbmm.py): metin katmanı olmayan belge ve sayfa sessizce geçilmemeli.

Neden: 7397 sayılı Kanunun PDF'i baştan sona görüntüdür ve ilk indirmede Türkçe verisi olmayan tesseract ile okunmuştu;
'ı, ş, ğ, ü, ö, ç' düştüğü için yollama taraması o metinde 'atıf' sözcüğünü hiçbir koşulda bulamazdı."""
import json
import os
import types

import pytest

import dogrulanan_uret as D
import tbmm
import yollama_tarama as Y

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOLU = 'MADDE 1. - Bu kanun hükümleri dairesinde murakabe olunur. ' * 10


def _pdftotext(monkeypatch, katman, sayfa=2):
    def calistir(komut, **_):
        return types.SimpleNamespace(stdout=katman if komut[0] == 'pdftotext' else f'Title: x\nPages:          {sayfa}\n')
    monkeypatch.setattr(tbmm.subprocess, 'run', calistir)


def test_metinsiz_sayfalar():
    assert tbmm.metinsiz_sayfalar(f'{DOLU}\f{DOLU}\f') == []
    assert tbmm.metinsiz_sayfalar(f'{DOLU}\f  - 47 -\n\f{DOLU}\f') == [2]
    assert tbmm.metinsiz_sayfalar(f'{DOLU}\f\f{DOLU}') == [2]


def test_goruntu_sayfa_bildirilir_metne_girmez(monkeypatch, capsys):
    _pdftotext(monkeypatch, f'{DOLU}\f\f{DOLU}\f')
    monkeypatch.setattr(tbmm.ocr, 'sayfalari_oku', lambda *a, **k: pytest.fail('metin katmanı olan belge OCR edilmez'))
    metin, bilgi = tbmm.pdf_oku('/yok/7139_c102.pdf')
    assert bilgi == {'metinsiz_sayfa': [2]} and metin.count('MADDE 1') == 20
    assert '7139_c102.pdf' in capsys.readouterr().err


def test_metin_katmani_yoksa_butun_belge_okunur(monkeypatch, capsys):
    _pdftotext(monkeypatch, '\f\f\f', sayfa=3)
    istek = []

    def oku(pdf, ilk, son):
        istek.append((ilk, son))
        return ['atıf', 'yapılan', 'hüküm'], dict(motor='tesseract (-l eng)', uyari='Türkçe veri yok')
    monkeypatch.setattr(tbmm.ocr, 'sayfalari_oku', oku)
    monkeypatch.setattr(tbmm, 'ELLE_DOGRULAMA', {})
    metin, bilgi = tbmm.pdf_oku('/yok/7397_c042.pdf')
    assert istek == [(1, 3)] and metin == 'atıf\nyapılan\nhüküm'
    assert bilgi['ocr']['uyari'] and 'Türkçe veri yok' in capsys.readouterr().err


def test_ocr_capraz():
    vision = 'MADDE 63. - Kooperatif şirketler. MADDE 64. - 1149 sayılı Kanun ve 3392 sayılı Kanun meriyetten kaldırılmıştır.\nMADDE 65. - 1959'
    tess = 'MADDE 63. — Kooperatif sirketler. MADDE 64. — 1149 sayih Kanun ve 3392 sayil1 Kanun meriyetten kaldirilmistir.\nMADDE 65. — 1959'
    c = tbmm.ocr_capraz(vision, tess)
    assert (c['sonuc'], c['yollama_kalibi_sonuc'], c['kaldirma_maddeleri']) == ('ayni', 'yok', {'64': ['1149', '3392']})
    assert tbmm.ocr_capraz(vision, tess.replace('3392', '3302'))['sonuc'] == 'FARKLI'
    assert tbmm.ocr_capraz('metin', 'metin')['sonuc'] == 'FARKLI'  # karşılaştırılacak kaldırma maddesi yoksa 'ayni' denmez
    yollamali = tess + ' Bu kanuna yapilan atif-\nlar yeni kanuna yapilmis sayilir.'  # yalnız ikinci motor görse de bildirilir
    assert tbmm.ocr_capraz(vision, yollamali)['yollama_kalibi_sonuc'].startswith('VAR')


def test_turkce_okunmamis_metin_kanit_sayilmaz(monkeypatch):
    monkeypatch.setattr(D, '_tbmm_kayit', {
        '1': dict(durum='bulundu'), '2': dict(durum='eslesmedi'), '3': dict(durum='bulundu', ocr=dict(motor='Vision')),
        '4': dict(durum='bulundu', ocr=dict(motor='tesseract (-l eng)', uyari='Türkçe veri yok'))})
    assert [D.tbmm_dogru(n) for n in (1, 2, 3, 4, 5)] == [True, False, True, False, False]
    assert [D.tbmm_ocr(n) for n in (1, 3, 5)] == [False, True, False]
    assert Y._etiket('/yok/tbmm/1.txt') == 'TBMM özgün metin'
    assert Y._etiket('/yok/tbmm/3.txt') == 'TBMM özgün metin (taranmış PDF; OCR)'


def test_yenile_eslesmeyen_belgeye_dokunmaz_ve_tekrarlanabilir(monkeypatch, tmp_path):
    (tmp_path / 'results').mkdir()
    dizin = tmp_path / 'corpus' / 'tbmm'
    dizin.mkdir(parents=True)
    yol = tmp_path / 'results' / 'tbmm_kanunlar.json'
    yol.write_text(json.dumps({'1': dict(no='1', durum='bulundu', tur='pdf', cilt=42), '2': dict(no='2', durum='eslesmedi')}))
    (dizin / '1_c042.pdf').write_bytes(b'')
    (dizin / '1.txt').write_text('hiikiim')
    (dizin / '2.txt').write_text('Kabul tarihi 1 . 12 . 1934\nMADDE 1 -')
    monkeypatch.setattr(tbmm, 'ROOT', str(tmp_path))
    monkeypatch.setattr(tbmm, 'DIR', str(dizin))
    okuma = []
    monkeypatch.setattr(tbmm, 'pdf_oku', lambda pdf: okuma.append(pdf) or ('MADDE 1. - hüküm', dict(ocr=dict(motor='Vision'))))
    tbmm.yenile()
    ilk = yol.read_text()
    kayit = json.loads(ilk)
    assert (dizin / '1.txt').read_text() == 'MADDE 1. - hüküm' and kayit['1']['madde_sayisi'] == 1
    assert kayit['2'] == dict(no='2', durum='eslesmedi')
    tbmm.yenile()
    assert yol.read_text() == ilk and len(okuma) == 1


def test_depodaki_kayitlarda_turkcesiz_ocr_yok():
    kayit = json.load(open(os.path.join(ROOT, 'results', 'tbmm_kanunlar.json')))
    assert [n for n, k in kayit.items() if (k.get('ocr') or {}).get('uyari')] == []
    assert kayit['7397']['capraz_sinama']['sonuc'] == 'ayni' and kayit['7139']['metinsiz_sayfa'] == [22, 23]
