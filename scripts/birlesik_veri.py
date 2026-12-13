#!/usr/bin/env python3
"""MevzuatLean'in bütün kayıtlarını ortak veri modelinde tek dosyada toplar -> results/birlesik/kayitlar.json

Kullanım: python3 scripts/birlesik_veri.py [cikti.json]

Kapsam: tarama adaylarının hepsi (dogrulanan.json: kabul 277 + reddedilen 953 = belirsiz 21 + sahte 932) ve hat öncesi
29 kayıt (bulgular.json). Kimlik: tarama 'ML-A<aday id>', hat öncesi 'ML-H<no>'.

Yalnız okur (results/, corpus/ yerel külliyatı); ağ kullanmaz, results/ altındaki mevcut dosyaları değiştirmez.
corpus/ git dışıdır: yoksa hedef madde metinleri null kalır.

İlkeler
  * Proje kaydındaki numara değiştirilmez; dönüşümün yaptığı her düzeltme kaydın `duzeltmeler` listesine yazılır.
  * Dil modeli (ajan) okuması `dil_modeli_okumasi` altındadır; insan doğrulaması değildir. `insan_dogrulama.durum`
    bütün kayıtlarda 'incelenmedi' olarak başlar.
  * Bilinmeyen alan null'dır: atfın oluşturulma tarihi proje tarafından çıkarılmaz (null); şerhte tarih yoksa
    kaldırılma tarihi null; yeni karşılık hüküm yalnız yollama alıntısında açıkça adı geçen bir madde varsa doldurulur.
  * KHK hedefleri: atıf metni hedef numarayı açıkça 'Kanun Hükmünde Kararname' diye anıyorsa hedef türü `khk` olur
    (proje kabul 118, 681, 683'ü Lean'de kanun gibi modeller; bu ayrıca `lean.not` alanına yazılır).

Yardımcı işlevler (tertip, ad, KHK, ek/geçici/mükerrer önek tespiti) anlama aşamasında yazılan ve bağımsız denetimden
geçen `mevzuatlean_donustur.py` (v2) dönüştürücüsünden alınmıştır.
"""
import glob
import json
import os
import re
import sys
from collections import Counter

BURASI = os.path.dirname(os.path.abspath(__file__))
KOK = os.path.dirname(BURASI)
sys.path.insert(0, BURASI)
os.environ.setdefault('MEVZUAT_TXT', os.path.join(KOK, 'corpus'))
import ortak_model as om  # noqa: E402

R = os.path.join(KOK, 'results')
CORPUS = os.path.join(KOK, 'corpus')
PROJE = 'mevzuat-lean'
VARSAYILAN_CIKTI = os.path.join(R, 'birlesik', 'kayitlar.json')
METIN_SINIRI = 6000  # hedef madde metni bu uzunlukta kesilir (kesildiği işaretlenir)


def yukle(*p):
    with open(os.path.join(KOK, *p), encoding='utf-8') as f:
        return json.load(f)


# --- Kanun adı ve tertip ---------------------------------------------------------------------------------------
KANUN, MULGA = {}, {}
_kp, _mp = os.path.join(KOK, 'corpus', '_kanunlar.json'), os.path.join(KOK, 'corpus', '_mulga.json')
if os.path.exists(_kp):
    for k in json.load(open(_kp, encoding='utf-8')):
        KANUN.setdefault(str(k['no']), []).append((str(k['tertip']), k['ad'].strip()))
if os.path.exists(_mp):
    for k in json.load(open(_mp, encoding='utf-8')):
        MULGA.setdefault(str(k['no']), []).append((str(k['tertip']), k['ad'].strip()))


def _bas(s):
    return re.sub(r'[^A-ZÇĞİÖŞÜ0-9]', '', s.upper().replace('I', 'I'))


_cakisma_secimi = {}


def kok_tertip(no):
    """Numara çakışmasında corpus/<no>.txt dosyasının hangi tertibe ait olduğunu başlıktan bul."""
    if no in _cakisma_secimi:
        return _cakisma_secimi[no]
    sec = (None, None)
    yol = os.path.join(KOK, 'corpus', f'{no}.txt')
    if os.path.exists(yol):
        bas = _bas(open(yol, encoding='utf-8', errors='ignore').read()[:3000])
        for ter, ad in KANUN[no]:
            if _bas(ad)[:40] and _bas(ad)[:40] in bas:
                sec = (ter, ad)
                break
    _cakisma_secimi[no] = sec
    return sec


def kanun_bilgi(no, tur):
    """(tertip, ad) döndürür; bilinmiyorsa None."""
    if no is None:
        return None, None
    if tur == 'anayasa':
        return '5', 'TÜRKİYE CUMHURİYETİ ANAYASASI'
    if tur == 'khk':
        return None, None
    if no.endswith('t3'):
        n = no[:-2]
        ad = next((a for t, a in KANUN.get(n, []) if t == '3'), None)
        return '3', ad
    if no in KANUN:
        if len(KANUN[no]) == 1:
            return KANUN[no][0]
        return kok_tertip(no)
    if no in MULGA and len(MULGA[no]) == 1:
        ter, ad = MULGA[no][0]
        # _mulga.json KHK'leri de içerir (ör. 644: 2011 KHK'si; atıf 1965 tarihli 644 sayılı Kanuna). Hedef 'kanun'
        # iken KHK adı yazılmaz; KHK'yi kabul eden kanunun adı ('... KABULÜ HAKKINDA KANUN') kanundur.
        if 'KARARNAME' in ad.upper() and 'KABUL' not in ad.upper():
            return None, None
        return ter, ad
    return None, None


def kanun_turu(no, htur=None):
    if htur == 'khk':
        return 'khk'
    if no == '2709':
        return 'anayasa'
    if no is None:
        return None
    return 'kanun' if re.fullmatch(r'\d+(t3)?', no) else 'diger'


def khk_mi(no, metin):
    """Atıf metni hedef numarayı açıkça KHK olarak anıyor mu? ('N sayılı ... Kanun Hükmünde Kararname', arada başka
    'sayılı' ya da düz 'Kanun' yok; KHK'yi kabul eden kanunun adı ('... Kararnamenin Değiştirilerek Kabulü Hakkında
    Kanun') sayılmaz). Proje bu ayrımı yalnız elle eklenen 1152 ve 1154'te yapar (hedef_tur='khk')."""
    if not no or not metin or not re.fullmatch(r'\d+', no):
        return False
    m = re.search(r'\b' + no + r' sayılı ((?:(?!sayılı|Kanun(?! Hükmünde))[^.;])*?)Kanun Hükmünde Kararname', metin)
    return bool(m) and not re.search(r'Kabul', metin[m.end():m.end() + 45])


KHK_DUZELTILEN = []


def gorunur_no(no):
    return no[:-2] if no and no.endswith('t3') else no


# --- Madde gösterimi --------------------------------------------------------------------------------------------
def madde_ayir(m):
    """Proje madde anahtarı -> (gösterim, tür)."""
    if m is None or m == '':
        return None, None
    m = str(m).strip()
    u = m.upper()
    mm = re.match(r'^(GEÇİCİ|GEÇICI|EK)\s+(.+)$', u)
    if mm:
        return (('Geçici ' if mm.group(1).startswith('GE') else 'Ek ') + m.split(None, 1)[1]), (
            'gecici' if mm.group(1).startswith('GE') else 'ek')
    return m, 'madde'


def ek_mi(alinti, num):
    """dogrulanan_uret.py ile aynı kural: alıntıda 'ek|geçici|mükerrer [madde] <num>' var mı."""
    if not alinti or not num or not re.fullmatch(r'\d+(?:/[A-Z])?', num):
        return None
    nn = num.split('/')[0]
    m = re.search(rf'(?:\bek|\bgeçici|\bmükerrer|\bEK|\bGEÇİCİ|\bMÜKERRER)\s*\.?\s*(?:madde\s*)?{nn}(?!\d)', alinti, re.I)
    if not m:
        return None
    s = m.group(0).lower()
    return 'gecici' if s.startswith('geç') else ('mukerrer' if s.startswith('mük') else 'ek')


# --- v2: sahibi belirli ek/geçici/mükerrer tespiti (bağımsız denetimden sonra) -----------------------------------
# v1'deki ek_mi() önekli numarayı metnin herhangi bir yerinde arıyordu. Denetimde şu yanlışlar görüldü: önek başka
# kanuna aitti (179 'bu Kanunun ek 3', 970/972 '3418 sayılı Kanunla eklenen ek 13' -> 213'ün maddesi, 968 'Mükerrer 298'
# 213'ündür), 'ek geçici N' 'Geçici N' yapılmıştı (212, 1138-1140), aynı numaranın düz hâli de geçiyordu (1129/1131
# '34, 35, 36, 37, 38 ve 43'), iki farklı önek vardı (815/816 'ek 1, 2, 3, 4' ve 'geçici 4'), madde tarihçesi notu
# ('ile gelen Ek 1 inci madde hükmü olup madde numarası teselsül ettirilmiştir') atıf sayılmıştı; liste hâlinde
# önek dağıtımı ('ek 1, 2, 3') ise hiç görülmüyordu. v2 önekli numaranın hangi kanuna ait olduğunu en yakın önceki
# çapadan ('N sayılı', 'bu Kanun', 'aynı Kanun') bulur; belirsizlikte dokunmaz (projenin değeri kalır).
ORD = r"(?:['’]?\s*(?:inci|ıncı|nci|ncı|üncü|uncu|ncü|ünci))"
_ONEK = re.compile(r"(?<![\wçğıöşüÇĞİÖŞÜ])(ek\s+geçici|ek|geçici|mükerrer)\s*\.?\s*(?:maddesi\s*|madde\s*)?"
                   r"((?:\d+(?:/[A-Za-z])?\s*(?:,|\bve\b|\bile\b)\s*)*)(\d+)(?!\d)", re.I)
# Kanun adı uzun olabilir ('... Kanunda Değişiklik Yapılmasına İlişkin Kanunun'); adı kapatan yalnız tamlayan eki sayılır.
_LAWW = re.compile(r"Kanun(?:u)?(?:nun|un|[’'”]\s?n?un)\b|Kararname(?:nin|[’']nin)\b", re.I)
_NOT = re.compile(r'^\W{0,3}(?:\w+\W+){0,3}?(?:hükmü olup madde numarası|maddeye dönüştürül)', re.I)


def _sahip(t, p, kaynak):
    """t[p] konumundaki madde numarasının ait olduğu kanun numarası; belirsizse None."""
    cap = [(m.start(), m.end(), m.group(1)) for m in re.finditer(r'(?<![\d/])(\d+)\s+say[ıi]l[ıi]', t, re.I)]
    cap += [(m.start(), m.end(), '@bu') for m in re.finditer(r"\b(?:bu|işbu)\s+kanun(?:un|[’']un)\b", t, re.I)]
    cap += [(m.start(), m.end(), '@ayni') for m in re.finditer(r"\baynı\s+kanun(?:un|[’']un)\b", t, re.I)]
    cap += [(m.start(), m.end(), None) for m in re.finditer(r'\bbu\s+maddeyi\s+ihdas', t, re.I)]
    once = sorted(c for c in cap if c[1] <= p)
    if not once:
        ad = list(_LAWW.finditer(t[:p]))
        if not ad:
            return kaynak
        # numarasız ad ('Gelir Vergisi Kanununun mükerrer 116'): adın kendisi döndürülür, çağıran hedef adıyla karşılaştırır
        return '@ad:' + t[max(0, ad[-1].start() - 80):ad[-1].start()] if len(ad) == 1 else None
    s, e, o = once[-1]
    if o == '@ayni':
        onceki = [c for c in once[:-1] if c[2] not in ('@ayni',)]
        o = onceki[-1][2] if onceki else None
    if o == '@bu':
        o, izin = kaynak, 0
    elif once[-1][2] == '@ayni':
        izin = 0
    else:
        izin = 1
    seg = t[e:p]
    if re.search(r'eklen|ihdas', seg, re.I) or len(_LAWW.findall(seg)) > izin:
        return None
    # 'N sayılı Kanuna/kanunlara tabi ... bu maddenin ... ek 5 inci madde': çapa tamlayan ekiyle kapanmıyor ve araya
    # başka bir madde/fıkra anılıyorsa önekli numara kaynak kanunun kendi maddesi olabilir (949, 731) -> belirsiz.
    if izin == 1 and not _LAWW.search(seg) and re.search(r'madde|fıkra', seg, re.I):
        return None
    return o


def _ayni(sahip, hedef_no, hedef_ad):
    if sahip is None:
        return False
    if sahip.startswith('@ad:'):
        son = re.split(r'say[ıi]l[ıi]|[;(]', sahip[4:])[-1]
        ortak = _soz(son) & _soz(hedef_ad)
        return bool(hedef_ad) and len(ortak) >= 2
    return sahip == hedef_no


def ek_tur(alinti, num, hedef_no, kaynak_no, hedef_ad=None):
    """Hedef madde numarasının hedef kanuna ait önekli (ek/geçici/mükerrer/ek geçici) bir atıf olduğu metinden
    tek anlamlı çıkıyorsa öneki döndürür; yoksa ya da belirsizse None."""
    if not alinti or not num or not re.fullmatch(r'\d+(?:/[A-Z])?', num):
        return None
    nn = num.split('/')[0]
    t = alinti
    onekli, kapsam = set(), []
    for m in _ONEK.finditer(t):
        kapsam.append((m.start(), m.end()))
        numaralar = re.findall(r'\d+', m.group(2)) + [m.group(3)]
        if nn not in numaralar:
            continue
        if _NOT.search(t[m.end():m.end() + 60]):
            return None
        if not _ayni(_sahip(t, m.start(), kaynak_no), hedef_no, hedef_ad):
            continue
        onekli.add(re.sub(r'\s+', ' ', m.group(1).lower()))
    if len(onekli) != 1:
        return None
    # aynı numaranın önceksiz hâli ya da aralık içinde geçmesi (hedefe ait) -> belirsiz
    # yalnız madde numarası olarak geçen düz hâl sayılır ('38 ve 43 üncü maddeleri'; '2 nci fıkrası' sayılmaz)
    for m in re.finditer(rf'(?<![\d/.\w]){nn}(?!\d)(?=(?:\s*(?:,|\bve\b|\bile\b|\bila\b|\bilâ\b|-)\s*\d+(?:/[A-Za-z])?)*\s*{ORD}?\s*madde)', t, re.I):
        if any(a <= m.start() < b for a, b in kapsam):
            continue
        if _ayni(_sahip(t, m.start(), kaynak_no), hedef_no, hedef_ad):
            return None
    for m in re.finditer(r'(?<![\d/])(\d+)\s*(?:' + ORD + r')?\s*(?:ila|ilâ|-)\s*(\d+)', t, re.I):
        if int(m.group(1)) < int(nn) < int(m.group(2)) and _ayni(_sahip(t, m.start(), kaynak_no), hedef_no, hedef_ad):
            return None
    return onekli.pop()


ONEK_GOSTERIM = {'ek': ('Ek ', 'ek'), 'geçici': ('Geçici ', 'gecici'), 'mükerrer': ('Mükerrer ', None),
                 'ek geçici': ('Ek Geçici ', None)}


# --- v2: hedef kanunun tertibi atıf metnindeki tarihe / ada göre --------------------------------------------------
# Aynı numaralı eski ve yeni kanun (3201 Emniyet Teşkilat 1937 / 3201 1985; 3670 Milli Piyango 1939 / 3670 1990;
# 1593 Umumi Hıfzıssıhha 1930 / Erişme Kontrollu Karayolları 1972; 1324 Damga Resmi 1928; 6326 Petrol 1954) projenin
# aday kaydında tek numarayla durur; v1 kök dosyanın adını yazıyordu. v2 metindeki 'gg/aa/yyyy tarihli ve N sayılı'
# tarihinden Düstur tertibini çıkarır (27.5.1960 öncesi 3, 25.10.1961 öncesi 4, sonrası 5); çelişirse o tertipteki
# kayda geçer, kayıt yoksa adı boşaltır. Tarih yoksa ve numaranın birden çok kaydı varsa metindeki adla eşleştirir.
TERTIP_DUZELTILEN = []
_TRC = str.maketrans('çğıöşüâîûÇĞİÖŞÜÂÎÛ', 'cgiosuaiuCGIOSUAIU')


def _soz(s):
    s = re.sub(r'[^a-z0-9 ]', ' ', (s or '').translate(_TRC).lower())
    return {w[:6] for w in s.split() if len(w) > 3 and w not in (
        'kanunu', 'kanun', 'kanunun', 'hakkinda', 'ilgili', 'dair', 'sayili', 'tarihli', 'kararname', 'hukmunde')}


def _tum_kayit(no):
    return [(t, a) for t, a in KANUN.get(no, [])] + [(t, a) for t, a in MULGA.get(no, []) if (t, a) not in KANUN.get(no, [])]


def tertip_metinden(hno, hter, had, metin):
    if not hno or not metin or not re.fullmatch(r'\d+', hno):
        return hter, had, None
    m = re.search(rf'(\d{{1,2}})[./](\d{{1,2}})[./](\d{{4}})\s+tarih\w*\s*(?:ve\s+)?{hno}\s+say[ıi]l[ıi]', metin, re.I)
    if m:
        g, a, y = int(m.group(1)), int(m.group(2)), int(m.group(3))
        bek = '3' if (y, a, g) < (1960, 5, 27) else '4' if (y, a, g) < (1961, 10, 25) else '5'
        if hter == bek:
            return hter, had, None
        uygun = [(t, a_) for t, a_ in _tum_kayit(hno) if t == bek]
        if uygun:
            return uygun[0][0], uygun[0][1], f'tarih {m.group(0)[:10]} -> tertip {bek}'
        return bek, None, f'tarih {m.group(0)[:10]} -> tertip {bek}, ad bilinmiyor'
    kayit = _tum_kayit(hno)
    if len({t for t, _ in kayit}) > 1:
        n = re.search(rf'(?<!\d){hno} say[ıi]l[ıi] ((?:(?!say[ıi]l[ıi])[^,;()])*?)(?:Kanun|Kararname)', metin, re.I)
        if n and _soz(n.group(1)):
            es = [(t, a_) for t, a_ in kayit if _soz(n.group(1)) & _soz(a_)]
            if len({t for t, _ in es}) == 1 and es[0][0] != hter:
                return es[0][0], es[0][1], f'ad "{n.group(1).strip()[:40]}" -> tertip {es[0][0]}'
    return hter, had, None



HAT_ONCESI = {
    1: [('3713', '20', '1', None, '5271', '250', None, None)],
    2: [('5271', '85', '1', None, '5271', '250', '1', None)],
    3: [('2803', 'EK 5', None, None, '5271', '250', '1', '(a),(b),(c)')],
    4: [('5271', '331', '3', None, '3005', None, None, None)],
    5: [('5271', m, f, 'c', '4389', '22', '3-4', None) for m, f in (('100', '3'), ('128', '2'), ('133', '4'), ('135', '8'), ('248', '2'))],
    6: [('5271', m, f, 'd', '4926', None, None, None) for m, f in (('100', '3'), ('128', '2'), ('133', '4'), ('135', '8'), ('248', '2'))]
       + [('3713', '4', None, 'ç', '4926', None, None, None)],
    7: [('3628', '17', None, None, '4389', None, None, None)],
    8: [('6136', '16', None, None, '1918', None, None, None)],
    9: [('4483', '2', 'son', None, '765', '243', None, None), ('4483', '2', 'son', None, '765', '245', None, None),
        ('4483', '2', 'son', None, '1412', '154', '4', None)],
    10: [('2559', '14', None, None, '765', '546', None, None)],
    11: [('5651', '5', '2', None, '5651', '9', None, None), ('5651', 'EK 4', '9', None, '5651', '9', None, None),
         ('5395', '41/G', None, None, '5651', '9', None, None)],
    12: [('5549', '27', '1', None, '5549', '19', None, None), ('5549', '27', '1', None, '5549', '20', None, None)],
    13: [('5846', '67', '3', None, '5846', '39', None, None)],
    14: [('2911', '23', None, 'k', '2911', '21', None, None)],
    15: [('5846', '7', None, None, '5680', '3', None, None), ('5846', '36', None, None, '5680', '14', None, None),
         ('5846', '83', None, None, '5680', '15', None, None)],
    16: [(None, '3', None, None, '2253', None, None, None)],
    17: [('2004', '311', '1', None, '765', '522', None, None)],
    18: [('2918', '83', '1', None, '765', '565', None, None)],
    19: [('2004', '50', 'son', None, '1086', '25', None, None)],
    20: [('6362', '30', '4', None, '6102', '428', None, None)],
    21: [('6362', '86', None, None, '6102', '341', None, None)],
    22: [('5411', '78', None, None, '5411', '72', None, None)],
    23: [('6831', '106', None, None, '6831', '73', None, None)],
    24: [('6831', '69', None, None, '6831', '71', None, None)],
    25: [('657', '147', None, 'Ç', '657', '123', None, None), ('657', '233', None, None, '657', '136', None, None)],
    26: [('4857', '55', '1', 'k', '4857', '65', None, None)],
    27: [('2820', '48', None, None, '2820', '38', None, None), ('2820', '51', None, None, '2820', '38', None, None)],
    28: [('1136', '121', '11', None, '1136', '31', None, None)],
    29: [('2863', '54', None, None, '2863', '53', None, None)],
}


ONEK_GOSTERIM_ORTAK = {'ek': 'ek', 'geçici': 'gecici', 'mükerrer': 'mukerrer', 'ek geçici': 'ek_gecici'}


# --- Külliyattan madde metni -----------------------------------------------------------------------------------
_PARSE_HEAD = None
_DOSYA_ONBELLEK = {}


def _head():
    global _PARSE_HEAD
    if _PARSE_HEAD is None:
        import parse  # scripts/parse.py: projenin madde başlığı düzenli ifadesi
        _PARSE_HEAD = parse.HEAD
    return _PARSE_HEAD


def dosya_maddeleri(yol):
    """Bir külliyat dosyasının maddeleri: {proje madde anahtarı: ham gövde}. parse.parse ile aynı kural (ilk başlık
    kazanır), ancak dosya yolu doğrudan verilir."""
    if yol in _DOSYA_ONBELLEK:
        return _DOSYA_ONBELLEK[yol]
    t = open(yol, encoding='utf-8', errors='ignore').read()
    ms = list(_head().finditer(t))
    arts = {}
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(t)
        pre = (m.group(1) or '').strip().upper()
        num = re.sub(r'\s', '', m.group(2))
        arts.setdefault((pre + ' ' if pre else '') + num, t[m.end():end])
    _DOSYA_ONBELLEK[yol] = arts
    return arts


def proje_anahtarlari(h):
    """Ortak hüküm yolu -> projenin ayrıştırıcı anahtar adayları ('14/A', 'EK 3', 'GEÇİCİ 2', 'GEÇICI 2')."""
    if not h or h.numara is None or h.numarasiz:
        return []
    n = h.numara + (f'/{h.harf}' if h.harf else '')
    return {'madde': [n], 'ek': [f'EK {n}'], 'gecici': [f'GEÇİCİ {n}', f'GEÇICI {n}']}.get(h.madde_tur, [])


def aday_dosyalar(k):
    """Hedef kimliği için metin aranacak külliyat dosyaları (öncelik sırasıyla)."""
    if not k or not k.no:
        return []
    y = []
    if k.tur in ('kanun', 'anayasa'):
        if k.tertip == '3' and os.path.exists(os.path.join(CORPUS, f'{k.no}t3.txt')):
            y.append(os.path.join(CORPUS, f'{k.no}t3.txt'))
        y.append(os.path.join(CORPUS, f'{k.no}.txt'))
        y.append(os.path.join(CORPUS, 'mulga', f'{k.no}.txt'))
        y.append(os.path.join(CORPUS, 'kaldiran', f'{k.no}.txt'))
    if k.tur == 'khk':
        y += [os.path.join(CORPUS, 'khk', f'{k.no}.txt'), os.path.join(CORPUS, 'mulga', f'{k.no}.txt')]
    return [p for p in y if os.path.exists(p) and os.path.getsize(p) > 1500]


def madde_metni(k, h):
    """(metin, dosya, anahtar, kesildi) ya da (None, ...). Metin: projenin ayrıştırıcısının gördüğü gövde (2709 için
    scan.anayasa_govde, diğerleri için scan.clean: ilk '\\xa0'e kadar), boşluklar tekleştirilmiş."""
    import scan
    for yol in aday_dosyalar(k):
        arts = dosya_maddeleri(yol)
        for a in proje_anahtarlari(h):
            if a in arts:
                g = arts[a]
                g = scan.anayasa_govde(g) if k.no == om.ANAYASA_NO else scan.clean(g)
                g = re.sub(r'\s+', ' ', g).strip()
                kes = len(g) > METIN_SINIRI
                return (g[:METIN_SINIRI] if kes else g), os.path.relpath(yol, KOK), a, kes
    return None, None, None, False


# --- Kaldırma / iptal şerhi ---------------------------------------------------------------------------------------
_SERH = re.compile(r'\(\s*(Mülga|İptal)\s*:?\s*((?:[^()]|\([^()]*\))*)\)', re.I)
_TARIH = re.compile(r'(\d{1,2})\s*[./]\s*(\d{1,2})\s*[./]\s*(\d{4})')


def mulga_eden_ayristir(s):
    """'6495/102' -> {'tur':'kanun','no':'6495','madde':'102'}; 'KHK-703/123' ya da 'KHK 703/123' -> khk;
    'AYM E.2011/1 K.2012/2' -> aym; ayrıştırılamazsa None."""
    if not s:
        return None
    m = re.match(r'\s*AYM\s+E\.?\s*(\d{4}/\d+)\s*,?\s*K\.?\s*(\d{4}/\d+)', s)
    if m:
        return {'tur': 'aym', 'esas': m.group(1), 'karar': m.group(2)}
    m = re.match(r'\s*(KHK)?[\s-]*(\d+)\s*(?:/\s*|\s+m\.\s*)([\w/]+)', s)
    if m:
        return {'tur': 'khk' if m.group(1) else 'kanun', 'no': m.group(2), 'madde': m.group(3)}
    m = re.match(r'\s*(KHK)?[\s-]*(\d+)\s*$', s)
    if m:
        return {'tur': 'khk' if m.group(1) else 'kanun', 'no': m.group(2), 'madde': None}
    return None


def kaldirma_bilgisi(alinti_mulga, mulga_eden, alan):
    """Şerhten kaldırma bilgisi. Tarih yalnız şerhte yazıyorsa doldurulur; şerhteki tarih değiştiren düzenlemenin
    kabul tarihidir (AYM'de karar tarihi), yürürlük tarihi değildir."""
    d = {'kaldiran_duzenleme': mulga_eden or None, 'kaldiran_ayrisik': mulga_eden_ayristir(mulga_eden),
         'kaldirma_turu': None, 'kaldirma_tarihi': None, 'tarih_turu': None, 'serh': None, 'kaynak_alan': None}
    if not alinti_mulga:
        return d
    serhler = list(_SERH.finditer(alinti_mulga))
    if not serhler:
        return d
    sec = serhler[0]
    ay = d['kaldiran_ayrisik'] or {}
    for s in serhler:  # mulga_eden ile aynı düzenlemeyi anan şerh öncelikli
        if ay.get('no') and re.search(rf'(?<!\d){ay["no"]}\s*/', s.group(2)):
            sec = s
            break
    tur = 'mulga' if sec.group(1).lower().startswith('m') else 'iptal'
    t = _TARIH.search(sec.group(2))
    d.update(kaldirma_turu=tur, serh=re.sub(r'\s+', ' ', sec.group(0))[:400], kaynak_alan=alan)
    if t:
        d['kaldirma_tarihi'] = f'{int(t.group(3)):04d}-{int(t.group(2)):02d}-{int(t.group(1)):02d}'
        d['tarih_turu'] = ('AYM karar tarihi (şerhteki)' if tur == 'iptal'
                           else 'şerhteki tarih: kaldıran düzenlemenin tarihi (kanunda kabul, KHK\'de karar tarihi; yürürlük tarihi değildir)')
    if tur == 'iptal':
        e = re.search(r'E\.?\s*:?\s*(\d{4}/\d+)', sec.group(2))
        k = re.search(r'K\.?\s*:?\s*(\d{4}/\d+)', sec.group(2))
        d['aym_karari'] = {'esas': e.group(1) if e else None, 'karar': k.group(1) if k else None}
    return d


# --- Yollama ve karşılık hüküm ----------------------------------------------------------------------------------------
_KARSILIK = re.compile(r'((?:\d+\s+sayılı[^.;]{0,120}?|bu\s+Kanunun\s+)(\d+(?:/[A-ZÇĞİÖŞÜ])?)\s*'
                       r"(?:['’]?\s*(?:inci|ıncı|nci|ncı|üncü|uncu|ncü|ncu))?\s+maddes\w*\s+yapılmış\s+sayılır)", re.I)


def yeni_karsilik(yollama_alinti):
    """Yollama hükmü kaldırılan hükme karşılık gelen maddeyi ADIYLA anıyorsa (ör. '... bu Kanunun 5 inci maddesine
    yapılmış sayılır') o ifade döner; genel yollama ('ilgili hükümlerine') ya da tahmin için None."""
    if not yollama_alinti:
        return None
    m = _KARSILIK.search(yollama_alinti)
    if not m:
        return None
    return {'ifade': m.group(1), 'kaynak_alan': 'yollama.alinti', 'not': 'yalnız yollama metninde açıkça geçen madde'}


# --- Proje verisi ------------------------------------------------------------------------------------------------
def veri_surumu():
    man = os.path.join(R, 'korpus_manifest.json')
    m = json.load(open(man, encoding='utf-8')) if os.path.exists(man) else {}
    return {'proje': PROJE, 'git_commit': om.git_commit(KOK),
            'korpus_manifest_ozet_sha256': m.get('ozet_sha256'), 'korpus_veri_tarihi': m.get('veri_tarihi'),
            'korpus_dosya_sayisi': m.get('dosya_sayisi'),
            'korpus_yerel_mevcut': os.path.isdir(CORPUS),
            'not': 'git_commit HEAD değeridir; çalışma ağacında commit edilmemiş değişiklik olabilir.'}


def mulga_kanun_mu(k):
    """Hedef kanun yürürlükteki kanun listesinde (corpus/_kanunlar.json) bu tertiple yoksa ve mülga listesinde varsa
    True."""
    if k.tur != 'kanun':
        return False
    if k.no not in KANUN:
        return k.no in MULGA
    return bool(k.tertip) and k.tertip not in {t for t, _ in KANUN[k.no]} and k.tertip in {t for t, _ in MULGA.get(k.no, [])}


def listede_yok(k):
    """Numara ve tertip ne yürürlükteki ne mülga kanun listesinde var (ör. 6326 tertip 3 Petrol Kanunu, 1111 tertip 3).
    Böyle bir kimlik için MevzuatTur=1 adresi kurulamaz; doğru tür bilinmediği için adres oluşturulmaz."""
    if k.tur != 'kanun' or not k.no or not k.tertip:
        return False
    return (k.tertip not in {t for t, _ in KANUN.get(k.no, [])}
            and k.tertip not in {t for t, _ in MULGA.get(k.no, [])} and not (k.no not in KANUN and k.no in MULGA))


def hukum_sozluk(k, h, ad, madde_proje, metin=False):
    d = {'tur': k.tur, 'no': k.no, 'tertip': k.tertip, 'ad': ad,
         'madde': h.gosterim() if h else None, 'madde_tur': h.madde_tur if h else None,
         'numara': h.numara if h else None, 'harf': h.harf if h else None,
         'fikra': h.fikra if h else None, 'bent': h.bent if h else None,
         'madde_proje_degeri': madde_proje,
         'resmi_baglanti': None if listede_yok(k) else om.resmi_baglanti(k, mulga_kanun=mulga_kanun_mu(k)),
         'resmi_baglanti_notu': None}
    if listede_yok(k):
        d['resmi_baglanti_notu'] = ('bu numara ve tertip ne yürürlükteki ne mülga kanun listesinde var '
                                    '(corpus/_kanunlar.json, _mulga.json); adres oluşturulmadı')
    elif d['resmi_baglanti'] and mulga_kanun_mu(k):
        d['resmi_baglanti_notu'] = 'mülga kanun adresi (MevzuatTur=5) kurala göre oluşturuldu; erişilerek doğrulanmadı'
    elif d['resmi_baglanti'] is None:
        d['resmi_baglanti_notu'] = 'tertip ya da tür bilinmediği için adres oluşturulmadı'
    if metin:
        mt, dos, an, kes = madde_metni(k, h) if (h and h.numara) else (None, None, None, False)
        d.update(metin=mt, metin_dosyasi=dos, metin_anahtari=an, metin_kesildi=kes)
        if mt is None:
            d['metin_notu'] = ('kanun düzeyinde atıf (madde yok)' if not (h and h.numara)
                               else 'külliyatta bu madde başlığı bulunamadı' if aday_dosyalar(k)
                               else 'hedef metni yerel külliyatta yok')
    return d


def anahtarlar(kk, km, hk, hm):
    return {d: {('tertipli' if t else 'tertipsiz'): om.anahtar_metni(om.atif_anahtari(kk, km, hk, hm, d, t))
                for t in (False, True)} for d in om.DUZEYLER}


def lean_not(hk, kume, khk):
    if khk and kume == 'kabul':
        return f'Hedef KHK; Lean üretiminde kanun gibi modellendi (t_{hk.no}, "N sayılı Kanun" yorumuyla).'
    return None


def tarama_kaydi(kume, x, adaylar, kararlar, liste_adi, aym_ok, aym_den, yollama_tar, VS):
    i = x['id']
    a = adaylar[i]
    r = kararlar.get(i, {})
    duz = []
    kk_ham = a['kaynak_kanun']
    ktur = kanun_turu(kk_ham)
    kter, kad = kanun_bilgi(kk_ham, ktur)
    kk = om.kimlik(ktur, kk_ham, kter)
    km = om.madde_ayristir(a['kaynak_madde'])
    if str(a['kaynak_madde']).upper().startswith('GEÇICI'):
        duz.append("kaynak madde anahtarı 'GEÇICI' (noktasız I) 'Geçici' olarak okundu")
    htur_p = a.get('hedef_tur')
    hk_ham = a['hedef_kanun']
    htur = kanun_turu(hk_ham, htur_p)
    hter, had = kanun_bilgi(hk_ham, htur)
    if htur_p == 'khk':
        had = a.get('hedef_ad')
    if 'yanlış çözülmüş' in (x.get('teorem_yok_nedeni') or ''):
        hter, had = None, None
        duz.append('proje hedefi yanlış çözülmüş saydığı için hedef tertip ve ad boşaltıldı')
    if kume == 'kabul' and x.get('alinti_atif'):
        alinti, alinti_kay = x['alinti_atif'], 'dogrulanan.kabul.alinti_atif'
    elif r.get('alinti_atif'):
        alinti, alinti_kay = r['alinti_atif'], 'dogrulama/cikti.alinti_atif'
    else:
        alinti, alinti_kay = a.get('baglam'), 'aday.baglam (tarama penceresi; tam cümle değil)'
    alinti_n = re.sub(r'\s+', ' ', alinti).strip() if alinti else None
    khk = False
    if htur == 'kanun' and khk_mi(hk_ham, alinti_n):
        khk = True
        htur, hter = 'khk', None
        had = next((a_ for t, a_ in MULGA.get(hk_ham, []) if 'KARARNAME' in a_.upper()), None)
        duz.append('atıf metni hedefi açıkça KHK diye andığı için hedef türü khk yapıldı (proje: kanun)')
    elif htur_p == 'khk':
        khk = True
    if htur == 'kanun':
        hter2, had2, gerekce = tertip_metinden(gorunur_no(hk_ham), hter, had, alinti_n)
        if gerekce:
            duz.append(f'hedef tertip/ad atıf metninden: {gerekce}')
            hter, had = hter2, had2
    hk = om.kimlik(htur, hk_ham, hter)
    hm_ham = x['hedef_madde'] if kume == 'kabul' else a['hedef_madde']
    liste = hm_ham if isinstance(hm_ham, list) else [hm_ham]
    if not liste:
        liste = [None]
    atiflar = []
    for j, hraw in enumerate(liste):
        hm = om.madde_ayristir(hraw)
        if hm.madde_tur == 'madde' and hraw is not None:
            e = ek_tur(alinti_n, str(hraw), gorunur_no(hk_ham), gorunur_no(kk_ham), had)
            if e:
                hm = om.HukumYolu(ONEK_GOSTERIM_ORTAK[e], hm.numara, hm.harf, hm.fikra, hm.bent, ham=hm.ham,
                                  not_=f'önek atıf metninden ({e}); proje değeri {hraw}')
                duz.append(f'hedef madde {hraw}: atıf metninde hedef kanuna ait "{e}" öneki görüldü -> {hm.gosterim()}')
        atiflar.append({
            'alt_kimlik': f'ML-A{i}' + (f'#{j}' if len(liste) > 1 else ''),
            'kaynak': hukum_sozluk(kk, km, kad, a['kaynak_madde']),
            'hedef': hukum_sozluk(hk, hm, had, hraw, metin=True),
            'eslesme_anahtarlari': anahtarlar(kk, km, hk, hm),
        })
    if kume == 'kabul':
        alinti_mulga, mulga_eden, kald_alan = x.get('alinti_mulga'), x.get('mulga_eden'), 'dogrulanan.kabul.alinti_mulga'
        yollama = x.get('yollama')
    else:
        alinti_mulga, mulga_eden, kald_alan = r.get('alinti_mulga'), r.get('mulga_eden'), 'dogrulama/cikti.alinti_mulga'
        yollama = r.get('yollama')
    yt = yollama_tar.get(str(i))
    aym = None
    if ('tarama', i) in aym_ok or ('tarama', i) in aym_den:
        aym = {'okuma': aym_ok.get(('tarama', i)), 'denetim_sinyali': aym_den.get(('tarama', i))}
    if kume == 'kabul':
        lean = {'durum': 'teorem' if x.get('teorem') else 'teorem_yok', 'teorem': x.get('teorem'),
                'sonuc': x.get('sonuc'), 'desig': x.get('desig'), 'teorem_yok_nedeni': x.get('teorem_yok_nedeni'),
                'not': lean_not(hk, kume, khk)}
    else:
        lean = {'durum': 'teorem_yok', 'teorem': None, 'sonuc': None, 'desig': None,
                'teorem_yok_nedeni': f"aday reddedildi ({x.get('karar')}); Lean'e yalnız kabul edilen kayıtlar girer",
                'not': None}
    return {
        'kimlik': f'ML-A{i}', 'kume': 'tarama', 'durum': kume, 'karar': x.get('karar'),
        'kategori': f"tarama:{x.get('karar')}",
        'aday': {'id': i, 'liste': liste_adi, 'tur': a['tur'], 'atif_bicimi': a.get('atif_biçimi'),
                 'etiketler': a.get('etiketler'), 'baglam': a.get('baglam')},
        'atiflar': atiflar,
        'hedef_khk': khk,
        'alinti_atif': alinti_n, 'alinti_atif_kaynagi': alinti_kay if alinti_n else None,
        'alinti_mulga': alinti_mulga, 'alinti_mulga_kanun': x.get('alinti_mulga_kanun') if kume == 'kabul' else None,
        'atif_olusturma_tarihi': None,
        'atif_olusturma_tarihi_notu': 'bilinmiyor: proje atfı yapan hükmün yürürlüğe giriş tarihini çıkarmaz',
        'kaldirma': kaldirma_bilgisi(alinti_mulga, mulga_eden, kald_alan),
        'yollama': yollama, 'yollama_taramasi': yt,
        'yeni_karsilik_hukum': yeni_karsilik((yollama or {}).get('alinti')),
        'aym': aym,
        'lean': lean,
        'dil_modeli_okumasi': {'karar': x.get('karar'), 'neden': x.get('neden') or r.get('neden'),
                               'not': 'dil modeli ajanının okuması; insan doğrulaması değildir'},
        'insan_dogrulama': {'durum': 'incelenmedi'},
        'duzeltmeler': duz,
        'kaynak_proje': PROJE, 'veri_surumu': VS,
    }


def hat_oncesi_kaydi(b, aym_ok, aym_den, teoremler, VS):
    satirlar = HAT_ONCESI[b['no']]
    atiflar = []
    for j, (kn, kmd, kf, kb, hn, hmd, hf, hb) in enumerate(satirlar):
        ktur = 'yonetmelik' if kn is None else kanun_turu(kn)
        kter, kad = kanun_bilgi(kn, ktur) if kn else (None, 'Yakalama, Gözaltına Alma ve İfade Alma Yönetmeliği')
        htur = kanun_turu(hn)
        hter, had = kanun_bilgi(hn, htur)
        kk, hk = om.kimlik(ktur, kn, kter), om.kimlik(htur, hn, hter)
        km, hm = om.madde_ayristir(kmd, kf, kb), om.madde_ayristir(hmd, hf, hb)
        atiflar.append({
            'alt_kimlik': f"ML-H{b['no']}" + (f'#{j}' if len(satirlar) > 1 else ''),
            'kaynak': hukum_sozluk(kk, km, kad, kmd),
            'hedef': hukum_sozluk(hk, hm, had, hmd, metin=True),
            'eslesme_anahtarlari': anahtarlar(kk, km, hk, hm),
        })
    no = b['no']
    aym = None
    if ('hat_oncesi', no) in aym_ok or ('hat_oncesi', no) in aym_den or b.get('belirsiz_nedeni'):
        aym = {'okuma': aym_ok.get(('hat_oncesi', no)), 'denetim_sinyali': aym_den.get(('hat_oncesi', no)),
               'belirsiz_nedeni': b.get('belirsiz_nedeni')}
    tl = [t for t in teoremler if t.get('bulgu') == no]
    return {
        'kimlik': f'ML-H{no}', 'kume': 'hat_oncesi', 'durum': b.get('durum'), 'karar': b.get('durum'),
        'kategori': f"hat_oncesi:{b.get('durum')}",
        'aday': None,
        'hat_oncesi': {'oncelik': b.get('oncelik'), 'tur': b.get('tur'), 'atif_yapan': b.get('atif_yapan'),
                       'atif_yapilan': b.get('atif_yapilan'), 'tespit': b.get('tespit'), 'kaynaklar': b.get('kaynaklar'),
                       'ayristirma_notu': ('kaynak/hedef serbest metinden elle çıkarılmış tablodan (HAT_ONCESI) gelir; '
                                           'bulgu 15 ve 25 eşleşmesi duyarlilik.py/gen_lean.py listelerinden')},
        'atiflar': atiflar,
        'hedef_khk': False,
        'alinti_atif': None, 'alinti_atif_kaynagi': None,
        'alinti_mulga': None, 'alinti_mulga_kanun': None,
        'atif_olusturma_tarihi': None,
        'atif_olusturma_tarihi_notu': 'bilinmiyor: hat öncesi kayıtlarda atıf cümlesi ve tarihi tutulmamış',
        'kaldirma': kaldirma_bilgisi(None, None, None),
        'yollama': b.get('yollama'), 'yollama_taramasi': None,
        'yeni_karsilik_hukum': None,
        'aym': aym,
        'lean': {'durum': 'teorem' if b.get('lean_teoremleri') else 'teorem_yok',
                 'teoremler': b.get('lean_teoremleri'), 'lean_ile_kanitli': b.get('lean_ile_kanitli'),
                 'teoremler_json': [{k: t.get(k) for k in ('teorem', 'kanun', 'madde', 'sonuc')} for t in tl],
                 'teorem_yok_nedeni': None if b.get('lean_teoremleri') else 'hat öncesi bulgunun Lean teoremi yok',
                 'not': None},
        'dil_modeli_okumasi': None,
        'insan_dogrulama': {'durum': 'incelenmedi'},
        'duzeltmeler': [],
        'kaynak_proje': PROJE, 'veri_surumu': VS,
    }


def uret():
    VS = veri_surumu()
    dog = yukle('results', 'dogrulanan.json')
    adaylar, liste_adi = {}, {}
    for ad, kisa in (('adaylar_tum.json', 'v1'), ('adaylar_v2.json', 'v2'), ('adaylar_v3.json', 'v3')):
        for x in yukle('results', ad)['aday']:
            adaylar[x['id']] = x
            liste_adi[x['id']] = kisa
    kararlar = {}
    for f in sorted(glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json'))):
        for r in json.load(open(f, encoding='utf-8')):
            kararlar[r['id']] = r
    aym_ok, aym_den = {}, {}
    p = os.path.join(R, 'aym_iptal_okuma.json')
    if os.path.exists(p):
        for x in json.load(open(p, encoding='utf-8'))['kayitlar']:
            aym_ok[(x['kume'], x['id'])] = {k: x.get(k) for k in ('karar', 'iptal_edilen', 'gerekce', 'dosya_satir')}
            if x.get('ikinci_okuma'):
                aym_ok[(x['kume'], x['id'])]['ikinci_okuma_karari'] = x['ikinci_okuma'].get('karar')
    p = os.path.join(R, 'aym_iptal_denetimi.json')
    if os.path.exists(p):
        for x in json.load(open(p, encoding='utf-8'))['kayitlar']:
            aym_den[(x['kume'], x['id'])] = {'sinyaller': x.get('sinyaller'), 'A_madde': x.get('A_madde')}
    yollama_tar = yukle('results', 'yollama_taramasi.json')
    kayitlar = []
    for kume in ('kabul', 'reddedilen'):
        for x in dog[kume]:
            kayitlar.append(tarama_kaydi(kume, x, adaylar, kararlar, liste_adi[x['id']], aym_ok, aym_den,
                                         yollama_tar, VS))
    bulgular = yukle('results', 'bulgular.json')
    assert {b['no'] for b in bulgular} == set(HAT_ONCESI), 'hat öncesi tablo bulgular.json ile uyuşmuyor'
    teoremler = yukle('results', 'teoremler.json')
    for b in bulgular:
        kayitlar.append(hat_oncesi_kaydi(b, aym_ok, aym_den, teoremler, VS))
    kayitlar.sort(key=lambda k: (k['kume'] != 'tarama', int(re.sub(r'\D', '', k['kimlik']))))
    return VS, kayitlar


def ozet(kayitlar):
    at = [a for k in kayitlar for a in k['atiflar']]
    return {
        'kayit': len(kayitlar),
        'kume_durum_karar': dict(Counter(f"{k['kume']}:{k['durum']}:{k['karar']}" for k in kayitlar)),
        'atif': len(at),
        'hedef_tur': dict(Counter(a['hedef']['tur'] for a in at)),
        'hedef_madde_tur': dict(Counter(a['hedef']['madde_tur'] for a in at)),
        'hedef_khk_kayit': sorted((k['kimlik'] for k in kayitlar if k['hedef_khk']), key=lambda s: int(s[4:])),
        'hedef_metni_dolu': sum(1 for a in at if a['hedef'].get('metin')),
        'hedef_metni_null': sum(1 for a in at if not a['hedef'].get('metin')),
        'kaldirma_tarihi_dolu': sum(1 for k in kayitlar if k['kaldirma']['kaldirma_tarihi']),
        'yeni_karsilik_hukum_dolu': sum(1 for k in kayitlar if k['yeni_karsilik_hukum']),
        'lean_teoremli': sum(1 for k in kayitlar if k['lean']['durum'] == 'teorem'),
        'insan_dogrulama': dict(Counter(k['insan_dogrulama']['durum'] for k in kayitlar)),
        'duzeltme_yapilan_kayit': sum(1 for k in kayitlar if k['duzeltmeler']),
    }


def main(argv):
    out = os.path.abspath(argv[1]) if len(argv) > 1 else VARSAYILAN_CIKTI
    VS, kayitlar = uret()
    belge = {
        'aciklama': ('MevzuatLean bütün kayıtları ortak veri modelinde. Kimlik: ML-A<aday id> (tarama), ML-H<no> '
                     '(hat öncesi). dil_modeli_okumasi insan doğrulaması değildir; insan_dogrulama.durum bütün '
                     'kayıtlarda incelenmedi. Eşleştirme anahtarı tanımları scripts/ortak_model.py içindedir.'),
        'uretim': 'scripts/birlesik_veri.py',
        'veri_surumu': VS,
        'ozet': ozet(kayitlar),
        'kayitlar': kayitlar,
    }
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, 'w', encoding='utf-8') as f:
        json.dump(belge, f, ensure_ascii=False, indent=1)
    print(json.dumps(belge['ozet'], ensure_ascii=False, indent=1))
    print('->', out)


if __name__ == '__main__':
    main(sys.argv)
