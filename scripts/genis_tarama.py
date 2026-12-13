#!/usr/bin/env python3
"""Genişletilmiş külliyat taraması: kanun dışındaki norm türlerinden (KHK, Cumhurbaşkanlığı kararnamesi ve yönetmeliği,
Bakanlar Kurulu yönetmeliği, tüzük, kurum yönetmeliği) kanunlara ve birbirlerine yapılan madde atıflarını çıkarır;
hedefi mülga madde, olmayan madde ya da bütünüyle mülga kanun/belge olan ADAYLARI üretir.

Girdi (salt okunur):
  kulliyat_genis/<TUR>/<no>_<tertip>.txt ve _liste.json   (scripts/kaynak_indir.py indirir; ortam değişkeni KULLIYAT_GENIS)
  results/kaynak_kaydi/<TUR>.json                         (kaynak kaydı: durum, sha256, erişim zamanı)
  corpus/<no>.txt, corpus/_kanunlar.json, corpus/_mulga.json (kanun külliyatı, 10-11 Aralık 2026 görüntüsü)
  results/okunamayan_kanunlar.json, results/cakisan_numaralar.json

Çıktı (yalnız results/genis/):
  adaylar.json          DOĞRULANMAMIŞ adaylar (hiçbiri okunmadı; insan doğrulaması "incelenmedi")
  ozet.json             tür başına kapsam (listede, indirilen, boş/hata, ayrıştırılan), çıkarılan atıf, aday sayıları
  ayristirilamayan.json madde başlığı bulunamayan belgeler ve indirme sorunlu belgeler (ör. 404 sayfası)
  hedef_bilinmiyor.json hedefi çözülemeyen atıflar (külliyatta da mülga listesinde de yok, metin yok vb.); bunlar
                        hiçbir zaman mülga ya da "madde yok" sayılmaz

Yöntem (tarama_v2.py ile aynı ilke: aday üret, süzgeç etiketlerini yaz, eleme politikasını ayrı uygula):
- Ayrıştırma: "MADDE 5 –", "Madde\\n5 –", "EK MADDE 3 –", "GEÇİCİ MADDE 1 –", "Mükerrer Madde 18 –", "14/A", Türkçe
  harfli ekler ("41/İ") ve farklı tire karakterleri (‐ – — ‒ −). Başlık bulunamazsa yedek kalıplar ("Madde\\n1" tire
  olmadan; "14 – …"; "2.") yalnız numaralar düzenli artıyorsa kabul edilir; bu belgelerden gelen adaylar
  `yedek_ayristirma` etiketi alır.
- Atıf: scan.REF'ten farklı olarak "ek", "geçici", "mükerrer" önekleri korunur ("ek 43 üncü madde" -> "EK 43").
- Hedef türü, son "N sayılı" ifadesinden sonra gelen ilk belge adından belirlenir: Kanun Hükmünde Kararname, Cumhurbaşkanlığı
  Kararnamesi, Cumhurbaşkanı Kararı (-> CB yönetmeliği listesi), Bakanlar Kurulu Kararı (-> tüzük/yönetmelik listesi),
  Resmî Gazete sayısı (-> Resmî Gazete sayısı ve adla tek eşleşme), Kanun. "29072 sayılı Resmî Gazete" bir kanun
  numarası sayılmaz.
- Mülga kümeleri türe göre ayrılır: Bedesten MULGA listesi (`corpus/_mulga.json`) adındaki türe göre kanun / KHK /
  Cumhurbaşkanlığı kararnamesi olarak bölünür (tarama_v2 bütün numaraları kanun sayıyordu). Kanunlar için ayrıca
  scan.MULGA_LAW ve külliyattaki "... yürürlükten kaldırılmıştır" cümleleri (tarama_v2.mulga_kanunlar kalıbı; N'den
  sonra "Kanunun … maddesi" gelen cümleler kanıt sayılmaz: N ya kaldıran kanundur ya da yalnız maddeleri kaldırılmıştır).
  Her mülga adayında dayanak `mulga_dayanagi` alanında, kaldırma cümlesi `mulga_kaniti` alanında yazılıdır.
- Yürürlükteki liste: Bedesten tür listeleri (`_liste.json`, `corpus/_kanunlar.json`).

Kullanım:
  python3 scripts/genis_tarama.py                 (bütün türler, o an mevcut belgelerle)
  python3 scripts/genis_tarama.py KHK TUZUK       (yalnız bu türler kaynak olarak taranır; hedef listeleri hep yüklenir)
"""
import argparse
import datetime as dt
import glob
import hashlib
import json
import os
import re
import sys
from collections import Counter, defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import scan  # noqa: E402
import tarama_v2  # noqa: E402  (yalnız etiketleme ve süzgeç tanımları; main() çağrılmaz)

GENIS = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))
KAYIT = os.path.join(ROOT, 'results', 'kaynak_kaydi')
CORPUS = os.path.join(ROOT, 'corpus')
CIKTI = os.path.join(ROOT, 'results', 'genis')

TURLER = ['KHK', 'CB_KARARNAME', 'CB_YONETMELIK', 'YONETMELIK', 'TUZUK', 'KKY']
HEDEF_TUR = {'KANUN': 'kanun', 'KHK': 'khk', 'CB_KARARNAME': 'cb_kararname', 'CB_YONETMELIK': 'cb_yonetmelik',
             'YONETMELIK': 'yonetmelik', 'TUZUK': 'tuzuk', 'KKY': 'kky'}
TUR_HEDEF = {v: k for k, v in HEDEF_TUR.items()}
SAYFA_YOK = '404 - Sayfa Bulunamad'

# ---------------------------------------------------------------- ayrıştırma

TIRE = '-–—‒−‐'
_ON = r'(?:(?:EK|[Ee]k)\s+(?:GEÇİCİ|GEÇICI|[Gg]eçici)|GEÇİCİ|GEÇICI|[Gg]eçici|[Ee][Kk]|MÜKERRER|[Mm]ükerrer)'  # "Ek Geçici Madde 12"
HEAD = re.compile(r'(?m)^\s*(' + _ON + r'\s+)?[Mm][Aa][Dd][Dd][Ee]\s+(\d+(?:\s*/\s*[A-ZÇĞİÖŞÜ])?)\s*\.?\s*[' + TIRE + ']')
# Yedek kalıplar: yalnız ana kalıp en az 2 başlık bulamazsa ve numaralar düzenli artıyorsa.
YEDEK = [
    ('madde_satiri', re.compile(r'(?m)^\s*(' + _ON + r'\s+)?[Mm][Aa][Dd][Dd][Ee]\s+(\d+(?:\s*/\s*[A-ZÇĞİÖŞÜ])?)\s*[:.]?[ \t\r\xa0]*$')),
    ('numara_tire', re.compile(r'(?m)^[ \t\xa0]*()(\d{1,3})[ \t\xa0]*[' + TIRE + r'][ \t\xa0]')),
    ('numara_nokta', re.compile(r'(?m)^[ \t\xa0]*()(\d{1,3})\.[ \t\r\xa0]*(?:\n|\S)')),
]
# Madde gövdesinin sonu: yalnız \xa0 içeren satır (mevzuat.gov.tr maddeleri böyle ayırır), dipnot işareti satırı, değişiklik tablosu.
GOVDE_SONU = re.compile(r'\n[ \t\r]*\xa0[ \t\r\xa0]*\n|\n[ \t\r\xa0]*\[\d+\][ \t\r\xa0]*\n|GÖSTERİR\s+(?:LİSTE|TABLO|CETVEL)')


def on_norm(on):
    on = re.sub(r'\s+', ' ', (on or '').strip().replace('i', 'İ').upper()).replace('GEÇICI', 'GEÇİCİ')
    return on if on in ('EK', 'GEÇİCİ', 'MÜKERRER', 'EK GEÇİCİ') else ''


def madde_anahtari(on, numara):
    numara = re.sub(r'\s', '', numara)
    on = on_norm(on)
    return f'{on} {numara}' if on else numara


def _duzenli(nums):
    if len(nums) < 3:
        return False
    ard = sum(1 for a, b in zip(nums, nums[1:]) if b == a + 1)
    return ard / (len(nums) - 1) >= 0.8


def ayristir(metin):
    """Metni maddelere böler. Dönüş: ({anahtar: gövde}, yöntem). Yöntem 'baslik' ya da yedek kalıbın adı; bulunamazsa None."""
    ms = list(HEAD.finditer(metin))
    yontem = 'baslik'
    if len(ms) < 2:
        ms, yontem = [], None
        for ad, kal in YEDEK:
            aday = list(kal.finditer(metin))
            if ad == 'madde_satiri':
                if len(aday) >= 2:
                    ms, yontem = aday, ad
                    break
                continue
            if _duzenli([int(m.group(2)) for m in aday]):
                ms, yontem = aday, ad
                break
    maddeler = {}
    for i, m in enumerate(ms):
        son = ms[i + 1].start() if i + 1 < len(ms) else len(metin)
        maddeler.setdefault(madde_anahtari(m.group(1), m.group(2)), metin[m.end():son])
    return maddeler, (yontem if maddeler else None)


def govde(b):
    return GOVDE_SONU.split(b, maxsplit=1)[0]


def mulga_mi(b):
    return scan.isrep(b)


# ---------------------------------------------------------------- atıf çıkarma

_NUM = (r'(?:' + _ON + r'\s+)?\d{1,4}(?:\s*/\s*[A-ZÇĞİÖŞÜ](?![a-zçğıöşü]))?'
        r"(?:\s*['’]?\s*(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü)\b|\.)?")
_SEP = r'(?:\s*,\s*|\s+ve\s+|\s+ila\s+|\s+veya\s+|\s*-\s*)'
REF = re.compile('(' + _NUM + '(?:' + _SEP + _NUM + r')*)\s*(?:\([^)]*\)\s*)?[Mm][Aa][Dd][Dd][Ee]\w*')
NUM_PARCA = re.compile(r'(?:(' + _ON + r')\s+)?(\d{1,4})(?:\s*/\s*([A-ZÇĞİÖŞÜ])(?![a-zçğıöşü]))?')
SAYILI = re.compile(r'(\d{4}\s*/\s*\d{1,5}|\d{1,5})\s+sayılı', re.I)
# "Bu Yönetmeliğin", "bu Kanun Hükmünde Kararnamenin" ...: kaynak belgenin kendisi
KENDI = re.compile(r'\b[Bb]u\s+(Kanun\s+Hükmünde\s+Kararname|Cumhurbaşkanlığı\s+Kararname|Kararname|Yönetmeli|Yönerge|'
                   r'Tüzü|Nizamname|Usul|Esas|Kanun)')
KENDI_TUR = {
    'KHK': ('Kanun Hükmünde Kararname', 'Kararname'), 'CB_KARARNAME': ('Cumhurbaşkanlığı Kararname', 'Kararname'),
    'CB_YONETMELIK': ('Yönetmeli', 'Usul', 'Esas', 'Yönerge'), 'YONETMELIK': ('Yönetmeli', 'Usul', 'Esas', 'Yönerge'),
    'KKY': ('Yönetmeli', 'Usul', 'Esas', 'Yönerge'), 'TUZUK': ('Tüzü', 'Nizamname'), 'KANUN': ('Kanun',),
}
# Atıf numarasından hemen önce numarasız bir belge adı: "Kanunun 5 inci", "Yönetmeliğin ek 3 üncü"
NUMARASIZ_AD = re.compile(r"\b(?:[Kk]anun|[Kk]ararname|[Tt]üzü|[Nn]izamname|[Yy]önetmeli|Yönerge|Tebliğ|Esas|Usul|Talimat|Genelge|"
                          r"Sözleşme|Anlaşma|Protokol|Karar|Liste|Cetvel|Şartname)\w*\s*(?:['’]\w*)?\s*$")
# "N sayılı Kanunla eklenen ek 4 üncü madde": N değiştiren belgedir; hedef ondan önce anılan belgedir.
DEGISTIREN_ILE = re.compile(r"(?:\bile|\w(?:la|le))\s+(?:değişik|eklenen|değiştirilen|ihdas\s+edilen)\s*$", re.I)
# "… Kanun Hükmünde Kararnamenin (Değiştirilerek) Kabul Edilmesine Dair Kanun": hedef KHK değil, kabul kanunudur.
KHK_KABUL = re.compile(r"Kararnamenin\s+(?:Değiştirilerek\s+)?Kabul\w*\s+(?:Edilmesine\s+)?(?:Dair|Hakkında)\s+Kanun", re.I)
# Değişiklik kaydı/dipnot cümlesi: "… Kararının 4 üncü maddesiyle … ibaresi … değiştirilmiştir", "yerine işlenmiştir".
DEGISIKLIK_KAYDI = re.compile(r"ibaresi|yerine\s+işlenmiştir|metne\s+işlen|maddesi(?:yle|\s+ile)\b[^.]{0,200}?"
                              r"(?:değiştiril|yürürlükten\s+kaldırıl|eklen|metne)", re.I)
TIP_KALIP = [  # (tür, kalıp); en erken eşleşen kazanır, eşit konumda listedeki sıra
    ('khk', re.compile(r'Kanun\s+Hükmünde\s+Kararname', re.I)),
    ('cb_kararname', re.compile(r'Cumhurbaşkanlığı\s+Kararname', re.I)),
    ('cb_karar', re.compile(r'Cumhurbaşkanı\s+Karar', re.I)),
    ('bkk', re.compile(r'Bakanlar\s+Kurulu\s+Karar', re.I)),
    ('rg', re.compile(r'Resm[îi]\s+Gazete', re.I)),
    ('kanun', re.compile(r'Kanun|Yasa', re.I)),
]


def tip_belirle(kuyruk):
    en = None
    for sira, (tip, kal) in enumerate(TIP_KALIP):
        m = kal.search(kuyruk)
        if m and (en is None or (m.start(), sira) < en[:2]):
            en = (m.start(), sira, tip)
    if en and en[2] == 'khk' and KHK_KABUL.search(kuyruk):
        return 'kanun'
    return en[2] if en else None


def numaralar(grup):
    out, on = [], ''
    for m in NUM_PARCA.finditer(grup):
        if m.group(1):
            on = on_norm(m.group(1))
        out.append(madde_anahtari(on, m.group(2) + ('/' + m.group(3) if m.group(3) else '')))
    if ' ila ' in grup or re.search(r'\d\s*-\s*\d', grup):
        out = [out[0], out[-1]]  # scan.py ile aynı: aralığın yalnız uçları
    return out


BELGE_ADI = re.compile(r'Kanun|Yönetmeli|Tüzü|Nizamname|Kararname|Karar|Esas|Usul|Yönerge|Tebliğ')


def _isim_capasi(pre):
    """scan.NAMES ve "Anayasa" anmalarından en sondakini döndürür: (konum, kanun no) ya da None."""
    en = None
    for ad, no in scan.NAMES.items():
        if no == 'AYM':
            continue
        i = pre.rfind(ad)
        if i < 0:
            continue
        # "Ateşli Silahlar ve Bıçaklar ile Diğer Aletler Hakkında Yönetmeliğin": addan sonraki ilk belge adı Kanun değilse geç
        sonraki = BELGE_ADI.search(pre, i)
        if sonraki and not sonraki.group(0).startswith('Kanun'):
            continue
        if en is None or i > en[0]:
            en = (i, no)
    ia = scan.son_anayasa(pre)
    if ia >= 0 and (en is None or ia > en[0]):
        en = (ia, '2709')
    return en


def hedef_tanimla(pre, kaynak_tur):
    """Atıftan önceki cümle parçasına bakarak hedefi tanımlar (listelere bakmadan).
    Dönüş: dict(tip, no, nasil) ya da dict(tip='bilinmiyor', neden=...). tip: kendi | kanun | khk | cb_kararname |
    cb_karar | bkk | rg."""
    lm = list(SAYILI.finditer(pre))
    kendi = list(KENDI.finditer(pre))
    kendi = kendi[-1] if kendi else None
    ia = scan.son_anayasa(pre)

    def kendi_sonuc():
        ad = re.sub(r'\s+', ' ', kendi.group(1))
        if any(ad.startswith(k) for k in KENDI_TUR.get(kaynak_tur, ())):
            return dict(tip='kendi', no=None, nasil='bu')
        return dict(tip='bilinmiyor', neden='bu_ifadesi_kaynak_turuyle_uyusmuyor', ifade=ad)

    isim = _isim_capasi(pre)
    if lm and not ia > lm[-1].start():
        s = lm[-1]
        if kendi and kendi.start() > s.end():
            return kendi_sonuc()
        # "3713 sayılı Terörle Mücadele Kanunu kapsamındaki …, Türk Ceza Kanununun 404 üncü": sayılı ifadenin belge adı
        # bittikten sonra adı geçen kanun atfın hedefidir.
        ilk_ad = min((m.end() for _, k in TIP_KALIP for m in [k.search(pre, s.end())] if m), default=None)
        if isim and ilk_ad is not None and isim[0] >= ilk_ad:
            if kendi and kendi.start() > isim[0]:
                return kendi_sonuc()
            return dict(tip='kanun', no=isim[1], nasil='ad')
        kuyruk = pre[s.end():]
        if DEGISTIREN_ILE.search(kuyruk):
            if len(lm) < 2:
                return dict(tip='bilinmiyor', neden='degistiren_belgeyle_eklenen_madde_asil_belge_yok')
            kuyruk = pre[lm[-2].end():s.start()]
            s = lm[-2]
        no = re.sub(r'\s|/', '', s.group(1))
        tip = tip_belirle(kuyruk)
        if tip is None:
            return dict(tip='bilinmiyor', neden='sayili_tur_belirlenemedi', no=no)
        return dict(tip=tip, no=no, nasil='sayılı', kuyruk=kuyruk)
    if isim:
        if kendi and kendi.start() > isim[0]:
            return kendi_sonuc()
        return dict(tip='kanun', no=isim[1], nasil='ad')
    if kendi:
        return kendi_sonuc()
    if NUMARASIZ_AD.search(pre[-60:]):
        return dict(tip='bilinmiyor', neden='numarasiz_belge_adi')
    return dict(tip='kendi', no=None, nasil='internal')


def atif_cikar(maddeler, kaynak_tur):
    """Belgenin maddelerinden atıfları çıkarır. Mülga kaynak maddeler taranmaz (scan.py ile aynı).
    Dönüş: [dict(kaynak_madde, nums, hedef, ctx)]"""
    out = []
    for anahtar, b in maddeler.items():
        if mulga_mi(b):
            continue
        tx = re.sub(r'\s+', ' ', scan.strip_notes(govde(b)))
        for m in REF.finditer(tx):
            pre = tx[max(0, m.start() - 160):m.start()]
            pre = re.split(r'[.;:]\s+(?=[A-ZÇĞİÖŞÜ(])', pre)[-1]
            out.append(dict(kaynak_madde=anahtar, nums=numaralar(m.group(1)), hedef=hedef_tanimla(pre, kaynak_tur),
                            ctx=tx[max(0, m.start() - 110):m.end() + 60], on_metin=tx[max(0, m.start() - 110):m.start()]))
    return out


# ---------------------------------------------------------------- dizin (listeler, metinler, mülga kümeleri)

def tr_kucuk(s):
    return s.replace('I', 'ı').replace('İ', 'i').lower()


def mulga_turu(ad):
    if re.search(r'KANUN\s*$', ad):
        return 'kanun'
    if 'CUMHURBAŞKANLIĞI KARARNAME' in ad:
        return 'cb_kararname'
    if 'KANUN HÜKMÜNDE KARARNAME' in ad:
        return 'khk'
    return 'kanun'


KALDIRMA = re.compile(r'(\d{3,4}) sayılı ([^.;]{0,120}?)Kanun[^.;]{0,160}?yürürlükten kaldırılmıştır')
# "2162 sayılı Kanunun 13 üncü maddesi ile yürürlükten kaldırılmıştır" (N kaldıran kanundur) ya da "1918 sayılı …
# Kanunun 15 ve 16 ncı maddeleri, yürürlükten kaldırılmıştır" (yalnız maddeler kaldırılmış): N bütünüyle mülga değildir.
KALDIRMA_MADDE = re.compile(r'Kanun(?:un|unun)\s+[^.;]{0,40}?madde', re.I)


def _yalniz_madde_ya_da_kaldiran(cumle):
    """Cümlede N'den sonraki ilk "Kanun…" sözcüğü "Kanunun … madde" biçimindeyse True."""
    ilk = re.search(r'Kanun\w*', cumle)
    return bool(ilk and KALDIRMA_MADDE.match(cumle, ilk.start()))


def kaldirma_cumlesi_kanunlar(corpus, yururlukte):
    """tarama_v2.mulga_kanunlar ile aynı cümle kalıbı, iki farkla: (1) cümlede N'den hemen sonra "Kanunun … maddesi"
    geliyorsa (N kaldıran kanun ya da yalnız maddeleri kaldırılmış) kanıt sayılmaz; (2) külliyat dizini parametredir.
    Dönüş: {kanun no: "<dosya>: <cümle>"} (ilk kanıt)."""
    out = {}
    for f in sorted(glob.glob(os.path.join(corpus, '*.txt'))):
        n = os.path.basename(f)[:-4]
        if n not in yururlukte:
            continue
        t = re.sub(r'\s+', ' ', open(f, encoding='utf-8', errors='ignore').read())
        for m in KALDIRMA.finditer(t):
            no = m.group(1)
            if no in yururlukte or 'Kararname' in m.group(2) or _yalniz_madde_ya_da_kaldiran(m.group(0)):
                continue
            out.setdefault(no, f'corpus/{n}.txt: {m.group(0)[:240]}')
    return out


class Dizin:
    """Hedef çözümü için yürürlükteki listeler, metinler ve mülga kümeleri. Metinler gerektiğinde ayrıştırılır."""

    def __init__(self, genis=GENIS, corpus=CORPUS, kanun_mulga_turet=True):
        self.genis, self.corpus = genis, corpus
        self.liste = {}       # hedef_tur -> {no: kayıt}
        self.rg = defaultdict(list)
        for tur in TURLER:
            p = os.path.join(genis, tur, '_liste.json')
            d = json.load(open(p)) if os.path.exists(p) else {'liste': []}
            self.liste[HEDEF_TUR[tur]] = {}
            for x in d['liste']:
                self.liste[HEDEF_TUR[tur]].setdefault(str(x['no']), x)
                if x.get('rg_sayi'):
                    rg = re.match(r'\d+', str(x['rg_sayi']))
                    if rg:
                        self.rg[rg.group(0)].append((HEDEF_TUR[tur], str(x['no']), x))
        kp = os.path.join(corpus, '_kanunlar.json')
        kan = json.load(open(kp)) if os.path.exists(kp) else []
        self.liste['kanun'] = {}
        for k in kan:
            self.liste['kanun'].setdefault(str(k['no']), k)
        mp = os.path.join(corpus, '_mulga.json')
        self.mulga = {'kanun': {}, 'khk': {}, 'cb_kararname': {}}
        for x in (json.load(open(mp)) if os.path.exists(mp) else []):
            t = mulga_turu(x['ad'])
            if str(x['no']) not in self.liste[t]:
                self.mulga[t][str(x['no'])] = 'bedesten_mulga_listesi'
        for n in scan.MULGA_LAW:
            if n not in self.liste['kanun']:
                self.mulga['kanun'].setdefault(n, 'scan_sabit_listesi')
        self.mulga_kaniti = {}  # kanun no -> "<dosya>: <cümle>" (yalnız kulliyatta_kaldirma_cumlesi için)
        if kanun_mulga_turet and kan:
            for n, kanit in kaldirma_cumlesi_kanunlar(corpus, set(self.liste['kanun'])).items():
                if n not in self.mulga['kanun']:
                    self.mulga['kanun'][n] = 'kulliyatta_kaldirma_cumlesi'
                    self.mulga_kaniti[n] = kanit
        op = os.path.join(ROOT, 'results', 'okunamayan_kanunlar.json')
        self.okunamayan = {str(k['no']) for k in json.load(open(op))['kanun']} if os.path.exists(op) else set()
        cp = os.path.join(ROOT, 'results', 'cakisan_numaralar.json')
        self.cakisan = set(json.load(open(cp))) if os.path.exists(cp) else set()
        self.cakisan_ad = json.load(open(cp)) if os.path.exists(cp) else {}
        self._metin = {}

    def cakisma_sec(self, no, kuyruk):
        """Numarası iki kanunda ortak olan hedefte atıftaki adı iki başlıkla karşılaştırır. Ad eski seriye (tertip 3)
        uyuyorsa ve onun metni (corpus/<no>t3.txt) varsa '3', yeni seriye uyuyorsa o tertip; karar verilemezse None
        (o zaman tarama_v2 gibi yeni seri metni kullanılır ve aday `numara_cakismasi` etiketi taşır)."""
        tertipler = (self.cakisan_ad.get(no) or {}).get('tertipler') or {}
        k = tr_kucuk(kuyruk)
        puan = {}
        for t, ad in tertipler.items():
            sozler = [w for w in re.findall(r'\w+', tr_kucuk(ad)) if len(w) > 3 and w not in ('kanun', 'kanunu', 'hakkında')]
            puan[t] = sum(w[:6] in k for w in sozler) / len(sozler) if sozler else 0
        if not puan or max(puan.values()) < 0.5:
            return None
        en = max(puan, key=puan.get)
        if list(puan.values()).count(puan[en]) > 1:
            return None
        if en == '3' and not os.path.exists(os.path.join(self.corpus, f'{no}t3.txt')):
            return None
        return en

    def maddeler(self, hedef_tur, no):
        """(maddeler, yöntem) ya da (None, neden)."""
        anahtar = (hedef_tur, no)
        if anahtar in self._metin:
            return self._metin[anahtar]
        sonuc = (None, 'hedef_metni_yok')
        if hedef_tur == 'kanun':
            f = os.path.join(self.corpus, f'{no}.txt')
            if no in self.okunamayan:
                sonuc = (None, 'hedef_kanun_okunamadi')
            elif os.path.exists(f):
                m, y = ayristir(open(f, encoding='utf-8', errors='ignore').read())
                sonuc = (m, y) if len(m) >= 2 else (None, 'hedef_ayristirilamadi')
        else:
            kayit = self.liste.get(hedef_tur, {}).get(no)
            if kayit is not None:
                f = os.path.join(self.genis, TUR_HEDEF[hedef_tur], f'{no}_{kayit["tertip"]}.txt')
                if os.path.exists(f):
                    t = open(f, encoding='utf-8', errors='ignore').read()
                    if SAYFA_YOK in t:
                        sonuc = (None, 'hedef_sayfa_bulunamadi_404')
                    else:
                        m, y = ayristir(t)
                        sonuc = (m, y) if len(m) >= 2 else (None, 'hedef_ayristirilamadi')
                else:
                    sonuc = (None, 'hedef_indirilmedi')
        self._metin[anahtar] = sonuc
        return sonuc

    def rg_coz(self, rg_no, kuyruk):
        adaylar = self.rg.get(rg_no, [])
        if len(adaylar) == 1:
            return adaylar[0][:2], None
        if not adaylar:
            return None, 'rg_sayisi_listelerde_yok'
        kuyruk_k = tr_kucuk(kuyruk)
        uyan = []
        for t, no, x in adaylar:
            sozler = [w for w in re.findall(r'\w+', tr_kucuk(x['ad'])) if len(w) > 3]
            if sozler and sum(w in kuyruk_k for w in sozler) / len(sozler) >= 0.6:
                uyan.append((t, no))
        return (uyan[0], None) if len(uyan) == 1 else (None, 'rg_sayisi_birden_cok_belgeye_uyuyor')


def hedef_coz(h, kaynak, dizin):
    """Tanımlanmış hedefi (hedef_tanimla) listelerle çözer.
    Dönüş: dict(hedef_tur, hedef_no) ya da dict(bilinmiyor=neden)."""
    tip = h['tip']
    if tip == 'bilinmiyor':
        return dict(bilinmiyor=h['neden'])
    if tip == 'kendi':
        return dict(hedef_tur=HEDEF_TUR[kaynak['tur']], hedef_no=kaynak['no'])
    no = h['no']
    if tip in ('kanun', 'khk', 'cb_kararname'):
        if tip == 'kanun' and len(no) > 4:
            return dict(bilinmiyor='kanun_numarasi_gecersiz')
        return dict(hedef_tur=tip, hedef_no=no)
    if tip == 'cb_karar':
        return dict(hedef_tur='cb_yonetmelik', hedef_no=no) if no in dizin.liste['cb_yonetmelik'] else dict(
            bilinmiyor='cb_karari_cb_yonetmelik_listesinde_yok')
    if tip == 'bkk':
        for t in ('tuzuk', 'yonetmelik'):
            if no in dizin.liste[t]:
                return dict(hedef_tur=t, hedef_no=no)
        return dict(bilinmiyor='bkk_tuzuk_yonetmelik_listesinde_yok')
    if tip == 'rg':
        r, neden = dizin.rg_coz(no, h.get('kuyruk', ''))
        return dict(hedef_tur=r[0], hedef_no=r[1]) if r else dict(bilinmiyor=neden)
    return dict(bilinmiyor='bilinmeyen_tip')


def siniflandir(atif, kaynak, dizin):
    """Bir atıf için adayları ve bilinmeyenleri üretir. Dönüş: (adaylar, bilinmiyor_nedeni ya da None)."""
    c = hedef_coz(atif['hedef'], kaynak, dizin)
    if 'bilinmiyor' in c:
        return [], c['bilinmiyor']
    ht, hn = c['hedef_tur'], c['hedef_no']
    yururlukte = hn in dizin.liste.get(ht, {})
    if not yururlukte:
        dayanak = dizin.mulga.get(ht, {}).get(hn)
        if dayanak:
            tur = 'mülga kanuna atıf' if ht == 'kanun' else 'mülga belgeye atıf'
            d = dict(hedef_tur=ht, hedef_no=hn, tur=tur, hedef_madde=atif['nums'], mulga_dayanagi=dayanak)
            if ht == 'kanun' and hn in getattr(dizin, 'mulga_kaniti', {}):
                d['mulga_kaniti'] = dizin.mulga_kaniti[hn]
            return [d], None
        return [], f'{ht}_yururluk_ve_mulga_listesinde_yok'
    metin_no, ek = hn, {}
    if ht == 'kanun' and hn in dizin.cakisan:
        secilen = dizin.cakisma_sec(hn, atif['hedef'].get('kuyruk', ''))
        ek = dict(hedef_tertip=secilen)
        if secilen == '3':
            metin_no = hn + 't3'
    m, y = dizin.maddeler(ht, metin_no)
    if m is None:
        return [], y
    out = []
    for x in atif['nums']:
        if x not in m:
            ust = x.split('/')[0] if '/' in x else None
            out.append(dict(hedef_tur=ht, hedef_no=hn, tur='hedef madde yok', hedef_madde=x, hedef_ayristirma=y,
                            harfli_ust_madde_var=bool(ust and ust in m), **ek))
        elif mulga_mi(m[x]):
            out.append(dict(hedef_tur=ht, hedef_no=hn, tur='hedef mülga', hedef_madde=x, hedef_ayristirma=y, **ek))
    return out, None


# ---------------------------------------------------------------- belge yükleme ve ana akış

def kaynak_kayitlari(tur, kayit=KAYIT):
    p = os.path.join(kayit, f'{tur}.json')
    if not os.path.exists(p):
        return {}
    return {(str(r['no']), str(r['tertip'])): r for r in json.load(open(p))['belgeler']}


def etiketler(atif, aday, kaynak, kaynak_yontem, degistiren, uygulama):
    ayni = aday['hedef_tur'] == HEDEF_TUR[kaynak['tur']] and aday['hedef_no'] == kaynak['no']
    c = dict(ctx=atif['ctx'], src_art=atif['kaynak_madde'], src_law=kaynak['anahtar'],
             target_law=kaynak['anahtar'] if ayni else f"{aday['hedef_tur']}:{aday['hedef_no']}")
    e = ['ayni_belge' if x == 'ayni_kanun' else x
         for x in tarama_v2.etiketle(c, None, None, degistiren, uygulama)]
    if kaynak_yontem != 'baslik' or aday.get('hedef_ayristirma') not in (None, 'baslik'):
        e.append('yedek_ayristirma')
    # tarama_v2 bu kalıbı ctx[:150] üzerinde arar; atıf "ek"/"geçici" önekiyle başladığında ya da cümle 40 karakter
    # içinde bittiğinde kaçırır ("… Kararnamenin mülga ek 18 inci maddesine göre, atanır."). Aynı kalıp atıfın hemen önünde de aranır.
    if 'bilincli_mulga_ifadesi' not in e and BILINCLI_MULGA.search(atif.get('on_metin', '')):
        e.append('bilincli_mulga_ifadesi')
    if (atif['hedef'].get('nasil') == 'ad' and aday['hedef_no'] in YENI_KOD
            and (kaynak.get('rg_tarih') or '9999')[:10] < YENI_KOD[aday['hedef_no']]):
        e.append('adla_cozum_eski_kanun_olabilir')
    if aday['tur'] == 'hedef madde yok' and aday.get('harfli_ust_madde_var'):
        e.append('harfli_bent_olabilir')
    if DEGISIKLIK_KAYDI.search(atif['ctx'][100:]):  # bilgi etiketi; eleme politikasına girmez
        e.append('degisiklik_kaydi')
    if aday['hedef_tur'] == 'kanun' and aday['hedef_no'] in kaynak['dizin'].cakisan:
        e.append('numara_cakismasi')
    return e


ELE = set(tarama_v2.ELE)
BILINCLI_MULGA = re.compile(r'(mülga|yürürlükten\s+kaldırılan|yürürlükteki|yürürlükte\s+iken|yürürlükte\s+bulunan)[^.]{0,50}$', re.I)
# Adla çözülen yeni kanunlar ve Resmî Gazete tarihleri: kaynak belge bundan önce yayımlandıysa ad eski kanunu (765, 1412,
# 818, 1086, 6762, 743) gösteriyor olabilir. Yalnız etiket; hedef değiştirilmez.
YENI_KOD = {'5237': '2004-10-12', '5271': '2004-12-17', '6098': '2011-02-04', '6100': '2011-02-04', '6102': '2011-02-14',
            '4721': '2001-12-08'}


def politika(adaylar):
    """tarama_v2.politika ile aynı eleme: ELE etiketlerinden biri olan ya da aynı belge içi 'hedef madde yok' olan adaylar
    elenir. Adaylar silinmez; yalnız kalanların kimlikleri döner."""
    return [a['id'] for a in adaylar if not (set(a['etiketler']) & ELE)
            and not ('ayni_belge' in a['etiketler'] and a['tur'] == 'hedef madde yok')]


def aday_anahtari(a):
    return (a['kaynak_tur'], a['kaynak_no'], str(a['kaynak_tertip']), a['kaynak_madde'], a['hedef_tur'],
            a['hedef_kanun'], json.dumps(a['hedef_madde'], ensure_ascii=False), a['tur'], a['baglam'][:80])


def simdi():
    return dt.datetime.now(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


def calistir(turler, cikti=CIKTI, dizin=None, kayit=KAYIT):
    dizin = dizin or Dizin()
    os.makedirs(cikti, exist_ok=True)
    onceki, en_buyuk = {}, 0
    p_aday = os.path.join(cikti, 'adaylar.json')
    # Yalnız bazı türler taranıyorsa taranmayan türlerin önceki kayıtları olduğu gibi taşınır; böylece kimlikleri
    # kaybolmaz ve sonraki tam çalıştırmada değişmez. Verilmiş bir kimlik hiçbir zaman başka bir adaya verilmez
    # (en_buyuk_kimlik).
    tasinan = dict(aday=[], bilinmeyen=[], sorunlu=[], ozet={})
    if os.path.exists(p_aday):
        od = json.load(open(p_aday))
        en_buyuk = od.get('en_buyuk_kimlik') or 0
        for a in od['aday']:
            en_buyuk = max(en_buyuk, a['id'])
            if a['kaynak_tur'] in turler:
                onceki[aday_anahtari(a)] = a['id']
            else:
                tasinan['aday'].append(a)
        if set(turler) != set(TURLER):
            for ad, anahtar, alan in (('hedef_bilinmiyor.json', 'atif', 'kaynak_tur'), ('ayristirilamayan.json', 'belgeler', 'tur')):
                pp = os.path.join(cikti, ad)
                if os.path.exists(pp):
                    tasinan['bilinmeyen' if anahtar == 'atif' else 'sorunlu'] = [
                        x for x in json.load(open(pp))[anahtar] if x[alan] not in turler]
            po = os.path.join(cikti, 'ozet.json')
            if os.path.exists(po):
                tasinan['ozet'] = {t: v for t, v in json.load(open(po)).get('turler', {}).items() if t not in turler}
    ozet, sorunlu, bilinmeyen, ham = {}, [], [], []
    for tur in turler:
        lp = os.path.join(dizin.genis, tur, '_liste.json')
        lst = json.load(open(lp)) if os.path.exists(lp) else None
        kay = kaynak_kayitlari(tur, kayit)
        o = Counter()
        o_aday, o_bil, o_hedef, o_yontem, o_etiket = Counter(), Counter(), Counter(), Counter(), Counter()
        for r in kay.values():
            o['kayit_' + r['durum']] += 1
        degistiren, uygulama = set(), set()
        belgeler = []
        for x in (lst or {}).get('liste', []):
            anahtar = f'{tur}:{x["no"]}_{x["tertip"]}'
            if re.search(tarama_v2.DEGISTIREN_GUCLU, x['ad'].upper()):
                degistiren.add(anahtar)
            if re.search(r'YÜRÜRLÜK VE UYGULAMA|UYGULAMA ŞEKLİ|YÜRÜRLÜĞE KONULMASI|UYGULAMA KANUNU', x['ad'].upper()):
                uygulama.add(anahtar)
            belgeler.append((anahtar, x))
        for anahtar, x in belgeler:
            no, ter = str(x['no']), str(x['tertip'])
            r = kay.get((no, ter))
            f = os.path.join(dizin.genis, tur, f'{no}_{ter}.txt')
            temel = dict(tur=tur, no=no, tertip=x['tertip'], ad=x['ad'], dosya=os.path.relpath(f, ROOT) if os.path.exists(f) else None,
                         kayit_durumu=(r or {}).get('durum'))
            if not os.path.exists(f):
                if r and r['durum'] in ('bos', 'hata'):
                    sorunlu.append(dict(temel, neden=f'kayit_{r["durum"]}', hata=r.get('hata')))
                else:
                    o['indirilmemis'] += 1
                continue
            o['dosya_var'] += 1
            if r is None:
                o['kaydi_henuz_yazilmamis_dosya'] += 1
            t = open(f, encoding='utf-8', errors='ignore').read()
            if SAYFA_YOK in t:
                o['sayfa_bulunamadi_404'] += 1
                sorunlu.append(dict(temel, neden='sayfa_bulunamadi_404 (kayıtta durum ' + str((r or {}).get('durum')) + ')'))
                continue
            o['gecerli_metin'] += 1
            maddeler, yontem = ayristir(t)
            if len(maddeler) < 2:
                o['ayristirilamayan'] += 1
                sorunlu.append(dict(temel, neden='madde_basligi_bulunamadi', madde_sayisi=len(maddeler), bayt=len(t.encode())))
                continue
            o['ayristirilan'] += 1
            o_yontem[yontem] += 1
            o['madde'] += len(maddeler)
            kaynak = dict(tur=tur, no=no, tertip=x['tertip'], ad=x['ad'], anahtar=anahtar, dizin=dizin, rg_tarih=x.get('rg_tarih'))
            atiflar = atif_cikar(maddeler, tur)
            o['cikarilan_atif'] += len(atiflar)
            for a in atiflar:
                o_hedef[a['hedef']['tip']] += 1
                ad_list, neden = siniflandir(a, kaynak, dizin)
                if neden:
                    o_bil[neden] += 1
                    bilinmeyen.append(dict(kaynak_tur=tur, kaynak_no=no, kaynak_tertip=x['tertip'], kaynak_madde=a['kaynak_madde'],
                                           hedef_ifadesi=a['hedef'], hedef_madde=a['nums'], neden=neden, baglam=a['ctx']))
                    continue
                for d in ad_list:
                    rec = dict(kaynak_kanun=anahtar, kaynak_madde=a['kaynak_madde'], hedef_kanun=d['hedef_no'],
                               hedef_madde=d['hedef_madde'], tur=d['tur'], atif_biçimi=a['hedef'].get('nasil'),
                               baglam=a['ctx'], etiketler=etiketler(a, d, kaynak, yontem, degistiren, uygulama),
                               kaynak_tur=tur, kaynak_no=no, kaynak_tertip=x['tertip'], kaynak_ad=x['ad'],
                               hedef_tur=d['hedef_tur'],
                               hedef_ad=(dizin.liste.get(d['hedef_tur'], {}).get(d['hedef_no']) or {}).get('ad'),
                               kaynak_kaydi=(r or {}).get('durum'), kaynak_sha256=(r or {}).get('sha256_metin'))
                    for alan in ('mulga_dayanagi', 'mulga_kaniti', 'hedef_tertip'):
                        if alan in d:
                            rec[alan] = d[alan]
                    rec.update(dogrulama='doğrulanmadı', insan_dogrulama='incelenmedi')
                    ham.append(rec)
        ozet[tur] = dict(listede=(lst or {}).get('bildirilen_toplam'), liste_alinan=(lst or {}).get('alinan'),
                         liste_erisim=(lst or {}).get('erisim_zamani'), **dict(sorted(o.items())),
                         ayristirma_yontemi=dict(o_yontem), atif_hedef_tipi=dict(o_hedef), hedef_bilinmiyor=dict(o_bil),
                         degistiren_belge=len(degistiren))
    # tekilleştirme (tarama_v2 ile aynı anahtar) ve kalıcı kimlik
    gor, tekil = set(), []
    for a in ham:
        k = (a['kaynak_kanun'], a['kaynak_madde'], a['hedef_tur'], a['hedef_kanun'], json.dumps(a['hedef_madde'], ensure_ascii=False),
             a['tur'], a['baglam'][:80])
        if k not in gor:
            gor.add(k)
            tekil.append(a)
    sira = {'hedef mülga': 0, 'mülga kanuna atıf': 1, 'mülga belgeye atıf': 2, 'hedef madde yok': 3}
    tekil.sort(key=lambda a: (sira[a['tur']], a['hedef_tur'], a['hedef_kanun'], a['kaynak_tur'], a['kaynak_no'], a['kaynak_madde'], a['baglam']))
    sonraki = max(list(onceki.values()) + [en_buyuk, 0]) + 1
    for a in tekil:
        k = aday_anahtari(a)
        if k in onceki:
            a['id'] = onceki[k]
        else:
            a['id'] = sonraki
            sonraki += 1
    adaylar = [dict(id=a['id'], kimlik=f'ML-G{a["id"]}', **{k: v for k, v in a.items() if k != 'id'}) for a in tekil]
    dusen = sorted(set(onceki.values()) - {a['id'] for a in adaylar})
    adaylar += tasinan['aday']
    adaylar.sort(key=lambda a: a['id'])
    en_buyuk = max([en_buyuk] + [a['id'] for a in adaylar])
    bilinmeyen += tasinan['bilinmeyen']
    sorunlu += tasinan['sorunlu']
    for t, v in tasinan['ozet'].items():
        ozet[t] = dict(v, onceki_calismadan_tasindi=True)
    kalan = politika(adaylar)
    for tur in turler:
        bu = [a for a in adaylar if a['kaynak_tur'] == tur]
        kalan_s = set(kalan)
        ozet[tur]['aday'] = dict(Counter(a['tur'] for a in bu))
        ozet[tur]['aday_hedef_turu'] = dict(Counter(a['hedef_tur'] for a in bu))
        ozet[tur]['aday_toplam'] = len(bu)
        ozet[tur]['politika_sonrasi_kalan'] = dict(Counter(a['tur'] for a in bu if a['id'] in kalan_s))
    zaman = simdi()
    json.dump(dict(not_=('DOĞRULANMAMIŞ ADAYLAR. Hiçbiri okunmadı; insan doğrulaması bütün kayıtlarda "incelenmedi". '
                         'kaynak_kanun alanı "<TÜR>:<no>_<tertip>" biçiminde belge anahtarıdır (kanun numarası değildir). '
                         'Etiket "ayni_belge", tarama_v2 "ayni_kanun" etiketinin karşılığıdır.'),
                   uretim_zamani=zaman, taranan_turler=turler, tasinan_turler=sorted(set(tasinan['ozet']) | {a['kaynak_tur'] for a in tasinan['aday']}),
                   kimlik_oneki='ML-G', en_buyuk_kimlik=en_buyuk,
                   politika_elenen_etiketler=sorted(ELE) + ['ayni_belge + hedef madde yok'], politika_sonrasi_kalan=len(kalan),
                   politika_kalan_kimlikler=kalan, onceki_calismadan_dusen_kimlikler=dusen, toplam_adet=len(adaylar),
                   aday=adaylar),
              open(p_aday, 'w'), ensure_ascii=False, indent=1)
    json.dump(dict(not_='Madde başlığı bulunamayan ya da indirme sorunlu (404 sayfası, boş, hata) belgeler. Bunlar taranmadı; '
                        'bunlara giden atıflar hedef_bilinmiyor.json içindedir, mülga ya da "madde yok" sayılmaz.',
                   uretim_zamani=zaman, sayi=len(sorunlu), belgeler=sorunlu),
              open(os.path.join(cikti, 'ayristirilamayan.json'), 'w'), ensure_ascii=False, indent=1)
    json.dump(dict(not_='Hedefi çözülemeyen atıflar. Bunlar aday DEĞİLDİR ve mülga sayılmaz.', uretim_zamani=zaman,
                   sayi=len(bilinmeyen), neden_sayilari=dict(Counter(b['neden'] for b in bilinmeyen)), atif=bilinmeyen),
              open(os.path.join(cikti, 'hedef_bilinmiyor.json'), 'w'), ensure_ascii=False, indent=1)
    genel = dict(
        not_=('Kapsam o an diskte olan belgelerle sınırlıdır; indirme (scripts/kaynak_indir.py) sürüyorsa sayılar artar. '
              'Adaylar doğrulanmamıştır. "listede": Bedesten tür listesindeki toplam; "gecerli_metin": dosyası olup 404 '
              'sayfası olmayan; "ayristirilan": en az 2 madde başlığı bulunan; "kaydi_henuz_yazilmamis_dosya": dosyası '
              'var ama results/kaynak_kaydi kaydı henüz yazılmamış (indirici kaydı 25 belgede bir yazar).'),
        uretim_zamani=zaman,
        hedef_listeleri={t: len(v) for t, v in dizin.liste.items()},
        mulga_kumeleri={t: dict(sayi=len(v), dayanak=dict(Counter(v.values()))) for t, v in dizin.mulga.items()},
        toplam=dict(aday=len(adaylar), aday_tur=dict(Counter(a['tur'] for a in adaylar)), politika_sonrasi_kalan=len(kalan),
                    hedef_bilinmiyor=len(bilinmeyen), ayristirilamayan_ya_da_sorunlu=len(sorunlu)),
        turler=ozet)
    json.dump(genel, open(os.path.join(cikti, 'ozet.json'), 'w'), ensure_ascii=False, indent=1)
    return genel


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('turler', nargs='*', default=TURLER)
    ap.add_argument('--cikti', default=CIKTI)
    a = ap.parse_args()
    for t in a.turler:
        if t not in TURLER:
            sys.exit(f'bilinmeyen tür: {t}')
    g = calistir(a.turler or TURLER, a.cikti)
    print(json.dumps(dict(toplam=g['toplam'], turler={t: {k: v[k] for k in ('listede', 'gecerli_metin', 'ayristirilan',
                                                                          'cikarilan_atif', 'aday') if k in v}
                                                        for t, v in g['turler'].items()}), ensure_ascii=False, indent=1))


if __name__ == '__main__':
    main()
