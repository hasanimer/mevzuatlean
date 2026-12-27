#!/usr/bin/env python3
"""Bulguları awesome-formal-law ortak biçiminde (taslak 0.1) yazar.
https://github.com/lexifina/awesome-formal-law/blob/main/STANDARDS.md

Girdi : results/dogrulanan.json, results/birlesik/kayitlar.json, inceleme/kayitlar.jsonl, results/korpus_manifest.json
Çıktı : formalisation.json, results/faults.csv, results/faults.jsonl, results/faults_excluded.csv, results/summary.json

Kurallar
  - faults.*: yollaması bulunamayan ve ikinci incelemede doğrulanan bulgular.
  - faults_excluded.csv: kabul edilen öbür bulgular (yollamalı, yanlış pozitif ya da incelemede yollaması bulunan).
    İki dosyanın toplamı, kabul edilen bulgu sayısına eşittir; hiçbir kayıt sessizce düşmez.
  - basis = reading: "yollama yok" yargısı okumaya dayanır. Lean yalnız hedefin durumunu kanıtlar;
    bu ayrıca target_status_basis ve lean_decl alanlarında gösterilir.

Çalıştırma: python3 scripts/ortak_bicim.py            dosyaları yazar
            python3 scripts/ortak_bicim.py --dogrula  yazmaz; dosyalar güncel değilse çıkış kodu 1
"""
import collections
import csv
import io
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STANDART = 'https://github.com/lexifina/awesome-formal-law/blob/main/STANDARDS.md'
SONUC_KIND = {'maddeMulga': 'refToInactive', 'kanunMulga': 'refToInactive', 'maddeYok': 'danglingRef'}
TUR_KIND = {'hedef mülga': 'refToInactive', 'mülga kanuna atıf': 'refToInactive', 'hedef madde yok': 'danglingRef'}
KARAR = {'Doğrulandı': 'upheld', 'Yanlış pozitif': 'false_positive', 'Yollama bulundu': 'redirect_found',
         'Ek araştırma gerekli': 'needs_research', 'Görüş ayrılığı var': 'disputed'}
ROL = {'insan': 'human', 'yz': 'ai'}
NORM = {'kanun': 'Law No. {}', 'khk': 'Decree-Law No. {}', 'anayasa': 'Constitution (Law No. {})'}
MADDE = {'madde': 'art.', 'ek': 'additional art.', 'gecici': 'provisional art.', 'mukerrer': 'repeated art.',
         'ek_gecici': 'additional provisional art.'}
SUTUN = ['id', 'family', 'kind', 'basis', 'citation', 'official_url', 'words', 'target_citation', 'target_words',
         'explanation', 'explanation_tr', 'lean_decl', 'target_status_basis', 'review_verdict', 'review_by',
         'review_date', 'as_of']


def oku(yol):
    with open(os.path.join(ROOT, yol), encoding='utf-8') as f:
        return json.load(f)


def incelemeler():
    """Bulgu başına son karar geçerlidir (dosyaya yalnız ekleme yapılır)."""
    son = {}
    with open(os.path.join(ROOT, 'inceleme/kayitlar.jsonl'), encoding='utf-8') as f:
        for satir in f:
            if satir.strip():
                r = json.loads(satir)
                son[r['kimlik']] = r
    return son


def hukum(h):
    ad = NORM[h['tur']].format(h['no'])
    if not h.get('madde_tur') or not h.get('numara'):
        return ad
    return f"{ad}, {MADDE[h['madde_tur']]} {h['numara']}" + (f"/{h['harf']}" if h.get('harf') else '')


def satir(k, b, inc, tarih):
    kind = SONUC_KIND.get(k['sonuc'])
    if not kind:
        # Teoremi olmayan kayıt: mülga alıntısı varsa hedef mülgadır, aday türü ne derse desin.
        kind = 'refToInactive' if 'mülga' in (k['alinti_mulga'] or '').lower().replace('i̇', 'i') \
            or 'yürürlükten kaldır' in (k['alinti_mulga'] or '') else TUR_KIND[k['tur']]
    kaynak = hukum(b['atiflar'][0]['kaynak'])
    hedef = '; '.join(dict.fromkeys(hukum(a['hedef']) for a in b['atiflar']))
    durum = 'is recorded as repealed or annulled' if kind == 'refToInactive' else 'was not found in the official text'
    dayanak = f" (instrument, as recorded in Turkish: {k['mulga_eden']})" if k.get('mulga_eden') else ''
    yollama = ('A redirect clause was found: ' + k['yollama']['hukum'] + '.') if k.get('yollama') \
        else 'No clause redirecting the citation was found.'
    return {
        'id': b['kimlik'], 'family': 'reference', 'kind': kind, 'basis': 'reading',
        'citation': kaynak, 'official_url': b['atiflar'][0]['kaynak']['resmi_baglanti'], 'words': k['alinti_atif'],
        'target_citation': hedef, 'target_words': k['alinti_mulga'],
        'explanation': f'{kaynak} cites {hedef}, which {durum}{dayanak}. {yollama}',
        'explanation_tr': k['neden'], 'lean_decl': k.get('teorem'),
        'target_status_basis': 'proved' if k.get('teorem') else 'not_proved',
        'review_verdict': KARAR[inc['durum']] if inc else 'not_reviewed',
        'review_by': ROL[inc['rol']] if inc else None, 'review_date': inc['tarih'][:10] if inc else None,
        'as_of': tarih,
    }


def csv_metni(satirlar, sutunlar):
    f = io.StringIO()
    w = csv.DictWriter(f, sutunlar, lineterminator='\n')
    w.writeheader()
    w.writerows(satirlar)
    return f.getvalue()


def json_metni(d):
    return json.dumps(d, ensure_ascii=False, indent=2) + '\n'


def say(satirlar, alan):
    return dict(sorted(collections.Counter(s[alan] or 'none' for s in satirlar).items()))


def uret():
    """{göreli yol: içerik}. Dosya yazmaz."""
    kabul = sorted(oku('results/dogrulanan.json')['kabul'], key=lambda k: k['id'])
    birlesik = {b['kimlik']: b for b in oku('results/birlesik/kayitlar.json')['kayitlar']}
    inc = incelemeler()
    manifest = oku('results/korpus_manifest.json')
    g = str(oku('results/lean_teoremleri.json')['uretim']['veri_gunu'])
    tarih = f'{g[:4]}-{g[4:6]}-{g[6:]}'

    hata, dis = [], []
    for k in kabul:
        kimlik = f"ML-A{k['id']}"
        s = satir(k, birlesik[kimlik], inc.get(kimlik), tarih)
        if k['karar'] == 'gercek_yollamali':
            dis.append({**s, 'exclusion_reason': 'redirect_clause'})
        elif s['review_verdict'] == 'upheld':
            hata.append(s)
        else:
            dis.append({**s, 'exclusion_reason': s['review_verdict']})

    with open(os.path.join(ROOT, 'lean-toolchain'), encoding='utf-8') as f:
        lean = f.read().strip().split(':v')[-1]
    ozet = {
        'standard': STANDART, 'standard_version': 'draft 0.1', 'as_of': tarih,
        'coverage': 'Main scan of Turkish statutes only. Other layers of the repository (regulations, presidential '
                    'decrees, the 29 earlier findings) are not in these files.',
        'faults': len(hata),
        'by_family': say(hata, 'family'), 'by_kind': say(hata, 'kind'), 'by_basis': say(hata, 'basis'),
        'by_target_status_basis': say(hata, 'target_status_basis'), 'by_reviewer': say(hata, 'review_by'),
        'accepted_findings': len(kabul), 'excluded': len(dis), 'excluded_by_reason': say(dis, 'exclusion_reason'),
        'redirect_clause_but_review_upheld': sum(
            s['exclusion_reason'] == 'redirect_clause' and s['review_verdict'] == 'upheld' for s in dis),
        'precision': None, 'recall': None,
        'notes': [
            'basis is "reading" for every fault: that no redirect clause exists is a reading, not a theorem. '
            'target_status_basis = "proved" means Lean checked, from the recorded data, that the target is inactive.',
            'The first reading was made by a language model. review_by shows who made the second one; '
            '"ai" is not a human check, and the two readings may share errors.',
            'Precision is not reported: the random sample has not been fully checked by hand.',
        ],
    }
    tanim = {
        'jurisdiction': 'TR', 'scope': ['statutes', 'regulations'], 'as_of': tarih,
        'sources': [{'url': 'https://www.mevzuat.gov.tr/', 'retrieved': tarih, 'sha256': manifest['ozet_sha256'],
                     'files': manifest['dosya_sayisi'], 'manifest': 'results/korpus_manifest.json',
                     'note': 'sha256 is the digest of the corpus manifest, which records a hash for every file. '
                             'Retrieved on 10-11 December 2026; some texts come from the Official Gazette and '
                             'the parliament archive, as listed in the manifest.'}],
        'levels': ['references'], 'prover': f'lean {lean}', 'results': 'results/',
        'licence': {'code': 'MIT', 'data': 'CC-BY-4.0'},
    }
    return {
        'formalisation.json': json_metni(tanim),
        'results/faults.csv': csv_metni(hata, SUTUN),
        'results/faults.jsonl': ''.join(json.dumps(s, ensure_ascii=False) + '\n' for s in hata),
        'results/faults_excluded.csv': csv_metni(dis, SUTUN + ['exclusion_reason']),
        'results/summary.json': json_metni(ozet),
    }


def main():
    eski = []
    for yol, icerik in uret().items():
        tam = os.path.join(ROOT, yol)
        if '--dogrula' in sys.argv:
            if not os.path.exists(tam) or open(tam, encoding='utf-8', newline='').read() != icerik:
                eski.append(yol)
        else:
            with open(tam, 'w', encoding='utf-8', newline='') as f:
                f.write(icerik)
            print('yazıldı:', yol)
    for yol in eski:
        print('güncel değil:', yol)
    return 1 if eski else 0


if __name__ == '__main__':
    sys.exit(main())
