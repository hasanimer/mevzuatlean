"""Bulguların hedef maddelerinin mülga tarihlerini çıkarır ve zaman teoremlerini üretir.

Kullanım: MEVZUAT_TXT=<kanun metinleri klasörü> python3 scripts/gen_zaman.py
Çıktı: MevzuatLean/Gen/ZamanTeoremleri.lean, results/zaman.json

Tarih (aaaammgg), mülga edici hükmün YÜRÜRLÜĞE GİRDİĞİ gündür; maddedeki "(Mülga: 15/2/2018-7099/23 md.)"
notundaki tarih kabul/karar tarihidir ve yürürlük tarihi değildir. Yürürlük tarihi, hedef kanun metninin
sonundaki "Yürürlüğe Giriş Tarihi" tablosundan veya kaldıran kanunun yürürlük hükmünden alınır.
Her kayıt külliyatla sınanır (mülga notu, yürürlük tarihi); sınanamayan değer üretilmez.
Atıfı yapan hükmün doğum tarihi çıkarılmadı (None): yalnızca "bugün kopuk, X'ten beri" ve
"X'ten önceki gün sağlamdı" teoremleri üretilir.
"""
import json, os, re, sys, datetime
sys.path.insert(0, os.path.dirname(__file__))

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TXT = os.environ.get('MEVZUAT_TXT', 'txt')
BUGUN = 20261210  # veri referans tarihi


def oku(n):
    return re.sub(r'\s+', '', open(os.path.join(TXT, f'{n}.txt'), encoding='utf-8').read())


def madde_govdesi(n, key):
    from parse import parse
    return re.sub(r'\s+', '', parse(n)[key])


def bir_onceki(g):
    d = datetime.date(g // 10000, g // 100 % 100, g % 100) - datetime.timedelta(days=1)
    return d.year * 10000 + d.month * 100 + d.day


# --- 0. Hedef kanunun yürürlüğe girdiği gün (yalnız mülga gününe yakın olanlar). Zaman modelinde yürürlüğe giriş
# kavramı yoktur; hedef madde mülga gününden önce hiç yürürlükte olmadıysa "bir gün önce atıf sağlam" teoremi
# olgusal olarak yanlış olur ve üretilmez (6102 m. 341: kanun 1/7/2012'de yürürlüğe girdi, madde aynı gün mülga).
HEDEF_YURURLUK = {
    '6102': (20120701, [('6102', 'dâhil olan bu Kanun 1/7/2012 tarihinde')]),
}

# --- 1. Bütünüyle mülga kanunlar: kanun -> (aaaammgg, kaynak, [(dosya, aranan metin)]) ---
KANUN_MULGA = {
    '765': (20050601, '5252 m. 12/b (765 sayılı Kanun yürürlükten kaldırılmıştır) ve m. 13/b (yürürlük 1 Haziran 2005)',
            [('5252', '765 sayılı Türk Ceza Kanunu bütün ek ve değişiklikleri ile birlikte, Yürürlükten kaldırılmıştır'),
             ('5252', 'Diğer hükümleri 1 Haziran 2005 tarihinde')]),
    '1412': (20050601, '5320 m. 18/1-(a): 1 Haziran 2005 tarihi itibarıyla',
             [('5320', '1 Haziran 2005 tarihi itibarıyla'), ('5320', '1412sayılı')]),
    '3005': (20050601, '5320 m. 18/1-(b): 1 Haziran 2005 tarihi itibarıyla',
             [('5320', '1 Haziran 2005 tarihi itibarıyla'), ('5320', '3005sayılı')]),
    '4389': (20051101, '5411 m. 168/A; 5411 m. 170: 168/A yayım tarihinde (RG 1/11/2005) yürürlüğe girer',
             [('5411', '1/11/2005'), ('5411', '4389sayılıBankalarKanunuileekvedeğişiklikleriyürürlükten'),
              ('5411', 'diğermaddeleriyayımıtarihindeyürürlüğegirer')]),
    '4926': (20070331, '5607 m. 25 ve m. 26: yayımı tarihinde (RG 31/3/2007) yürürlüğe girer',
             [('5607', '31/3/2007'), ('5607', '4926sayılıKaçakçılıklaMücadeleKanunu'),
              ('5607', 'BuKanunyayımıtarihindeyürürlüğegirer')]),
    '1918': (20030719, '4926 m. 38 ve m. 39: yayımı tarihinde (RG 19/7/2003) yürürlüğe girer (mevzuat.gov.tr 4926 metni; külliyatta 4926 dosyası boş)',
             []),
    '5680': (20040626, '5187 m. 30 ve m. 31: yayımı tarihinde (RG 26/6/2004) yürürlüğe girer',
             [('5187', '26/6/2004'), ('5187', '5680sayılıBasınKanunuyürürlüktenkaldırılmıştır'),
              ('5187', 'BuKanunyayımıtarihindeyürürlüğegirer')]),
    '2253': (20050715, '5395 m. 48/1 ve m. 49/c: yayımı tarihinde (RG 15/7/2005) yürürlüğe girer',
             [('5395', '15/7/2005'), ('5395', '2253sayılıÇocukMahkemelerinin'), ('5395', 'c)Diğerhükümleriyayımıtarihinde')]),
    '1086': (20111001, '6100 m. 450 (yürürlükten kaldırma) ve m. 451 (1/10/2011 tarihinde yürürlüğe girer)',
             [('6100', 'Bu Kanun 1/10/2011 tarihinde yürürlüğe girer'.replace(' ', '')),
              ('6100', '1086sayılıHukukUsulüMuhakemeleriKanunuekvedeğişiklikleriilebirliktetümüyle')]),
}

# --- 2. Madde bazında mülga: (bulgu, kanun, desig) -> (aaaammgg, mülga notu, yürürlük kaynağı, [(dosya, aranan)]) ---
MADDE_MULGA = {
    ('5651', 900): (20241010, '2023/172',
                    'AYM 11/10/2023 E.2020/76 K.2023/172: karar RG\'de yayımından 9 ay sonra (10/10/2024) yürürlük; 5651 sonundaki iptal tablosu',
                    [('5651', '10/10/2024')]),
    ('5549', 1900): (20180709, '2/7/2018-KHK-703/15',
                     'KHK/703 yürürlüğü: Cumhurbaşkanının göreve başladığı tarih (9/7/2018); 5549 sonundaki değişiklik tablosu',
                     [('5549', '(9/7/2018)'), ('5549', 'KHK/703')]),
    ('5549', 2000): (20180709, '2/7/2018-KHK-703/15',
                     'KHK/703 yürürlüğü: Cumhurbaşkanının göreve başladığı tarih (9/7/2018); 5549 sonundaki değişiklik tablosu',
                     [('5549', '(9/7/2018)'), ('5549', 'KHK/703')]),
    ('5846', 3900): (20010303, '21/2/2001-4630/36',
                     '4630 yürürlük tarihi 3/3/2001 (5846 sonundaki değişiklik tablosu; satırda madde listesi yok, kanunun tümü)',
                     [('5846', '4630––3/3/2001')]),
    ('2911', 2100): (20020409, '26/3/2002-4748/7',
                     '4748 yürürlük tarihi 9/4/2002 (2911 sonundaki tabloda 9, 17, 19, 21 sayılı maddeler)',
                     [('2911', '9,17,19,219/4/2002')]),
    ('6102', 42800): (20180310, '15/2/2018-7099/23',
                      '7099 yürürlük tarihi 10/3/2018 (6102 sonundaki tabloda 40, 64, 428, 430, 431)',
                      [('6102', '7099 40,64,428,430,431 10/3/2018'.replace(' ', ''))]),
    ('6102', 34100): (20120701, '26/6/2012-6335/43',
                      '6335 yürürlük tarihi 1/7/2012 (6102 sonundaki tabloda 341 var)',
                      [('6102', '1/7/2012'), ('6102', '336,341,343')]),
    ('5411', 7200): (20121230, '6/12/2012-6362/145',
                     '6362 yürürlük tarihi 30/12/2012 (5411 sonundaki tabloda 33, 37, 72)',
                     [('5411', '6362 33,37,72 30/12/2012'.replace(' ', ''))]),
    ('6831', 7300): (20180428, '19/4/2018-7139/18',
                     '7139 yürürlük tarihi 28/4/2018 (6831 sonundaki tabloda 73 var)',
                     [('6831', '7139 7,9,18,30,40,69,70,72,73'.replace(' ', '')), ('6831', '28/4/2018')]),
    ('6831', 7100): (20230405, '23/3/2023-7442/31',
                     '7442 yürürlük tarihi 5/4/2023 (6831 sonundaki tabloda 71 var)',
                     [('6831', '71,75,89,94,97,100,105,109,110'), ('6831', '5/4/2023')]),
    ('657', 12300): (20110225, '13/2/2011-6111/117',
                     '6111 yürürlük tarihi 25/2/2011 (657 sonundaki tablo)',
                     [('657', '25/2/2011')]),
    ('657', 13600): (20110225, '13/2/2011-6111/117',
                     '6111 yürürlük tarihi 25/2/2011 (657 sonundaki tablo)',
                     [('657', '25/2/2011')]),
    ('4857', 6500): (20080526, '15/5/2008-5763/37',
                     '5763 yürürlük tarihi 26/5/2008 (4857 sonundaki tabloda 3, 33, 65, 78 ... grubu)',
                     [('4857', '26/5/2008'), ('4857', '3,33,65,78,81')]),
    ('2820', 3800): (19951028, '27/10/1995-4125/21',
                     '4125 yürürlük tarihi 28/10/1995 (2820 sonundaki tabloda 38, 46)',
                     [('2820', '4125 38,46 28/10/1995'.replace(' ', '')), ('2820', '28/10/1995')]),
    ('2863', 5300): (20180709, '2/7/2018-KHK-700/78',
                     'KHK/700 yürürlüğü: Cumhurbaşkanının göreve başladığı tarih (9/7/2018); 2863 sonundaki değişiklik tablosu',
                     [('2863', '(9/7/2018)'), ('2863', 'KHK/700')]),
}

# (bulgu, hedef kanun, madde, beklenen) -- scripts/gen_lean.py IDDIALAR ile aynı sıra ve içerik
IDDIALAR = [
    (4, '3005', 0), (5, '4389', 0), (6, '4926', 0), (7, '4389', 0), (8, '1918', 0),
    (9, '765', 0), (9, '1412', 0), (10, '765', 0),
    (11, '5651', 900), (12, '5549', 1900), (12, '5549', 2000), (13, '5846', 3900), (14, '2911', 2100),
    (15, '5680', 0), (16, '2253', 0), (17, '5237', 52200), (18, '5237', 56500), (19, '1086', 0),
    (20, '6102', 42800), (21, '6102', 34100), (22, '5411', 7200), (23, '6831', 7300), (24, '6831', 7100),
    (25, '657', 12300), (25, '657', 13600), (26, '4857', 6500), (27, '2820', 3800),
    (28, '1136', 3100), (29, '2863', 5300),
]
KAPSAM_DISI = {
    1: 'CMK m. 250 mülga edildi (6352/105) ve aynı numarayla yeniden düzenlendi (7188/23): tek mülga tarihi modele uymaz',
    2: 'CMK m. 250 mülga edildi (6352/105) ve aynı numarayla yeniden düzenlendi (7188/23): tek mülga tarihi modele uymaz',
    3: 'CMK m. 250 mülga edildi (6352/105) ve aynı numarayla yeniden düzenlendi (7188/23): tek mülga tarihi modele uymaz',
}
MADDE_YOK = {(17, '5237', 52200), (18, '5237', 56500)}  # hedefte madde hiç yok: zaman boyutu yok
DOGRULANAMADI = {
    (28, '1136', 3100): '1136 m. 31 notu "Mülga: 28/11/2006-5558/1 md." ama dipnot [13]: 5558 m.1 ile düzenlenen hüküm AYM 15/10/2009 E.2007/16 K.2009/147 ile iptal edilmiş; hükmün bugünkü durumu ve mülga gününün geçerliliği külliyattan kesinleştirilemedi (5558 yürürlük tablosu 14/12/2006)',
}


def desig_ad(m):
    return f'{m // 100}' if m else 'k'


def lean_kanun_adi(n):
    return f'z_{n}'


def main():
    from parse import parse
    # --- külliyat sınaması ---
    for n, (gun, kaynak, kontroller) in KANUN_MULGA.items():
        for dosya, aranan in kontroller:
            assert aranan.replace(' ', '') in oku(dosya), ('kanun', n, dosya, aranan)
    for (n, m), (gun, ref, kaynak, kontroller) in MADDE_MULGA.items():
        key = str(m // 100)
        body = madde_govdesi(n, key)
        assert 'Mülga' in body or 'İptal' in body, (n, m, 'mülga notu yok')
        assert ref.replace(' ', '') in body, (n, m, ref, body[:120])
        for dosya, aranan in kontroller:
            assert aranan.replace(' ', '') in oku(dosya), ('madde', n, m, dosya, aranan)
    for n, (gun, kontroller) in HEDEF_YURURLUK.items():
        for dosya, aranan in kontroller:
            assert aranan.replace(' ', '') in oku(dosya), ('yürürlük', n, dosya, aranan)

    # --- Lean kanunları: yalnızca teoremi üretilecek bulgulara ait hedefler ---
    kanunlar = {}  # n -> (kanun mülga tarihi, {desig: gun})
    kayitlar = []
    sira = 0
    for no, n, m in IDDIALAR:
        sira += 1
        kayit = dict(bulgu=no, hedef_kanun=n, madde=(m // 100 if m else None), desig=m,
                     atif_yapan_dogum=None, teoremler=[])
        if (no, n, m) in DOGRULANAMADI:
            kayit.update(durum='tarih_dogrulanamadi', not_=DOGRULANAMADI[(no, n, m)])
        elif (no, n, m) in MADDE_YOK:
            kayit.update(durum='kapsam_disi', not_=f'5237\'de m. {m // 100} hiç yok: hedefte mülga tarihi yoktur; zaman modeli uygulanmaz')
        elif m == 0 and n in KANUN_MULGA:
            gun, kaynak, _ = KANUN_MULGA[n]
            kanunlar.setdefault(n, (gun, {}))
            kayit.update(durum='uretildi', mulga_gun=gun, mulga_gun_kaynak=kaynak, mulga_turu='kanun')
        elif (n, m) in MADDE_MULGA:
            gun, ref, kaynak, _ = MADDE_MULGA[(n, m)]
            kanunlar.setdefault(n, (0, {}))[1][m] = gun
            kayit.update(durum='uretildi', mulga_gun=gun, mulga_gun_kaynak=f'mülga notu {ref}; yürürlük: {kaynak}', mulga_turu='madde')
        else:
            raise SystemExit(f'tanımsız kayıt: {no} {n} {m}')
        kayit['_sira'] = sira
        kayitlar.append(kayit)

    out = ['import MevzuatLean.Zaman', 'set_option maxRecDepth 200000', 'namespace Mevzuat.ZamanBulgular',
           'open Mevzuat Mevzuat.Zaman', '']
    for n in sorted(kanunlar):
        kg, md = kanunlar[n]
        lst = ', '.join(f'⟨{d}, {g}⟩' for d, g in sorted(md.items()))
        tur = 'bütünüyle mülga' if kg else f'{len(md)} madde mülga tarihiyle'
        out += [f'/-- {n} sayılı Kanun (zamanlı): {tur}. -/', f'def {lean_kanun_adi(n)} : KanunT := ⟨{kg}, [{lst}]⟩', '']
    for k in kayitlar:
        if k['durum'] != 'uretildi':
            continue
        n, m, no, i, g = k['hedef_kanun'], k['desig'], k['bulgu'], k['_sira'], k['mulga_gun']
        ad = f'z{no:02d}_{n}_{desig_ad(m)}'
        z = lean_kanun_adi(n)
        onc = bir_onceki(g)
        sonuc = 'kanunMulga' if k['mulga_turu'] == 'kanun' else 'maddeMulga'
        t = [
            (f'{ad}_bugun', f'sonucAl {z} ⟨{i}, {m}, {BUGUN}⟩ = .{sonuc}', 'bugün (10/12/2026) atıf kopuk'),
            (f'{ad}_ilkgun', f'sonucAl {z} ⟨{i}, {m}, {g}⟩ = .{sonuc}', f'mülga gününde ({g}) atıf kopuk'),
            (f'{ad}_oncesi', f'sonucAl {z} ⟨{i}, {m}, {onc}⟩ = .tamam', f'bir gün önce ({onc}) atıf sağlam'),
            (f'{ad}_beri', f'kopukGunu {z} ⟨{i}, {m}, {BUGUN}⟩ = {g}', f'{g} gününden beri kopuk'),
        ]
        if n in HEDEF_YURURLUK and HEDEF_YURURLUK[n][0] >= g:
            t = [x for x in t if not x[0].endswith('_oncesi')]
            k['oncesi_uretilmedi'] = (f'hedef kanun {HEDEF_YURURLUK[n][0]} gününde yürürlüğe girdi; madde mülga gününden '
                                      f'önce yürürlükte değildi, "bir gün önce sağlam" iddiası kurulmaz')
        out.append(f'-- Bulgu {no} (kanun {n}, madde {m // 100 if m else "bütün"}): mülga tarihi {g}.')
        for tad, ifade, ac in t:
            out += [f'/-- Bulgu {no}: {ac} -/', f'theorem {tad} : {ifade} := by decide +kernel', '']
            k['teoremler'].append(f'Mevzuat.ZamanBulgular.{tad}')
    out.append('end Mevzuat.ZamanBulgular')
    open(os.path.join(ROOT, 'MevzuatLean/Gen/ZamanTeoremleri.lean'), 'w').write('\n'.join(out) + '\n')

    # --- JSON ---
    res = []
    for no in range(1, 30):
        if no in KAPSAM_DISI:
            res.append(dict(bulgu=no, durum='kapsam_disi', not_=KAPSAM_DISI[no], teoremler=[]))
    for k in kayitlar:
        k.pop('_sira')
        res.append(k)
    for r in res:
        if 'not_' in r:
            r['not'] = r.pop('not_')
    res.sort(key=lambda r: (r['bulgu'], r.get('desig', 0)))
    meta = dict(referans_tarihi=BUGUN, tarih_biçimi='aaaammgg; mülga tarihi = mülga edici hükmün yürürlüğe girdiği gün (0 = hiç mülga olmamış)',
                atif_yapan_dogum_notu='Atıfı yapan hükmün doğum/değişiklik tarihi çıkarılmadı; dogduguGundeKopuk teoremi üretilmedi.',
                kayitlar=res)
    json.dump(meta, open(os.path.join(ROOT, 'results/zaman.json'), 'w'), ensure_ascii=False, indent=1)
    uretilen = [k for k in kayitlar if k['durum'] == 'uretildi']
    nteo = sum(len(k['teoremler']) for k in kayitlar)
    print(f'{len(uretilen)} hedef kaydı için tarih; {len(set(k["bulgu"] for k in uretilen))} bulgu; {nteo} teorem;',
          'doğrulanamadı:', [k['bulgu'] for k in kayitlar if k['durum'] == 'tarih_dogrulanamadi'],
          'kapsam dışı:', sorted(set(list(KAPSAM_DISI) + [k['bulgu'] for k in kayitlar if k['durum'] == 'kapsam_disi'])))


main()
