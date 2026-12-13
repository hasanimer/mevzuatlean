"""Bulguları Lean teoremlerine çevirir.

Kullanım: MEVZUAT_TXT=<kanun metinleri klasörü> python3 scripts/gen_lean.py
Çıktı: MevzuatLean/Gen/Hedefler.lean, MevzuatLean/Gen/Teoremler.lean, results/teoremler.json
Her iddia önce metin külliyatıyla sınanır; külliyat iddiayı desteklemiyorsa betik durur.
"""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
from scan import load

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Bütünüyle mülga kanunlar ve bunu kanıtlayan kaldırma hükmü (metni elle okundu).
MULGA_KANUN = {
    '765': 'Türk Ceza Kanunu (1926), 5252 m. 12/b ve m. 13/b',
    '1412': 'Ceza Muhakemeleri Usulü Kanunu, 5320 m. 18/1-(a)',
    '3005': 'Meşhut Suçların Muhakeme Usulü Kanunu, 5320 m. 18/1-(b)',
    '4389': 'Bankalar Kanunu, 5411 m. 168/A',
    '4926': 'Kaçakçılıkla Mücadele Kanunu, 5607 m. 25',
    '1918': 'Kaçakçılığın Men ve Takibine Dair Kanun, 4926 m. 38 (atıf aktarımı: 5607 Geçici m. 1)',
    '5680': 'Basın Kanunu, 5187 m. 30',
    '2253': 'Çocuk Mahkemelerinin Kuruluşu, Görev ve Yargılama Usulleri Hakkında Kanun, 5395 m. 48/1',
    '1086': 'Hukuk Usulü Muhakemeleri Kanunu, 6100 m. 450',
}

# (bulgu no, hedef kanun, madde (0 = kanunun bütünü), beklenen sonuç, kısa açıklama)
IDDIALAR = [
    (4, '3005', 0, 'kanunMulga', 'CMK m. 331/3 mülga 3005 sayılı Kanuna gönderiyor'),
    (5, '4389', 0, 'kanunMulga', 'CMK m. 100, 128, 133, 135, 248 mülga 4389 sayılı Kanuna gönderiyor'),
    (6, '4926', 0, 'kanunMulga', 'CMK katalogları ve 3713 m. 4 mülga 4926 sayılı Kanuna gönderiyor'),
    (7, '4389', 0, 'kanunMulga', '3628 m. 17 mülga 4389 sayılı Kanuna gönderiyor'),
    (8, '1918', 0, 'kanunMulga', '6136 m. 16 mülga 1918 sayılı Kanuna gönderiyor'),
    (9, '765', 0, 'kanunMulga', '4483 m. 2 mülga 765 sayılı TCK m. 243 ve 245\'e gönderiyor'),
    (9, '1412', 0, 'kanunMulga', '4483 m. 2 mülga 1412 sayılı CMUK m. 154/4\'e gönderiyor'),
    (10, '765', 0, 'kanunMulga', '2559 m. 14 mülga 765 sayılı TCK m. 546\'ya gönderiyor'),
    (11, '5651', 900, 'maddeMulga', '5651 m. 5/2, Ek m. 4/9 ve 5395 m. 41/G, AYM kararıyla iptal edilen m. 9\'a gönderiyor'),
    (12, '5549', 1900, 'maddeMulga', '5549 m. 27 mülga m. 19\'a gönderiyor'),
    (12, '5549', 2000, 'maddeMulga', '5549 m. 27 mülga m. 20\'ye gönderiyor'),
    (13, '5846', 3900, 'maddeMulga', '5846 m. 67 mülga m. 39\'a gönderiyor'),
    (14, '2911', 2100, 'maddeMulga', '2911 m. 23/k mülga m. 21\'e gönderiyor'),
    (15, '5680', 0, 'kanunMulga', '5846 m. 7, 36, 83 mülga 5680 sayılı Basın Kanununa gönderiyor'),
    (16, '2253', 0, 'kanunMulga', 'Yakalama, Gözaltına Alma ve İfade Alma Yönetmeliği m. 3 mülga 2253 sayılı Kanunu dayanak sayıyor'),
    (17, '5237', 52200, 'maddeYok', 'İİK m. 311 "TCK m. 522"ye gönderiyor; 5237\'de m. 522 yok (765 TCK m. 522 kastedilmiş)'),
    (18, '5237', 56500, 'maddeYok', '2918 m. 83 "TCK m. 565"e gönderiyor; 5237\'de m. 565 yok (765 TCK m. 565 kastedilmiş)'),
    (19, '1086', 0, 'kanunMulga', 'İİK m. 50 mülga 1086 sayılı HUMK m. 25\'e gönderiyor'),
    (20, '6102', 42800, 'maddeMulga', '6362 m. 30/4 mülga TTK m. 428\'e gönderiyor'),
    (21, '6102', 34100, 'maddeMulga', '6362 m. 86 mülga TTK m. 341\'e gönderiyor'),
    (22, '5411', 7200, 'maddeMulga', '5411 m. 78 listesi mülga m. 72\'yi sayıyor'),
    (23, '6831', 7300, 'maddeMulga', '6831 m. 106 mülga m. 73\'e gönderiyor'),
    (24, '6831', 7100, 'maddeMulga', '6831 m. 69 mülga m. 71\'e gönderiyor'),
    (25, '657', 12300, 'maddeMulga', '657 m. 147 mülga m. 123\'e gönderiyor'),
    (25, '657', 13600, 'maddeMulga', '657 m. 233 mülga m. 136\'ya gönderiyor'),
    (26, '4857', 6500, 'maddeMulga', '4857 m. 55 mülga m. 65\'e gönderiyor'),
    (27, '2820', 3800, 'maddeMulga', '2820 m. 48 ve 51 mülga m. 38\'e gönderiyor'),
    # Bulgu 28 (1136 m. 121 -> m. 31) belirsiz sayıldı: m. 31'i kaldıran 5558/1 AYM E.2007/16 K.2009/147 ile iptal
    # edilmiştir (results/bulgular.json `belirsiz_nedeni`, results/aym_iptal_okuma.json). Teoremi üretilmez.
    (29, '2863', 5300, 'maddeMulga', '2863 m. 54 mülga m. 53\'e gönderiyor'),
]
# Kontrol (olumlu) örnekler: Lean'in "sorun yok" dediği, ama anlamsal olarak değişmiş hükümler.
KONTROL = [
    ('5271', 25000, 'tamam', 'CMK m. 250 yürürlükte (yeniden düzenlendi); Lean 3713 m. 20, CMK m. 85 ve 2803 Ek m. 5\'teki anlam kaymasını yakalayamaz'),
]
HEDEFLER = sorted({i[1] for i in IDDIALAR} | {k[0] for k in KONTROL} - set(MULGA_KANUN) | {'5237'})
HEDEFLER = [h for h in HEDEFLER if h not in MULGA_KANUN]

def desig(key):
    m = re.fullmatch(r'(\d+)(?:/([A-Z]))?', key)
    if not m: return None
    return int(m.group(1)) * 100 + (ord(m.group(2)) - 64 if m.group(2) else 0)

def tree(items):
    if not items: return '.leaf'
    mid = len(items) // 2
    n, mulga = items[mid]
    return f'(.node {tree(items[:mid])} (Madde.mk {n} {"true" if mulga else "false"}) {tree(items[mid+1:])})'

def main():
    corpus = {n: load(n) for n in HEDEFLER}
    out = ['import MevzuatLean.Model', 'set_option maxRecDepth 200000', 'namespace Mevzuat.Gen', 'open Mevzuat', '']
    for n, why in MULGA_KANUN.items():
        out += [f'/-- {n} sayılı Kanun: bütünüyle mülga ({why}) -/', f'def k_{n} : Kanun := Kanun.mk true .leaf false', '']
    for n in HEDEFLER:
        items = sorted({desig(k): v[1] for k, v in corpus[n].items() if desig(k) is not None}.items())
        out += [f'/-- {n} sayılı Kanun: {len(items)} madde, güncel mevzuat.gov.tr metninden -/',
                f'def k_{n} : Kanun := Kanun.mk false {tree(items)} true', '']
    out.append('end Mevzuat.Gen')
    open(os.path.join(ROOT, 'MevzuatLean/Gen/Hedefler.lean'), 'w').write('\n'.join(out) + '\n')

    th = ['import MevzuatLean.Gen.Hedefler', 'set_option maxRecDepth 200000', 'namespace Mevzuat.Bulgular', 'open Mevzuat Mevzuat.Gen', '']
    res = []
    def doğrula(n, madde, beklenen):
        if n in MULGA_KANUN: return beklenen == 'kanunMulga'
        arts = {desig(k): v[1] for k, v in corpus[n].items() if desig(k) is not None}
        if madde not in arts: return beklenen == 'maddeYok'
        return beklenen == ('maddeMulga' if arts[madde] else 'tamam')
    for no, n, madde, beklenen, acik in IDDIALAR:
        assert doğrula(n, madde, beklenen), (no, n, madde, beklenen)
    for n, madde, beklenen, acik in KONTROL:
        assert doğrula(n, madde, beklenen), (n, madde, beklenen)
    for i, (no, n, madde, beklenen, acik) in enumerate(IDDIALAR, 1):
        ad = f'b{no:02d}_{n}_{madde // 100 if madde else "k"}'
        th += [f'/-- Bulgu {no}: {acik} -/', f'theorem {ad} : sonuc k_{n} ⟨{i}, {madde}⟩ = .{beklenen} := by decide +kernel', '']
        res.append(dict(bulgu=no, teorem=f'Mevzuat.Bulgular.{ad}', kanun=n, madde=madde // 100 if madde else None, sonuc=beklenen, aciklama=acik))
    for j, (n, madde, beklenen, acik) in enumerate(KONTROL, 1):
        ad = f'kontrol_{n}_{madde // 100}'
        th += [f'/-- Kontrol: {acik} -/', f'theorem {ad} : sonuc k_{n} ⟨{900+j}, {madde}⟩ = .{beklenen} := by decide +kernel', '']
        res.append(dict(bulgu=None, teorem=f'Mevzuat.Bulgular.{ad}', kanun=n, madde=madde // 100, sonuc=beklenen, aciklama=acik))
    th.append('end Mevzuat.Bulgular')
    open(os.path.join(ROOT, 'MevzuatLean/Gen/Teoremler.lean'), 'w').write('\n'.join(th) + '\n')
    json.dump(res, open(os.path.join(ROOT, 'results/teoremler.json'), 'w'), ensure_ascii=False, indent=1)
    print(len(res), 'teorem;', len(HEDEFLER), 'hedef kanun')

main()
