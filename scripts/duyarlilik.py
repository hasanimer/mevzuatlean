#!/usr/bin/env python3
"""Duyarlılık (recall) sınaması: hat öncesi bulunmuş bulguların taramanın hangi aşamasında kaybolduğunu ölçer.

Aşamalar: (1) ham aday listesi, (2) süzgeçten geçen aday listesi, (3) doğrulanan (kod kanıt kontrolünden geçen)
bulgu. Bilinen bulgular `results/bulgular.json` içindeki `durum: bulgu` olan hat öncesi bulgulardır (yönetmelik katmanındaki
#16 hariç: yönetmelikler bu taramanın külliyatında yok). Atıf çiftleri aşağıda açıkça listelenir.

Yan etki: yok (salt okunur). Çalıştırma: python3 scripts/duyarlilik.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = os.path.join(ROOT, 'results')

# (bulgu no, kaynak kanun, kaynak madde, hedef kanun, hedef madde ya da None)
BILINEN = [
    (1, '3713', '20', '5271', '250'),
    (2, '5271', '85', '5271', '250'),
    (3, '2803', '5', '5271', '250'),
    (4, '5271', '331', '3005', None),
    (5, '5271', '100', '4389', None), (5, '5271', '128', '4389', None),
    (5, '5271', '133', '4389', None), (5, '5271', '135', '4389', None),
    (6, '5271', '100', '4926', None), (6, '5271', '128', '4926', None),
    (6, '5271', '133', '4926', None), (6, '5271', '135', '4926', None),
    (7, '3628', '17', '4389', None),
    (8, '6136', '16', '1918', None),
    (9, '4483', '2', '765', None),
    (10, '2559', '14', '765', '546'),
    (11, '5651', '5', '5651', '9'), (11, '5395', '41', '5651', '9'),
    (12, '5549', '27', '5549', '19'),
    (13, '5846', '67', '5846', '39'),
    (14, '2911', '23', '2911', '21'),
    (15, '5846', '7', '5680', '3'), (15, '5846', '36', '5680', '14'), (15, '5846', '83', '5680', '15'),
    (17, '2004', '311', '765', '522'),
    (18, '2918', '83', '765', '565'),
    (19, '2004', '50', '1086', '25'),
    (20, '6362', '30', '6102', '428'),
    (21, '6362', '86', '6102', '341'),
    (22, '5411', '78', '5411', '72'),
    (23, '6831', '106', '6831', '73'),
    (24, '6831', '69', '6831', '71'),
    (25, '657', '147', '657', '123'), (25, '657', '233', '657', '136'),
    (26, '4857', '55', '4857', '65'),
    (27, '2820', '48', '2820', '38'), (27, '2820', '51', '2820', '38'),
    # Bulgu 28 (1136 m. 121 -> m. 31) ölçümden çıkarıldı: AYM iptali nedeniyle belirsiz sayıldı (results/bulgular.json).
    (29, '2863', '54', '2863', '53'),
]


def yukle(ad, anahtar='aday'):
    p = os.path.join(R, ad)
    if not os.path.exists(p):
        return []
    d = json.load(open(p))
    return d[anahtar] if isinstance(d, dict) else d


def sayilar(x):
    """Bir madde alanından ('GEÇICI 29', ['7','8'], '20/1', 85) baştaki numaraları çıkarır."""
    if x is None:
        return set()
    if isinstance(x, (list, tuple, set)):
        out = set()
        for y in x:
            out |= sayilar(y)
        return out
    return set(re.findall(r'\d+', str(x).split('/')[0]))


# Tarayıcı "Türk Ceza Kanunu" adını 5237'ye çözer; eski 765 sayılı Kanunun madde numaralarına yapılan atıflar bu
# yüzden `hedef_kanun = 5237` ile aday olur (hedef madde 5237'de yoktur). Test bunu aynı hedef sayar.
EŞDEĞER_HEDEF = {'765': {'765', '5237'}}


def eslesir(aday, bilinen):
    _, kk, km, hk, hm = bilinen
    if str(aday['kaynak_kanun']) != kk or str(aday['hedef_kanun']) not in EŞDEĞER_HEDEF.get(hk, {hk}):
        return False
    if km not in sayilar(aday['kaynak_madde']):
        return False
    return hm is None or hm in sayilar(aday['hedef_madde'])


# Ham aşamada kaçan çiftlerin nedeni (kaynak madde metni okunarak belirlendi):
#  'a' numarası yeniden kullanılan / yürürlükte kalan madde (CMK 250; hedef madde mülga işaretli değil)
#  'b' kanun numarası var, madde numarası yok ("4926 sayılı ... Kanununda tanımlanan suçlar")
#  'c' kanun yalnızca adıyla anılıyor, sayı yok ("Bankalar Kanununun 22 nci maddesi", "Basın Kanununun 15 inci maddesi")
# Not: CMK m. 135 çiftleri (bulgu 5 ve 6) m. 128 ve 133 ile aynı katalog metnidir; m. 135 bağlamı ayrıca okunmadı.
NEDEN = {
    (1, '3713', '20'): 'a', (2, '5271', '85'): 'a', (3, '2803', '5'): 'a',
    (6, '5271', '100'): 'b', (7, '3628', '17'): 'b', (8, '6136', '16'): 'b',
    (4, '5271', '331'): 'c', (5, '5271', '128'): 'c', (5, '5271', '133'): 'c', (5, '5271', '135'): 'c',
    (6, '5271', '128'): 'c', (6, '5271', '133'): 'c', (6, '5271', '135'): 'c',
    (10, '2559', '14'): 'c', (15, '5846', '36'): 'c', (15, '5846', '83'): 'c',
}


def olc():
    """Ölçümü sözlük olarak döndürür (README ve Excel bunu kullanır)."""
    ham = yukle('adaylar_ham.json')
    suzulen = yukle('adaylar_tum.json') + yukle('adaylar_v2.json') + yukle('adaylar_v3.json')
    dog = json.load(open(os.path.join(R, 'dogrulanan.json')))['kabul']
    ciftler = []
    for b in BILINEN:
        ciftler.append(dict(
            bulgu=b[0], kaynak=b[1], madde=b[2], hedef=b[3], hedef_madde=b[4],
            aday=any(eslesir(x, b) for x in suzulen) if suzulen else None,
            dogrulandi=any(eslesir(x, b) for x in dog),
            nedeni=NEDEN.get((b[0], b[1], b[2]))))
    return dict(
        cift=len(ciftler), bulgu=len({c['bulgu'] for c in ciftler}), ciftler=ciftler,
        aday=sum(1 for c in ciftler if c['aday']), dogrulanan=sum(1 for c in ciftler if c['dogrulandi']),
        bulgu_aday=len({c['bulgu'] for c in ciftler if c['aday']}),
        bulgu_dogrulanan=len({c['bulgu'] for c in ciftler if c['dogrulandi']}))


def main():
    ham = yukle('adaylar_ham.json')
    suzulen = yukle('adaylar_tum.json') + yukle('adaylar_v2.json') + yukle('adaylar_v3.json')
    dog = json.load(open(os.path.join(R, 'dogrulanan.json')))['kabul']
    asama = [('ham aday', ham), ('süzülmüş aday', suzulen), ('doğrulanan bulgu', dog)]
    sayim = {a: 0 for a, _ in asama}
    bulgu_no = {}
    eksik = []
    for b in BILINEN:
        satir = []
        for ad, liste in asama:
            var = any(eslesir(x, b) for x in liste)
            satir.append(var)
            sayim[ad] += var
        bulgu_no.setdefault(b[0], []).append(satir)
        if not all(satir):
            eksik.append((b, satir))
    n = len(BILINEN)
    print(f'bilinen atıf çifti: {n} ({len(bulgu_no)} bulgu)')
    for ad, _ in asama:
        print(f'  {ad:18s}: {sayim[ad]:3d}/{n}  (%{100 * sayim[ad] / n:.0f})')
    print('bulgu düzeyi (bulgunun herhangi bir çifti yakalandı mı):')
    for k, ad in enumerate(a for a, _ in asama):
        yak = sum(1 for v in bulgu_no.values() if any(s[k] for s in v))
        print(f'  {ad:18s}: {yak}/{len(bulgu_no)}')
    print('\nHer aşamada yakalanamayanlar (kaynak kanun m. → hedef kanun m.):')
    for b, satir in eksik:
        ad = 'ham' if not satir[0] else ('süzgeçte elendi' if not satir[1] else 'doğrulanmadı')
        print(f'  bulgu #{b[0]:>2}: {b[1]} m.{b[2]} → {b[3]} m.{b[4] or "-"}  [{ad}]')


if __name__ == '__main__':
    main()
