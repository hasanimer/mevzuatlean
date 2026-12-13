#!/usr/bin/env python3
"""Yönetmelik atıf çıkarımı, dayanak incelemesi, bağlam sınıflandırması ve doğrulama katmanı.

Deterministik, ağsız ve hızlı çalışır. Korumalı dosyalara (scripts/ek_okuma.py, results/ek_okuma_2/,
results/dogrulanan.json, corpus/) dokunmaz; yalnızca results/yonetmelik/ altına çıktı yazar.

Girdiler (salt okunur):
  - results/yonetmelik/envanter.json
  - kulliyat_genis/{KKY,CB_YONETMELIK,YONETMELIK,KHK,CB_KARARNAME}/
  - corpus/
  - results/ek_okuma/kabul.json, results/ek_okuma/adaylar.json
  - results/yollama_taramasi.json, results/dogrulanan.json

Çıktılar (results/yonetmelik/):
  - atiflar.json
  - dayanaklar.json
  - adaylar.json
  - dogrulanan.json

Kullanım:
  python3 scripts/yonetmelik_atif.py
"""
from __future__ import annotations

import datetime as dt
import glob
import json
import os
import re
import sys
from collections import Counter, defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))

import dogrulanan_uret as D  # noqa: E402
import genis_tarama as GT  # noqa: E402
import ortak_model as OM  # noqa: E402
import scan  # noqa: E402

GENIS = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))
CORPUS = os.path.join(ROOT, 'corpus')
CIKTI = os.path.join(ROOT, 'results', 'yonetmelik')
ENVANTER_YOL = os.path.join(CIKTI, 'envanter.json')
EK_OKUMA_KABUL = os.path.join(ROOT, 'results', 'ek_okuma', 'kabul.json')
EK_OKUMA_ADAYLAR = os.path.join(ROOT, 'results', 'ek_okuma', 'adaylar.json')
YOLLAMA_YOL = os.path.join(ROOT, 'results', 'yollama_taramasi.json')
DOGRULANAN_YOL = os.path.join(ROOT, 'results', 'dogrulanan.json')

YONETMELIK_TURLERI = ('KKY', 'CB_YONETMELIK', 'YONETMELIK')
YONETMELIK_HEDEF_TURLERI = ('kky', 'cb_yonetmelik', 'yonetmelik')

# --------------------------------------------------------------------------------------------------- yardımcı desenler

# Teselsül / yeniden düzenleme / madde numarası değişikliği şerhleri
TESELSUL_RE = re.compile(
    r'teselsül|madde\s+numarası[^.]{0,80}değiştiril|maddesinin\s+numarası[^.]{0,80}olarak|'
    r'yeniden\s+düzenleme\s*:|madde\s+numaraları\s+teselsül',
    re.I,
)
MADDE_NO_DEGISIK_GENEL_RE = re.compile(
    r'(?:teselsül|madde\s+numarası[^.]{0,60}(?:değiştiril|olarak\s+teselsül))',
    re.I,
)

# Tarih ayıklama (ör. 17/1/2020, 12.03.2015, 2020-01-17)
TARIH_DMY_RE = re.compile(r'\b(\d{1,2})\s*[./]\s*(\d{1,2})\s*[./]\s*((?:19|20)\d{2})\b')
MULGA_TARIH_RE = re.compile(
    r'\(\s*(?:Mülga|İptal|Değişik|Yeniden\s+düzenleme)\s*:\s*(?:RG-)?(\d{1,2})\s*[./]\s*(\d{1,2})\s*[./]\s*((?:19|20)\d{2})',
    re.I,
)

# Geçiş hükmü sinyalleri
GECIS_SINYAL_RE = re.compile(
    r'\bgeçici\b|tarihinden\s+önce|kazanılmış\s+hak|yürürlüğe\s+girdiği\s+tarihten\s+önce|'
    r'yürürlüğe\s+girmesinden\s+önce|devam\s+olunur|devam\s+eder',
    re.I,
)

# Bilinçli tarihsel atıf sinyalleri
TARIHSEL_ATIF_RE = re.compile(
    r'yürürlükten\s+kaldırılan|mülga\s+\d{1,5}\s+sayılı|mülga\s+(?:ek\s+|geçici\s+)?\d+|'
    r'önceki\s+[^.]{0,40}?(?:uyarınca|gereğince|hükümlerine\s+göre)|'
    r'yürürlükte\s+iken|yürürlükte\s+bulunan|mülga\s+[A-ZÇĞİÖŞÜ]',
    re.I,
)

# Dayanak tespiti
DAYANAK_BASLIK_RE = re.compile(r'(?:^|\n)\s*Dayanak\s*$', re.I)
DAYANAK_IFADE_RE = re.compile(
    r'dayanılarak\s+(?:hazırlanmış|çıkarılmış|düzenlenmiş|yürürlüğe\s+konulmuş)|'
    r'hükümlerine\s+dayanılarak|maddesine\s+dayanılarak|maddelerine\s+dayanılarak|'
    r'maddesi(?:ne|leri?ne)\s+göre\s+hazırlanmış|hükümlerine\s+göre\s+hazırlanmış|'
    r'dayanılarak[^.]{0,80}(?:hazırlanmış|çıkarılmış|düzenlenmiş)|'
    r'istinaden\s+(?:hazırlanmış|çıkarılmış|düzenlenmiş)',
    re.I,
)

# Dayanak içindeki maddesiz veya maddeli kanun/KHK/CBK anmaları
DAYANAK_BELGE_RE = re.compile(
    r'(\d{1,5})\s+(?:sayılı|numaralı)(?!\s+(?:Eki\b|Ek\b\s*[,;]|Resm[iî]\s+Gazete))\s+([^.;]{0,160}?)'
    r'(Kanun\s+Hükmünde\s+Kararname|Cumhurbaşkanlığı\s+Kararname|Kanun|Yasa)\w*',
    re.I,
)

# Yönetmelik -> Yönetmelik ve Kanun -> Yönetmelik doğrudan atıf kalıpları
RG_YONETMELIK_RE = re.compile(
    r'(?:(\d{1,2})\s*[./]\s*(\d{1,2})\s*[./]\s*((?:19|20)\d{2})\s+tarihli\s+ve\s+)?'
    r'(\d{4,5})\s+sayılı\s+Resm[îi]\s+Gazete[^.;]{0,220}?'
    r'(Yönetmeli(?:k|ğ)[a-zçğıöşü]*|Usul\s+ve\s+Esaslar[a-zçğıöşü]*)',
    re.I,
)
BKK_CBK_YONETMELIK_RE = re.compile(
    r'(\d{4}\s*/\s*\d{1,5}|\d{1,5})\s+sayılı\s+'
    r'(Bakanlar\s+Kurulu\s+Karar|Cumhurbaşkanı\s+Karar)[a-zçğıöşü]*[^.;]{0,200}?'
    r'(Yönetmeli(?:k|ğ)[a-zçğıöşü]*|Usul\s+ve\s+Esaslar[a-zçğıöşü]*)',
    re.I,
)
YONETMELIK_SOZCUK_RE = re.compile(
    r'\b(?:Yönetmeli(?:ği|ğinin|ğine|ğinde|ğinden|ğini|ğe|k|ğin|kte|kten|ğiyle|kle|kteki|ğindeki|kler\w*)|'
    r'Usul\s+ve\s+Esaslar[a-zçğıöşü]*)\b',
    re.I,
)
GENEL_YONETMELIK_YETKI_RE = re.compile(
    r'yönetmeli(?:kle|kte|k\s+ile)\s+(?:düzenlen|belirlen|tespit\s+ed|gösteril|saptan|esas|usul|çıkarıl)|'
    r'(?:çıkarılacak|hazırlanacak|yürürlüğe\s+konulacak)\s+(?:bir\s+)?yönetmeli(?:k|ğ)|'
    r'yönetmelik\s+(?:çıkarılır|çıkarılabilir|hazırlanır|düzenlenir|ile\s+düzenlenir|ile\s+belirlenir)',
    re.I,
)

# Bilinen genel yollama haritası (eski mülga kanun -> yeni kanun ve yollama hükmü)
BILINEN_YOLLAMA = {
    '765': {'yeni_kanun': '5237', 'yollama_kanunu': '5252', 'aciklama': '5252 sayılı Kanun m. 3 (765 sayılı TCK yollaması)'},
    '1412': {'yeni_kanun': '5271', 'yollama_kanunu': '5320', 'aciklama': '5320 sayılı Kanun m. 3 (1412 sayılı CMUK yollaması)'},
    '647': {'yeni_kanun': '5275', 'yollama_kanunu': '5252', 'aciklama': '5252 sayılı Kanun m. 3 / 5275 sayılı Kanun (647 sayılı Kanun yollaması)'},
    '506': {'yeni_kanun': '5510', 'yollama_kanunu': '5510', 'aciklama': '5510 sayılı Kanun m. 104 (506 sayılı SSK yollaması)'},
    '1479': {'yeni_kanun': '5510', 'yollama_kanunu': '5510', 'aciklama': '5510 sayılı Kanun m. 104 (1479 sayılı Bağ-Kur yollaması)'},
    '2925': {'yeni_kanun': '5510', 'yollama_kanunu': '5510', 'aciklama': '5510 sayılı Kanun m. 104 (2925 sayılı Kanun yollaması)'},
    '2926': {'yeni_kanun': '5510', 'yollama_kanunu': '5510', 'aciklama': '5510 sayılı Kanun m. 104 (2926 sayılı Kanun yollaması)'},
    '5434': {'yeni_kanun': '5510', 'yollama_kanunu': '5510', 'aciklama': '5510 sayılı Kanun geçici m. 4 / m. 104 (5434 sayılı Emekli Sandığı yollaması)'},
    '1086': {'yeni_kanun': '6100', 'yollama_kanunu': '6100', 'aciklama': '6100 sayılı HMK m. 447 (1086 sayılı HUMK yollaması)'},
    '6762': {'yeni_kanun': '6102', 'yollama_kanunu': '6102', 'aciklama': '6102 sayılı TTK m. 1534 / 6103 sayılı Kanun (6762 sayılı TTK yollaması)'},
    '818': {'yeni_kanun': '6098', 'yollama_kanunu': '6101', 'aciklama': '6101 sayılı Kanun m. 9 (818 sayılı BK yollaması)'},
    '743': {'yeni_kanun': '4721', 'yollama_kanunu': '4722', 'aciklama': '4722 sayılı Kanun m. 22 (743 sayılı MK yollaması)'},
    '2499': {'yeni_kanun': '6362', 'yollama_kanunu': '6362', 'aciklama': '6362 sayılı SPKn m. 139 (2499 sayılı SPKn yollaması)'},
    '4389': {'yeni_kanun': '5411', 'yollama_kanunu': '5411', 'aciklama': '5411 sayılı Bankacılık Kanunu m. 168 (4389 sayılı Kanun yollaması)'},
    '1475': {'yeni_kanun': '4857', 'yollama_kanunu': '4857', 'aciklama': '4857 sayılı İş Kanunu m. 120 / geçici maddeler (1475 sayılı Kanun yollaması)'},
    '2821': {'yeni_kanun': '6356', 'yollama_kanunu': '6356', 'aciklama': '6356 sayılı Kanun m. 81 (2821 sayılı Sendikalar Kanunu yollaması)'},
    '2822': {'yeni_kanun': '6356', 'yollama_kanunu': '6356', 'aciklama': '6356 sayılı Kanun m. 81 (2822 sayılı TİSGLK yollaması)'},
    '1918': {'yeni_kanun': '5607', 'yollama_kanunu': '5607', 'aciklama': '5607 sayılı Kaçakçılıkla Mücadele Kanunu m. 25 (1918 sayılı Kanun yollaması)'},
    '4926': {'yeni_kanun': '5607', 'yollama_kanunu': '5607', 'aciklama': '5607 sayılı Kaçakçılıkla Mücadele Kanunu m. 25 (4926 sayılı Kanun yollaması)'},
    '2253': {'yeni_kanun': '5395', 'yollama_kanunu': '5395', 'aciklama': '5395 sayılı Çocuk Koruma Kanunu m. 48 (2253 sayılı Kanun yollaması)'},
    '1580': {'yeni_kanun': '5393', 'yollama_kanunu': '5393', 'aciklama': '5393 sayılı Belediye Kanunu m. 85 (1580 sayılı Kanun yollaması)'},
    '3030': {'yeni_kanun': '5216', 'yollama_kanunu': '5216', 'aciklama': '5216 sayılı Büyükşehir Belediyesi Kanunu m. 31 (3030 sayılı Kanun yollaması)'},
    '1050': {'yeni_kanun': '5018', 'yollama_kanunu': '5018', 'aciklama': '5018 sayılı KMYKK m. 81 (1050 sayılı Muhasebei Umumiye Kanunu yollaması)'},
    '4077': {'yeni_kanun': '6502', 'yollama_kanunu': '6502', 'aciklama': '6502 sayılı TKHK m. 86 (4077 sayılı Kanun yollaması)'},
}


# --------------------------------------------------------------------------------------------------- yardımcı işlevler

def simdi() -> str:
    return dt.datetime.now(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


def tr_kucuk(s: str) -> str:
    return (s or '').replace('I', 'ı').replace('İ', 'i').lower()


def ad_norm(s: str) -> str:
    """Yönetmelik adını karşılaştırma için normalleştirir (Türkçe küçük harf, noktalama temiz)."""
    t = tr_kucuk(s)
    t = re.sub(r"['’`\"“”()\[\],.;:–—\-/]", ' ', t)
    t = re.sub(r'\s+', ' ', t).strip()
    return t


def ad_kok(s: str) -> str:
    """Sonundaki yönetmelik / esaslar çekim ekini soyarak sabit kök üretir."""
    n = ad_norm(s)
    n = re.sub(r'\byönetmeli[ğk][a-zçğıöşü]*$', 'yönetmelik', n)
    n = re.sub(r'\busul ve esaslar[a-zçğıöşü]*$', 'usul ve esaslar', n)
    return n


def rg_sayi_temiz(rg_sayi) -> str | None:
    if not rg_sayi:
        return None
    m = re.match(r'(\d+)', str(rg_sayi).strip())
    return m.group(1) if m else None


def iso_tarih(tarih_str: str | None) -> str | None:
    if not tarih_str:
        return None
    s = str(tarih_str).strip()
    if re.match(r'^\d{4}-\d{2}-\d{2}', s):
        return s[:10]
    m = TARIH_DMY_RE.search(s)
    if m:
        g, a, y = int(m.group(1)), int(m.group(2)), int(m.group(3))
        if 1 <= g <= 31 and 1 <= a <= 12:
            return f'{y:04d}-{a:02d}-{g:02d}'
    return None


def madde_degisiklik_tarihi(govde_metin: str | None) -> str | None:
    """Madde başındaki Mülga/İptal/Değişik şerhinden ISO tarih çıkarır."""
    if not govde_metin:
        return None
    m = MULGA_TARIH_RE.search(govde_metin[:300])
    if m:
        g, a, y = int(m.group(1)), int(m.group(2)), int(m.group(3))
        if 1 <= g <= 31 and 1 <= a <= 12:
            return f'{y:04d}-{a:02d}-{g:02d}'
    return None


def zamansal_karsilastir(yonetmelik_rg: str | None, hedef_tarih: str | None) -> str:
    y = iso_tarih(yonetmelik_rg)
    h = iso_tarih(hedef_tarih)
    if not y or not h:
        return 'bilinmiyor'
    return 'once' if y < h else 'sonra'


def madde_teselsul_var_mi(govde_metin: str | None) -> bool:
    if not govde_metin:
        return False
    return bool(TESELSUL_RE.search(govde_metin[:350]))


def belgede_madde_teselsul_var_mi(tam_metin: str | None, madde_no: str) -> bool:
    """Hedef madde bulunamadığında belge metninde o madde numarası için teselsül / numara değişikliği şerhi arar."""
    if not tam_metin or not madde_no:
        return False
    if not MADDE_NO_DEGISIK_GENEL_RE.search(tam_metin):
        return False
    num = re.escape(madde_no)
    return bool(re.search(rf'(?:{num}\s*(?:üncü|uncu|inci|ıncı|nci|ncı|\.)?\s*madde[^.]{{0,80}}teselsül|'
                          rf'teselsül[^.]{{0,80}}\b{num}\b)', tam_metin, re.I))


def yollama_haritasi_yukle(yollama_yol=YOLLAMA_YOL, dogrulanan_yol=DOGRULANAN_YOL) -> dict[str, dict]:
    """Bilinen genel yollama haritasını results/yollama_taramasi.json ile birleştirir."""
    harita: dict[str, dict] = {}
    for k, v in BILINEN_YOLLAMA.items():
        harita[k] = dict(kaynak='bilinen_yollama_haritasi', **v)

    if os.path.exists(yollama_yol) and os.path.exists(dogrulanan_yol):
        yol = json.load(open(yollama_yol, encoding='utf-8'))
        dog = json.load(open(dogrulanan_yol, encoding='utf-8'))
        kabul_list = dog.get('kabul', []) if isinstance(dog, dict) else dog
        by_id = {str(x.get('id')): x for x in kabul_list}
        for yid, yv in yol.items():
            if yv.get('durum') != 'okundu_atif_var':
                continue
            bulgu = by_id.get(str(yid))
            if not bulgu:
                continue
            hk = str(bulgu.get('hedef_kanun') or '')
            if not hk:
                continue
            kaldiran = yv.get('kaldiran') or []
            cumle = (yv.get('cumleler') or [''])[0][:220]
            if hk not in harita:
                harita[hk] = dict(
                    kaynak='yollama_taramasi',
                    yeni_kanun=','.join(str(x) for x in kaldiran) if kaldiran else None,
                    yollama_kanunu=','.join(str(x) for x in kaldiran) if kaldiran else None,
                    aciklama=cumle or 'yollama_taramasi.json içinde yollama cümlesi tespit edildi',
                )
            else:
                harita[hk]['yollama_taramasi_dogrulandi'] = True
    return harita


# --------------------------------------------------------------------------------------------------- yönetmelik indeksi

class YonetmelikIndeksi:
    """Envanterdeki 4.406 yönetmeliği kalıcı kimlikle indeksler ve eşleştirme sağlar."""

    def __init__(self, envanter: dict, genis: str = GENIS):
        self.genis = genis
        self.belgeler: list[dict] = envanter['belgeler']
        self.by_id: dict[str, dict] = {b['kimlik']: b for b in self.belgeler}
        self.by_tur_no_tertip: dict[tuple[str, str, str], list[str]] = defaultdict(list)
        self.by_tur_no: dict[tuple[str, str], list[str]] = defaultdict(list)
        self.by_rg_sayi: dict[str, list[dict]] = defaultdict(list)
        self.by_rg_tarih_sayi: dict[tuple[str, str], list[dict]] = defaultdict(list)
        self.by_cb_karar: dict[str, list[dict]] = defaultdict(list)
        self.by_bkk: dict[str, list[dict]] = defaultdict(list)
        self.by_ad_kok: dict[str, list[dict]] = defaultdict(list)
        self.tekil_ad_son2: dict[tuple[str, str], list[tuple[str, str]]] = defaultdict(list)

        for b in self.belgeler:
            cid = b['kimlik']
            tur = b['tur']
            no = str(b['mevzuat_gov_no'])
            ter = str(b['tertip'])
            self.by_tur_no_tertip[(tur, no, ter)].append(cid)
            self.by_tur_no[(tur, no)].append(cid)

            rg = rg_sayi_temiz(b.get('rg_sayi'))
            rt = iso_tarih(b.get('rg_tarih'))
            if rg:
                self.by_rg_sayi[rg].append(b)
                if rt:
                    self.by_rg_tarih_sayi[(rt, rg)].append(b)
            if tur == 'CB_YONETMELIK':
                self.by_cb_karar[no].append(b)
            elif tur == 'YONETMELIK':
                self.by_bkk[no].append(b)

            ak = ad_kok(b['ad'])
            if ak:
                self.by_ad_kok[ak].append(b)

        # Envanterde benzersiz olan ve en az 20 karakter / 3 kelime uzunluğundaki yönetmelik adlarını indeksle
        for ak, bler in self.by_ad_kok.items():
            if len(bler) != 1 or len(ak) < 20:
                continue
            kelimeler = ak.split()
            if len(kelimeler) < 3:
                continue
            # Son kelimeden önceki 2 kelime anahtarı (son kelime 'yönetmelik' veya 'esaslar')
            if kelimeler[-1] == 'yönetmelik' and len(kelimeler) >= 3:
                anahtar = (kelimeler[-3], kelimeler[-2])
            elif kelimeler[-3:] == ['usul', 've', 'esaslar'] and len(kelimeler) >= 5:
                anahtar = (kelimeler[-5], kelimeler[-4])
            else:
                continue
            self.tekil_ad_son2[anahtar].append((ak, bler[0]['kimlik']))

        # Uzun adlar önce eşleşsin
        for k in self.tekil_ad_son2:
            self.tekil_ad_son2[k].sort(key=lambda x: -len(x[0]))

        self._metin_cache: dict[str, str] = {}
        self._madde_cache: dict[str, tuple[dict, str | None]] = {}

    def metin_oku(self, cid: str) -> str:
        if cid in self._metin_cache:
            return self._metin_cache[cid]
        b = self.by_id[cid]
        dosya = b.get('dosya')
        if not dosya or b.get('metin_durumu') != 'tamam':
            self._metin_cache[cid] = ''
            return ''
        yol = os.path.join(self.genis, dosya)
        if not os.path.exists(yol):
            self._metin_cache[cid] = ''
            return ''
        t = open(yol, encoding='utf-8', errors='ignore').read()
        self._metin_cache[cid] = t
        return t

    def maddeler_oku(self, cid: str) -> tuple[dict, str | None]:
        if cid in self._madde_cache:
            return self._madde_cache[cid]
        t = self.metin_oku(cid)
        if not t or GT.SAYFA_YOK in t:
            res = ({}, None)
        else:
            res = GT.ayristir(t)
        self._madde_cache[cid] = res
        return res

    def kimlik_bul(self, tur: str, no: str, tertip=None) -> str | None:
        if tertip not in (None, ''):
            ids = self.by_tur_no_tertip.get((tur, str(no), str(tertip)), [])
            if ids:
                return ids[0]
        ids = self.by_tur_no.get((tur, str(no)), [])
        return ids[0] if ids else None

    def rg_eslestir(self, rg_no: str, tarih_iso: str | None = None, baglam: str = '') -> str | None:
        if tarih_iso:
            adaylar = self.by_rg_tarih_sayi.get((tarih_iso, rg_no), [])
            if len(adaylar) == 1:
                return adaylar[0]['kimlik']
            if adaylar:
                sec = self._adla_sec(adaylar, baglam)
                if sec:
                    return sec
        adaylar = self.by_rg_sayi.get(rg_no, [])
        if len(adaylar) == 1:
            return adaylar[0]['kimlik']
        if adaylar:
            return self._adla_sec(adaylar, baglam)
        return None

    def karar_eslestir(self, tip: str, no: str, baglam: str = '') -> str | None:
        temiz_no = re.sub(r'\s|/', '', str(no))
        adaylar = self.by_cb_karar.get(temiz_no, []) if tip == 'cb_karar' else self.by_bkk.get(temiz_no, [])
        if len(adaylar) == 1:
            return adaylar[0]['kimlik']
        if adaylar:
            return self._adla_sec(adaylar, baglam)
        return None

    def _adla_sec(self, adaylar: list[dict], baglam: str) -> str | None:
        if not baglam:
            return None
        bk = tr_kucuk(baglam)
        uyan = []
        for b in adaylar:
            sozler = [w for w in re.findall(r'\w+', tr_kucuk(b['ad']))
                      if len(w) > 3 and w not in ('hakkında', 'yönetmelik', 'yönetmeliği', 'dair', 'ilişkin', 'usul', 'esaslar')]
            if not sozler:
                continue
            oran = sum(w[:6] in bk for w in sozler) / len(sozler)
            if oran >= 0.6:
                uyan.append((oran, b['kimlik']))
        if len(uyan) == 1:
            return uyan[0][1]
        if uyan:
            uyan.sort(reverse=True)
            if uyan[0][0] > uyan[1][0] + 0.15:
                return uyan[0][1]
        return None

    def tam_ad_eslestir(self, pencere: str, haric_kimlik: str | None = None) -> str | None:
        """'… Yönetmeliği' ile biten pencerenin sonunda envanterdeki tekil tam yönetmelik adını arar."""
        pk = ad_kok(pencere)
        kelimeler = pk.split()
        if len(kelimeler) < 3:
            return None
        if kelimeler[-1] == 'yönetmelik':
            anahtar = (kelimeler[-3], kelimeler[-2])
        elif len(kelimeler) >= 5 and kelimeler[-3:] == ['usul', 've', 'esaslar']:
            anahtar = (kelimeler[-5], kelimeler[-4])
        else:
            return None
        for ak, cid in self.tekil_ad_son2.get(anahtar, ()):
            if cid == haric_kimlik:
                continue
            if pk.endswith(ak):
                # Öncesi kelime sınırında olmalı
                bas = len(pk) - len(ak)
                if bas == 0 or pk[bas - 1] == ' ':
                    return cid
        return None


# --------------------------------------------------------------------------------------------------- yardımcı durum kontrolü

class KanunMetinOnbellek:
    """corpus/*.txt dosyalarını ve ayrıştırılmış maddelerini önbellekler."""

    def __init__(self, dizin: GT.Dizin):
        self.dizin = dizin
        self._ham: dict[str, str] = {}

    def ham_metin(self, hedef_tur: str, no: str) -> str:
        k = f'{hedef_tur}:{no}'
        if k in self._ham:
            return self._ham[k]
        if hedef_tur == 'kanun':
            p = os.path.join(self.dizin.corpus, f'{no}.txt')
        else:
            kayit = self.dizin.liste.get(hedef_tur, {}).get(no)
            if not kayit:
                self._ham[k] = ''
                return ''
            p = os.path.join(self.dizin.genis, GT.TUR_HEDEF[hedef_tur], f'{no}_{kayit["tertip"]}.txt')
        t = open(p, encoding='utf-8', errors='ignore').read() if os.path.exists(p) else ''
        self._ham[k] = t
        return t


def hedef_madde_durumu(hedef_tur: str, hedef_no: str, madde_no: str | None,
                       dizin: GT.Dizin, onbellek: KanunMetinOnbellek,
                       kuyruk: str = '') -> tuple[str, dict]:
    """Hedef belge + madde durumunu çözer.

    Dönüş: (durum, detay)
    durum: 'yururlukte' | 'mulga_belge' | 'kaldirilmis_madde' | 'madde_yok' | 'degismis_madde_no' | 'cozulemeyen'
    """
    yururlukte = hedef_no in dizin.liste.get(hedef_tur, {})
    if not yururlukte:
        dayanak = dizin.mulga.get(hedef_tur, {}).get(hedef_no)
        if dayanak:
            detay = {'mulga_dayanagi': dayanak}
            if hedef_tur == 'kanun' and hedef_no in dizin.mulga_kaniti:
                detay['mulga_kaniti'] = dizin.mulga_kaniti[hedef_no]
                detay['hedef_degisiklik_tarih'] = iso_tarih(dizin.mulga_kaniti[hedef_no])
            return 'mulga_belge', detay
        return 'cozulemeyen', {'neden': f'{hedef_tur}_yururluk_ve_mulga_listesinde_yok'}

    if madde_no is None:
        return 'yururlukte', {}

    metin_no = hedef_no
    detay = {}
    if hedef_tur == 'kanun' and hedef_no in dizin.cakisan:
        secilen = dizin.cakisma_sec(hedef_no, kuyruk)
        detay['hedef_tertip'] = secilen
        if secilen == '3':
            metin_no = hedef_no + 't3'

    maddeler, yontem = dizin.maddeler(hedef_tur, metin_no)
    if maddeler is None:
        return 'cozulemeyen', {'neden': yontem}

    detay['hedef_ayristirma'] = yontem
    if madde_no not in maddeler:
        ham = onbellek.ham_metin(hedef_tur, metin_no)
        if belgede_madde_teselsul_var_mi(ham, madde_no):
            return 'degismis_madde_no', dict(detay, neden='teselsul_veya_numara_degisikligi')
        ust = madde_no.split('/')[0] if '/' in madde_no else None
        detay['harfli_ust_madde_var'] = bool(ust and ust in maddeler)
        return 'madde_yok', detay

    b = maddeler[madde_no]
    if GT.mulga_mi(b):
        detay['hedef_degisiklik_tarih'] = madde_degisiklik_tarihi(b)
        return 'kaldirilmis_madde', detay
    if madde_teselsul_var_mi(b):
        detay['hedef_degisiklik_tarih'] = madde_degisiklik_tarihi(b)
        detay['neden'] = 'teselsul_veya_yeniden_duzenleme_serhi'
        return 'degismis_madde_no', detay
    return 'yururlukte', detay


def yonetmelik_hedef_madde_durumu(hedef_cid: str, madde_no: str | None,
                                  indeks: YonetmelikIndeksi) -> tuple[str, dict]:
    b = indeks.by_id.get(hedef_cid)
    if not b:
        return 'cozulemeyen', {'neden': 'envanterde_yok'}
    if b.get('metin_durumu') != 'tamam':
        return 'cozulemeyen', {'neden': 'hedef_metin_eksik'}
    if madde_no is None:
        return 'yururlukte', {}
    maddeler, yontem = indeks.maddeler_oku(hedef_cid)
    if not maddeler or len(maddeler) < 2:
        return 'cozulemeyen', {'neden': 'hedef_ayristirilamadi'}
    if madde_no not in maddeler:
        ham = indeks.metin_oku(hedef_cid)
        if belgede_madde_teselsul_var_mi(ham, madde_no):
            return 'degismis_madde_no', {'hedef_ayristirma': yontem, 'neden': 'teselsul_veya_numara_degisikligi'}
        ust = madde_no.split('/')[0] if '/' in madde_no else None
        return 'madde_yok', {'hedef_ayristirma': yontem, 'harfli_ust_madde_var': bool(ust and ust in maddeler)}
    gov = maddeler[madde_no]
    if GT.mulga_mi(gov):
        return 'kaldirilmis_madde', {'hedef_ayristirma': yontem, 'hedef_degisiklik_tarih': madde_degisiklik_tarihi(gov)}
    if madde_teselsul_var_mi(gov):
        return 'degismis_madde_no', {
            'hedef_ayristirma': yontem,
            'hedef_degisiklik_tarih': madde_degisiklik_tarihi(gov),
            'neden': 'teselsul_veya_yeniden_duzenleme_serhi',
        }
    return 'yururlukte', {'hedef_ayristirma': yontem}


# --------------------------------------------------------------------------------------------------- yönetmelik -> yönetmelik çıkarıcı

def yonetmelik_dogrudan_atiflar(metin: str, indeks: YonetmelikIndeksi,
                                haric_cid: str | None = None) -> list[dict]:
    """Bir madde/metin içinden başka yönetmeliklere RG, BKK/CBK veya tam adla yapılan doğrudan atıfları çıkarır.
    Dönüş: [dict(hedef_cid, yontem, baglam, madde_no_listesi)]
    """
    sonuclar = []
    gorulen_aralik: list[tuple[int, int]] = []

    def ekle(bas: int, son: int, cid: str | None, yontem: str, baglam: str, maddeler: list[str] | None = None):
        for b0, s0 in gorulen_aralik:
            if not (son <= b0 or bas >= s0):
                return
        gorulen_aralik.append((bas, son))
        sonuclar.append({
            'hedef_cid': cid,
            'yontem': yontem,
            'baglam': baglam,
            'maddeler': maddeler or [],
        })

    def sonraki_maddeler(pos: int) -> list[str]:
        kuyruk = metin[pos:pos + 90]
        m = GT.REF.search(kuyruk)
        if m and m.start() < 45:
            return GT.numaralar(m.group(1))
        return []

    # 1. RG tarih/sayılı yönetmelik atfı
    for m in RG_YONETMELIK_RE.finditer(metin):
        tarih = f'{int(m.group(3)):04d}-{int(m.group(2)):02d}-{int(m.group(1)):02d}' if m.group(1) else None
        rg_no = m.group(4)
        cid = indeks.rg_eslestir(rg_no, tarih, m.group(0))
        if cid == haric_cid:
            continue
        ekle(m.start(), m.end(), cid, 'rg_tarih_sayi',
             metin[max(0, m.start() - 30):min(len(metin), m.end() + 70)],
             sonraki_maddeler(m.end()))

    # 2. BKK / Cumhurbaşkanı Kararı sayılı yönetmelik atfı
    for m in BKK_CBK_YONETMELIK_RE.finditer(metin):
        no = re.sub(r'\s|/', '', m.group(1))
        tip = 'cb_karar' if 'cumhurbaşkan' in tr_kucuk(m.group(2)) else 'bkk'
        cid = indeks.karar_eslestir(tip, no, m.group(0))
        if cid == haric_cid:
            continue
        ekle(m.start(), m.end(), cid, tip,
             metin[max(0, m.start() - 30):min(len(metin), m.end() + 70)],
             sonraki_maddeler(m.end()))

    # 3. Envanterdeki benzersiz tam yönetmelik adıyla eşleştirme
    for m in YONETMELIK_SOZCUK_RE.finditer(metin):
        # Daha önce RG veya BKK ile yakalanmış aralıktaysa geç
        if any(b0 <= m.start() <= s0 for b0, s0 in gorulen_aralik):
            continue
        bas_pencere = max(0, m.start() - 220)
        pencere = metin[bas_pencere:m.end()]
        # Son cümle sınırından sonrasını al
        pencere = re.split(r'[.;:]\s+', pencere)[-1]
        # "Bu Yönetmelik" ise atla
        if re.search(r'\bbu\s+yönetmeli', tr_kucuk(pencere[-35:])):
            continue
        cid = indeks.tam_ad_eslestir(pencere, haric_kimlik=haric_cid)
        if cid:
            ekle(max(0, m.end() - 120), m.end(), cid, 'tam_ad',
                 metin[max(0, m.start() - 80):min(len(metin), m.end() + 70)],
                 sonraki_maddeler(m.end()))

    return sonuclar


# --------------------------------------------------------------------------------------------------- dayanak incelemesi

def dayanak_maddesi_bul(tam_metin: str, maddeler: dict) -> tuple[str | None, str | None]:
    """Yönetmelikte dayanak maddesini ve gövde metnini bulur. Dönüş: (madde_no, govde_metin)."""
    if maddeler:
        anahtarlar = list(maddeler.keys())
        # 1. İlk 10 maddede açık dayanak ifadesi ("dayanılarak hazırlanmıştır" vb.) ara
        for k in anahtarlar[:10]:
            gov = GT.govde(maddeler[k])
            temiz = re.sub(r'\s+', ' ', scan.strip_notes(gov)).strip()
            if DAYANAK_IFADE_RE.search(temiz):
                return k, temiz
        # 2. İlk 10 maddede hemen üstünde tek başına 'Dayanak' kenar başlığı olan maddeyi ara
        for idx, k in enumerate(anahtarlar[:10]):
            onceki_son = maddeler[anahtarlar[idx - 1]][-80:] if idx > 0 else ''
            if onceki_son and DAYANAK_BASLIK_RE.search(onceki_son):
                gov = GT.govde(maddeler[k])
                return k, re.sub(r'\s+', ' ', scan.strip_notes(gov)).strip()
        # 3. Kalan maddelerde açık dayanak ifadesi ara
        for k in anahtarlar[10:]:
            gov = GT.govde(maddeler[k])
            temiz = re.sub(r'\s+', ' ', scan.strip_notes(gov)).strip()
            if DAYANAK_IFADE_RE.search(temiz):
                return k, temiz
    else:
        # Ayrıştırılamayan metinde ilk 4000 karakterde ara
        bas = re.sub(r'\s+', ' ', tam_metin[:4000])
        m = DAYANAK_IFADE_RE.search(bas)
        if m:
            s = max(0, m.start() - 350)
            e = min(len(bas), m.end() + 80)
            return 'ayristirilamadi', bas[s:e].strip()
    return None, None


def dayanak_hedeflerini_cikar(madde_metni: str, kaynak_tur: str, dizin: GT.Dizin,
                              onbellek: KanunMetinOnbellek) -> list[dict]:
    """Dayanak maddesinden tüm kanun, KHK ve CBK dayanak hedeflerini (maddeli ve maddesiz) çıkarır."""
    hedefler = []
    gorulen: set[tuple[str, str, str | None]] = set()

    # 1. Maddeli atıflar (genis_tarama ile aynı mantık)
    for m in GT.REF.finditer(madde_metni):
        pre = madde_metni[max(0, m.start() - 200):m.start()]
        pre = re.split(r'[.;:]\s+(?=[A-ZÇĞİÖŞÜ(])', pre)[-1]
        h = GT.hedef_tanimla(pre, kaynak_tur)
        tip = h.get('tip')
        if tip not in ('kanun', 'khk', 'cb_kararname'):
            continue
        no = h.get('no')
        if tip == 'kanun' and len(str(no)) > 4:
            continue
        for num in GT.numaralar(m.group(1)):
            key = (tip, str(no), num)
            if key in gorulen:
                continue
            gorulen.add(key)
            durum, detay = hedef_madde_durumu(tip, str(no), num, dizin, onbellek, h.get('kuyruk', ''))
            hedefler.append({
                'hedef_tur': tip,
                'hedef_no': str(no),
                'hedef_madde': num,
                'hedef_ad': (dizin.liste.get(tip, {}).get(str(no)) or {}).get('ad'),
                'durum': durum,
                'detay': detay,
            })

    # 2. Maddesiz genel dayanak belgeleri (ör. "2872 sayılı Çevre Kanunu ve ...")
    maddeli_belgeler = {(t, n) for (t, n, _) in gorulen}
    for m in DAYANAK_BELGE_RE.finditer(madde_metni):
        no = m.group(1)
        belge_turu_str = tr_kucuk(m.group(3))
        kuyruk_orta = m.group(2)
        if 'kanun hükmünde kararname' in belge_turu_str:
            tip = 'kanun' if GT.KHK_KABUL.search(m.group(0)) else 'khk'
        elif 'cumhurbaşkanlığı kararname' in belge_turu_str:
            tip = 'cb_kararname'
        else:
            # "Resmî Gazete" veya "Bakanlar Kurulu Kararı" değilse kanun
            if 'resm' in tr_kucuk(kuyruk_orta) or 'karar' in tr_kucuk(kuyruk_orta):
                continue
            tip = 'kanun'
            if len(no) > 4:
                continue
        if (tip, no) in maddeli_belgeler:
            continue
        key = (tip, no, None)
        if key in gorulen:
            continue
        gorulen.add(key)
        durum, detay = hedef_madde_durumu(tip, no, None, dizin, onbellek, kuyruk_orta)
        hedefler.append({
            'hedef_tur': tip,
            'hedef_no': no,
            'hedef_madde': None,
            'hedef_ad': (dizin.liste.get(tip, {}).get(no) or {}).get('ad'),
            'durum': durum,
            'detay': detay,
        })

    # 3. Adla anılan kanunlar (ör. "Anayasanın 124 üncü maddesi" veya "Devlet Memurları Kanunu")
    if not hedefler:
        ia = scan.son_anayasa(madde_metni)
        if ia >= 0:
            durum, detay = hedef_madde_durumu('kanun', '2709', None, dizin, onbellek)
            hedefler.append({
                'hedef_tur': 'kanun',
                'hedef_no': '2709',
                'hedef_madde': None,
                'hedef_ad': (dizin.liste.get('kanun', {}).get('2709') or {}).get('ad'),
                'durum': durum,
                'detay': detay,
            })

    return hedefler


# --------------------------------------------------------------------------------------------------- kanun -> yönetmelik taraması

def kanun_yonetmelik_tara(indeks: YonetmelikIndeksi, dizin: GT.Dizin) -> tuple[dict, dict, dict]:
    """corpus/ içindeki yürürlükteki kanunlardan yönetmeliklere yapılan atıfları çıkarır.

    Dönüş:
      - ozet_ky: kanun_yonetmelik özet sayıları (dogrudan_atif vs genel_yetki_gonderme ayrı)
      - gelen_kanun_by_yon: { yonetmelik_cid: Counter({kanun_no: sayi}) }
      - kanun_dogrudan_eslesme: { kanun_no: Counter({yonetmelik_cid: sayi}) }
    """
    ozet = Counter()
    gelen_kanun_by_yon: dict[str, Counter] = defaultdict(Counter)
    kanun_dogrudan_eslesme: dict[str, Counter] = defaultdict(Counter)

    kanun_nolar = sorted(dizin.liste.get('kanun', {}).keys(), key=lambda x: (len(x), x))
    for kno in kanun_nolar:
        if kno in dizin.okunamayan:
            continue
        p = os.path.join(dizin.corpus, f'{kno}.txt')
        if not os.path.exists(p):
            continue
        tam = open(p, encoding='utf-8', errors='ignore').read()
        if not tam or len(tam) < 200:
            continue
        # Hızlı ön-kontrol: metinde yönetmelik/usul ve esaslar geçmiyorsa atla
        if not re.search(r'[Yy]önetmeli|Usul\s+ve\s+Esaslar', tam):
            continue
        ozet['taranan_kanun_yonetmelik_gecen'] += 1
        maddeler, _ = dizin.maddeler('kanun', kno)
        parcalar = []
        if maddeler:
            for _, gov in maddeler.items():
                if GT.mulga_mi(gov):
                    continue
                parcalar.append(re.sub(r'\s+', ' ', scan.strip_notes(GT.govde(gov))))
        else:
            parcalar.append(re.sub(r'\s+', ' ', scan.strip_notes(tam)))

        for tx in parcalar:
            if not re.search(r'[Yy]önetmeli|Usul\s+ve\s+Esaslar', tx):
                continue
            dogrudan = yonetmelik_dogrudan_atiflar(tx, indeks, haric_cid=None)
            for d in dogrudan:
                ozet['dogrudan_atif_toplam'] += 1
                if d['hedef_cid']:
                    ozet['dogrudan_atif_cozulen'] += 1
                    gelen_kanun_by_yon[d['hedef_cid']][kno] += 1
                    kanun_dogrudan_eslesme[kno][d['hedef_cid']] += 1
                else:
                    ozet['dogrudan_atif_cozulemeyen'] += 1

            # Genel yönetmelik yetki / gönderme ifadeleri
            genel_say = len(GENEL_YONETMELIK_YETKI_RE.findall(tx))
            if genel_say:
                ozet['genel_yetki_gonderme'] += genel_say

    ozet['toplam'] = ozet['dogrudan_atif_toplam'] + ozet['genel_yetki_gonderme']
    ozet['eslesen_kanun_sayisi'] = len(kanun_dogrudan_eslesme)
    ozet['eslesen_yonetmelik_sayisi'] = len(gelen_kanun_by_yon)
    return dict(ozet), gelen_kanun_by_yon, kanun_dogrudan_eslesme


# --------------------------------------------------------------------------------------------------- doğrulama katmanı

def _genis_metin_havuzu(genis: str) -> dict[str, str]:
    havuz = {}
    for f in glob.glob(os.path.join(genis, '*', '*.txt')):
        havuz[os.path.relpath(f, genis)] = D.norm(open(f, encoding='utf-8', errors='ignore').read())
    return havuz


def _metinde_ara(alinti: str | None, genis_havuz: dict[str, str],
                 oncelikli_metin: str | None = None) -> tuple[bool, str | None]:
    a = D.norm(alinti)
    if len(a) < 25:
        return False, None
    if oncelikli_metin and a in oncelikli_metin:
        return True, 'hedef_metin'
    yer = D.hicbirinde_var(a)
    if yer:
        return True, f'corpus:{yer}'
    for ad, t in genis_havuz.items():
        if a in t:
            return True, f'genis:{ad}'
    return False, None


def dogrulama_katmani_uret(indeks: YonetmelikIndeksi,
                           kabul_yol: str = EK_OKUMA_KABUL,
                           adaylar_yol: str = EK_OKUMA_ADAYLAR) -> dict:
    """results/ek_okuma/kabul.json içindeki yönetmelik kayıtlarını kalıcı kimliğe bağlar ve birebir alıntı doğrular."""
    kabul_veri = json.load(open(kabul_yol, encoding='utf-8'))
    ek_adaylar = json.load(open(adaylar_yol, encoding='utf-8')) if os.path.exists(adaylar_yol) else {'aday': []}
    incelenen_yonetmelik = [x for x in ek_adaylar.get('aday', []) if x.get('kaynak_tur') in YONETMELIK_TURLERI]

    kabul_yon = [x for x in kabul_veri.get('kabul', []) if x.get('kaynak_tur') in YONETMELIK_TURLERI]
    redd_yon = [x for x in kabul_veri.get('reddedilen', []) if x.get('kaynak_tur') in YONETMELIK_TURLERI]

    # Deterministik sıralama: G1, G2, ... sayısal sırasına göre
    def _id_sira(rec: dict) -> tuple[str, int, str]:
        m = re.match(r'^([A-Za-z]+)(\d+)$', str(rec.get('id', '')))
        return (m.group(1), int(m.group(2)), str(rec.get('id', ''))) if m else ('Z', 999999, str(rec.get('id', '')))

    kabul_yon.sort(key=_id_sira)
    genis_havuz = _genis_metin_havuzu(indeks.genis)

    kayitlar = []
    say_iki_okuma_gercek = 0
    say_alinti_dogrulanan = 0
    say_gorus_ayriligi = 0

    for sira, rec in enumerate(kabul_yon, 1):
        kk = rec.get('kaynak_kanun', '')
        tur = rec.get('kaynak_tur')
        no, ter = None, None
        if ':' in kk:
            _, rest = kk.split(':', 1)
            if '_' in rest:
                no, ter = rest.split('_', 1)
            else:
                no = rest
        yon_cid = indeks.kimlik_bul(tur, no, ter) if no else None
        kaynak_norm = D.norm(indeks.metin_oku(yon_cid)) if yon_cid else ''

        # 1. alinti_atif kaynak yönetmelikte birebir doğrulanır
        atif_norm = D.norm(rec.get('alinti_atif'))
        atif_ok = bool(len(atif_norm) >= 25 and kaynak_norm and atif_norm in kaynak_norm)

        # 2. alinti_mulga doğrulanır
        mulga_alinti = rec.get('alinti_mulga')
        mulga_ok = None
        mulga_yer = None
        if mulga_alinti:
            mulga_ok, mulga_yer = _metinde_ara(mulga_alinti, genis_havuz)
            if not mulga_ok and rec.get('tur') == 'mülga kanuna atıf' and rec.get('hedef_tur') in (None, 'kanun'):
                qm = D.norm(mulga_alinti)
                if len(qm) >= 25 and qm in D.mulga_metin(str(rec.get('hedef_kanun'))):
                    mulga_ok, mulga_yer = True, f'mulga_metin:{rec.get("hedef_kanun")}'

        # 3. yollama.alinti varsa doğrulanır
        yollama = rec.get('yollama')
        yol_ok = None
        yol_yer = None
        if isinstance(yollama, dict) and yollama.get('alinti'):
            yol_ok, yol_yer = _metinde_ara(yollama.get('alinti'), genis_havuz)

        alinti_dogrulandi = atif_ok and (mulga_ok is not False) and (yol_ok is not False)
        if alinti_dogrulandi:
            say_alinti_dogrulanan += 1

        # Okuma durumu
        ikinci = rec.get('ikinci_okuma')
        ham_uyum = rec.get('iki_okuma_uyumu')
        if ham_uyum == 'uyusuyor':
            okuma_durumu = 'iki_okuma_uyusuyor'
            ikinci_karar = (ikinci or {}).get('ikinci_karar')
            if ikinci_karar in ('gercek_yollamasiz', 'gercek_yollamali'):
                say_iki_okuma_gercek += 1
        elif ham_uyum == 'gorus_ayriligi':
            okuma_durumu = 'gorus_ayriligi'
            say_gorus_ayriligi += 1
        else:
            okuma_durumu = 'tek_okuma'

        # Hedef yönetmelikse onun da kalıcı kimliğini bağla
        hedef_yon_cid = None
        ht = rec.get('hedef_tur')
        if ht in YONETMELIK_HEDEF_TURLERI:
            ht_upper = GT.TUR_HEDEF[ht]
            hedef_yon_cid = indeks.kimlik_bul(ht_upper, str(rec.get('hedef_kanun')))

        kayitlar.append({
            'kimlik': f'ML-Y{sira}',
            'ek_okuma_kimlik': rec.get('id'),
            'yonetmelik_kimlik': yon_cid,
            'yonetmelik_ad': (indeks.by_id.get(yon_cid) or {}).get('ad'),
            'kaynak_tur': tur,
            'kaynak_kanun': kk,
            'kaynak_madde': rec.get('kaynak_madde'),
            'hedef_tur': ht,
            'hedef_kanun': rec.get('hedef_kanun'),
            'hedef_yonetmelik_kimlik': hedef_yon_cid,
            'hedef_madde': rec.get('hedef_madde'),
            'tur': rec.get('tur'),
            'karar': rec.get('karar'),
            'birinci_okuma': {
                'karar': rec.get('karar'),
                'neden': rec.get('neden'),
            },
            'ikinci_okuma': {
                'karar': (ikinci or {}).get('ikinci_karar'),
                'gerekce': (ikinci or {}).get('gerekce'),
            } if ikinci else None,
            'okuma_durumu': okuma_durumu,
            'yz_okumasi': True,
            'insan_dogrulama': 'incelenmedi',
            'alinti_atif': rec.get('alinti_atif'),
            'alinti_mulga': mulga_alinti,
            'mulga_eden': rec.get('mulga_eden'),
            'yollama': yollama,
            'alinti_dogrulandi': alinti_dogrulandi,
            'alinti_dogrulama_detay': {
                'alinti_atif': atif_ok,
                'alinti_mulga': mulga_ok,
                'alinti_mulga_yer': mulga_yer,
                'yollama_alinti': yol_ok,
                'yollama_alinti_yer': yol_yer,
            },
        })

    return {
        'uretim_zamani': simdi(),
        'not_': (
            'Yönetmelik kaynaklı (KKY, CB_YONETMELIK, YONETMELIK) ek okuma doğrulama katmanıdır. '
            'Ana kanun bulgularına KARIŞTIRILMAZ. Tüm kayıtlar yapay zekâ okumasıdır '
            '(yz_okumasi: true, insan_dogrulama: "incelenmedi"); alıntılar kodla birebir yeniden doğrulanmıştır.'
        ),
        'ozet': {
            'incelenen': len(incelenen_yonetmelik) or (len(kabul_yon) + len(redd_yon)),
            'kabul_edilen': len(kayitlar),
            'reddedilen': len(redd_yon),
            'iki_okumada_gercek': say_iki_okuma_gercek,
            'alinti_dogrulanan': say_alinti_dogrulanan,
            'gorus_ayriligi': say_gorus_ayriligi,
            'tur_dagilimi': dict(Counter(k['kaynak_tur'] for k in kayitlar)),
            'karar_dagilimi': dict(Counter(k['karar'] for k in kayitlar)),
        },
        'kayitlar': kayitlar,
    }


# --------------------------------------------------------------------------------------------------- ana çalışma akışı

def _iliski_sayac_bos() -> dict:
    return {
        'toplam': 0,
        'cozulen': 0,
        'cozulemeyen': 0,
        'yururlukte': 0,
        'mulga_belge': 0,
        'kaldirilmis_madde': 0,
        'madde_yok': 0,
        'degismis_madde_no': 0,
    }


def _durum_isle(sayac: dict, durum: str):
    sayac['toplam'] += 1
    if durum == 'cozulemeyen':
        sayac['cozulemeyen'] += 1
    else:
        sayac['cozulen'] += 1
        sayac[durum] += 1


def calistir(envanter_yol: str = ENVANTER_YOL, cikti: str = CIKTI,
             genis: str = GENIS, corpus: str = CORPUS) -> dict:
    os.makedirs(cikti, exist_ok=True)
    envanter = json.load(open(envanter_yol, encoding='utf-8'))
    indeks = YonetmelikIndeksi(envanter, genis=genis)
    dizin = GT.Dizin(genis=genis, corpus=corpus, kanun_mulga_turet=True)
    onbellek = KanunMetinOnbellek(dizin)
    yollama_harita = yollama_haritasi_yukle()

    # 6 ilişki özet sayaçları
    iliski_ozet = {
        'yonetmelik_kanun': _iliski_sayac_bos(),
        'yonetmelik_yonetmelik': _iliski_sayac_bos(),
        'yonetmelik_khk': _iliski_sayac_bos(),
        'yonetmelik_cbk': _iliski_sayac_bos(),
        'kanun_yonetmelik': {},
        'yonetmelik_ici': _iliski_sayac_bos(),
    }

    # Belge bazlı özet yapıları
    # belge_giden[cid][kategori][hedef_key] -> Counter(durum)
    belge_giden: dict[str, dict[str, dict[str, Counter]]] = defaultdict(
        lambda: {'kanun': defaultdict(Counter), 'yonetmelik': defaultdict(Counter),
                 'khk': defaultdict(Counter), 'cbk': defaultdict(Counter)}
    )
    belge_gelen_yon: dict[str, Counter] = defaultdict(Counter)
    belge_ic_atif: Counter = Counter()
    belge_cozulemeyen: Counter = Counter()

    # Kanun -> ilgili yönetmelikler: kanun_no -> {(yon_cid, iliski): sayi}
    kanun_ilgili: dict[str, Counter] = defaultdict(Counter)

    # Dayanak çıktıları
    belge_dayanaklari: dict[str, dict] = {}
    inceleme_gerekli_kayitlar: list[dict] = []
    dayanak_durum_say = Counter()
    dayanak_neden_say = Counter()

    # Doğrulanmamış adaylar
    ham_adaylar: list[dict] = []

    def aday_ekle(b: dict, iliski: str, kaynak_madde: str, hedef_tur: str, hedef_no: str,
                  hedef_ad: str | None, hedef_madde, durum: str, baglam: str,
                  detay: dict, atif_bicimi: str | None = None):
        gecis = bool(
            str(kaynak_madde).upper().startswith(('GEÇİCİ', 'GEÇICI', 'EK GEÇİCİ', 'EK GEÇICI'))
            or GECIS_SINYAL_RE.search(baglam)
        )
        tarihsel = bool(TARIHSEL_ATIF_RE.search(baglam) or GT.BILINCLI_MULGA.search(baglam[:130]))
        yol_bilgi = yollama_harita.get(str(hedef_no)) if hedef_tur == 'kanun' else None
        hedef_tarih = detay.get('hedef_degisiklik_tarih')
        zamansal = zamansal_karsilastir(b.get('rg_tarih'), hedef_tarih)
        ham_adaylar.append({
            'kaynak_kimlik': b['kimlik'],
            'kaynak_tur': b['tur'],
            'kaynak_ad': b['ad'],
            'kaynak_madde': kaynak_madde,
            'iliski': iliski,
            'hedef_tur': hedef_tur,
            'hedef_no': str(hedef_no),
            'hedef_ad': hedef_ad,
            'hedef_madde': hedef_madde,
            'sorun_turu': durum,
            'atif_bicimi': atif_bicimi,
            'baglam': baglam,
            'gecis_hukmu': gecis,
            'tarihsel_atif': tarihsel,
            'yollama_bilgisi': yol_bilgi,
            'zamansal_baglam': zamansal,
            'yonetmelik_rg_tarih': iso_tarih(b.get('rg_tarih')),
            'hedef_degisiklik_tarih': hedef_tarih,
            'dogrulama_durumu': 'dogrulanmamis_aday',
            'yz_okumasi': False,
            'insan_dogrulama': 'incelenmedi',
        })

    # 1. Tüm 4.406 yönetmeliği tara
    for b in indeks.belgeler:
        cid = b['kimlik']
        tur = b['tur']
        no = str(b['mevzuat_gov_no'])

        if b.get('metin_durumu') != 'tamam':
            belge_dayanaklari[cid] = {
                'madde': None,
                'metin_ozet': None,
                'hedefler': [],
                'durum': 'eksik_metin',
            }
            dayanak_durum_say['eksik_metin'] += 1
            continue

        tam_metin = indeks.metin_oku(cid)
        maddeler, _yontem = indeks.maddeler_oku(cid)

        # ---- (a) Dayanak incelemesi
        d_madde, d_metin = dayanak_maddesi_bul(tam_metin, maddeler)
        if not d_metin:
            belge_dayanaklari[cid] = {
                'madde': None,
                'metin_ozet': None,
                'hedefler': [],
                'durum': 'tespit_edilemedi',
            }
            dayanak_durum_say['tespit_edilemedi'] += 1
        else:
            d_hedefler = dayanak_hedeflerini_cikar(d_metin, tur, dizin, onbellek)
            sorunlu_hedefler = []
            for h in d_hedefler:
                if h['hedef_tur'] == 'kanun':
                    kanun_ilgili[h['hedef_no']][(cid, 'dayanak')] += 1
                if h['durum'] in ('mulga_belge', 'kaldirilmis_madde', 'madde_yok', 'degismis_madde_no', 'cozulemeyen'):
                    sorunlu_hedefler.append(h)
                    dayanak_neden_say[h['durum']] += 1
            if sorunlu_hedefler:
                d_durum = 'inceleme_gerekli'
                neden_ozet = ', '.join(sorted({h['durum'] for h in sorunlu_hedefler}))
                inceleme_gerekli_kayitlar.append({
                    'yonetmelik_kimlik': cid,
                    'yonetmelik_tur': tur,
                    'yonetmelik_ad': b['ad'],
                    'rg_tarih': iso_tarih(b.get('rg_tarih')),
                    'dayanak_madde': d_madde,
                    'dayanak_metin_ozet': d_metin[:400],
                    'sorunlu_hedefler': sorunlu_hedefler,
                    'tum_hedef_sayisi': len(d_hedefler),
                    'durum': 'inceleme_gerekli',
                    'hukuki_gecersizlik_iddiasi': False,
                    'not_': (
                        f'Dayanak incelemesinde şu durum(lar) tespit edildi: {neden_ozet}. '
                        'Dayanak kanunun veya maddenin değişmesi/mülga olması yönetmeliğin kendiliğinden '
                        'hukuken geçersiz olduğu anlamına gelmez; uzman hukuki incelemesi gerektirir.'
                    ),
                })
            else:
                d_durum = 'tamam' if d_hedefler else 'tespit_edilemedi'
            belge_dayanaklari[cid] = {
                'madde': d_madde,
                'metin_ozet': d_metin[:400],
                'hedefler': d_hedefler,
                'durum': d_durum,
                'hukuki_gecersizlik_iddiasi': False,
            }
            dayanak_durum_say[d_durum] += 1

        if not maddeler or len(maddeler) < 2:
            continue

        # ---- (b) Madde bazlı atıflar (kanun, KHK, CBK, yönetmelik içi, yönetmelik)
        kaynak_sozluk = {'tur': tur, 'no': no}
        atiflar = GT.atif_cikar(maddeler, tur)
        for a in atiflar:
            h = a['hedef']
            tip = h['tip']
            nums = a['nums']
            ctx = a['ctx']
            km = a['kaynak_madde']

            # Yönetmelik içi
            if tip == 'kendi':
                for x in nums:
                    belge_ic_atif[cid] += 1
                    if x not in maddeler:
                        if belgede_madde_teselsul_var_mi(tam_metin, x):
                            durum = 'degismis_madde_no'
                            detay = {'neden': 'teselsul_veya_numara_degisikligi'}
                        else:
                            durum = 'madde_yok'
                            detay = {}
                    elif GT.mulga_mi(maddeler[x]):
                        durum = 'kaldirilmis_madde'
                        detay = {'hedef_degisiklik_tarih': madde_degisiklik_tarihi(maddeler[x])}
                    elif madde_teselsul_var_mi(maddeler[x]):
                        durum = 'degismis_madde_no'
                        detay = {'hedef_degisiklik_tarih': madde_degisiklik_tarihi(maddeler[x])}
                    else:
                        durum = 'yururlukte'
                        detay = {}
                    _durum_isle(iliski_ozet['yonetmelik_ici'], durum)
                    if durum in ('kaldirilmis_madde', 'degismis_madde_no'):
                        aday_ekle(b, 'yonetmelik_ici', km, GT.HEDEF_TUR[tur], cid, b['ad'], x, durum, ctx, detay, h.get('nasil'))
                continue

            # Kanun / KHK / CBK
            if tip in ('kanun', 'khk', 'cb_kararname'):
                iliski_adi = {'kanun': 'yonetmelik_kanun', 'khk': 'yonetmelik_khk', 'cb_kararname': 'yonetmelik_cbk'}[tip]
                kat = {'kanun': 'kanun', 'khk': 'khk', 'cb_kararname': 'cbk'}[tip]
                hno = str(h['no'])
                if tip == 'kanun' and len(hno) > 4:
                    for _ in nums:
                        _durum_isle(iliski_ozet[iliski_adi], 'cozulemeyen')
                        belge_cozulemeyen[cid] += 1
                    continue

                if tip == 'kanun':
                    kanun_ilgili[hno][(cid, 'atif')] += len(nums)

                hedef_ad = (dizin.liste.get(tip, {}).get(hno) or {}).get('ad')
                # Hedef belge bütünüyle mülga mı? (tek kez kontrol)
                yururlukte_belge = hno in dizin.liste.get(tip, {})
                if not yururlukte_belge:
                    durum, detay = hedef_madde_durumu(tip, hno, None, dizin, onbellek, h.get('kuyruk', ''))
                    for _ in nums:
                        _durum_isle(iliski_ozet[iliski_adi], durum)
                        if durum == 'cozulemeyen':
                            belge_cozulemeyen[cid] += 1
                        else:
                            belge_giden[cid][kat][hno][durum] += 1
                    if durum == 'mulga_belge':
                        aday_ekle(b, iliski_adi, km, tip, hno, hedef_ad, nums, durum, ctx, detay, h.get('nasil'))
                    continue

                for x in nums:
                    durum, detay = hedef_madde_durumu(tip, hno, x, dizin, onbellek, h.get('kuyruk', ''))
                    _durum_isle(iliski_ozet[iliski_adi], durum)
                    if durum == 'cozulemeyen':
                        belge_cozulemeyen[cid] += 1
                    else:
                        belge_giden[cid][kat][hno][durum] += 1
                    if durum in ('kaldirilmis_madde', 'madde_yok', 'degismis_madde_no'):
                        aday_ekle(b, iliski_adi, km, tip, hno, hedef_ad, x, durum, ctx, detay, h.get('nasil'))
                continue

            # Diğerleri (cb_karar, bkk, rg, bilinmiyor) -> yönetmelik_yonetmelik aşamasında ele alınacak veya çözülemez
            if tip in ('cb_karar', 'bkk', 'rg'):
                c = GT.hedef_coz(h, kaynak_sozluk, dizin)
                if 'bilinmiyor' not in c and c['hedef_tur'] in YONETMELIK_HEDEF_TURLERI:
                    hedef_cid = indeks.kimlik_bul(GT.TUR_HEDEF[c['hedef_tur']], str(c['hedef_no']))
                    if hedef_cid and hedef_cid != cid:
                        for x in nums:
                            durum, detay = yonetmelik_hedef_madde_durumu(hedef_cid, x, indeks)
                            _durum_isle(iliski_ozet['yonetmelik_yonetmelik'], durum)
                            belge_giden[cid]['yonetmelik'][hedef_cid][durum] += 1
                            belge_gelen_yon[hedef_cid][cid] += 1
                            if durum in ('kaldirilmis_madde', 'madde_yok', 'degismis_madde_no'):
                                aday_ekle(b, 'yonetmelik_yonetmelik', km, 'yonetmelik', hedef_cid,
                                          indeks.by_id[hedef_cid]['ad'], x, durum, ctx, detay, tip)
                        continue
            # Çözülemeyen (yalnız tip=='bilinmiyor' ise say)
            if tip == 'bilinmiyor':
                belge_cozulemeyen[cid] += len(nums)

        # ---- (c) Yönetmelik -> Yönetmelik doğrudan atıfları (RG, BKK/CBK, tam ad)
        for km, gov in maddeler.items():
            if GT.mulga_mi(gov):
                continue
            tx = re.sub(r'\s+', ' ', scan.strip_notes(GT.govde(gov)))
            if not re.search(r'[Yy]önetmeli|Usul\s+ve\s+Esaslar', tx):
                continue
            for d in yonetmelik_dogrudan_atiflar(tx, indeks, haric_cid=cid):
                hedef_cid = d['hedef_cid']
                if not hedef_cid:
                    _durum_isle(iliski_ozet['yonetmelik_yonetmelik'], 'cozulemeyen')
                    belge_cozulemeyen[cid] += 1
                    continue
                if d['maddeler']:
                    for x in d['maddeler']:
                        durum, detay = yonetmelik_hedef_madde_durumu(hedef_cid, x, indeks)
                        _durum_isle(iliski_ozet['yonetmelik_yonetmelik'], durum)
                        belge_giden[cid]['yonetmelik'][hedef_cid][durum] += 1
                        belge_gelen_yon[hedef_cid][cid] += 1
                        if durum in ('kaldirilmis_madde', 'madde_yok', 'degismis_madde_no'):
                            aday_ekle(b, 'yonetmelik_yonetmelik', km, 'yonetmelik', hedef_cid,
                                      indeks.by_id[hedef_cid]['ad'], x, durum, d['baglam'], detay, d['yontem'])
                else:
                    durum, detay = yonetmelik_hedef_madde_durumu(hedef_cid, None, indeks)
                    _durum_isle(iliski_ozet['yonetmelik_yonetmelik'], durum)
                    belge_giden[cid]['yonetmelik'][hedef_cid][durum] += 1
                    belge_gelen_yon[hedef_cid][cid] += 1

    # 2. Kanun -> Yönetmelik taraması
    ky_ozet, gelen_kanun_by_yon, kanun_dogrudan_eslesme = kanun_yonetmelik_tara(indeks, dizin)
    iliski_ozet['kanun_yonetmelik'] = ky_ozet
    for kno, c_yon in kanun_dogrudan_eslesme.items():
        for yon_cid, sayi in c_yon.items():
            kanun_ilgili[kno][(yon_cid, 'kanun_atfi')] += sayi

    # 3. Kompakt belge_ozetleri oluştur
    def _giden_liste(sozluk: dict[str, Counter]) -> list[dict]:
        out = []
        for hedef, c in sorted(sozluk.items(), key=lambda kv: (-sum(kv[1].values()), kv[0])):
            out.append({'hedef': hedef, 'sayi': sum(c.values()), 'durumlar': dict(sorted(c.items()))})
        return out

    def _gelen_liste(c: Counter) -> list[dict]:
        return [{'kaynak': k, 'sayi': v} for k, v in sorted(c.items(), key=lambda kv: (-kv[1], kv[0]))]

    belge_ozetleri = {}
    for b in indeks.belgeler:
        cid = b['kimlik']
        g = belge_giden.get(cid)
        belge_ozetleri[cid] = {
            'giden_kanun': _giden_liste(g['kanun']) if g else [],
            'giden_yonetmelik': _giden_liste(g['yonetmelik']) if g else [],
            'giden_khk': _giden_liste(g['khk']) if g else [],
            'giden_cbk': _giden_liste(g['cbk']) if g else [],
            'gelen_yonetmelik': _gelen_liste(belge_gelen_yon[cid]) if cid in belge_gelen_yon else [],
            'gelen_kanun': _gelen_liste(gelen_kanun_by_yon[cid]) if cid in gelen_kanun_by_yon else [],
            'ic_atif': belge_ic_atif.get(cid, 0),
            'cozulemeyen': belge_cozulemeyen.get(cid, 0),
        }

    # 4. kanun_ilgili_yonetmelikler oluştur
    iliski_oncelik = {'dayanak': 0, 'kanun_atfi': 1, 'atif': 2}
    kanun_ilgili_yonetmelikler = {}
    for kno, c in sorted(kanun_ilgili.items(), key=lambda kv: (len(kv[0]), kv[0])):
        liste = [
            {'id': yon_cid, 'iliski': iliski, 'sayi': sayi}
            for (yon_cid, iliski), sayi in c.items()
        ]
        liste.sort(key=lambda x: (iliski_oncelik[x['iliski']], -x['sayi'], x['id']))
        kanun_ilgili_yonetmelikler[kno] = liste

    # 5. Adayları tekilleştir ve sırala
    gor, tekil_adaylar = set(), []
    for a in ham_adaylar:
        key = (
            a['kaynak_kimlik'], a['kaynak_madde'], a['iliski'], a['hedef_tur'], a['hedef_no'],
            json.dumps(a['hedef_madde'], ensure_ascii=False), a['sorun_turu'], a['baglam'][:80],
        )
        if key not in gor:
            gor.add(key)
            tekil_adaylar.append(a)

    sira_tur = {'mulga_belge': 0, 'kaldirilmis_madde': 1, 'degismis_madde_no': 2, 'madde_yok': 3}
    tekil_adaylar.sort(key=lambda a: (
        sira_tur.get(a['sorun_turu'], 9), a['iliski'], a['hedef_tur'], a['hedef_no'],
        a['kaynak_kimlik'], str(a['kaynak_madde']),
    ))
    adaylar = [dict(aday_kimlik=f'ML-YA{i}', **a) for i, a in enumerate(tekil_adaylar, 1)]

    zaman = simdi()

    # Çıktı 1: atiflar.json
    atiflar_cikti = {
        'uretim_zamani': zaman,
        'not_': (
            '6 atıf ilişkisinin (yonetmelik_kanun, yonetmelik_yonetmelik, yonetmelik_khk, yonetmelik_cbk, '
            'kanun_yonetmelik, yonetmelik_ici) deterministik analizi. Çözülemeyen atıflar mülga veya madde yok sayılmaz.'
        ),
        'ozet': iliski_ozet,
        'belge_ozetleri': belge_ozetleri,
        'kanun_ilgili_yonetmelikler': kanun_ilgili_yonetmelikler,
    }

    # Çıktı 2: dayanaklar.json
    inceleme_gerekli_kayitlar.sort(key=lambda x: (x['yonetmelik_tur'], x['yonetmelik_kimlik']))
    dayanaklar_cikti = {
        'uretim_zamani': zaman,
        'not_': (
            'Yönetmelik dayanak hükümlerinin deterministik incelemesi. Dayanak kanunun/KHK/CBK veya maddenin '
            'değişmesi/mülga olması durumunda ASLA otomatik hukuki geçersizlik sonucu çıkarılmaz; yalnızca '
            'durum="inceleme_gerekli" ve hukuki_gecersizlik_iddiasi=false kaydı oluşturulur.'
        ),
        'ozet': {
            'toplam_yonetmelik': len(indeks.belgeler),
            'dayanak_bulunan': dayanak_durum_say['tamam'] + dayanak_durum_say['inceleme_gerekli'],
            'tamam': dayanak_durum_say['tamam'],
            'inceleme_gerekli': dayanak_durum_say['inceleme_gerekli'],
            'tespit_edilemedi': dayanak_durum_say['tespit_edilemedi'],
            'eksik_metin': dayanak_durum_say['eksik_metin'],
            'sorun_neden_dagilimi': dict(sorted(dayanak_neden_say.items())),
        },
        'inceleme_gerekli_kayitlar': inceleme_gerekli_kayitlar,
        'belge_dayanaklari': belge_dayanaklari,
    }

    # Çıktı 3: adaylar.json
    adaylar_cikti = {
        'uretim_zamani': zaman,
        'not_': (
            'DOĞRULANMAMIŞ ADAYLAR. Ana bulgu sayılarına eklenmez; insan doğrulaması bütün kayıtlarda '
            '"incelenmedi" durumundadır. Geçiş hükmü, tarihsel atıf, yollama bilgisi ve zamansal bağlam etiketleri eklenmiştir.'
        ),
        'ozet': {
            'toplam_aday': len(adaylar),
            'iliski_dagilimi': dict(Counter(a['iliski'] for a in adaylar)),
            'sorun_turu_dagilimi': dict(Counter(a['sorun_turu'] for a in adaylar)),
            'baglam_dagilimi': {
                'gecis_hukmu': sum(1 for a in adaylar if a['gecis_hukmu']),
                'tarihsel_atif': sum(1 for a in adaylar if a['tarihsel_atif']),
                'yollama_bilgisi_var': sum(1 for a in adaylar if a['yollama_bilgisi'] is not None),
                'zamansal_baglam': dict(Counter(a['zamansal_baglam'] for a in adaylar)),
            },
        },
        'adaylar': adaylar,
    }

    # Çıktı 4: dogrulanan.json
    dogrulanan_cikti = dogrulama_katmani_uret(indeks)

    for ad, veri in (
        ('atiflar.json', atiflar_cikti),
        ('dayanaklar.json', dayanaklar_cikti),
        ('adaylar.json', adaylar_cikti),
        ('dogrulanan.json', dogrulanan_cikti),
    ):
        with open(os.path.join(cikti, ad), 'w', encoding='utf-8') as f:
            json.dump(veri, f, ensure_ascii=False, indent=1)

    return {
        'atiflar_ozet': atiflar_cikti['ozet'],
        'dayanaklar_ozet': dayanaklar_cikti['ozet'],
        'adaylar_ozet': adaylar_cikti['ozet'],
        'dogrulanan_ozet': dogrulanan_cikti['ozet'],
    }


def main():
    sonuc = calistir()
    print(json.dumps(sonuc, ensure_ascii=False, indent=2))


if __name__ == '__main__':
    main()
