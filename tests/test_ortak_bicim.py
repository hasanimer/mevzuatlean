"""Ortak biçim çıktıları (formalisation.json, results/faults*, results/summary.json) kaynak kayıtlarla uyumlu mu?"""
import csv
import io
import json
import re

import pytest

import ortak_bicim as O

ZORUNLU = {'id', 'family', 'kind', 'basis', 'citation', 'official_url', 'words', 'target_citation', 'explanation',
           'lean_decl', 'as_of'}


@pytest.fixture(scope='module')
def cikti():
    return O.uret()


def tablo(cikti, yol):
    return list(csv.DictReader(io.StringIO(cikti[yol])))


def test_dosyalar_guncel(cikti):
    for yol, icerik in cikti.items():
        with open(f'{O.ROOT}/{yol}', encoding='utf-8', newline='') as f:
            assert f.read() == icerik, f'{yol}: python3 scripts/ortak_bicim.py çalıştırın'


def test_hicbir_bulgu_kaybolmadi(cikti):
    kabul = {f"ML-A{k['id']}" for k in O.oku('results/dogrulanan.json')['kabul']}
    ic, dis = ([s['id'] for s in tablo(cikti, f'results/{a}.csv')] for a in ('faults', 'faults_excluded'))
    assert len(ic) == len(set(ic)) and len(dis) == len(set(dis))
    assert not set(ic) & set(dis)
    assert set(ic) | set(dis) == kabul


def test_hatalar_yollamasiz_ve_dogrulanmis(cikti):
    kabul = {f"ML-A{k['id']}": k for k in O.oku('results/dogrulanan.json')['kabul']}
    satirlar = [json.loads(x) for x in cikti['results/faults.jsonl'].splitlines()]
    assert ZORUNLU <= set(satirlar[0])
    for s in satirlar:
        k = kabul[s['id']]
        assert k['karar'] == 'gercek_yollamasiz' and s['review_verdict'] == 'upheld'
        assert s['words'] == k['alinti_atif'] and s['target_words'] == k['alinti_mulga']
        assert s['official_url'].startswith('https://www.mevzuat.gov.tr/')
        assert s['basis'] == 'reading'
        assert (s['target_status_basis'] == 'proved') == bool(s['lean_decl'])


def test_teoremler_lean_dosyasinda(cikti):
    lean = open(f'{O.ROOT}/MevzuatLean/Gen/TaramaTeoremler.lean', encoding='utf-8').read()
    adlar = set(re.findall(r'^theorem (\w+)', lean, re.M))
    for s in tablo(cikti, 'results/faults.csv') + tablo(cikti, 'results/faults_excluded.csv'):
        if s['lean_decl']:
            assert s['lean_decl'].split('.')[-1] in adlar, s['id']


def test_ozet_satirlarla_ayni(cikti):
    o = json.loads(cikti['results/summary.json'])
    ic, dis = tablo(cikti, 'results/faults.csv'), tablo(cikti, 'results/faults_excluded.csv')
    assert (o['faults'], o['excluded'], o['accepted_findings']) == (len(ic), len(dis), len(ic) + len(dis))
    for alan in ('by_family', 'by_kind', 'by_basis', 'by_target_status_basis', 'by_reviewer'):
        assert sum(o[alan].values()) == len(ic), alan
    assert sum(o['excluded_by_reason'].values()) == len(dis)
