"""Bulgular için `Mevzuat.Hukuk` modelinde somut atıf ilişkisi teoremleri üretir.

Kullanım: python3 scripts/gen_hukuk.py           (ağ kullanmaz; yalnız corpus/ ve results/ okur)

Girdi : results/dogrulanan.json (kabul), results/bulgular.json (hat öncesi), corpus/*.txt (parse.py, scan.py)
Çıktı : MevzuatLean/Gen/HukukVeri.lean, MevzuatLean/Gen/HukukTeoremleri.lean, results/lean_teoremleri.json

Her bulgu için bir teorem üretilir (ML-A<aday id>, ML-H<bulgu no>). Önerme dört parçadır:
  1. Kaynak hükmün (kaynak norm + madde) metninden bu betiğin çıkardığı atıf listesinde hedef bulunur.
  2. Kaynak hüküm, veri gününde, güncel metne göre yürürlüktedir.
  3. Hedefin durumu (norm düzeyinde mülga, madde mülga/iptal, tam madde dizininde yok).
  4. Yollama çözümü: kayıtlı yollama varsa hangi dayanağa gittiği; yoksa "kayıt yok" (yollama yokluğu
     kanıtlanmış sayılmaz; veritabanının yollama listesi tam değildir).
Bütün veri tek bir `Veritabani` değerindedir; teorem `decide +kernel` ile kanıtlanır.

Kurallar (uydurma yok):
  * Hedef madde durumu güncel metindeki nottan okunur (scan.isrep; ek olarak yalnız nottan oluşan
    "(… Mülga: …)" gövdesi). Metinde yürürlükte görünen hedef mülga sayılmaz; böyle kayıt "çelişki" olarak
    ayrı tutulur ve bulgu teoremi üretilmez.
  * Yokluk iddiası ("yok") yalnız hedef normun bütün madde dizini verildiğinde (tamListe) yapılır. Metinde
    "Madde N – M –" biçimli aralık başlığı varsa dizin tam sayılmaz.
  * Ajan (dil modeli) kararı insan doğrulaması değildir; JSON'da her kayıt insan_dogrulamasi="incelenmedi" ile başlar.
"""
import json
import os
import re
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS = os.path.join(ROOT, 'corpus')
os.environ['MEVZUAT_TXT'] = CORPUS
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
from parse import parse  # noqa: E402
from scan import load, strip_notes, LAWNO, NAMES, SEP, son_anayasa, isrep  # noqa: E402

VERI_GUNU = 20261211  # korpus_manifest.json: veri_tarihi "10-11 Aralık 2026"
GEN_VERI = os.path.join(ROOT, 'MevzuatLean', 'Gen', 'HukukVeri.lean')
GEN_TEOREM = os.path.join(ROOT, 'MevzuatLean', 'Gen', 'HukukTeoremleri.lean')
JSON_CIKTI = os.path.join(ROOT, 'results', 'lean_teoremleri.json')

ALFABE = 'ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ'

# Hat öncesi bulgular (results/bulgular.json serbest metin): kaynak -> hedef çiftleri. Tablo, gen_lean.py
# IDDIALAR listesi ve bulgular.json metninden elle çıkarılmıştır. 1-3 (anlam kayması; hedef yürürlükte) ve 28
# (belirsiz) bulgu teoremi almaz. 16'nın kaynağı yönetmeliktir (külliyatta yok).
HAT_ONCESI = {
    4: [('5271', '331', '3005', None)],
    5: [('5271', m, '4389', None) for m in ('100', '128', '133', '135', '248')],
    6: [('5271', m, '4926', None) for m in ('100', '128', '133', '135', '248')] + [('3713', '4', '4926', None)],
    7: [('3628', '17', '4389', None)],
    8: [('6136', '16', '1918', None)],
    9: [('4483', '2', '765', None), ('4483', '2', '1412', None)],
    10: [('2559', '14', '765', None)],
    11: [('5651', '5', '5651', '9'), ('5651', 'EK 4', '5651', '9'), ('5395', '41/G', '5651', '9')],
    12: [('5549', '27', '5549', '19'), ('5549', '27', '5549', '20')],
    13: [('5846', '67', '5846', '39')],
    14: [('2911', '23', '2911', '21')],
    15: [('5846', '7', '5680', None), ('5846', '36', '5680', None), ('5846', '83', '5680', None)],
    16: [(None, '3', '2253', None)],
    17: [('2004', '311', '5237', '522')],
    18: [('2918', '83', '5237', '565')],
    19: [('2004', '50', '1086', None)],
    20: [('6362', '30', '6102', '428')],
    21: [('6362', '86', '6102', '341')],
    22: [('5411', '78', '5411', '72')],
    23: [('6831', '106', '6831', '73')],
    24: [('6831', '69', '6831', '71')],
    25: [('657', '147', '657', '123'), ('657', '233', '657', '136')],
    26: [('4857', '55', '4857', '65')],
    27: [('2820', '48', '2820', '38'), ('2820', '51', '2820', '38')],
    29: [('2863', '54', '2863', '53')],
}
HAT_ONCESI_DISI = {1: 'anlam kayması: hedef (CMK m. 250) yürürlükte; model bunu kopukluk olarak ifade etmez',
                   2: 'anlam kayması: hedef (CMK m. 250) yürürlükte', 3: 'anlam kayması: hedef (CMK m. 250) yürürlükte',
                   28: 'bulgu belirsiz (kaldıran hüküm AYM kararıyla iptal edilmiş; results/bulgular.json)'}
# Hat öncesi yollamalar (results/bulgular.json `yollama` metninden elle; hedef norm -> dayanak). Bulgu metni
# yollama bulunamadığını söylüyorsa kayıt yoktur. 17/18: bulgu hedefi 765 sayılı TCK sayar; atıf metni (ad ile)
# 5237'ye çözülür. 5252 m. 3 765'e yapılan atıfları kapsar; tarama kaydı ML-A226 da aynı atıf için bu yollamayı
# kaydetmiştir. Yollamanın 5237 hedefine uygulanması bir okumadır (kanıt dışı).
HAT_YOLLAMA = {
    5: {'4389': '5411 m. 169'}, 6: {'4926': '5607 geçici m. 1'}, 7: {'4389': '5411 m. 169'},
    8: {'1918': '5607 geçici m. 1'}, 9: {'765': '5252 m. 3', '1412': '5320 m. 3'}, 10: {'765': '5252 m. 3'},
    16: {'2253': '5395 m. 48/2'}, 17: {'5237': '5252 m. 3'}, 18: {'5237': '5252 m. 3'}, 19: {'1086': '6100 m. 447/2'},
}

# Hat öncesi bütünüyle mülga kanunlar ve kaldıran hüküm (gen_lean.py MULGA_KANUN; metni elle okunmuş).
HAT_MULGA = {
    '765': '5252 m. 12/b ve m. 13/b', '1412': '5320 m. 18/1-(a)', '3005': '5320 m. 18/1-(b)',
    '4389': '5411 m. 168/A', '4926': '5607 m. 25', '1918': '4926 m. 38', '5680': '5187 m. 30',
    '2253': '5395 m. 48/1', '1086': '6100 m. 450',
}

# ---------------------------------------------------------------------------------------------------------------
# Madde anahtarları


def harf_sira(c):
    return ALFABE.index(c) + 1 if c and c in ALFABE else 0


def anahtar_coz(key):
    """parse.py anahtarı ("14", "14/A", "EK 3", "GEÇİCİ 2", "GEÇICI 2") -> (tur, no, harf) ya da None."""
    k = re.sub(r'\s+', ' ', (key or '').strip()).replace('İ', 'I').upper()
    m = re.fullmatch(r'(?:(EK|GEÇICI|GECICI|MÜKERRER|EK GEÇICI) )?(\d+)(?:\s*/\s*([A-ZÇĞIİÖŞÜ]))?', k)
    if not m:
        return None
    tur = {None: 'madde', 'EK': 'ek', 'GEÇICI': 'gecici', 'GECICI': 'gecici', 'MÜKERRER': 'mukerrer',
           'EK GEÇICI': 'ekGecici'}[m.group(1)]
    harf = m.group(3)
    # Anahtarı büyük harfe çevirirken 'İ' 'I' olmuştu; harf ekinde özgün harfi geri al.
    if harf:
        ozgun = re.search(r'/\s*([A-ZÇĞİIÖŞÜ])\s*$', key.strip())
        harf = ozgun.group(1) if ozgun else harf
    return (tur, int(m.group(2)), harf_sira(harf))


TUR_SIRA = {'madde': 0, 'ek': 1, 'gecici': 2, 'ekGecici': 3, 'mukerrer': 4}


def kod(mno):
    tur, no, harf = mno
    return (TUR_SIRA[tur] * 10000 + no) * 32 + harf


def mno_lean(mno):
    tur, no, harf = mno
    return f'⟨.{tur}, {no}, {harf}⟩'


def mno_goster(mno):
    tur, no, harf = mno
    h = ('/' + ALFABE[harf - 1]) if harf else ''
    return {'madde': 'm. ', 'ek': 'ek m. ', 'gecici': 'geçici m. ', 'ekGecici': 'ek geçici m. ',
            'mukerrer': 'mükerrer m. '}[tur] + f'{no}{h}'


def mno_ad(mno):
    tur, no, harf = mno
    return {'madde': 'm', 'ek': 'ek', 'gecici': 'gec', 'ekGecici': 'ekgec', 'mukerrer': 'muk'}[tur] + f'{no}' + (
        f'h{harf}' if harf else '')


# ---------------------------------------------------------------------------------------------------------------
# Güncel metinden madde durumu

NOT_MULGA = re.compile(r'(Mülga|İptal)\s*:', re.I)


def ilk_parantez(b):
    """b '(' ile başlıyorsa dengeli ilk parantez grubunun içi ve sonrası."""
    if not b.startswith('('):
        return None, b
    derin = 0
    for i, c in enumerate(b):
        derin += c == '('
        derin -= c == ')'
        if derin == 0:
            return b[1:i], b[i + 1:]
    return None, b


def yalniz_mulga_notu(govde):
    """Gövde yalnız '(… Mülga: … md.)' türü bir nottan oluşuyorsa True (5434 ek m. 68 gibi uzun notlar)."""
    b = re.sub(r'\[\d+\]', '', (govde or '').replace('\xa0', ' ')).strip()
    ic, kalan = ilk_parantez(b)
    if ic is None or not NOT_MULGA.search(ic):
        return False
    kalan = re.sub(r'\(\s*\d+\s*\)|\s', '', kalan.split('\xa0')[0])
    return len(kalan) < 25


def madde_durumu(govde, rep):
    """'yururlukte' | 'mulga' | 'iptal'."""
    if not (rep or yalniz_mulga_notu(govde)):
        return 'yururlukte'
    bas = (govde or '')[:200]
    m = re.search(r'(Mülga|İptal)', bas, re.I)
    if m and m.group(1).lower().startswith('i') and not re.search(r'Mülga', bas, re.I):
        return 'iptal'
    return 'mulga'


_kanun = {}
_aralik_eklenen = {}

ONEK_RE = r'((?:GEÇİCİ|EK|Geçici|Ek)\s+)?'
ARALIK = re.compile(r'(?m)^\s*' + ONEK_RE + r'[Mm][Aa][Dd][Dd][Ee]\s+(\d+)\s*(?:[-–—]|il[âa])\s*(\d+)\s*[-–—]')


def dizin_kesintisiz(maddeler):
    """Düz madde numaraları 1..en büyük aralığında boşluksuz mu (ek/geçici/harfli maddeler sayılmaz)."""
    n = {k[1] for k in maddeler if k[0] == 'madde' and not k[2]}
    return bool(n) and n == set(range(1, max(n) + 1))


def kanun_maddeleri(no):
    """{(tur,no,harf): (durum, isrep_sonucu)}; scan.load ile aynı gövde kuralı. Aralık başlıkları ("Madde 53 – 54 –",
    "Geçici Madde 1 ilâ 7 –") aralıktaki her numarayı başlığın notundaki durumla ekler (parse.py yalnız ilk numarayı
    görür ya da 'ilâ' biçimini hiç görmez)."""
    if no not in _kanun:
        ham = parse(no)
        yuk = load(no)
        out = {}
        for k, (govde, rep) in yuk.items():
            m = anahtar_coz(k)
            if m is None or m in out:
                continue
            out[m] = (madde_durumu(ham.get(k, govde), rep), rep)
        eklenen = []
        t = open(os.path.join(CORPUS, f'{no}.txt'), encoding='utf-8', errors='ignore').read()
        for m in ARALIK.finditer(t):
            onek = (m.group(1) or '').strip().replace('İ', 'I').upper()
            tur = 'ek' if onek == 'EK' else 'gecici' if onek.startswith('GE') else 'madde'
            a, b = int(m.group(2)), int(m.group(3))
            if not a < b <= a + 200:
                continue
            govde = t[m.end():m.end() + 400]
            durum = madde_durumu(govde, isrep(govde))
            for n in range(a, b + 1):
                anahtar = (tur, n, 0)
                if anahtar not in out:
                    out[anahtar] = (durum, None)
                    eklenen.append(anahtar)
                elif n == a and out[anahtar][0] != durum and out[anahtar][1] is not None:
                    out[anahtar] = (durum, out[anahtar][1])
        _aralik_eklenen[no] = eklenen
        _kanun[no] = out
    return _kanun[no]


def kanun_var(no):
    return no is not None and os.path.exists(os.path.join(CORPUS, f'{no}.txt'))


# ---------------------------------------------------------------------------------------------------------------
# Kaynak hükmün atıf listesi (scan.py kuralının ek/geçici/mükerrer önekini ve norm türünü koruyan biçimi)

ONEK = r'(?:ek|Ek|EK|geçici|Geçici|GEÇİCİ|mükerrer|Mükerrer)'
ITEM = r'(?:' + ONEK + r'\s+)?\d{1,4}(?:\s*/\s*[A-ZÇĞİÖŞÜ])?(?:\.|\s?\'?(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü))?'
REF2 = re.compile(r'((?:' + ITEM + SEP + r')*' + ITEM + r')\s*(?:\([^)]*\)\s*)?madde\w*', re.I)
NUM2 = re.compile(r'(?:(' + ONEK + r')\s+)?(\d{1,4})(?:\s*/\s*([A-ZÇĞİÖŞÜ]))?')
LAWNO2 = re.compile(r'(?<![\d./])(\d{1,4})\s+sayılı(?!\s+(?:cetvel|liste|tablo|ek|kadro))', re.I)
TURLER = re.compile(r'Kanun Hükmünde Kararname|Cumhurbaşkanlığı Kararname|Kanun')


def norm_turu(no, sonra):
    """'N sayılı' sonrasındaki ilk tür adı. 2709 her zaman anayasa."""
    if no == '2709':
        return 'anayasa'
    m = TURLER.search(sonra[:250])
    if m and m.group(0).startswith('Kanun Hükmünde'):
        return 'khk'
    if m and m.group(0).startswith('Cumhurbaşkanlığı'):
        return 'cbk'
    return 'kanun'


def kimlik(tur, no):
    return (tur, int(no))


def atiflari_cikar(kaynak_no, govde):
    """Kaynak madde gövdesinden atıflar: {(kimlik, yol|None)}. yol = (tur, no, harf)."""
    tx = re.sub(r'\s+', ' ', strip_notes(re.sub(r'\[\d+\]', ' ', govde.replace('\xa0', ' '))))
    out = []
    for lm in LAWNO2.finditer(tx):  # norm düzeyinde anma: 'N sayılı …' (1-4 basamak; cetvel/liste hariç)
        out.append((kimlik(norm_turu(lm.group(1), tx[lm.end():]), lm.group(1)), None))
    for ad, no in NAMES.items():  # norm düzeyinde anma: ad ile (scan.NAMES sözlüğü)
        if no != 'AYM' and ad in tx:
            out.append((kimlik('anayasa' if no == '2709' else 'kanun', no), None))
    for m in REF2.finditer(tx):
        pre = tx[max(0, m.start() - 160):m.start()]
        pre = re.split(r'[.;:]\s+(?=[A-ZÇĞİÖŞÜ(])', pre)[-1]
        law, tur = None, 'kanun'
        lms = list(LAWNO.finditer(pre))
        ia = son_anayasa(pre)
        if lms and not ia > lms[-1].start():
            law = lms[-1].group(1)
            tur = norm_turu(law, pre[lms[-1].end():] + ' ' + tx[m.start():])
        else:
            best = None
            for ad, no in NAMES.items():
                i = pre.rfind(ad)
                if i >= 0 and (best is None or i > best[0]):
                    best = (i, no)
            if ia >= 0 and (best is None or ia > best[0]):
                best = (ia, '2709')
            if best:
                law = best[1]
        if re.search(r'\bbu\s+Kanun', pre[-40:], re.I) and not lms:
            law = kaynak_no
        if law is None:
            law = kaynak_no
        if law == 'AYM':
            continue
        if law == '2709':
            tur = 'anayasa'
        on_ek = re.search(r'(?i)\b(geçici|ek)\s*$', pre)
        for nm in NUM2.finditer(m.group(1)):
            onek = (nm.group(1) or (on_ek.group(1) if on_ek and nm.start() == 0 else '') or '').lower()
            mt = 'ek' if onek == 'ek' else 'gecici' if onek.startswith('ge') else 'mukerrer' if onek.startswith('mü') else 'madde'
            out.append((kimlik(tur, law), (mt, int(nm.group(2)), harf_sira(nm.group(3)))))
    tekil = []
    for x in out:
        if x not in tekil:
            tekil.append(x)
    return tekil


# ---------------------------------------------------------------------------------------------------------------
# Lean yazımı


def dayanak_duzelt(s):
    """Yollama dayanağı yazımını birleştir: '6100 m.447(2)' -> '6100 m. 447/2'."""
    s = re.sub(r'\s+', ' ', s or '').strip()
    s = re.sub(r'\s*\((\d+)\)', r'/\1', s)
    s = re.sub(r'\bm\.\s*', 'm. ', s)
    return s


def lean_str(s):
    s = re.sub(r'\s+', ' ', s or '').strip()
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


def kimlik_lean(k):
    return f'⟨.{k[0]}, {k[1]}, none⟩'


def hedef_lean(h):
    k, yol = h
    return f'⟨{kimlik_lean(k)}, ' + ('none' if yol is None else f'some ⟨{mno_lean(yol)}, none, none⟩') + '⟩'


def norm_ad(k):
    return f'n_{k[0]}_{k[1]}'


def norm_goster(k):
    return {'anayasa': 'Anayasa', 'kanun': '{} sayılı Kanun', 'khk': '{} sayılı KHK', 'cbk': '{} sayılı CBK'}[k[0]].format(k[1])


def agac(items):
    """items: sıralı [(kod, lean_kayit)]"""
    if not items:
        return '.bos'
    o = len(items) // 2
    k, v = items[o]
    return f'(.dugum {agac(items[:o])} {k} {v} {agac(items[o + 1:])})'


OLAY = {'yururlukte': 'yrr', 'mulga': 'mlg', 'iptal': 'ipt'}


# ---------------------------------------------------------------------------------------------------------------


def main(gen_veri=GEN_VERI, gen_teorem=GEN_TEOREM, json_cikti=JSON_CIKTI, degistir=None):
    """degistir: negatif kontroller için isteğe bağlı kancalar {'normlar': f(normlar, kaynaklar),
    'yollamalar': f(yollama_tanim, yollama_sira)}; yalnız scripts/lean_negatif_kontrol.py kullanır."""
    degistir = degistir or {}
    t0 = time.time()
    kabul = json.load(open(os.path.join(ROOT, 'results', 'dogrulanan.json'), encoding='utf-8'))['kabul']
    bulgular = json.load(open(os.path.join(ROOT, 'results', 'bulgular.json'), encoding='utf-8'))

    normlar = {}  # kimlik -> dict(mulga=None|kaldiran, tam=False, maddeler=set(), kaynak=...)
    kaynaklar = {}  # (kimlik, mno) -> atif listesi
    yollamalar = []  # dict(kapsam, dayanak, tur)
    kayitlar = []  # bulgu kayıtları (teoremli ya da teoremsiz)
    ek_mulga_farki = []

    def norm_kaydi(k):
        return normlar.setdefault(k, dict(mulga=None, tam=False, gereken=set()))

    def kaynak_hazirla(no, madde_key):
        """Kaynak hüküm: (kimlik, mno, atiflar) ya da hata."""
        if not kanun_var(no):
            return None, 'kaynak norm külliyatta yok'
        mno = anahtar_coz(madde_key)
        if mno is None:
            return None, f'kaynak madde anahtarı çözülemedi: {madde_key}'
        ham = parse(no)
        govde = None
        for k, v in ham.items():
            if anahtar_coz(k) == mno:
                govde = v
                break
        if govde is None:
            return None, 'kaynak madde külliyat ayrıştırmasında yok'
        k = kimlik('anayasa' if no == '2709' else 'kanun', no)
        anahtar = (k, mno)
        if anahtar not in kaynaklar:
            kaynaklar[anahtar] = atiflari_cikar(no, govde)
        norm_kaydi(k)['gereken'].add(mno)
        return anahtar, None

    def hedef_coz(no, madde, tur_kayit, alinti, hedef_tur):
        """Kaydın hedefini modele çevir: (kimlik, yol|None)."""
        tur = hedef_tur or 'kanun'
        if no == '2709':
            tur = 'anayasa'
        elif tur == 'kanun' and alinti:
            ilk = re.search(rf'(?<!\d){re.escape(no)}\s+sayılı', alinti)
            if ilk:
                tur = norm_turu(no, alinti[ilk.end():])
        k = kimlik(tur, no)
        if madde is None:
            return k, None
        mno = anahtar_coz(madde)
        if mno is None:
            return k, 'çözülemedi'
        if mno[0] == 'madde' and alinti:  # ek/geçici/mükerrer öneki alıntıda (dogrulanan_uret.py kuralı)
            mm = re.search(rf'\b(ek|geçici|mükerrer)\s*\.?\s*(?:madde\s*)?{mno[1]}(?!\d)', alinti, re.I)
            if mm:
                o = mm.group(1).lower()
                mno = ('ek' if o == 'ek' else 'gecici' if o.startswith('ge') else 'mukerrer', mno[1], mno[2])
        return k, mno

    # --- ML-A: tarama bulguları ---------------------------------------------------------------------------------
    for r in kabul:
        kimlik_ad = f'ML-A{r["id"]}'
        kayit = dict(kimlik=kimlik_ad, kaynak_kanun=r['kaynak_kanun'], kaynak_madde=r['kaynak_madde'],
                     hedef_kanun=r['hedef_kanun'], hedef_madde=r['hedef_madde'], kayit_turu=r['tur'],
                     proje_sonucu=r['sonuc'], karar=r['karar'], teorem=None, neden=None)
        kayitlar.append(kayit)
        yeniden_cozuldu = False
        if r['sonuc'] is None:
            if r['teorem_yok_nedeni'].startswith('atıf ek/geçici'):
                pass  # ek/geçici: bu modelde ifade edilebilir
            elif r['id'] == 1029:
                yeniden_cozuldu = True  # alıntıda 'ek 24 üncü maddesi': ek önekiyle yeniden çözülür
            else:
                kayit['neden'] = 'teorem üretilmedi: ' + r['teorem_yok_nedeni']
                continue
        kaynak, hata = kaynak_hazirla(r['kaynak_kanun'], r['kaynak_madde'])
        if hata:
            kayit['neden'] = 'teorem üretilmedi: ' + hata
            continue
        if r['tur'] == 'mülga kanuna atıf':
            maddeler = r['hedef_madde'] if isinstance(r['hedef_madde'], list) else [r['hedef_madde']]
            maddeler = [m for m in maddeler if m]
            hedefler = [hedef_coz(r['hedef_kanun'], m, r['tur'], r['alinti_atif'], r.get('hedef_tur')) for m in maddeler] or \
                [hedef_coz(r['hedef_kanun'], None, r['tur'], r['alinti_atif'], r.get('hedef_tur'))]
        else:
            hedefler = [hedef_coz(r['hedef_kanun'], r['hedef_madde'], r['tur'], r['alinti_atif'], r.get('hedef_tur'))]
        if any(h[1] == 'çözülemedi' for h in hedefler):
            kayit['neden'] = 'teorem üretilmedi: hedef madde anahtarı çözülemedi'
            continue
        kayit.update(_kaynak=kaynak, _hedefler=hedefler, _yeniden_cozuldu=yeniden_cozuldu,
                     _mulga_kanun=(r['mulga_eden'] or '?') if r['tur'] == 'mülga kanuna atıf' else None,
                     _yollama=(r['yollama'] or {}).get('hukum') if r['karar'] == 'gercek_yollamali' else None,
                     _yollama_alinti=(r['yollama'] or {}).get('alinti'), _tur=r['tur'])

    # --- ML-H: hat öncesi bulgular --------------------------------------------------------------------------------
    for b in bulgular:
        kimlik_ad = f'ML-H{b["no"]}'
        kayit = dict(kimlik=kimlik_ad, kaynak_kanun=b['atif_yapan'], kaynak_madde=None, hedef_kanun=b['atif_yapilan'],
                     hedef_madde=None, kayit_turu=b['tur'], proje_sonucu=None, karar=b['durum'], teorem=None, neden=None)
        kayitlar.append(kayit)
        if b['no'] in HAT_ONCESI_DISI:
            kayit['neden'] = 'teorem üretilmedi: ' + HAT_ONCESI_DISI[b['no']]
            continue
        ciftler = []
        for kk, km, hk, hm in HAT_ONCESI[b['no']]:
            if kk is None:
                ciftler.append((None, hedef_coz(hk, hm, None, None, None)))
                continue
            kaynak, hata = kaynak_hazirla(kk, km)
            if hata:
                kayit['neden'] = 'teorem üretilmedi: ' + hata
                break
            ciftler.append((kaynak, hedef_coz(hk, hm, None, None, None)))
        else:
            y = b.get('yollama') or ''
            yollama = HAT_YOLLAMA.get(b['no'])
            kayit.update(_ciftler=ciftler, _yollama=yollama, _yollama_alinti=y,
                         _mulga_kanun_h={hk: HAT_MULGA[hk] for _, (hkim, _) in ciftler for hk in [str(hkim[1])] if hk in HAT_MULGA})

    # --- Hedef normlar ve hükümler --------------------------------------------------------------------------------
    def hedef_hazirla(h, mulga_kaldiran):
        k, yol = h
        nk = norm_kaydi(k)
        if mulga_kaldiran is not None:
            nk['mulga'] = nk['mulga'] or mulga_kaldiran
            return
        if yol is not None:
            nk['gereken'].add(yol)
            if yol not in kanun_maddeleri(str(k[1])):
                nk['tam'] = True

    for x in kayitlar:
        if '_hedefler' in x:
            x['_ciftler'] = [(x['_kaynak'], h) for h in x['_hedefler']]
            for h in x['_hedefler']:
                hedef_hazirla(h, x['_mulga_kanun'])
        elif '_ciftler' in x:
            for _, h in x['_ciftler']:
                hedef_hazirla(h, x['_mulga_kanun_h'].get(str(h[0][1])))

    # Mülga kanun hem kısmen yürürlükte (kaynak/hedef maddesi) modellenmesin.
    for k, nk in normlar.items():
        if nk['mulga'] is not None and (nk['gereken'] - set()) and any(
                kk == k for (kk, _) in kaynaklar):
            raise SystemExit(f'{k}: hem bütünüyle mülga hedef hem kaynak norm')

    tam_degil = {}
    for k, nk in normlar.items():
        if nk['tam'] and k[0] not in ('kanun', 'anayasa'):
            nk['tam'] = False
            tam_degil[k] = 'norm metni külliyatta kanun olarak yok; madde dizini verilmedi'
        elif nk['tam'] and not dizin_kesintisiz(kanun_maddeleri(str(k[1]))):
            # Numaralandırma boşluğu ("Madde 1-13/E- (Mülga...)" gibi ayrıştırılamayan aralık başlığı) varken
            # "madde yok" iddiası boşluktan çıkar; yokluk iddiası verilmez.
            nk['tam'] = False
            tam_degil[k] = 'madde dizininde numaralandırma boşluğu var; yokluk iddiası verilmedi'

    if 'normlar' in degistir:
        degistir['normlar'](normlar, kaynaklar)

    # --- Lean veri dosyası --------------------------------------------------------------------------------------
    v = ['-- Bu dosya scripts/gen_hukuk.py tarafından üretilir; elle düzenlemeyin.',
         'import MevzuatLean.Hukuk', 'set_option maxRecDepth 400000', 'namespace Mevzuat.Hukuk.Veri',
         'open Mevzuat.Hukuk', '',
         f'/-- Veri günü: kaynak metinlerin alındığı gün (results/korpus_manifest.json, "10-11 Aralık 2026"). -/',
         f'def veriGunu : Gun := {VERI_GUNU}', '',
         'def yrr : List Olay := [.yururlugeGiris none]',
         'def mlg : List Olay := [.yururlugeGiris none, .ilga none "güncel metindeki mülga notu"]',
         'def ipt : List Olay := [.yururlugeGiris none, .iptal none none]', '']
    norm_sirasi = sorted(normlar, key=lambda k: (k[0], k[1]))
    veri_teoremleri = []
    for k in norm_sirasi:
        nk = normlar[k]
        if nk['mulga'] is not None:
            v += [f'/-- {norm_goster(k)}: bütünüyle mülga (kaldıran: {nk["mulga"]}). Madde verisi yok. -/',
                  f'def {norm_ad(k)} : NormVerisi := ⟨{kimlik_lean(k)}, [.yururlugeGiris none, .ilga none {lean_str(nk["mulga"])}], .bos, false, veriGunu⟩', '']
            continue
        mad = kanun_maddeleri(str(k[1]))
        secilen = sorted(mad) if nk['tam'] else sorted(m for m in nk['gereken'] if m in mad)
        items = sorted((kod(m), f'⟨{mno_lean(m)}, {OLAY[mad[m][0]]}, [], false⟩') for m in secilen)
        assert all(m[1] < 10000 and m[2] < 32 for m in secilen)
        aciklama = (f'{len(secilen)} madde, tam madde dizini (yokluk iddiası yapılabilir)' if nk['tam']
                    else f'{len(secilen)} madde (yalnız gereken maddeler; dizin tam değil)')
        v += [f'/-- {norm_goster(k)}: {aciklama}; güncel mevzuat.gov.tr metninden. -/',
              f'def {norm_ad(k)} : NormVerisi := ⟨{kimlik_lean(k)}, yrr, {agac(items)}, {"true" if nk["tam"] else "false"}, veriGunu⟩', '']
        if nk['tam']:
            ad = f'{norm_ad(k)}_dizin'
            v += [f'/-- {norm_goster(k)}: madde ağacı sıralı ve her anahtar kaydın madde numarasının kodu. -/',
                  f'theorem {ad} : {norm_ad(k)}.maddeler.sirali = true ∧',
                  f'    {norm_ad(k)}.maddeler.elemanlar.all (fun p => p.1 == p.2.no.kod && p.2.no.gecerli) = true := by decide +kernel', '']
            veri_teoremleri.append(f'Mevzuat.Hukuk.Veri.{ad}')

    # Yollamalar (kayıt düzeyi)
    yollama_tanim = {}
    yollama_sira = []  # Lean listesindeki sırayla (kimlik, yol|None=norm kapsamı, dayanak)
    for x in kayitlar:
        if not x.get('_ciftler') or not x.get('_yollama'):
            continue
        for _, h in x['_ciftler']:
            k, yol = h
            if isinstance(x['_yollama'], dict):  # hat öncesi: hedef norma göre
                if str(k[1]) not in x['_yollama']:
                    continue
                kayit_yollama = x['_yollama'][str(k[1])]
            else:
                kayit_yollama = x['_yollama']
            norm_dz = x.get('_tur') == 'mülga kanuna atıf' or x['kimlik'].startswith('ML-H') and str(k[1]) in HAT_MULGA
            kapsam = f'.norm {kimlik_lean(k)}' if (norm_dz or yol is None) else f'.hukum {kimlik_lean(k)} ⟨{mno_lean(yol)}, none, none⟩'
            al = x.get('_yollama_alinti') or ''
            tur = '.genel' if (re.search(r'yapılmış sayılır', al) and not re.search(r'\d+\s*(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü)\s+madde', al)) else '.belirtilmedi'
            dayanak = dayanak_duzelt(kayit_yollama)
            anahtar = (kapsam, dayanak)
            if anahtar not in yollama_tanim:
                yollama_tanim[anahtar] = f'⟨{tur}, {kapsam}, none, {lean_str(dayanak)}, none, veriGunu⟩'
                yollama_sira.append((k, None if kapsam.startswith('.norm') else yol, dayanak))
    if 'yollamalar' in degistir:
        degistir['yollamalar'](yollama_tanim, yollama_sira)
    v += ['/-- Kayıtlı yollamalar (dayanak metni ajan kaydından ya da hat öncesi bulgu metninden; kapsadığı atıf',
          '    okumaya dayanır). Liste tam değildir: kayıt bulunmaması yollama yokluğunu göstermez. -/',
          'def yollamalar : List Yollama := [']
    v += ['  ' + t + ',' for t in yollama_tanim.values()]
    if yollama_tanim:
        v[-1] = v[-1].rstrip(',')
    v += [']', '']
    v += ['/-- Bütün veri. Norm listesi ve yollama listesi tam değildir. -/',
          'def db : Veritabani := ⟨[' + ', '.join(norm_ad(k) for k in norm_sirasi) + '], false, yollamalar, false, []⟩', '']
    # Kaynak hükümler
    for (k, mno), atiflar in sorted(kaynaklar.items(), key=lambda t: (t[0][0], kod(t[0][1]))):
        ad = f'kh_{k[0]}_{k[1]}_{mno_ad(mno)}'
        hl = ', '.join(hedef_lean(h) for h in atiflar)
        v += [f'/-- {norm_goster(k)} {mno_goster(mno)}: metinden çıkarılan {len(atiflar)} atıf. -/',
              f'def {ad} : KaynakHukum := ⟨⟨{kimlik_lean(k)}, ⟨{mno_lean(mno)}, none, none⟩⟩, [{hl}]⟩', '']
    v.append('end Mevzuat.Hukuk.Veri')
    open(gen_veri, 'w', encoding='utf-8').write('\n'.join(v) + '\n')

    # --- Teoremler --------------------------------------------------------------------------------------------------
    def kh_ad(kaynak):
        k, mno = kaynak
        return f'kh_{k[0]}_{k[1]}_{mno_ad(mno)}'

    def ilk_yollama(h):
        """Lean'deki yollamaCozumu ile aynı: kapsayan ilk kayıtlı yollama (bütün günler bilinmiyor = veri gününde evet)."""
        for k, yol, dy in yollama_sira:
            if k == h[0] and (yol is None or yol == h[1]):
                return dy
        return None

    def hedef_durumu_py(h):
        k, yol = h
        nk = normlar[k]
        if nk['mulga'] is not None:
            return ('mulga', True)
        mad = kanun_maddeleri(str(k[1]))
        if yol is None:
            return ('yururlukte', True)
        if yol in mad:
            return (mad[yol][0], False)
        return ('yok', False) if nk['tam'] else ('bilinmiyor', False)

    t = ['-- Bu dosya scripts/gen_hukuk.py tarafından üretilir; elle düzenlemeyin.',
         'import MevzuatLean.Gen.HukukVeri', 'set_option maxRecDepth 400000',
         '-- Çok hedefli bulgularda önerme uzun bir birleşimdir; Decidable örneği için sınır yükseltilir.',
         'set_option synthInstance.maxSize 8192', 'set_option synthInstance.maxHeartbeats 1000000',
         'namespace Mevzuat.Hukuk.Teorem',
         'open Mevzuat.Hukuk Mevzuat.Hukuk.Veri', '',
         '/-! Her bulgu için bir teorem. Önerme: kaynak hükmün çıkarılmış atıf listesinde hedef var ∧ kaynak hüküm',
         'yürürlükte ∧ hedef durumu ∧ yollama çözümü ∧ atıf sonucu. `kayitYok`: kayıtlı yollama yok (yollama yokluğu',
         'kanıtlanmış değildir). -/', '']
    celiski_t = []
    DURUM_TR = {'mulga': 'mülga', 'iptal': 'iptal edilmiş', 'yok': 'tam madde dizininde yok', 'yururlukte': 'yürürlükte',
                'bilinmiyor': 'bilinmiyor'}
    for x in kayitlar:
        if not x.get('_ciftler'):
            continue
        parcalar, metinler, veri = [], [], []
        sonuc_ozet = []
        celiski = False
        atif_bulunamadi = []
        for kaynak, h in x['_ciftler']:
            durum, nd = hedef_durumu_py(h)
            hl = hedef_lean(h)
            hg = f'{norm_goster(h[0])}' + (f' {mno_goster(h[1])}' if h[1] else '')
            if durum in ('yururlukte', 'bilinmiyor'):
                celiski = True
            if kaynak is not None:
                atif_var = h in kaynaklar[kaynak]
                kg = f'{norm_goster(kaynak[0])} {mno_goster(kaynak[1])}'
                if atif_var:
                    parcalar.append(f'{kh_ad(kaynak)}.atifVar {hl} = true')
                    metinler.append(f'{kg} metninden çıkarılan atıf listesinde {hg} var')
                else:
                    atif_bulunamadi.append(f'{kg} -> {hg}')
                parcalar.append(f'kaynakDurumu db {kh_ad(kaynak)}.yer veriGunu = .yururlukte')
                metinler.append(f'{kg} veri gününde yürürlükte')
                yer = f'{kh_ad(kaynak)}.yer'
            else:
                yer = '⟨⟨.diger, 0, none⟩, ⟨⟨.madde, 0, 0⟩, none, none⟩⟩'
                metinler.append('kaynak hüküm külliyatta yok (yönetmelik); atıf ilişkisi önermeye girmedi')
            parcalar.append(f'hedefTespiti db {hl} veriGunu = (.{durum}, {"true" if nd else "false"})')
            metinler.append(f'{hg} veri gününde {DURUM_TR[durum]}' + (' (norm bütünüyle)' if nd and h[1] else ''))
            if durum in ('yururlukte', 'bilinmiyor'):
                sonuc = '.tamam' if durum == 'yururlukte' else '.bilinmiyor'
                yc = None
            elif ilk_yollama(h) is not None:
                dy = ilk_yollama(h)
                ky = x.get('_yollama')
                if not (str(h[0][1]) in ky if isinstance(ky, dict) else ky):
                    raise SystemExit(f'{x["kimlik"]}: yollamasız kayıt başka kaydın yollamasıyla çözülüyor ({dy}); kapsam fazla geniş')
                yc = f'.cozuldu {lean_str(dy)} none'
                sonuc = f'.yollamaylaCozuldu {lean_str(dy)} none'
                metinler.append(f'kayıtlı yollama ({dy}) atıfı çözüyor; yeni karşılık belirtilmemiş')
            else:
                yc = '.kayitYok'
                sonuc = f'.kopuk .{durum} {"true" if nd else "false"} false'
                metinler.append('kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil)')
            if yc:
                parcalar.append(f'yollamaCozumu db {hl} veriGunu = {yc}')
            parcalar.append(f'atifSonucu db ⟨{yer}, {hl}, veriGunu⟩ = {sonuc}')
            sonuc_ozet.append(dict(hedef=hg, durum=durum, norm_duzeyinde=nd, sonuc=sonuc.lstrip('.')))
            veri.append(dict(kaynak=(f'{norm_goster(kaynak[0])} {mno_goster(kaynak[1])}' if kaynak else None),
                             kaynak_atif_sayisi=(len(kaynaklar[kaynak]) if kaynak else None),
                             hedef=hg, hedef_durumu_metinden=durum, norm_duzeyinde=nd))
        x['_parcalar'] = parcalar
        x['_metin'] = ' ∧ '.join(metinler)
        x['_veri'] = veri
        x['_ozet'] = sonuc_ozet
        x['_atif_bulunamadi'] = atif_bulunamadi
        x['_celiski'] = celiski
        no = x['kimlik'][4:]
        ad = ('celiski_' if celiski else '') + ('ml_a' if x['kimlik'].startswith('ML-A') else 'ml_h') + no
        x['_ad'] = ad
        govde = [f'/-- {x["kimlik"]}: {x["_metin"]}. -/', f'theorem {ad} :']
        govde += ['    ' + p + (' ∧' if i < len(parcalar) - 1 else ' := by decide +kernel') for i, p in enumerate(parcalar)]
        govde.append('')
        (celiski_t if celiski else t).extend(govde)
    if celiski_t:
        t += ['/-! ### Çelişki teoremleri', 'Güncel metinde hedef yürürlükte görünen (ya da durumu bilinmeyen) bulgular. Bunlar bulgu teoremi',
              'değildir; bulgunun güncel metinle desteklenmediğini gösterir ve insan incelemesi gerektirir. -/', ''] + celiski_t
    t.append('end Mevzuat.Hukuk.Teorem')
    open(gen_teorem, 'w', encoding='utf-8').write('\n'.join(t) + '\n')

    # Satır numaraları
    satirlar = open(gen_teorem, encoding='utf-8').read().split('\n')
    satir = {}
    for i, s in enumerate(satirlar, 1):
        m = re.match(r'theorem (\S+) :', s)
        if m:
            satir[m.group(1)] = i

    # --- JSON ------------------------------------------------------------------------------------------------------
    VARSAYIM = [
        'Hedef ve kaynak maddelerin durumu güncel metindeki notlardan (scan.isrep ve yalnız nottan oluşan gövde) okunur; tarih çıkarılmaz, olaylar veri gününden önce gerçekleşmiş sayılır.',
        'Kaynak hükmün atıf listesi bu betiğin düzenli ifadeleriyle çıkarılır (scan.py kuralının ek/geçici/mükerrer önekini koruyan biçimi); çıkarım hatası teoremle yakalanmaz.',
        'tamListe = true olan normda madde dizini parse.py başlık ayrıştırmasından gelir; ayrıştırıcının kaçırdığı başlık (ör. aralıklı başlık) varsa yokluk iddiası yanlış olabilir.',
        'Norm listesi ve yollama listesi tam değildir (normListesiTam = false, yollamaListesiTam = false).',
        'Bütünüyle mülga norm bilgisi kaldıran hükmün alıntısına (ajan kaydı, kodla külliyatta aranmış) ya da elle okunmuş tabloya (hat öncesi) dayanır.',
    ]
    KANIT_DISI = [
        'Atıf cümlesinin gerçekten bu hedefi kastettiği (numara çakışması, ad ile atıf, anlam kayması).',
        'Yollamanın bu atfı kapsadığı ve yeni karşılığın hangi hüküm olduğu (dil modeli okuması; Lean yalnız kaydı çözümler).',
        'Kayıtlı yollama yoksa yollama bulunmadığı (yalnız okuma; kanıtlanmış değil).',
        'Anayasa Mahkemesi iptallerinin ve kaldırmanın iptalinin hukuki etkisi; yürürlük tarihleri.',
        'Fıkra ve bent düzeyi (veride yok).',
        'Bulgunun hukuki önemi ve düzeltme gereği.',
    ]
    # Eski modelle (Mevzuat.Tarama, results/dogrulanan.json `sonuc`) hedef durumu karşılaştırması. Fark bir hata
    # bildirimi değildir: yeni model aralık başlıklarını ("Madde 1 ilâ 96 – (Mülga: …)") ve İptal notunu ayrıca okur.
    ESKI_UYUMLU = {'kanunMulga': {'mulga'}, 'maddeMulga': {'mulga', 'iptal'}, 'maddeYok': {'yok'}}

    def eski_model_farki(x):
        if not x.get('_ad') or x['_celiski'] or not x['kimlik'].startswith('ML-A'):
            return None
        yeni = [s['durum'] for s in x['_ozet']]
        if x['proje_sonucu'] is None:
            return 'eski modelde teorem yok; yeni modelde: ' + ', '.join(sorted(set(yeni)))
        if any(d not in ESKI_UYUMLU.get(x['proje_sonucu'], set()) for d in yeni):
            return f'eski model {x["proje_sonucu"]}; yeni model: ' + ', '.join(sorted(set(yeni)))
        return None

    for x in kayitlar:
        x['_eski_fark'] = eski_model_farki(x)

    json_kayit = []
    for x in kayitlar:
        ad = x.get('_ad')
        dosya = os.path.relpath(GEN_TEOREM, ROOT) if ad else None
        e = dict(kimlik=x['kimlik'], insan_dogrulamasi='incelenmedi',
                 karar_kaynagi=('dil modeli ajanı kararı + kodla alıntı denetimi (dogrulanan_uret.py)'
                                if x['kimlik'].startswith('ML-A') else 'hat öncesi elle/ajanla yazılmış bulgu (results/bulgular.json)'),
                 karar=x['karar'], kayit_turu=x['kayit_turu'], proje_lean_sonucu=x['proje_sonucu'],
                 teorem=(f'Mevzuat.Hukuk.Teorem.{ad}' if ad else None), dosya=dosya, satir=satir.get(ad),
                 teorem_turu=(None if not ad else 'celiski' if x['_celiski'] else 'bulgu'),
                 onerme=x.get('_metin'), kaynak_metinden_cikarilan=x.get('_veri'), sonuc=x.get('_ozet'),
                 kaynak_atif_listesinde_bulunamayan=x.get('_atif_bulunamadi') or None,
                 ek_on_ekle_yeniden_cozuldu=x.get('_yeniden_cozuldu') or None,
                 yollama_kaydi=x.get('_yollama'), eski_model_farki=x.get('_eski_fark'),
                 model_varsayimlari=(VARSAYIM if ad else None), kanit_disi=(KANIT_DISI if ad else None),
                 teorem_yok_nedeni=x.get('neden'))
        json_kayit.append({k: v for k, v in e.items() if v is not None or k in ('teorem', 'insan_dogrulamasi')})

    bulgu_t = [x for x in kayitlar if x.get('_ad') and not x['_celiski']]
    onermeler = {' ∧ '.join(x['_parcalar']) for x in bulgu_t}
    atiflar = {(c[0], c[1]) for x in bulgu_t for c in x['_ciftler']}
    hedefler = {c[1] for x in bulgu_t for c in x['_ciftler']}
    genel = genel_teorem_say()
    sayilar = dict(
        bulgu_teoremi=len(bulgu_t),
        celiski_teoremi=sum(1 for x in kayitlar if x.get('_ad') and x['_celiski']),
        veri_butunlugu_teoremi=len(veri_teoremleri),
        genel_teorem=genel,
        benzersiz_onerme=len(onermeler),
        benzersiz_atif=len(atiflar),
        benzersiz_hedef=len(hedefler),
        teoremi_olan_bulgu=len({x['kimlik'] for x in bulgu_t}),
        teoremi_olan_ML_A=sum(1 for x in bulgu_t if x['kimlik'].startswith('ML-A')),
        teoremi_olan_ML_H=sum(1 for x in bulgu_t if x['kimlik'].startswith('ML-H')),
        teoremsiz_bulgu=sum(1 for x in kayitlar if not x.get('_ad')),
        atif_listesinde_bulunamayan_cift=sum(len(x.get('_atif_bulunamadi') or []) for x in kayitlar),
        eski_modelle_farkli_hedef_durumu=sum(1 for x in bulgu_t if x['_eski_fark'] and not x['_eski_fark'].startswith('eski modelde teorem yok')),
        eski_modelde_teoremi_olmayan=sum(1 for x in bulgu_t if x['_eski_fark'] and x['_eski_fark'].startswith('eski modelde teorem yok')),
        tam_dizinli_norm=sum(1 for nk in normlar.values() if nk['tam']),
        norm=len(normlar), kaynak_hukum=len(kaynaklar), yollama_kaydi=len(yollama_tanim),
    )
    tanim = dict(
        bulgu_teoremi='Mevzuat.Hukuk.Teorem içinde ml_a*/ml_h* adlı teoremler (bulgu başına en çok bir).',
        celiski_teoremi='Hedefi güncel metinde yürürlükte (ya da bilinmiyor) görünen bulgular için celiski_* teoremleri; bulgu teoremi sayılmaz.',
        veri_butunlugu_teoremi='Tam dizinli her norm için ağacın sıralı ve anahtarların tutarlı olduğu teoremi.',
        genel_teorem='MevzuatLean/Hukuk/*.lean içindeki her veri için geçerli teoremler (theorem anahtar sözcüğü).',
        benzersiz_onerme='Ad dışında aynı olan bulgu teoremi önermeleri bir sayılır.',
        benzersiz_atif='(kaynak hüküm, hedef) çiftleri; kaynağı külliyatta olmayan çift kaynak=None ile sayılır.',
        benzersiz_hedef='(norm kimliği, hüküm yolu) hedefleri.',
        teoremi_olan_bulgu='Bulgu teoremi olan kimlik sayısı.',
        eski_modelle_farkli_hedef_durumu='ML-A bulgu teoremlerinden hedef durumu eski modelin sonucuyla (dogrulanan.json sonuc) uyuşmayanlar (ör. eski maddeYok, yeni mülga: aralık başlığından okunan mülga notu).',
        eski_modelde_teoremi_olmayan='Eski modelde sonucu olmayan (ek/geçici madde ya da ek önekiyle yeniden çözülen) ama yeni modelde teorem alan ML-A bulguları.',
    )
    json.dump(dict(uretim=dict(betik='scripts/gen_hukuk.py', veri_gunu=VERI_GUNU,
                               not_='Yapay zekâ (dil modeli) okuması insan doğrulaması değildir; insan_dogrulamasi alanı bütün kayıtlarda "incelenmedi" ile başlar. Hazır istatistiklerin aritmetiği hukuki doğrulama değildir.'),
                   sayilar=sayilar, sayi_tanimlari=tanim, tam_sayilmayan_dizinler={norm_goster(k): v for k, v in tam_degil.items()},
                   veri_butunlugu_teoremleri=veri_teoremleri, kayitlar=json_kayit),
              open(json_cikti, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(json.dumps(sayilar, ensure_ascii=False))
    print(f'süre {time.time() - t0:.1f} sn; {os.path.getsize(gen_veri)} + {os.path.getsize(gen_teorem)} bayt')
    return sayilar


def genel_teorem_say():
    n = 0
    d = os.path.join(ROOT, 'MevzuatLean', 'Hukuk')
    for f in sorted(os.listdir(d)):
        if f.endswith('.lean'):
            n += len(re.findall(r'(?m)^theorem ', open(os.path.join(d, f), encoding='utf-8').read()))
    return n


if __name__ == '__main__':
    main()
