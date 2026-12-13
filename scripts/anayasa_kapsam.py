#!/usr/bin/env python3
"""Anayasa (2709 sayılı Kanun) kapsamını ölçer ve Anayasa ayrıştırmasını bağımsız bir kaynakla sınar.

0. Tarayıcı sınaması: Anayasanın mülga maddelerine numarayla atıf yapan ifadeler, tarayıcıdan bağımsız iki gevşek düzenli
   ifadeyle de aranır; ikisinin bulduğu her atıf tarayıcının adayları arasında olmalıdır (değişiklik kanunu dipnotları hariç).
1. Ayrıştırma sınaması: Anayasa metninde mülga notu '6771/16' olan maddeler, 6771 sayılı Kanunun m. 16/E fıkrasındaki
   'yürürlükten kaldırılmıştır' listesiyle (Resmî Gazete 11/2/2017, corpus/kaldiran/6771.txt) karşılaştırılır.
2. Anayasaya yapılan atıflar: kaç atıf çıkarıldı, kaçı mülga maddeyi gösteriyor, kaçı politikayla elendi, kaçı doğrulandı.
3. Anayasadan çıkan atıflar (kaynak 2709): hedef kanunlar ve durumları.

Çıktı: results/anayasa_kapsam.json
Çalıştırma: python3 scripts/anayasa_kapsam.py   (önce scripts/resmi_kaynak.py kaldiran/6771 çalıştırılmış olmalı)
"""
import collections
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tarama_v2 as T  # noqa: E402

ROOT = T.ROOT


def md_listesi(s):
    """'91, 99, 100 ve 164' biçiminden madde numaraları."""
    return sorted({int(x) for x in re.findall(r'\d+', s)})


def main():
    kan, corpus = T.yukle()
    mulga, _ = T.mulga_kanunlar(kan, corpus)
    T.scan.MULGA_LAW = set(T.scan.MULGA_LAW) | mulga
    A = corpus['2709']
    sayi_madde = sorted(int(k) for k in A if k.isdigit())

    # --- 1. Ayrıştırma sınaması: Anayasanın mülga maddeleri ↔ 6771 m. 16/E
    mulga_madde = {k: A[k][1] for k in A if A[k][1]}
    metin = open(os.path.join(ROOT, 'corpus', '2709.txt'), encoding='utf-8', errors='ignore').read()
    anahtar_not = {}  # 'Madde 91' -> '91'; 'Geçici Madde 4' -> 'GEÇICI 4' (ayrıştırıcının anahtarı)
    for m in re.finditer(r'(Geçici\s+)?Madde\s+(\d+)\s*[–-]\s*\(Mülga:\s*([^)]*)\)', metin):
        anahtar_not[('GEÇICI ' if m.group(1) else '') + m.group(2)] = m.group(3).strip()
    a6771 = sorted(int(k) for k, v in anahtar_not.items() if k.isdigit() and '6771/16' in v)
    rg = re.sub(r'\s+', ' ', open(os.path.join(ROOT, 'corpus', 'kaldiran', '6771.txt'), encoding='utf-8').read())
    m = re.search(r'E\) 82 nci.*? ile ([\d, ]+(?:ve \d+)?) üncü maddeleri yürürlükten kaldırılmıştır', rg)
    rg_liste = md_listesi(m.group(1)) if m else []
    capraz = dict(
        anayasa_mulga_madde_sayisi=len(mulga_madde),
        anayasa_6771_16_notlu=a6771,
        kanun_6771_m16E_listesi=rg_liste,
        liste_ayni=a6771 == rg_liste,
        diger_mulga_notlari={k: v for k, v in anahtar_not.items() if '6771/16' not in v},
        ayristirma_mulga_isaretli=sorted((k for k in mulga_madde), key=lambda x: (not x.isdigit(), int(re.sub(r'\D', '', x) or 0))),
        not_ile_ayristirma_ayni=sorted(anahtar_not) == sorted(mulga_madde),
    )

    # --- 2/3. Atıflar
    refs = T.scan.scan(corpus)
    hedef = [r for r in refs if r['target_law'] == '2709']
    kaynak = [r for r in refs if r['src_law'] == '2709']
    sayim = collections.Counter()
    for r in hedef:
        for x in r['nums']:
            sayim['madde_numarasi_atfi'] += 1
            if x not in A:
                sayim['madde_yok'] += 1
            elif A[x][1]:
                sayim['mulga_madde'] += 1
    adaylar = json.load(open(os.path.join(ROOT, 'results', 'adaylar_ham.json')))['aday']
    a_ham = [a for a in adaylar if a['hedef_kanun'] == '2709']
    etiket = collections.Counter(t for a in a_ham for t in a['etiketler'])
    elenen = [a for a in a_ham if set(a['etiketler']) & T.ELE]
    kabul = json.load(open(os.path.join(ROOT, 'results', 'dogrulanan.json')))['kabul']
    kab = [x for x in kabul if x['hedef_kanun'] == '2709' and x.get('hedef_tur', 'kanun') == 'kanun']
    kab_kaynak = [x for x in kabul if x['kaynak_kanun'] == '2709']
    # --- Tarayıcıdan bağımsız düzenli ifade taraması
    mulga_no = sorted((k for k in A if k.isdigit() and A[k][1]), key=int)
    alt = '|'.join(mulga_no)
    gev = [re.compile(r'Anayasa[^.]{0,120}?(?<![\d/.,])\b(' + alt + r')\b\s*(?:\'?(?:inci|ıncı|uncu|üncü|nci|ncı|\.)\s*)?(?:madde|maddeler)', re.I),
           re.compile(r'(?<![\d/.,])\b(' + alt + r')\b\s*(?:\'?(?:inci|ıncı|uncu|üncü|nci|ncı)\s*)(?:madde|maddeler)[^.]{0,80}?Anayasa', re.I)]
    regex_kume, dipnot = set(), set()
    for dosya in sorted(glob.glob(os.path.join(ROOT, 'corpus', '*.txt'))):
        no = os.path.basename(dosya)[:-4]
        if not no.isdigit():
            continue
        t = re.sub(r'\s+', ' ', open(dosya, encoding='utf-8', errors='ignore').read())
        for rg in gev:
            for m in rg.finditer(t):
                (dipnot if 'Bu Kanun ile Anayasanın' in t[max(0, m.start() - 40):m.end()] else regex_kume).add((no, m.group(1)))
    tarayici = {(r['src_law'], x) for r in hedef for x in r['nums'] if x in A and A[x][1]}
    bagimsiz = dict(regex_eslesme=len(regex_kume), tarayicida_olan=len(regex_kume & tarayici),
                    tarayicida_olmayan=sorted(regex_kume - tarayici), degisiklik_kanunu_dipnotu=sorted(dipnot),
                    tarayici_mulga_maddeye_atif=len(tarayici))
    out = dict(
        anayasa=dict(madde=len(sayi_madde), en_buyuk_madde=max(sayi_madde), gecici_madde=len([k for k in A if k.startswith('GE')])),
        capraz_sinama=capraz, bagimsiz_regex=bagimsiz,
        anayasaya_atif=dict(
            toplam_atif=len(hedef), **dict(sayim),
            kaynak_kanun_sayisi=len({r['src_law'] for r in hedef}),
            ham_aday=len(a_ham), ham_aday_turleri=dict(collections.Counter(a['tur'] for a in a_ham)),
            politika_ile_elenen=len(elenen), etiketler=dict(etiket),
            dogrulanan_bulgu=len(kab), dogrulanan_kimlikler=sorted(x['id'] for x in kab)),
        anayasadan_atif=dict(
            toplam_atif=len(kaynak),
            hedef_kanunlar=dict(collections.Counter(r['target_law'] for r in kaynak).most_common()),
            dogrulanan_bulgu=len(kab_kaynak), dogrulanan_kimlikler=sorted(x['id'] for x in kab_kaynak)),
        toplam_cikarilan_atif=len(refs))
    json.dump(out, open(os.path.join(ROOT, 'results', 'anayasa_kapsam.json'), 'w'), ensure_ascii=False, indent=1)
    print(json.dumps(out, ensure_ascii=False, indent=1))


if __name__ == '__main__':
    main()
