"""CBK metinlerindeki açık tek madde atıflarını yerel dizinle karşılaştırır."""
from collections import defaultdict
from pathlib import Path
import json
import re

import gen_yonetmelik_lean as Y
from gen_yonetmelik_lean import G

ROOT = Path(Y.ROOT)
DOSYA = ROOT / 'MevzuatLean/Gen/CbkTeoremleri.lean'
OZET = ROOT / 'results/cbk/lean_teoremleri.json'
AD = 'Mevzuat.Hukuk.Cbk'
ATIF = re.compile(
    r"\b(?:(\d+) sayılı (Kanunun|Kanun Hükmünde Kararnamenin|Cumhurbaşkanlığı Kararnamesinin)"
    r"|Bu Cumhurbaşkanlığı Kararnamesinin) ((?:(?:ek|geçici) )?\d+(?:/[A-ZÇĞİÖŞÜ])?)"
    r"\s*['’]?(?:ıncı|inci|uncu|üncü|ncı|nci|ncu|ncü|\.)\s*maddesi\w*", re.I)
TUR = {'kanunun': 'kanun', 'kanun hükmünde kararnamenin': 'khk',
       'cumhurbaşkanlığı kararnamesinin': 'cb_kararname'}


def cikar(no, metin):
    for m in ATIF.finditer(' '.join(Y.strip_notes(metin).split())):
        if m[0].lower().endswith('maddesiyle'):
            continue
        tip = TUR[m[2].lower()] if m[2] else 'cb_kararname'
        hedef = m[1] or no
        anahtar = G.anahtar_coz(m[3].upper())
        if anahtar:
            yield tip, hedef, anahtar, m[0]


def anahtar(m):
    return G.mno_goster(m).replace('m. ', '').upper().replace("GEÇICI", "GEÇİCİ")


def main():
    kaynaklar = defaultdict(dict)
    normlar = defaultdict(dict)
    disarida = []
    for path in sorted((ROOT / 'kulliyat_genis/CB_KARARNAME').glob('*_5.txt')):
        no = path.stem.split('_')[0]
        kaynak = ('cbk', int(no), 5)
        for km, (durum, govde) in Y.parse_dosya(str(path)).items():
            if durum != 'yururlukte':
                continue
            for tip, hn, hm, alinti in cikar(no, govde):
                yol = Y.hedef_dosya_yolu(tip, hn)
                if tip == 'kanun' and (ROOT / 'corpus' / (hn + 't3.txt')).exists():
                    neden = 'tertip_belirsiz'
                elif not yol or hm not in Y.parse_dosya(yol):
                    neden = 'hedef_dizinde_bulunamadi'
                else:
                    neden = None
                if neden:
                    disarida.append(dict(cbk=no, madde=anahtar(km), alinti=alinti, neden=neden))
                    continue
                hedef = (Y.TUR_MAP[tip], int(hn), None if tip == 'kanun' else 5)
                normlar[hedef][hm] = Y.parse_dosya(yol)[hm][0]
                normlar[kaynak][km] = durum
                kaynaklar[kaynak, km][hedef, hm] = alinti
    if not kaynaklar:
        raise ValueError('Yerel külliyatta eşleşen atıf yok')
    lines = ['-- scripts/gen_cbk_lean.py ile üretilir.', 'import MevzuatLean.Hukuk.Atif',
             'namespace ' + AD, 'open Mevzuat.Hukuk', 'def gun : Gun := ' + str(Y.VERI_GUNU),
             'def yrr : List Olay := [.yururlugeGiris none]',
             'def mlg : List Olay := [.yururlugeGiris none, .ilga none "metin"]',
             'def ipt : List Olay := [.yururlugeGiris none, .iptal none none]']
    isim = lambda k: f'n_{k[0]}_{k[1]}'
    for k, maddeler in sorted(normlar.items()):
        items = sorted((G.kod(m), f'⟨{G.mno_lean(m)}, {Y.OLAY[d]}, [], false⟩') for m, d in maddeler.items())
        lines.append(f'def {isim(k)} : NormVerisi := ⟨{Y.kimlik_lean(k)}, yrr, {G.agac(items)}, false, gun⟩')
    kayitlar = []
    for (k, km), atiflar in sorted(kaynaklar.items()):
        ad = f'cbk_{k[1]}_{G.mno_ad(km)}'
        liste = ', '.join(Y.hedef_lean(h) for h in sorted(atiflar))
        yer = f'⟨{Y.kimlik_lean(k)}, ⟨{G.mno_lean(km)}, none, none⟩⟩'
        lines.append(f'def {ad} : KaynakHukum := ⟨{yer}, [{liste}]⟩')
        for (h, hm), alinti in sorted(atiflar.items()):
            durum = normlar[h][hm]
            t = f'{ad}_{h[0]}_{h[1]}_{G.mno_ad(hm)}'
            kayitlar.append(dict(cbk=str(k[1]), madde=anahtar(km), hedef_tur=h[0], hedef_no=str(h[1]),
                                 hedef_madde=anahtar(hm), alinti=alinti, durum=durum,
                                 teorem=AD + '.' + t, satir=len(lines) + 1))
            lines += [f'theorem {t} :',
                      f'    {ad}.yer = {yer} ∧ {isim(k)}.hukumDurumu {ad}.yer.yol gun = .yururlukte ∧',
                      f'    {ad}.atifVar {Y.hedef_lean((h, hm))} = true ∧',
                      f'    {isim(h)}.kimlik = {Y.kimlik_lean(h)} ∧',
                      f'    {isim(h)}.hukumDurumu ⟨{G.mno_lean(hm)}, none, none⟩ gun = .{durum} := by decide +kernel']
    DOSYA.write_text('\n'.join(lines + ['end ' + AD, '']), encoding='utf-8')
    OZET.parent.mkdir(exist_ok=True)
    veri = dict(veri_gunu=Y.VERI_GUNU, teoremler=kayitlar, disarida=disarida)
    OZET.write_text(json.dumps(veri, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(len(kayitlar), 'teorem,', len(disarida), 'kapsam dışı eşleşme')


if __name__ == '__main__':
    main()
