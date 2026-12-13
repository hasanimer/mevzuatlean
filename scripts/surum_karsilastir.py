#!/usr/bin/env python3
"""Bulguların sürümler arası karşılaştırması: yeni, kaldırılan ve kararı değişen kayıtlar; ayrıca metni değişmiş
kanunlara dokunan (giderilmiş olabilecek) bulgular.

Girdi:
- results/birlesik/kayitlar.json: çalışma ağacındaki hâli ile bir git referansındaki (--onceki) hâli.
- İsteğe bağlı --degisiklik: scripts/degisiklik_kontrol.py çıktısı. `metin_karsilastirmasi` içinde metni manifestten
  farklı çıkan kanunlara kaynak ya da hedef olarak dokunan kabul edilmiş bulgular "yeniden tarama gerekir" diye listelenir.
  Metin farkı bir bulgunun giderildiğini göstermez; yalnız yeniden okunması gerektiğini gösterir.

Ağ kullanmaz, dosya yazmaz (yalnız --ozet ile verilen Markdown dosyasını yazar).

Kullanım:
  python3 scripts/surum_karsilastir.py --onceki main
  python3 scripts/surum_karsilastir.py --onceki HEAD --degisiklik results/degisiklik/son.json --ozet fark.md
"""
import argparse
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
YOL = 'results/birlesik/kayitlar.json'


def yukle_ref(ref):
    try:
        raw = subprocess.run(['git', '-C', ROOT, 'show', f'{ref}:{YOL}'], capture_output=True, check=True).stdout
    except subprocess.CalledProcessError:
        return None
    return json.loads(raw)


def ozetle(d):
    return {k['kimlik']: (k.get('durum'), k.get('karar')) for k in d['kayitlar']}


def karsilastir(eski, yeni):
    e, y = ozetle(eski) if eski else {}, ozetle(yeni)
    return dict(
        yeni=sorted(set(y) - set(e)),
        kaldirilan=sorted(set(e) - set(y)),
        karar_degisen=sorted((k, e[k], y[k]) for k in set(e) & set(y) if e[k] != y[k]),
        yeni_kabul=sorted(k for k in set(y) if y[k][0] == 'kabul' and (k not in e or e[k][0] != 'kabul')),
        dusen_kabul=sorted(k for k in set(e) if e[k][0] == 'kabul' and (k not in y or y[k][0] != 'kabul')),
    )


def metni_degisen_bulgular(yeni, degisiklik):
    farkli = {str(x['no']) for x in (degisiklik.get('metin_karsilastirmasi') or []) if x.get('durum') == 'farkli'}
    out = []
    for k in yeni['kayitlar']:
        if k.get('durum') != 'kabul':
            continue
        nolar = {a['kaynak']['no'] for a in k['atiflar']} | {a['hedef']['no'] for a in k['atiflar']}
        if nolar & farkli:
            out.append(dict(kimlik=k['kimlik'], kanunlar=sorted(nolar & farkli)))
    return sorted(farkli), out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--onceki', default='HEAD')
    ap.add_argument('--degisiklik', default=None)
    ap.add_argument('--ozet', default=None)
    a = ap.parse_args()
    yeni = json.load(open(os.path.join(ROOT, YOL)))
    eski = yukle_ref(a.onceki)
    k = karsilastir(eski, yeni)
    satir = [f'# Sürüm karşılaştırması ({a.onceki} → çalışma ağacı)', '']
    if eski is None:
        satir.append(f'`{a.onceki}` referansında `{YOL}` yok; bütün kayıtlar yeni sayıldı.')
    for ad in ('yeni_kabul', 'dusen_kabul', 'yeni', 'kaldirilan'):
        satir.append(f'- {ad}: {len(k[ad])}' + (f" ({', '.join(k[ad][:20])}{' …' if len(k[ad]) > 20 else ''})" if k[ad] else ''))
    satir.append(f'- karar_degisen: {len(k["karar_degisen"])}')
    for kim, e, y in k['karar_degisen'][:50]:
        satir.append(f'  - {kim}: {e} → {y}')
    if a.degisiklik and os.path.exists(a.degisiklik):
        farkli, etkilenen = metni_degisen_bulgular(yeni, json.load(open(a.degisiklik)))
        satir += ['', f'Metni manifestten farklı kanun: {len(farkli)} ({", ".join(farkli[:30])})',
                  f'Bu kanunlara dokunan kabul edilmiş bulgu (yeniden okunmalı; giderildiği anlamına gelmez): {len(etkilenen)}']
        satir += [f'  - {x["kimlik"]}: {", ".join(x["kanunlar"])}' for x in etkilenen[:100]]
    metin = '\n'.join(satir) + '\n'
    print(metin)
    if a.ozet:
        open(a.ozet, 'w').write(metin)


if __name__ == '__main__':
    sys.exit(main())
