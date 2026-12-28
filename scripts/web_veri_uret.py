"""Web arayüzü için küçük, parçalı JSON dosyaları üretir (web/public/veri/).

Kullanım:
    python3 scripts/web_veri_uret.py                 # kısaltma kanunları tam; öteki kayıt kanunlarından kayıt maddeleri
    python3 scripts/web_veri_uret.py --metin bulgulu # kayıtlarda geçen bütün kanunların tam metni
    python3 scripts/web_veri_uret.py --metin tum     # külliyattaki bütün kanunların madde metinleriyle
    python3 scripts/web_veri_uret.py --metin yok     # madde metni üretmeden

Girdiler yalnız okunur; depodaki sonuç dosyalarına yazılmaz. Ağ kullanılmaz. `corpus/` (git dışı) yoksa madde
metinleri, mülga hüküm listeleri ve atıf ağı "veri yok" olarak işaretlenir.

Diğer ajanların ürettiği dosyalar varsa okunur, yoksa o bölüm `durum: "henuz_uretilmedi"` ile boş bırakılır:
    results/birlesik/kayitlar.json, results/denetim/bulgu_denetimi.json,
    results/lean_teoremleri.json, inceleme/kayitlar.jsonl, results/genis/ozet.json, results/kaynak_kaydi/ozet.json,
    results/degisiklik/son.json

Kimlikler: tarama kayıtları `ML-A<aday id>`, hat öncesi bulgular `ML-H<no>`.
İnsan doğrulama durumu her kayıtta "incelenmedi" olarak başlar; yalnız inceleme/kayitlar.jsonl bunu değiştirir.
Dil modeli (yapay zekâ) okuması insan incelemesi sayılmaz ve ayrı alanda tutulur.
"""
import argparse
import csv
import datetime as dt
import glob
import gzip
import json
import os
import re
import shutil
import sqlite3
import subprocess
import sys
from collections import Counter, defaultdict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from denetim_motoru import etiketi_mulga  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'results')
CORPUS = os.path.join(ROOT, 'corpus')
VARSAYILAN_CIKTI = os.path.join(ROOT, 'web', 'public', 'veri')
GITHUB = 'https://github.com/hasanimer/mevzuatlean'

HENUZ = 'henuz_uretilmedi'

# Kısaltma sözlüğü (arayüzdeki arama ayrıştırıcısıyla aynı; web/src/lib/kisaltmalar.ts).
KISALTMALAR = {
    'AY': '2709', 'ANAYASA': '2709', 'TBK': '6098', 'HMK': '6100', 'İİK': '2004', 'TCK': '5237', 'CMK': '5271',
    'TMK': '4721', 'TTK': '6102', 'İYUK': '2577', 'DMK': '657', 'GVK': '193', 'VUK': '213', 'KVKK': '6698',
    'İŞ K.': '4857', 'İŞK': '4857', 'KVK': '5520', 'KDVK': '3065', 'AATUHK': '6183', 'SSGSSK': '5510',
    'CGTİK': '5275', 'KMK': '634', 'TKHK': '6502', 'SPKN': '6362', 'TEBK': '7201', 'AVUKATLIK K.': '1136',
    'NOTERLİK K.': '1512', 'İMAR K.': '3194', 'KABAHATLER K.': '5326',
}

ALAN_YONTEMI = ('Otomatik, kural tabanlı: kanun adındaki anahtar sözcüklere göre (ör. "VERGİ", "CEZA", "SOSYAL '
                'SİGORTA") sıralı kurallarla atanır; ilk eşleşen kural kazanır. Hukuki bir sınıflandırma değildir; '
                'çok konulu kanunlar tek alana düşer. Kurallar: scripts/web_veri_uret.py ALAN_KURALLARI.')

# Sıra önemlidir: ilk eşleşen kazanır.
ALAN_KURALLARI = [
    ('uluslararasi', 'Uluslararası anlaşma onayı', [r'ONAYLANMASININ UYGUN', r'ANLAŞMASININ', r'SÖZLEŞMESİNİN ONAY']),
    ('anayasa', 'Anayasa ve anayasa yargısı', [r'^TÜRKİYE CUMHURİYETİ ANAYASASI', r'ANAYASA MAHKEMESİ']),
    ('usul', 'Usul ve yargı örgütü', [r'MUHAKEME', r'YARGILAMA USUL', r'İCRA VE İFLAS', r'TEBLİGAT', r'NOTER',
                                      r'AVUKATLIK', r'HÂKİMLER|HAKİMLER', r'YARGITAY', r'DANIŞTAY', r'MAHKEME',
                                      r'ARABULUCULUK', r'BİLİRKİŞİ', r'ADLİ|ADLÎ', r'ÇEKİŞMESİZ', r'TAHKİM']),
    ('vergi', 'Vergi ve kamu maliyesi', [r'VERGİ', r'HARÇ', r'GÜMRÜK', r'BÜTÇE', r'KAMU MALİ', r'MALİ YÖNETİM',
                                         r'AMME ALACAK', r'SAYIŞTAY', r'HAZİNE', r'KATMA DEĞER', r'DAMGA', r'FON',
                                         r'BORÇLANMA', r'GELİR', r'MUHASEBE']),
    ('ceza', 'Ceza ve infaz', [r'CEZA', r'İNFAZ', r'KAÇAKÇILI', r'TERÖR', r'SUÇ', r'KABAHAT', r'UYUŞTURUCU',
                               r'ATEŞLİ SİLAH', r'ÇOCUK KORUMA', r'KARA PARA', r'İSTİMLAK', r'DENETİMLİ SERBESTLİK']),
    ('is_sosyal', 'İş ve sosyal güvenlik', [r'\bİŞ KANUNU', r'SENDİKA', r'TOPLU İŞ', r'SOSYAL SİGORTA',
                                             r'SOSYAL GÜVENLİK', r'EMEKLİ', r'İŞSİZLİK', r'İŞ SAĞLIĞI', r'SOSYAL HİZMET',
                                             r'BASIN MESLEĞ', r'DENİZ İŞ', r'ÇALIŞMA', r'ENGELLİ', r'MALULLÜK',
                                             r'ŞEHİT', r'GAZİ']),
    ('ticaret', 'Ticaret, ekonomi ve finans', [r'TİCARET', r'ŞİRKET', r'BANKA', r'SERMAYE PİYASASI', r'SİGORTA',
                                                 r'REKABET', r'TÜKETİCİ', r'KOOPERATİF', r'ODALAR', r'BORSA', r'\bÇEK\b',
                                                 r'KAMBİYO', r'YATIRIM', r'TEŞVİK', r'İHALE', r'ÖDEME', r'FİNANS',
                                                 r'MARKA', r'PATENT', r'FİKİR VE SANAT', r'ESNAF', r'SANAYİ', r'ÜRÜN',
                                                 r'SERBEST BÖLGE', r'ÖZELLEŞTİRME', r'MAĞAZA', r'ELEKTRONİK İMZA',
                                                 r'ACENTA', r'PİYANGO', r'AT YARIŞ', r'RULET', r'İNHİSAR', r'İSTATİSTİK',
                                                 r'ÖLÇÜLER', r'STANDARD', r'TEKNOLOJİ', r'ARAŞTIRMA, GELİŞTİRME',
                                                 r'DEĞERLİ KAĞIT', r'EVRENSEL HİZMET',
                                                 r'İHRACAT', r'KALKINMA', r'PİYASA', r'PARA', r'KREDİ']),
    ('temel_haklar', 'Temel haklar, kişi ve aile', [r'KİŞİSEL VERİ', r'AİLENİN KORUNMASI', r'ŞİDDET',
                                                     r'İNSAN HAKLARI', r'FIRSAT EŞİTLİĞİ', r'ÇOCUK KAÇIRMA',
                                                     r'EŞİTLİK', r'KADIN']),
    ('medeni', 'Medeni hukuk, borçlar ve eşya', [r'ÖZEL HUKUK', r'KEFALET', r'REHNİ', r'FAİZ', r'MEDENİ|MEDENÎ', r'BORÇLAR', r'KAT MÜLKİYETİ', r'TAPU',
                                                   r'KADASTRO', r'MİRAS', r'NÜFUS', r'EVLEN', r'KİRA', r'VAKIF',
                                                   r'DERNEK', r'KAMULAŞTIRMA', r'MÜLKİYET']),
    ('guvenlik', 'Güvenlik ve savunma', [r'ASKER', r'SİLAHLI KUVVET', r'MİLLÎ SAVUNMA|MİLLİ SAVUNMA', r'JANDARMA',
                                         r'POLİS', r'EMNİYET', r'SAHİL GÜVENLİK', r'İSTİHBARAT', r'SEFERBERLİK',
                                         r'HARP', r'SUBAY', r'ERBAŞ', r'YEDEK', r'GÜVENLİK', r'SINIR', r'OLAĞANÜSTÜ',
                                         r'SIKIYÖNETİM', r'AFET', r'SİVİL SAVUNMA', r'TOPLANTI VE GÖSTERİ',
                                         r'ASAYİŞ', r'KOLLUK', r'BEKÇİ', r'ÇAVUŞ', r'MÜDAFAA', r'MİLLİ KORUNMA',
                                         r'SİLAH', r'HARB', r'İLTİCA', r'\bERLERİ']),
    ('egitim_saglik', 'Eğitim, kültür ve sağlık', [r'EĞİTİM', r'ÖĞRETİM', r'ÜNİVERSİTE', r'KÜLTÜR', r'SAĞLIK',
                                                     r'HEKİM', r'ECZA', r'İLAÇ', r'SPOR', r'TABİP', r'HASTANE',
                                                     r'DİYANET', r'BASIN', r'RADYO', r'TELEVİZYON', r'DİL KURUMU',
                                                     r'TARİH', r'MÜZE', r'ESER', r'BİLİM', r'GENÇLİK', r'HIFZISSIHHA', r'TABABET',
                                                     r'İSPENÇİYARİ', r'HEMŞİRE', r'OPTİSYEN', r'KOZMETİK', r'ORGAN',
                                                     r'VEREM', r'SITMA', r'KALITSAL', r'UÇUCU', r'MATBAA', r'SİNEMA',
                                                     r'MAARİF', r'ÖĞRETMEN', r'TEDRİSAT', r'TALEBE', r'HARFLERİ',
                                                     r'ÖĞRENİM', r'ÖLÇME, SEÇME', r'AKADEMİ', r'KİMYAGER']),
    ('altyapi', 'İmar, çevre, enerji, ulaştırma ve tarım', [r'İMAR', r'ÇEVRE', r'ENERJİ', r'ELEKTRİK', r'MADEN',
                                                              r'PETROL', r'KARAYOL', r'DEMİRYOL', r'HAVA', r'DENİZ',
                                                              r'LİMAN', r'ULAŞTIRMA', r'TARIM', r'ORMAN', r'\bSU\b',
                                                              r'SULAR', r'MERA', r'HAYVAN', r'\bAV\b', r'BALIK',
                                                              r'GIDA', r'TOHUM', r'KIYI', r'TURİZM', r'KENTSEL',
                                                              r'AFET RİSKİ', r'HABERLEŞME', r'POSTA', r'TELGRAF',
                                                              r'BAYINDIRLIK', r'KÖY', r'ŞEKER', r'TÜTÜN', r'ÇAY',
                                                              r'ATOM', r'NÜKLEER', r'YAPI', r'TOPRAK', r'ARAZİ', r'GECEKONDU', r'KONUT',
                                                              r'ARSA', r'PARK', r'BOĞAZİÇİ', r'ALANI HAKKINDA', r'ÇELTİK',
                                                              r'PAMUK', r'ZEYTİN', r'FINDIK', r'SULAMA', r'AVCILI',
                                                              r'İKLİM', r'METEOROLOJİ', r'BİTKİ', r'ÇİFTÇİ', r'HARİTA',
                                                              r'TAŞKÖMÜRÜ', r'KAPLICA', r'TAŞIT']),
    ('idare', 'İdare, teşkilat ve personel', [r'MEMUR', r'PERSONEL', r'TEŞKİLAT', r'BAKANLI', r'BELEDİYE',
                                              r'İL İDARE', r'İL ÖZEL', r'KAMU GÖREVLİ', r'GÖREV VE YETKİ', r'KURUMU',
                                              r'KURULU', r'İDARİ|İDARÎ', r'BAŞKANLI', r'MÜSTEŞARLI', r'GENEL MÜDÜRLÜ',
                                              r'DEVLET', r'KAMU', r'SEÇİM', r'MECLİS', r'SİYASİ PARTİ', r'DİLEKÇE',
                                              r'BİLGİ EDİNME', r'KADRO', r'AYLIK', r'ÜCRET', r'TAZMİNAT', r'HARCIRAH', r'İLÇE',
                                              r'İL KURULMASI', r'İLİNİN KURULMASI', r'MAHALLİ İDARE', r'MUHTAR',
                                              r'VATANDAŞLI', r'PASAPORT', r'YABANCILAR', r'KİMLİK', r'SOYADI',
                                              r'İSKAN', r'YÖNETMELİK', r'ÖDENEK', r'MİLLETLERARASI MÜNASEBET',
                                              r'KOMİSYONU']),
]
ALAN_DIGER = ('diger', 'Diğer / sınıflandırılamadı')
ALAN_ADLARI = {k: a for k, a, _ in ALAN_KURALLARI}
ALAN_ADLARI[ALAN_DIGER[0]] = ALAN_DIGER[1]

AY_ADLARI = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım',
             'Aralık']

SONUC_ADLARI = {
    'kanunMulga': 'Hedef kanun bütünüyle mülga',
    'maddeMulga': 'Hedef madde mülga',
    'maddeYok': 'Hedef madde metinde yok',
    None: 'Lean önermesi yok',
}
TUR_ADLARI = {
    'hedef mülga': 'Mülga maddeye atıf',
    'mülga kanuna atıf': 'Mülga kanuna atıf',
    'hedef madde yok': 'Var olmayan maddeye atıf',
}
KARAR_ADLARI = {
    'gercek_yollamali': 'Sorunlu atıf; genel yollama hükmü var',
    'gercek_yollamasiz': 'Sorunlu atıf; yollama hükmü tespit edilemedi',
    'belirsiz': 'Belirsiz',
    'sahte': 'Sorun yok (yanlış alarm)',
}


# ----------------------------------------------------------------------------------------------------------------
# Yardımcılar
# ----------------------------------------------------------------------------------------------------------------
def oku_json(*yol):
    p = os.path.join(ROOT, *yol)
    if not os.path.exists(p):
        return None
    with open(p, encoding='utf-8') as f:
        return json.load(f)


def oku_jsonl(*yol):
    p = os.path.join(ROOT, *yol)
    if not os.path.exists(p):
        return None
    out = []
    with open(p, encoding='utf-8') as f:
        for satir in f:
            satir = satir.strip()
            if satir:
                try:
                    out.append(json.loads(satir))
                except json.JSONDecodeError:
                    continue
    return out


def yaz(cikti, ad, veri, girinti=None):
    p = os.path.join(cikti, ad)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'w', encoding='utf-8') as f:
        json.dump(veri, f, ensure_ascii=False, indent=girinti, separators=None if girinti else (',', ':'))


def git(*arg):
    try:
        r = subprocess.run(['git', '-C', ROOT, *arg], capture_output=True, text=True, timeout=20)
        return r.stdout.strip() if r.returncode == 0 else None
    except Exception:  # noqa: BLE001
        return None


def tr_ust(s):
    return (s or '').replace('i', 'İ').replace('ı', 'I').upper()


def alan_bul(ad, no=None):
    if no == '2709':
        return 'anayasa'
    u = tr_ust(ad)
    if not u:
        return ALAN_DIGER[0]
    for anahtar, _, kaliplar in ALAN_KURALLARI:
        for k in kaliplar:
            if re.search(k, u):
                return anahtar
    return ALAN_DIGER[0]


def bosluk(s):
    return re.sub(r'\s+', ' ', (s or '').replace('\xa0', ' ')).strip()


def tarih_iso(s):
    """'12/7/2013' -> '2013-07-12'; geçersizse None."""
    m = re.fullmatch(r'\s*(\d{1,2})[./](\d{1,2})[./](\d{4})\s*', s or '')
    if not m:
        return None
    g, a, y = int(m.group(1)), int(m.group(2)), int(m.group(3))
    try:
        return dt.date(y, a, g).isoformat()
    except ValueError:
        return None


MADDE_ONEKI = re.compile(r'^(EK\s+GEÇ[İI]C[İI]|GEÇ[İI]C[İI]|EK|MÜKERRER|MUVAKKAT)\s+(.+)$')


def madde_gosterim(m):
    if m is None or m == '':
        return None
    m = str(m).strip()
    mm = MADDE_ONEKI.match(tr_ust(m))
    if mm:
        on = madde_anahtari(m).rsplit(' ', 1)[0]
        ad = {'EK': 'Ek', 'GEÇİCİ': 'Geçici', 'EK GEÇİCİ': 'Ek Geçici', 'MÜKERRER': 'Mükerrer', 'MUVAKKAT': 'Muvakkat'}[on]
        return ad + ' ' + m[mm.start(2):]
    return m


def madde_anahtari(m):
    """Arayüzde kullanılan madde anahtarı: '210', '14/A', 'EK 3', 'GEÇİCİ 2', 'MÜKERRER 298', 'EK GEÇİCİ 1'."""
    if m is None:
        return None
    m = str(m).strip()
    mm = MADDE_ONEKI.match(tr_ust(m))
    if mm:
        on = re.sub(r'\s+', ' ', mm.group(1))
        on = 'EK GEÇİCİ' if on.startswith('EK G') else 'GEÇİCİ' if on.startswith('GE') else on
        return on + ' ' + mm.group(2).replace(' ', '')
    return m.replace(' ', '')


def mevzuat_url(no, tertip, tur=1):
    if not no or not re.fullmatch(r'\d+', str(no)):
        return None
    return f'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo={no}&MevzuatTur={tur}&MevzuatTertip={tertip or 5}'


# ----------------------------------------------------------------------------------------------------------------
# Kanun listesi ve külliyat
# ----------------------------------------------------------------------------------------------------------------
def kanun_listesi():
    kan = oku_json('corpus', '_kanunlar.json') or []
    mul = oku_json('corpus', '_mulga.json') or []
    return kan, mul


def kanun_adi(ad):
    """Mülga listesindeki "TÜRK CEZA KANUNUNUN YÜRÜRLÜKTEN KALDIRILMIŞ HÜKÜMLERİ" gibi adlardan kanunun kendi adı."""
    m = re.fullmatch(r"(.+?)\s+YÜRÜRLÜKTEN\s+KALDIRIL(?:MIŞ|AN)\s+HÜKÜMLERİ", bosluk(ad))
    if not m:
        return ad
    kok = re.sub(r"KANUNU[´'’]?NUN$", 'KANUNU', m.group(1))
    kok = re.sub(r'\b(HAKKINDA|HAKKINDAKİ|DAİR|İLİŞKİN) KANUNUN$', r'\1 KANUN', kok)
    return re.sub(r"(?<=[IİUÜ])[´'’]?N[IİUÜ]N$", '', re.sub(r'\bKANUNUN$', 'KANUNU', kok))


def baslik_bilgisi(metin):
    """Külliyat dosyasının başındaki künye: kabul tarihi, Resmî Gazete tarih/sayı, tertip."""
    b = bosluk(metin[:4000])
    out = {}
    m = re.search(r'Kabul Tarihi\s*:\s*(\d{1,2}/\d{1,2}/\d{4})', b)
    if m:
        out['kabul_tarihi'] = tarih_iso(m.group(1))
    m = re.search(r'Resm[îi] Gazete\s*:\s*Tarih\s*:\s*(\d{1,2}/\d{1,2}/\d{4})\s*Sayı\s*:\s*(\d+)', b)
    if m:
        out['rg_tarihi'] = tarih_iso(m.group(1))
        out['rg_sayi'] = m.group(2)
    m = re.search(r'Tertip\s*:\s*(\d+)', b)
    if m:
        out['dustur_tertip'] = m.group(1)
    return out


def ham_paragraflar(govde):
    """Boş olmayan paragraflar, satır içi boşlukları korunmuş olarak."""
    t = govde.replace('\r', '').replace('\xa0', ' ')
    return [p for p in re.split(r'\n[ \t]*\n', t) if bosluk(p)]


def paragraflar(govde):
    """Ham madde gövdesini paragraflara ayırır; kelime kaydırmasından gelen satır sonlarını birleştirir."""
    return [bosluk(p) for p in ham_paragraflar(govde)]


def baslik_dipnotsuz(ham):
    """Kenar başlığından dipnot işaretlerini atar: 'Levhadan silme [28]', 'Bağlantılı sözleşme   2', 'Ceza hükümleri (1)'.

    Çıplak rakam yalnız ham metinde başlıktan en az iki boşlukla ayrılmışsa dipnottur; '% 45' gibi asıl metin kalır.
    """
    t = re.sub(r'\s*\[\s*\d+\s*\]', '', ham.replace('\xa0', ' ')).rstrip()
    t = re.sub(r'(?<=\S)(?:[ \t]{2,}\d{1,3})+$', '', t)
    t = re.sub(r'(?<=\S)\s*\(\d{1,3}\)$', '', t)
    return bosluk(t).rstrip(':').strip() or None


SAYFA_SONU = re.compile(r'(\n\n[ \t]*\n[ \t]*)?\n\n[ \t]*(\d{1,5})[ \t]*(?=\n\n)')
EK_SAYFA = re.compile(r'\n\n[ \t]*((\d{1,5})-\d{1,3}(?:[ \t]*\n[ \t]*(\d{1,5}))?)[ \t]*(?=\n\n)')
AYRAC = re.compile(r'\n[ \t]*[_—–\-]{5,}[ \t]*(?=\n)')
DIPNOT_BASI = re.compile(r'\(\s*(?:\d{1,2}|\*+)\s*\)')
DIPNOT, DIPNOT_BELIRSIZ = '\ue000', '\ue001'  # dipnot paragraflarının geçici işaretleri; çıktıya yazılmaz
PARAGRAF_ARASI = re.compile(r'\n[ \t]*\n')


# Madde başlığı. parse.HEAD'in tanıdığı her başlığı tanır; onun atladığı biçimleri de ayırır: mükerrer, ek geçici ve muvakkat
# maddeler, küçük ya da çift harfli ekler (308/ç, 792/AA), ortak başlıklar (7 ila 10; 60, 61, 62; 56 – 62; 23- 24- 25-;
# (3 - 5)), numaradan sonra dipnot işareti ([2]), farklı tireler ve kaynaktaki yazım hataları (Gecici, GEÇİÇİ, G eçici, Madda,
# Maddde, M adde, adde, MADDE l8, Madde 4l7, 'Madde – 635 :'). parse.py'yi atıf taraması ve Lean üretimi kullandığı için kural oraya
# değil buraya yazılmıştır.
_BOS = r'[ \t\xa0]*'
_TIRE = '[-–—‒−‐]'
_ONEK = (r'(?:[Ee][Kk]\s+)?G' + _BOS + r'(?:EÇİCİ|EÇICI|EÇİÇİ|eçici|ecici)|[Ee][Kk]|MÜKERRER|[Mm]ükerrer|MUVAKKAT|[Mm]uvakkat')
_NUMARA = (r'(?:\d+(?:l\d+)?|l\d+|l(?=\W|$))(?:\s*/\s*[A-Za-zÇĞİÖŞÜçğıöşü]{1,2}(?!\w)|[A-Z](?=\s*' + _TIRE + r'|$)|[a-zçğıöşü](?=\s|$|' + _TIRE + '))?')
_MADDE = r'(?:[Mm]' + _BOS + r')?[Aa][Dd]{2,3}[EeAa]'
_ILA = r'(?:il[aâ]|İL[AÂ])'
_ORTAK = r'(?:\s*(?:,|' + _TIRE + r'?\s*\b' + _ILA + r'(?=\s|\d)|\bve\b)\s*(?:' + _MADDE + r'\s+)?' + _NUMARA + ')*'
_ARALIK = r'(?:\s*' + _TIRE + r'{1,2}\s*' + _NUMARA + ')+'
_BASLIK = r'(?m)^\s*(?:(?P<onek>' + _ONEK + r')\s+)?' + _MADDE
MADDE_BASI = re.compile(
    _BASLIK + r'(?:'
    r'\s+(?P<aralik>' + _NUMARA + _ARALIK + r')(?=\s*' + _TIRE + r'?\s*\(|\s*' + _TIRE + r')(?:\s*' + _TIRE + r')?'  # 56 – 62 – (Mülga
    r'|\s*\((?P<ayrac>\d+\s*(?:' + _TIRE + '|' + _ILA + r')\s*\d+)\s*\)\s*' + _TIRE +  # (3 - 5) –
    r'|\s*(?P<no>' + _NUMARA + _ORTAK + r')\xad?\s*(?:(?:\[\d+\]|\(\d\))\s*)*\.?\s*' + _TIRE +
    r'|\s+' + _TIRE + r'\s*(?P<ters>' + _NUMARA + r')\s*(?::|(?=\())'  # Madde – 635 :
    r')')
# Kaynakta çizgisi unutulmuş başlık ('MADDE 428  İşyerinin …', 'Madde 87 (Mülga: …)'); yalnız madde_basliklari sınayarak kullanır.
CIZGISIZ = re.compile(_BASLIK + r'\s+(?P<no>' + _NUMARA + ')' + _BOS + r'(?:\(\s*(?=Mülga)|(?:\[\d+\]\s*)+(?=\(1\))|(?<=\s)(?=[A-ZÇĞİÖŞÜ][a-zçğıöşü]))')
# Kenar başlığı ile madde aynı satırdaysa ('Uygulanacak hükümler      MADDE 135-') satırın parçaları ayrı paragraf yapılır.
SATIR_ICI_BASLIK = re.compile(r'(?m)^(?=[^\n]*\S[ \t\xa0]{4,}(?:MADDE|Madde)[ \t]+\d+[ \t]*[-–])[^\n]*$')
ISLENEMEYEN = 'İŞLENEMEYEN'  # kanunun sonundaki, başka kanunlara ait hükümler bölümünün anahtarı


def madde_anahtarlari(on, numara):
    """Başlıktaki önek ve numaranın madde anahtarları; ortak başlıkta ('7 ila 10', '60, 61, 62') birden çok."""
    on = re.sub(r'\s+', ' ', tr_ust(on or '')).strip()
    on = 'EK GEÇİCİ' if re.match(r'EK G', on) else 'GEÇİCİ' if on.startswith('G') else on
    num = [re.sub(r'(?<=\d)(?=[^\W\d]+$)', '/', re.sub(r'\s', '', tr_ust(re.sub(r'^(\d*)l', r'\g<1>1', x))))
           for x in re.findall(_NUMARA, numara)]
    if len(num) == 2 and re.search(_ILA + r'|\d\S*\s*' + _TIRE, numara):
        a, b = (int(re.match(r'\d+', x).group()) for x in num)
        if a < b and num[0].isdigit():  # '1-13/E': 1, 2, …, 13 ve 13/E
            num = [str(i) for i in range(a, b + 1)] + ([] if num[1].isdigit() else [num[1]])
    return [(on + ' ' if on else '') + x for x in num]


def aralik_mi(aralik, devam):
    """'56 – 62 – (Mülga' ve '23- 24- 25- (' ortak başlıktır; '8 – 1 - Sefer' ve '3- 2003-2004 yılında' değildir."""
    sayilar = [int(x) for x in re.findall(r'(?<![\d/])\d+', re.sub(r'(?<!\w)l(?=\d|\W)', '1', aralik))]
    ardisik = all(b == a + 1 for a, b in zip(sayilar, sayilar[1:]))
    return len(sayilar) > 1 and (ardisik or (len(sayilar) == 2 and sayilar[0] < sayilar[1] and devam.lstrip().startswith('(')))


def madde_basliklari(metin):
    """Metindeki madde başlıkları, sırayla: (başlangıç, bitiş, anahtarlar, başlıktaki numara yazımı)."""
    ms = []
    for m in MADDE_BASI.finditer(metin):
        on, n, son = m['onek'], m['aralik'] or m['ayrac'] or m['no'] or m['ters'], m.end()
        if m['aralik'] and not aralik_mi(n, metin[son:son + 40]):  # yalnız ilk numara başlığa, gerisi metne aittir
            n = re.match(_NUMARA, n).group()
            son = m.start('aralik') + re.match(re.escape(n) + r'\s*' + _TIRE, m['aralik']).end()
        ms.append((m.start(), son, madde_anahtarlari(on, n), bosluk(n)))
    if not ms:
        return ms
    var = {a for x in ms for a in x[2]}
    for m in CIZGISIZ.finditer(metin):
        a = madde_anahtarlari(m['onek'], m['no'])[0]
        onceki = [x for x in ms if x[0] < m.start()]
        if a in var or not onceki or len(onceki) == len(ms):
            continue
        # Numara, önceki maddenin bir fazlası olmalı; notsuz başlıkta sonraki madde de bir fazlası olmalı.
        n = re.match(r'(.*?)(\d+)$', a)
        if not n or onceki[-1][2][-1] != f'{n[1]}{int(n[2]) - 1}':
            continue
        if not re.search(r'[(\]]\s*$', m.group()) and ms[len(onceki)][2][0] != f'{n[1]}{int(n[2]) + 1}':
            continue
        son = m.end() - 1 if m.group().endswith('(') else m.end()
        ms.append((m.start(), son, [a], m['no']))
        ms.sort()
    return ms


BOLUM_SATIRI = re.compile(r'(?m)^[ \t\xa0]*\d{1,2}/\d{1,2}/\d{4}\s+TARİH(?:Lİ)?\s+VE\s+\d+\s+SAYILI\s+(?:ANA\s+)?KANUNA\s+İŞLENEM[Eİ]YEN')


def islenemeyen_baslangici(metin, bas):
    """Kanunun sonuna eklenen 'N SAYILI KANUNA İŞLENEMEYEN HÜKÜMLER' bölümünün başı; yoksa metnin sonu.

    Bu bölümdeki 'Geçici Madde 1 –' gibi başlıklar değişiklik yapan kanunların kendi maddeleridir, bu kanunun maddesi değildir.
    """
    # Bölümün adı iki paragrafa bölünmüş olabilir: '… SAYILI ANA KANUNA' / 'İŞLENEMEYEN HÜKÜMLER:'.
    satir = BOLUM_SATIRI.search(metin, bas)  # başlık önceki notun altına boş satırsız yazılmış olabilir
    onceki = (bas, '')
    for m in re.finditer(r'\S(?:.*\S)?(?:[ \t\xa0]*\n[ \t\xa0]*\S.*)*', metin[bas:]):
        x = tr_ust(bosluk(m.group()[:400]))
        if re.search(r'İŞLENEM[Eİ]YEN|DERCEDİLEMEYEN', x):
            for yer, ad in ((bas + m.start(), x), (onceki[0], onceki[1] + ' ' + x)):
                ad = re.match(r'.*?(?:İŞLENEM[Eİ]YEN|DERCEDİLEMEYEN)', ad).group()
                if len(ad) < 200 and '(' not in ad and re.search(r'SAYILI .*(?:KANUN\w*A|KARARNAME\w*) ', ad):
                    return min(yer, satir.start()) if satir else yer
        onceki = (bas + m.start(), x)
    return satir.start() if satir else len(metin)


def sayfa_dipnotlari(blok):
    """Ayraç çizgisi ile sayfa numarası arasındaki metin dipnotsa [(işaret, [paragraf, …])], değilse None."""
    parcalar = [x.strip() for x in PARAGRAF_ARASI.split(blok) if bosluk(x)]
    if not parcalar or len(parcalar) > 12 or madde_basliklari(blok) or not DIPNOT_BASI.match(bosluk(parcalar[0])):
        return None
    if any(re.match(r'[a-zçğıöşü]\)', bosluk(x)) for x in parcalar):  # notun ardından madde bendi sürüyor
        return None
    notlar = []
    for x in parcalar:
        bas = DIPNOT_BASI.match(x)
        if bas:
            notlar.append((re.sub(r'[\s()]', '', bas.group()), [x]))
        else:
            notlar[-1][1].append(x)
    return notlar


def dipnot_yerleri(govde, isaret, bas_sayfa=False):
    """Sayfada dipnot işaretinin geçtiği her madde için notun ekleneceği konum.

    Bölüm ya da kenar başlığındaki işaret, başlığın altındaki ilk maddeye aittir. İlk maddeden önceki (kanunun adındaki) işaret
    hiçbir maddeye ait değildir.
    """
    baslar = [x[1] - len(govde[x[0]:x[1]].lstrip()) for x in madde_basliklari(govde)]
    yerler = {}
    for m in re.finditer(r'\(\s*' + re.escape(isaret) + r'\s*\)(?!\s*(?:sayılı|numaralı|[iıuü]?nc[iıuü]))', govde):
        onceki = [x.end() for x in PARAGRAF_ARASI.finditer(govde, 0, m.start())]
        if not govde[onceki[-1] if onceki else 0:m.start()].strip():
            continue  # paragrafı açan "(1)" fıkra numarasıdır
        ara = PARAGRAF_ARASI.search(govde, m.end())
        son = ara.start() if ara else len(govde)
        madde = sum(b <= m.start() for b in baslar)
        ust = [govde[onceki[-1] if onceki else 0:son]]
        ust += [x for x in PARAGRAF_ARASI.split(govde[son:baslar[madde]])] if madde < len(baslar) else ['.']
        ust = [re.sub(r'(?:\s*\(\s*[\d*]+\s*\))+$', '', bosluk(x)) for x in ust if x.strip()]
        if any(re.match(r'(Kanun Numarası|Kabul Tarihi)\b', x) for x in ust):
            continue  # işaret kanunun adındadır, hiçbir maddeye ait değildir
        if all(len(x) < 150 and not re.search(r'[.;,)]$', x) for x in ust):  # maddeye kadar yalnız başlıklar var
            ara = PARAGRAF_ARASI.search(govde, baslar[madde])
            son = ara.start() if ara else len(govde)
            madde += 1
        if madde or not bas_sayfa:
            yerler[madde] = son
    return list(yerler.values())


def dipnotlari_yerlestir(govde, notlar, bas_sayfa=False):
    """Notu işaretinin geçtiği maddeye ekler.

    İşaret birden çok maddede geçiyorsa her birine, hiç bulunamazsa sayfanın sonuna DIPNOT_BELIRSIZ ile eklenir.
    """
    ekler = []
    sayilar = Counter(isaret for isaret, _ in notlar)
    for sira, (isaret, parcalar) in enumerate(notlar):
        yerler = dipnot_yerleri(govde, isaret, bas_sayfa)
        im = DIPNOT if len(yerler) == 1 and sayilar[isaret] == 1 else DIPNOT_BELIRSIZ
        for yer in yerler or [len(govde)]:
            ekler.append((yer, sira, '\n\n' + '\n\n'.join(im + x for x in parcalar) + '\n\n'))
    for yer, _, metin in sorted(ekler, reverse=True):
        govde = govde[:yer] + metin + govde[yer:]
    return govde


def sayfa_numarasiz(metin):
    """Basılı külliyattan aktarılan metinlerde satır olarak kalan sayfa numaralarını atar.

    Sayfa sonunun ham metinde kendine özgü bir boşluk düzeni vardır; bu düzendeki sayılar dosya boyunca artar.
    Düzeni bozulmuş bir sayı yalnız komşu sayfa numarasını bir artırıyor ya da ondan bir eksikse atılır.
    Sonradan eklenen yaprakların numarası ('5294-2') yalnız ilk parçası bilinen bir sayfaysa atılır.
    Cetvel ve tablo değerleri bu koşullara uymaz, yerinde kalır; metinde tek bir aday varsa hiçbir şey atılmaz.
    Sayfanın altındaki dipnotlar ayraç çizgisi ile sayfa numarası arasındadır; silinmez, ait oldukları maddeye taşınır.
    """
    t = metin.replace('\r', '').replace('\xa0', ' ')
    adaylar = [(m.start(2), m.end(2), int(m.group(2)), bool(m.group(1))) for m in SAYFA_SONU.finditer(t)]
    kesin = [x for x in adaylar if x[3]]
    if len(kesin) < 2:
        return metin
    sil = list(kesin)
    for x in adaylar:
        if not x[3]:
            once = [k[2] for k in kesin if k[0] < x[0]][-1:]
            sonra = [k[2] for k in kesin if k[0] > x[0]][:1]
            if (once == [x[2] - 1] and (not sonra or sonra[0] > x[2])) or (sonra == [x[2] + 1] and (not once or once[0] < x[2])):
                sil.append(x)
    sayfalar = {x[2] for x in sil}
    sayfalar.add(max(sayfalar) + 1)
    araliklar = [x[:2] for x in sil]
    for m in EK_SAYFA.finditer(t):
        if int(m.group(2)) in sayfalar and (not m.group(3) or int(m.group(3)) == int(m.group(2)) + 1):
            araliklar.append(m.span(1))
    araliklar.sort()
    parcalar, konum = [], 0
    for bas, son in araliklar:
        sayfa = t[konum:bas]
        ayraclar = list(AYRAC.finditer(sayfa))
        notlar = sayfa_dipnotlari(sayfa[ayraclar[-1].end():]) if ayraclar else None
        parcalar.append(sayfa if notlar is None else dipnotlari_yerlestir(
            sayfa[:ayraclar[-1].start()], notlar, not madde_basliklari(t[:konum])))
        konum = son
    return ''.join(parcalar) + t[konum:]


ESKI_HUKUM_BASLIGI = re.compile(r'KALDIRILMIŞ\s+HÜKÜMLER')
ESKI_HUKUM_NOTU = re.compile(r'\d{4}\s*(?:tarih|gün)[^()]{0,80}say[ıi]l[ıi][^()]{0,60}h[üu]\w{0,7}d[üu]r', re.I)


def esas_metin_sirasi(metin, ms):
    """Dosya kanunun değiştirilmiş eski hükümleriyle açılıyorsa asıl metnin ilk maddesinin sırası, yoksa 0.

    Bu bölümdeki maddeler "(1/3/1926 tarih ve 765 sayılı Kanunun hükmüdür.)" gibi bir notla başlar; bölüm bitince
    numaralar 1'den yeniden başlar.
    """
    if not ms or not ESKI_HUKUM_BASLIGI.search(metin[:min(1000, ms[0][0])]):
        return 0
    eski = [i for i, m in enumerate(ms) if ESKI_HUKUM_NOTU.search(metin[m[1]:m[1] + 250])]
    numara = [m[2][0] for m in ms]
    for i in range(eski[-1] + 1 if eski else 0, len(ms) - 1):
        if numara[i] == '1' and numara[i + 1] == '2':
            return i
    print('UYARI: eski hükümler bölümü var ama asıl metnin başı bulunamadı:', bosluk(metin[:80]), file=sys.stderr)
    return 0


def madde_ayikla(metin):
    """Metni maddelere ayırır; her madde için anahtar (m), başlık (b), paragraflar (p).

    Yalnız varsa eklenen alanlar:
    - ortak: birden çok maddenin ortak başlığı ('7 ila 10'); maddelerin her biri aynı metinle verilir.
    - d, d_belirsiz: sayfa altı dipnotları (işareti maddede geçenler; hangi maddeye ait olduğu belirlenemeyenler).
    - ayni: aynı numarayı taşıyan sonraki maddeler; sonra: kendinden önceki madde, yer: ondan önceki son asıl kayıt.
    Dosyanın başındaki eski hükümler bölümü atlanır. Sondaki işlenemeyen hükümler tek kayıt olur (m = ISLENEMEYEN).
    """
    metin = SATIR_ICI_BASLIK.sub(lambda m: re.sub(r'(?<=\S)[ \t\xa0]{4,}(?=\S)', '\n\n', m.group()), sayfa_numarasiz(metin))
    ms = madde_basliklari(metin)
    if not ms:
        return []
    kuyruk = islenemeyen_baslangici(metin, ms[0][1])
    ms = [x for x in ms if x[0] < kuyruk]
    esas = esas_metin_sirasi(metin, ms)
    hepsi = []
    onceki_baslik = None
    for i, (_, bas, anahtarlar, yazim) in enumerate(ms):
        son = ms[i + 1][0] if i + 1 < len(ms) else kuyruk
        ham = ham_paragraflar(metin[bas:son])
        ek = {ad: [bosluk(x.replace(im, '')) for x in ham if im in x] for ad, im in (('d', DIPNOT), ('d_belirsiz', DIPNOT_BELIRSIZ))}
        ham = [x for x in ham if DIPNOT not in x and DIPNOT_BELIRSIZ not in x]
        p = [bosluk(x) for x in ham]
        # Sonraki maddenin kenar başlığı bu gövdenin sonunda kalır: kısa, noktasız son paragraf başlık sayılır.
        sonraki_baslik = None
        if (p and i + 1 < len(ms) and len(p[-1]) < 100 and not re.search(r'[.;,]$', p[-1])
                and not re.match(r'\(|\d+\s*[-–)]|[a-zçğıöşü]\)', p[-1]) and len(p) > 1):
            if re.search(r'[^\W\d_]', p[-1]):  # harfsiz satır ('% 45', '3600') tablo değeridir, gövdede kalır
                aday = baslik_dipnotsuz(ham[-1])
                if aday and not re.search(r'[.;,]$', aday):  # 'mahkûm edilir. (1)' cümledir, başlık değil
                    p.pop()
                    sonraki_baslik = aday
        if len(anahtarlar) > 1:
            ek['ortak'] = yazim
        hepsi.append((anahtarlar, {'b': onceki_baslik, 'p': p, **{ad: x for ad, x in ek.items() if x}}))
        onceki_baslik = sonraki_baslik
    hepsi = hepsi[esas:]
    tekler = {a[0] for a, _ in hepsi if len(a) == 1}
    sonuc = {}
    onceki = None
    for anahtarlar, x in hepsi:  # ilk görülen asıl kayıttır; aynı numaralı sonraki maddeler onun altında verilir
        yeni = [a for a in anahtarlar if a not in sonuc and (len(anahtarlar) == 1 or a not in tekler)]
        for a in yeni:
            sonuc[a] = {'m': a, **x}
        if not yeni and anahtarlar[0] in sonuc:
            sonuc[anahtarlar[0]].setdefault('ayni', []).append({'sonra': onceki, 'yer': next(reversed(sonuc)), **x})
        onceki = anahtarlar[-1]
    if kuyruk < len(metin):
        sonuc[ISLENEMEYEN] = {'m': ISLENEMEYEN, 'b': None, 'p': paragraflar(metin[kuyruk:])}
    return list(sonuc.values())


# Değişiklik notu: '(Mülga: ...)', '(Ek: ...; Mülga: ...)', '(İptal birinci fıkra: ...)', '(Birinci fıkra mülga: ...)'. İç içe ayraç olabilir.
NOT_AYRACI = re.compile(r'\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)')
ISLEM = re.compile(r'(?:^|[;.,¸(]\s*|\b(?:fıkra|cümle|bent|madde)\s+)(?:başlığı\s+ile\s+birlikte\s+)?'
                   r'(m[üu]lga|iptal|e\s?k|değişik|yeniden\s+düzenle\w+|ihya)\b|\b(teselsül|ile\s+gelen)\b|\b(mülga)dır\.?$')
TAM_KALDIRMA = re.compile(r'(?:^|[;.,¸]\s*)(?:m[üu]lga|iptal)(?:\s+madde)?\s*(?:[:–-]|anayasa|\d)[^;]*'
                          r'(?:;\s*(?:aynen|değiştirilerek)\s+kabul[^;]*)*$')  # maddenin tamamı, bir fıkrası değil
FIKRA_IMI = re.compile(r'^(?:\(?\d+\s*[.)-]|\(?[a-zçğıöşü]{1,2}\s*\)|[-–.\s])+', re.I)


def mulga_madde_mi(x):
    """Maddenin yürürlükte hükmü kalmamış mı? Madde yalnız değişiklik notlarıyla başlıyor, bunların sonuncusu kaldırma ya da
    iptal ise ve ardından yalnız sonraki bölümün başlıkları geliyorsa evet. Tek cümle ya da fıkra bile kalmışsa hayır.
    Başka kanunu kaldıran hükümler ('... yürürlükten kaldırılmıştır.') ve yerine işlenmiş maddeler not değil hükümdür.

    Maddenin tamamını kaldıran nottan sonra numarasız ve notsuz bir metin duruyorsa bu, resmî metinde silinmemiş eski
    hükümdür; madde yine mülgadır (4566 m. 14: 7078 m. 189 maddeyi bütünüyle kaldırdı)."""
    notlar = []

    def not_mu(m):
        ic = m.group()[1:-1].replace('İ', 'i').replace('I', 'ı').lower().strip()
        if re.fullmatch(r'[.…\s]*', ic):
            return '…'  # '(…)': metinden çıkarılmış ibare
        bulunan = ISLEM.findall(ic)
        if not bulunan:
            return m.group()
        notlar.append((''.join(bulunan[-1]), bool(TAM_KALDIRMA.search(ic))))
        return ''

    son, tam = None, False
    kalan = []
    for y in x['p']:
        if re.fullmatch(r'[_—–-]{5,}', y):  # bundan sonrası sayfa altı dipnotudur
            break
        y = re.sub(r'\[\d+\]|(?<=;)\s*\((?=\s*[Mm]ülga)', '', y).strip()
        if re.fullmatch(r'\([^()]+|(?:Mülga|İptal)\s*:[^()]*', y):  # kaynakta kapanmamış ya da unutulmuş ayraç
            y = '(' + y.lstrip('(') + ')'
        elif y.count(')') > y.count('('):  # açılışı unutulmuş ayraç: '(Değişik: ...) İptal: ...)' (2876 m. 5)
            y = re.sub(r'(?<=\))(\s*)(?=(?:Mülga|İptal)\s*:)', r'\1(', y, count=1)
        adet = len(notlar)
        z = NOT_AYRACI.sub(not_mu, y).strip()
        metin = FIKRA_IMI.sub('', z).strip()
        if kalan or re.search(r'[^\W\d_]', metin):
            tam = tam and metin == z and len(notlar) == adet
            kalan.append(metin)
        elif len(notlar) > adet:
            son, tam = notlar[-1]
    if son not in ('mülga', 'mulga', 'iptal'):
        return False
    # Başlık cümle değildir: nokta ya da noktalı virgülle bitmez (virgülle biten satır alttaki satırda sürer).
    kalan = [y for y in kalan if y]
    if tam or not kalan:
        return True
    # Tek fıkrayı kaldıran nottan sonra noktasız bitmiş bir hüküm de gelebilir: yüklemle biten satır başlık değildir.
    return (all(len(y) <= 300 and not re.search(r'[.;]$|(?:[dt][ıiuü]r|(?<!l)[ae]r|[ıiuü]r|m[ae]z)$', y) for y in kalan)
            and not kalan[-1].endswith(','))


def mulga_listesi(maddeler):
    """Bütünüyle mülga madde numaraları. Aynı numarayı taşıyan maddelerden biri yürürlükteyse numara listeye girmez."""
    return [x['m'] for x in maddeler if x['m'] != ISLENEMEYEN and all(map(mulga_madde_mi, [x, *x.get('ayni', [])]))]


def kulliyat_yukle(kan):
    """scan.load ile ayrıştırma (pickle önbelleği kullanılmaz). corpus yoksa boş sözlük."""
    if not os.path.isdir(CORPUS):
        return {}, None
    os.environ['MEVZUAT_TXT'] = CORPUS
    sys.path.insert(0, os.path.join(ROOT, 'scripts'))
    import scan  # noqa: E402
    corpus = {}
    for k in kan:
        n = str(k['no'])
        f = os.path.join(CORPUS, f'{n}.txt')
        if n not in corpus and os.path.exists(f) and os.path.getsize(f) > 300:
            corpus[n] = scan.load(n)
    for f in sorted(glob.glob(os.path.join(CORPUS, '*t3.txt'))):
        n = os.path.basename(f)[:-4]
        if os.path.getsize(f) > 300:
            corpus[n] = scan.load(n)
    return corpus, scan


def bas_ad(s):
    return re.sub(r'[^A-ZÇĞİÖŞÜ0-9]', '', tr_ust(s))


def kok_tertip_sec(no, adaylar):
    """Numara çakışmasında corpus/<no>.txt dosyasının hangi kayda ait olduğunu başlıktan bul."""
    yol = os.path.join(CORPUS, f'{no}.txt')
    if not os.path.exists(yol):
        return None
    bas = bas_ad(open(yol, encoding='utf-8', errors='ignore').read()[:3000])
    for k in adaylar:
        if bas_ad(k['ad'])[:40] and bas_ad(k['ad'])[:40] in bas:
            return k
    return None


# ----------------------------------------------------------------------------------------------------------------
# Hat öncesi bulguların yapılandırılmış kaynak/hedefi
# ----------------------------------------------------------------------------------------------------------------
# results/bulgular.json alanları serbest metindir. Bu tablo, aynı depodaki scripts/duyarlilik.py ve scripts/gen_lean.py
# listeleriyle bulgular.json metninden elle çıkarılmıştır (ortak dönüştürücüyle aynı tablo).
# Öğe: (kaynak_no, kaynak_madde, fıkra, bent, hedef_no, hedef_madde, fıkra, bent); kaynak_no None: yönetmelik.
HAT_ONCESI = {
    1: [('3713', '20', '1', None, '5271', '250', None, None)],
    2: [('5271', '85', '1', None, '5271', '250', '1', None)],
    3: [('2803', 'EK 5', None, None, '5271', '250', '1', '(a),(b),(c)')],
    4: [('5271', '331', '3', None, '3005', None, None, None)],
    5: [('5271', m, f, 'c', '4389', '22', '3-4', None) for m, f in
        (('100', '3'), ('128', '2'), ('133', '4'), ('135', '8'), ('248', '2'))],
    6: [('5271', m, f, 'd', '4926', None, None, None) for m, f in
        (('100', '3'), ('128', '2'), ('133', '4'), ('135', '8'), ('248', '2'))]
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


# ----------------------------------------------------------------------------------------------------------------
# Lean teorem dizini
# ----------------------------------------------------------------------------------------------------------------
def lean_baglantisi(commit, dosya, satir):
    if not commit or not dosya or not satir:
        return None
    return f'{GITHUB}/blob/{commit}/{dosya}#L{satir}'


def lean_dizini(commit):
    """MevzuatLean/**/*.lean içindeki `theorem` bildirimleri: tam ad -> {dosya, satir, onerme, aciklama}."""
    dizin = {}
    for yol in sorted(glob.glob(os.path.join(ROOT, 'MevzuatLean', '**', '*.lean'), recursive=True)):
        rel = os.path.relpath(yol, ROOT)
        ns = []
        satirlar = open(yol, encoding='utf-8').read().split('\n')
        for i, s in enumerate(satirlar, 1):
            m = re.match(r'\s*namespace\s+(\S+)', s)
            if m:
                ns.append(m.group(1))
                continue
            m = re.match(r'\s*end\s+(\S+)\s*$', s)
            if m and ns and ns[-1] == m.group(1):
                ns.pop()
                continue
            m = re.match(r'\s*theorem\s+(\S+)\s*(.*)$', s)
            if not m:
                continue
            ad = '.'.join(ns + [m.group(1)])
            govde = m.group(2)
            j = i
            while ':=' not in govde and j < len(satirlar):
                govde += ' ' + satirlar[j].strip()
                j += 1
            onerme = govde.split(':=')[0].strip()
            onerme = re.sub(r'^:\s*', '', onerme)
            aciklama = None
            if i >= 2:
                d = re.match(r'\s*/--\s*(.*?)\s*-/\s*$', satirlar[i - 2])
                if d:
                    aciklama = d.group(1)
            dizin[ad] = {'ad': ad, 'dosya': rel, 'satir': i, 'onerme': onerme, 'aciklama': aciklama,
                         'url': lean_baglantisi(commit, rel, i)}
    return dizin


# ----------------------------------------------------------------------------------------------------------------
# Ana üretim
# ----------------------------------------------------------------------------------------------------------------
def cbk_verisi(cikti):
    lean = oku_json('results', 'cbk', 'lean_teoremleri.json') or {}
    lean_ref = os.environ.get('LEAN_BAGLANTI_REF') or git('rev-parse', 'HEAD')
    try:
        tdizin = lean_dizini(lean_ref)
    except Exception as e:  # noqa: BLE001
        print(f'uyarı: Lean teorem dizini okunamadı, CBK teoremleri bağlantısız kalacak: {e}', file=sys.stderr)
        tdizin = {}
    teoremler = defaultdict(list)
    for t in lean.get('teoremler', []):
        # Bağlantı yalnız teorem Lean dosyalarında bulunursa verilir; bulunamazsa arayüz adı düz kod olarak gösterir.
        d = tdizin.get(t['teorem'])
        t['url'] = lean_baglantisi(lean_ref, d['dosya'], d['satir']) if d else None
        teoremler[t['cbk']].append(t)
    disarida = Counter(x['cbk'] for x in lean.get('disarida', []))
    envanter = oku_json('results', 'yonetmelik', 'envanter.json') or {}
    adlar = {b['kimlik']: b.get('ad') for b in envanter.get('belgeler', [])}
    dizin = oku_json('kulliyat_genis', 'CB_KARARNAME', '_liste.json')
    if not dizin:
        return
    atif = oku_json('results', 'yonetmelik', 'atiflar.json') or {}
    dayanak = oku_json('results', 'yonetmelik', 'dayanaklar.json') or {}
    ilgili = defaultdict(dict)
    for kimlik, belge in atif.get('belge_ozetleri', {}).items():
        for x in belge['giden_cbk']:
            ilgili[x['hedef']][kimlik] = {'atif': x['sayi'], 'dayanak': [], 'ad': adlar.get(kimlik)}
    for kimlik, belge in dayanak.get('belge_dayanaklari', {}).items():
        for h in belge['hedefler']:
            if h['hedef_tur'] == 'cb_kararname':
                satir = ilgili[h['hedef_no']].setdefault(kimlik, {'atif': 0, 'dayanak': [], 'ad': adlar.get(kimlik)})
                satir['dayanak'].append(h['hedef_madde'])

    liste = []
    basliklar = []
    os.makedirs(os.path.join(cikti, 'cbk'), exist_ok=True)
    for x in sorted(dizin['liste'], key=lambda x: int(x['no'])):
        no = x['no']
        if not re.fullmatch('[0-9]+', no):
            raise ValueError(no)
        yol = os.path.join(ROOT, 'kulliyat_genis', 'CB_KARARNAME', f"{no}_{x['tertip']}.txt")
        maddeler = []
        tarih = x['rg_tarih']
        if os.path.isfile(yol):
            with open(yol, encoding='utf-8') as f:
                metin = f.read()
            maddeler = madde_ayikla(metin)
            if not tarih and maddeler and x['rg_sayi']:
                kunye = re.search(r'(\d{1,2}/\d{1,2}/\d{4})\s*[-–—]\s*' + re.escape(x['rg_sayi']) + r'\b', metin[:1200])
                if kunye:
                    tarih = tarih_iso(kunye[1])
        ad = re.sub(r'\s*\(KARARNAME NUMARASI:\s*' + no + r'\)$', '', x['ad'])
        liste.append({
            'no': no, 'ad': ad, 'tarih': tarih, 'sayi': x['rg_sayi'],
            'url': mevzuat_url(no, x['tertip'], x['tur_id']),
            'adet': sum(m['m'] != ISLENEMEYEN for m in maddeler), 'ilgili': len(ilgili[no]), 'teorem': len(teoremler[no]),
        })
        basliklar.extend([no, m['m'], re.sub(r'\s*\[\d+\]', '', m['b']).strip()] for m in maddeler if m.get('b'))
        for t in teoremler[no]:
            # Tarama parse.py ile yapıldı; orada bir önceki maddenin içinde kalmış hüküm burada kendi maddesindedir.
            var = [any(t.get('alinti') and t['alinti'] in p for y in [m, *m.get('ayni', [])] for p in y['p']) for m in maddeler]
            sira = next((i for i, m in enumerate(maddeler) if m['m'] == t['madde']), -1)
            if any(var) and not (sira >= 0 and var[sira]) and (sira >= 0 or sum(var) == 1):
                sonraki = next((i for i in range(sira + 1, len(maddeler)) if var[i]), None)
                if sonraki is not None:
                    t['madde'] = maddeler[sonraki]['m']
        veri = {'maddeler': maddeler, 'ilgili': ilgili[no], 'teoremler': teoremler[no],
                'disarida_sayi': disarida[no], 'veri_gunu': lean.get('veri_gunu')}
        with open(os.path.join(cikti, 'cbk', no + '.json.gz'), 'wb') as f:
            f.write(gzip.compress(json.dumps(veri, ensure_ascii=False).encode(), mtime=0))
    yaz(cikti, 'cbk/dizin.json', liste)
    yaz(cikti, 'cbk/basliklar.json', basliklar)


def yonetmelik_verisi(cikti):
    """Kanun sayılarına katılmayan dizin, ters ilişkiler ve kimlik sonuna göre parçalar."""
    def oku(ad):
        return oku_json('results', 'yonetmelik', ad + '.json')

    def kaydet(ad, veri):
        yaz(cikti, f'yonetmelik/{ad}.json', veri)

    envanter = oku('envanter')
    if not envanter:
        kaydet('ozet', {'mevcut': False})
        kaydet('dizin', [])
        kaydet('ilgili', {})
        return
    belgeler = envanter['belgeler']
    atif = oku('atiflar')
    dayanak = oku('dayanaklar')['belge_dayanaklari']
    adaylar = defaultdict(list)
    bulgular = defaultdict(list)
    teoremler = {t['kimlik']: t for t in oku('lean_teoremleri')['teoremler']}
    for a in oku('adaylar')['adaylar']:
        adaylar[a['kaynak_kimlik']].append(a)
    for b in oku('dogrulanan')['kayitlar']:
        t = teoremler.get(b['kimlik'])
        if t and t['yonetmelik_kimlik'] != b['yonetmelik_kimlik']:
            raise ValueError(b['kimlik'])
        bulgular[b['yonetmelik_kimlik']].append({
            **b, 'teorem': t['teorem_adi'] if t else None,
        })

    dizin = []
    parcalar = defaultdict(dict)
    kimlikler = {b['kimlik'] for b in belgeler}
    if (len(kimlikler) != len(belgeler) or not (adaylar.keys() | bulgular.keys()) <= kimlikler
            or any(x['id'] not in kimlikler for v in atif['kanun_ilgili_yonetmelikler'].values() for x in v)):
        raise ValueError('Yönetmelik kimlikleri tutarsız')
    ayrintilar = defaultdict(dict)
    for b in belgeler:
        k = b['kimlik']
        if not re.fullmatch(r'(kky|cby|bky)-[0-9]+', k):
            raise ValueError(k)
        dizin.append({
            **{a: b[a] for a in ('kimlik', 'ad', 'tur', 'kurum', 'rg_tarih', 'rg_sayi')},
            'durum': dayanak[k]['durum'],
            'aday': len(adaylar[k]), 'bulgular': [x['kimlik'] for x in bulgular[k]],
        })
        son = k[-2:]
        # Harita yalnızca komşuluk listesini ister. Metin ve kanıtlar ayrı yüklenir.
        parcalar[son][k] = atif['belge_ozetleri'][k]
        d = dayanak[k]
        ayrintilar[son][k] = {
            'belge': {a: b[a] for a in ('url', 'madde_sayisi', 'cakisma_bayraklari', 'erisim_zamani')},
            'dayanak': {
                'madde': d.get('madde'), 'metin_ozet': d.get('metin_ozet'),
                'hedefler': [{a: h.get(a) for a in ('hedef_tur', 'hedef_no', 'hedef_madde', 'durum')}
                             for h in d['hedefler']],
            },
            'adaylar': [{a: x[a] for a in ('aday_kimlik', 'kaynak_madde', 'baglam', 'sorun_turu',
                                            'gecis_hukmu', 'tarihsel_atif', 'yollama_bilgisi')}
                        for x in adaylar[k]],
            'bulgular': bulgular[k],
        }
    for son, parca in parcalar.items():
        kaydet(son, parca)
        ham = json.dumps(ayrintilar[son], ensure_ascii=False, separators=(',', ':')).encode()
        with open(os.path.join(cikti, 'yonetmelik', son + '.json.gz'), 'wb') as f:
            f.write(gzip.compress(ham, mtime=0))
    kaydet('dizin', dizin)
    kaydet('ilgili', atif['kanun_ilgili_yonetmelikler'])
    kaydet('ozet', {
        'mevcut': True, **envanter['ozet']['toplam'],
        'aday': sum(map(len, adaylar.values())), 'bulgu': sum(map(len, bulgular.values())),
        'teorem': sum(bool(x['teorem']) for v in bulgular.values() for x in v),
        'insan': sum(x['insan_dogrulama'] != 'incelenmedi' for v in bulgular.values() for x in v),
        'ayrilik': sum(x['okuma_durumu'] == 'gorus_ayriligi' for v in bulgular.values() for x in v),
    })


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--metin', choices=['kayit', 'bulgulu', 'tum', 'yok'], default='kayit',
                    help='madde metni politikası (varsayılan kayit: kısaltma kanunları tam, öteki kayıt kanunları '
                         'yalnız kayıtlarda geçen maddeler)')
    ap.add_argument('--cikti', default=VARSAYILAN_CIKTI)
    ap.add_argument('--ek-okuma', default=os.path.join(RES, 'ek_okuma', 'kabul.json'),
                    help='ek okuma turunun kodla kabul dosyası (scripts/ek_okuma.py kabul üretir); yoksa boş durum')
    ap.add_argument('--inceleme', default=os.path.join(ROOT, 'inceleme', 'kayitlar.jsonl'),
                    help='insan inceleme kayıtları (scripts/inceleme.py); yalnız rol=insan satırları sayılır')
    ap.add_argument('--genis', default=os.path.join(RES, 'genis', 'adaylar.json'),
                    help='kanun dışı normların doğrulanmamış adayları (scripts/genis_tarama.py); yoksa boş durum')
    ap.add_argument('--yalniz-yonetmelik', action='store_true')
    args = ap.parse_args()
    cikti = os.path.abspath(args.cikti)
    yonetmelik_verisi(cikti)
    cbk_verisi(cikti)
    if args.yalniz_yonetmelik:
        return
    # Eski üretimden kalan parça dosyaları (kaldırılmış kanun/kayıt) yanıltmasın: yalnız bu betiğin dizinleri temizlenir.
    for alt in ('kanun', 'metin', 'kayit', 'indir'):
        p = os.path.join(cikti, alt)
        if os.path.isdir(p) and os.path.commonpath([p, os.path.join(ROOT, 'web')]) == os.path.join(ROOT, 'web'):
            shutil.rmtree(p)
    os.makedirs(cikti, exist_ok=True)

    simdi = dt.datetime.now().astimezone()
    kaynak_durumu = {}

    def durum(ad, var, aciklama=None):
        kaynak_durumu[ad] = {'durum': 'mevcut' if var else HENUZ, 'aciklama': aciklama}

    # --- Girdi dosyaları ---------------------------------------------------------------------------------------
    dog = oku_json('results', 'dogrulanan.json')
    if dog is None:
        sys.exit('results/dogrulanan.json bulunamadı')
    bulgular = oku_json('results', 'bulgular.json') or []
    adaylar = {}
    for ad in ('adaylar_tum.json', 'adaylar_v2.json', 'adaylar_v3.json'):
        for x in (oku_json('results', ad) or {}).get('aday', []):
            adaylar[x['id']] = x
    cikti_dosyasi = {}
    for f in sorted(glob.glob(os.path.join(RES, 'dogrulama', 'cikti_*.json'))):
        for r in json.load(open(f, encoding='utf-8')):
            cikti_dosyasi[r['id']] = os.path.relpath(f, ROOT)
    tarama_ozeti = oku_json('results', 'tarama_ozeti.json')
    manifest = oku_json('results', 'korpus_manifest.json')
    yollama_t = oku_json('results', 'yollama_taramasi.json') or {}
    aym_okuma = oku_json('results', 'aym_iptal_okuma.json')
    aym = {}
    for x in (aym_okuma or {}).get('kayitlar', []):
        aym[(x['kume'], x['id'])] = x
    teoremler_hat = oku_json('results', 'teoremler.json') or []
    zaman = oku_json('results', 'zaman.json') or {}

    birlesik = oku_json('results', 'birlesik', 'kayitlar.json')
    durum('birlesik_kayitlar', birlesik is not None, 'results/birlesik/kayitlar.json')
    denetim = oku_json('results', 'denetim', 'bulgu_denetimi.json')
    durum('bulgu_denetimi', denetim is not None, 'results/denetim/bulgu_denetimi.json')
    lean_teoremleri = oku_json('results', 'lean_teoremleri.json')
    durum('lean_teoremleri', lean_teoremleri is not None, 'results/lean_teoremleri.json (yoksa Lean dosyaları doğrudan taranır)')
    inceleme = oku_jsonl(args.inceleme)
    durum('inceleme', inceleme is not None, os.path.relpath(args.inceleme, ROOT))
    genis = oku_json('results', 'genis', 'ozet.json')
    durum('genis_kapsam', genis is not None, 'results/genis/ozet.json')
    kaynak_kaydi = oku_json('results', 'kaynak_kaydi', 'ozet.json')
    durum('kaynak_kaydi', kaynak_kaydi is not None, 'results/kaynak_kaydi/ozet.json')
    degisiklik = degisiklik_ozeti(oku_json('results', 'degisiklik', 'son.json'))
    durum('degisiklik', degisiklik is not None, 'results/degisiklik/son.json')
    ek_okuma = ek_okuma_katmani(args.ek_okuma)
    durum('ek_okuma', ek_okuma['durum'] == 'mevcut', os.path.relpath(args.ek_okuma, ROOT))
    genis_aday = genis_adaylari(args.genis)
    durum('genis_adaylar', genis_aday['durum'] == 'mevcut', os.path.relpath(args.genis, ROOT))

    kan, mul = kanun_listesi()
    durum('kanun_listesi', bool(kan), 'corpus/_kanunlar.json (git dışı)')
    corpus, scan = kulliyat_yukle(kan)
    durum('kulliyat', bool(corpus), 'corpus/ (git dışı)')
    mulga_kume, mulga_kaynak = set(), {}
    if corpus:
        import tarama_v2  # noqa: E402  (yalnız mulga_kanunlar işlevi; pickle önbelleğini kullanan yukle() çağrılmaz)
        mk, kaldirilan = tarama_v2.mulga_kanunlar(kan, corpus)
        mulga_kume = set(mk)
        bedesten = {str(m['no']) for m in mul}
        for n in mulga_kume:
            mulga_kaynak[n] = ('Bedesten mülga listesi' if n in bedesten else
                               'külliyatta kaldırma cümlesi' if n in kaldirilan else 'projenin sabit mülga kümesi')

    # --- Kanun düğümleri -----------------------------------------------------------------------------------
    kanun_kayit = defaultdict(list)
    for k in kan:
        kanun_kayit[str(k['no'])].append(k)
    mulga_kayit = defaultdict(list)
    for k in mul:
        mulga_kayit[str(k['no'])].append(k)

    kanunlar = {}  # kimlik -> sözlük

    def kanun_ekle(kimlik, no, tertip, ad, durum_, dosya=None):
        if kimlik in kanunlar:
            return kanunlar[kimlik]
        d = {'id': kimlik, 'no': no, 'tertip': str(tertip) if tertip else None, 'ad': bosluk(ad) if ad else None,
             'durum': durum_, 'alan': alan_bul(ad, no), 'url': None, 'kunye': {}, 'madde_sayisi': None,
             'mulga_madde_sayisi': None, 'metin': False, 'giden': 0, 'gelen': 0, 'giden_sorunlu': 0,
             'gelen_sorunlu': 0, 'ic_atif': 0, 'kayit_kaynak': 0, 'kayit_hedef': 0, 'metin_kismi': False}
        if durum_ == 'yururlukte':
            d['url'] = mevzuat_url(no, tertip)
        if dosya and os.path.exists(dosya):
            d['kunye'] = baslik_bilgisi(open(dosya, encoding='utf-8', errors='ignore').read(6000))
        kanunlar[kimlik] = d
        return d

    for no, liste in kanun_kayit.items():
        if len(liste) == 1:
            k = liste[0]
            kanun_ekle(no, no, k['tertip'], k['ad'], 'yururlukte', os.path.join(CORPUS, f'{no}.txt'))
        else:
            kok = kok_tertip_sec(no, liste) or max(liste, key=lambda x: int(x['tertip']))
            kanun_ekle(no, no, kok['tertip'], kok['ad'], 'yururlukte', os.path.join(CORPUS, f'{no}.txt'))
            for k in liste:
                if k is kok:
                    continue
                kimlik = f'{no}t{k["tertip"]}'
                kanun_ekle(kimlik, no, k['tertip'], k['ad'], 'yururlukte', os.path.join(CORPUS, f'{kimlik}.txt'))
    for kimlik in corpus:
        if kimlik not in kanunlar:
            no = re.sub(r't\d+$', '', kimlik)
            kanun_ekle(kimlik, no, None, None, 'yururlukte', os.path.join(CORPUS, f'{kimlik}.txt'))

    def mulga_kanun(no):
        """Külliyatta (yürürlükteki kanun listesinde) olmayan hedef düğümü. Durum yalnız kanıt varsa 'mulga':
        Bedesten mülga listesi, projenin sabit mülga kümesi ya da külliyatta kaldırma cümlesi (tarama_v2 ile aynı
        kural). Kanıt yoksa 'bilinmiyor' (ör. KHK, CBK ya da listede olmayan düzenleme); bilinmeyen mülga sayılmaz."""
        if no in kanunlar:
            return kanunlar[no]
        ad, ter = None, None
        if len(mulga_kayit.get(no, [])) == 1:
            m = mulga_kayit[no][0]
            if not ('KARARNAME' in tr_ust(m['ad']) and 'KABUL' not in tr_ust(m['ad'])):
                ad, ter = kanun_adi(m['ad']), m['tertip']
        # Askerlik Kanunu, kullanıcının sağladığı ilk sayfa (s. 831).
        if no == '1111':
            ad, ter = 'ASKERLİK KANUNU', '3'
        d = kanun_ekle(no, no, ter, ad, 'mulga' if no in mulga_kume else 'bilinmiyor',
                       os.path.join(CORPUS, 'mulga', f'{no}.txt'))
        d['durum_kaynagi'] = mulga_kaynak.get(no)
        if no == '1111':
            d['kunye'].update(kabul_tarihi='1927-06-21', rg_tarihi='1927-07-12', rg_bitis='1927-07-17',
                              rg_sayi='631–635', dustur='3. tertip, 8. cilt, s. 866')
        return d

    _metin_onb = {}

    def madde_metin_onbellek(yol):
        if yol not in _metin_onb:
            _metin_onb[yol] = madde_ayikla(open(yol, encoding='utf-8', errors='ignore').read())
        return _metin_onb[yol]

    # Madde sayıları ve mülga maddeler
    mulga_maddeler = {}
    for kimlik in corpus:
        d = kanunlar[kimlik]
        maddeler = [x for x in madde_metin_onbellek(os.path.join(CORPUS, f'{kimlik}.txt')) if x['m'] != ISLENEMEYEN]
        d['madde_sayisi'] = len(maddeler)
        # İşaret maddenin kendi metninden okunur; scan.isrep gövdeyi ilk boşlukta kestiği için burada kullanılmaz.
        mm = mulga_listesi(maddeler)
        d['mulga_madde_sayisi'] = len(mm)
        mulga_maddeler[kimlik] = mm

    # --- Atıf ağı (kanun düzeyi) ---------------------------------------------------------------------------
    atiflar = scan.scan(corpus) if corpus else []
    kenar_sayi = Counter()
    ic_sayi = Counter()
    nasil = Counter()
    for r in atiflar:
        nasil[r['how']] += 1
        if r['target_law'] == r['src_law']:
            ic_sayi[r['src_law']] += 1
        else:
            kenar_sayi[(r['src_law'], r['target_law'])] += 1
    for (s, t) in kenar_sayi:
        if t not in kanunlar:
            if t == 'AYM':
                continue
            mulga_kanun(t) if re.fullmatch(r'\d+', t) else None

    # --- Kayıtlar ----------------------------------------------------------------------------------------
    commit = git('rev-parse', 'HEAD')
    # Teorem bağlantılarının dalı/commit'i. Yayımlanan veri `main`e bağlanır (LEAN_BAGLANTI_REF=main); verilmezse HEAD.
    lean_ref = os.environ.get('LEAN_BAGLANTI_REF') or commit
    teorem_dizini = lean_dizini(lean_ref)
    hat_teorem = defaultdict(list)
    for t in teoremler_hat:
        if t.get('bulgu') is not None:
            hat_teorem[t['bulgu']].append(t['teorem'])
    zaman_kayit = defaultdict(list)
    for z in zaman.get('kayitlar', []):
        zaman_kayit[z['bulgu']].append(z)

    def teorem_bilgi(ad, tur):
        t = teorem_dizini.get(ad)
        if not t:
            return {'ad': ad, 'tur': tur, 'dosya': None, 'satir': None, 'onerme': None, 'url': None,
                    'not': 'Lean dosyalarında bulunamadı'}
        return {**t, 'tur': tur}

    def kanun_ozet(no, tertip=None):
        if no is None:
            return {'id': None, 'no': None, 'tertip': None, 'ad': None, 'alan': ALAN_DIGER[0]}
        if no not in kanunlar and re.fullmatch(r'\d+', no):
            mulga_kanun(no)
        d = kanunlar.get(no)
        if not d:
            return {'id': no, 'no': no, 'tertip': tertip, 'ad': None, 'alan': ALAN_DIGER[0]}
        return {'id': d['id'], 'no': d['no'], 'tertip': d['tertip'], 'ad': d['ad'], 'alan': d['alan']}

    def madde_metni(kimlik, madde, sinir=6000):
        """Kaydın kaynak ya da hedef hükmünün metni (külliyattan; mülga kanunlar corpus/mulga/)."""
        if not kimlik or madde is None:
            return None
        yol = os.path.join(CORPUS, f'{kimlik}.txt')
        if not os.path.exists(yol) or os.path.getsize(yol) <= 300:
            yol = os.path.join(CORPUS, 'mulga', f'{kimlik}.txt')
        if not os.path.exists(yol):
            return None
        anahtar = madde_anahtari(madde)
        for m in madde_metin_onbellek(yol):
            if m['m'] == anahtar:
                metin = '\n\n'.join(m['p'])
                return {'madde': anahtar, 'baslik': m['b'], 'metin': metin[:sinir],
                        'kisaltildi': len(metin) > sinir, 'kaynak': os.path.relpath(yol, ROOT),
                        **{ad: m[a] for ad, a in (('dipnotlar', 'd'), ('dipnotlar_belirsiz', 'd_belirsiz')) if m.get(a)}}
        return None

    def zaman_cizelgesi(kaynak_id, hedef_id, alinti_mulga, mulga_eden, ek=None):
        olaylar = list(ek or [])  # önce birleşik kayıt/zaman.json olayları: aynı günlü ilga olayında onlar kalır
        for rol, kid in (('kaynak', kaynak_id), ('hedef', hedef_id)):
            d = kanunlar.get(kid) if kid else None
            if d and d['kunye'].get('kabul_tarihi'):
                olaylar.append({'tarih': d['kunye']['kabul_tarihi'], 'olay': f'{d["no"]} sayılı kanunun kabulü',
                                'rol': rol, 'kaynak': f'corpus/{kid}.txt künyesi'})
        for m in re.finditer(r'(Mülga|İptal)\s*:\s*(\d{1,2}/\d{1,2}/\d{4})\s*-\s*([\w/ .]+?)\s*md\.?',
                             alinti_mulga or ''):
            t = tarih_iso(m.group(2))
            if t:
                olaylar.append({'tarih': t, 'olay': f'{m.group(1)}: {m.group(3).strip()} md. (kabul tarihi)',
                                'rol': 'ilga', 'kaynak': 'hedef hükmün mülga notu'})
        tekil = {}
        for o in olaylar:
            tekil.setdefault((o['tarih'], 'ilga' if o['rol'] == 'ilga' else o['olay']), o)
        return sorted(tekil.values(), key=lambda o: o['tarih'])

    kayitlar = []
    for x in dog['kabul']:
        a = adaylar.get(x['id'], {})
        kimlik = f'ML-A{x["id"]}'
        kk = x['kaynak_kanun']
        hk = x['hedef_kanun']
        kaynak = kanun_ozet(kk)
        hedef = kanun_ozet(hk)
        if x.get('hedef_tur') == 'khk' or a.get('hedef_tur') == 'khk':
            hedef = {**hedef, 'tur': 'khk', 'ad': x.get('hedef_ad') or a.get('hedef_ad')}
        hm = x['hedef_madde']
        hedef_maddeler = hm if isinstance(hm, list) else ([hm] if hm is not None else [])
        y = yollama_t.get(str(x['id']))
        yollama = x.get('yollama') or None
        teoremler = [teorem_bilgi(x['teorem'], 'tarama')] if x.get('teorem') else []
        ay = aym.get(('tarama', x['id']))
        kayitlar.append({
            'kimlik': kimlik, 'kume': 'tarama', 'aday_id': x['id'],
            'kaynak': {**kaynak, 'madde': madde_anahtari(x['kaynak_madde']),
                       'madde_gosterim': madde_gosterim(x['kaynak_madde']), 'fikra': None, 'bent': None},
            'hedef': {**hedef, 'maddeler': [madde_anahtari(h) for h in hedef_maddeler],
                      'madde_gosterim': ', '.join(madde_gosterim(h) for h in hedef_maddeler) or None},
            # Sonuç tarama türüne üstündür: "hedef madde yok" adayı aralık başlığıyla mülga bulunduysa mülga maddedir.
            # Ek/geçici maddeyi düz numara diye arayıp bulamadığı, ama mülgalık notu bulunan maddelerde de öyledir (506 ek m. 24).
            'tur': x['tur'], 'tur_ad': (TUR_ADLARI['hedef mülga'] if x.get('sonuc') == 'maddeMulga' or etiketi_mulga(x)
                                        else TUR_ADLARI.get(x['tur'], x['tur'])),
# 'metin': alıntı maddenin kendi başlığıyla başlıyor; 'kaldiran': not maddenin metninde yok, kaldıran hükümde (5434 ek m. 73).
            'mulga_notu_yeri': (None if not etiketi_mulga(x) else
                                'metin' if re.match(r'(?:Ek|Geçici|Mükerrer)\s+Madde\s+\d', x['alinti_mulga'], re.I) else 'kaldiran'),
            'sonuc': x.get('sonuc'), 'sonuc_ad': SONUC_ADLARI.get(x.get('sonuc'), x.get('sonuc')),
            'teorem_yok_nedeni': x.get('teorem_yok_nedeni'),
            'yollama_var': x['karar'] == 'gercek_yollamali',
            'yollama': yollama,
            'yollama_taramasi': y,
            'alinti_atif': x.get('alinti_atif'),
            'alinti_mulga': x.get('alinti_mulga'),
            'mulga_eden': x.get('mulga_eden'),
            'yz_okumasi': {'karar': x['karar'], 'karar_ad': KARAR_ADLARI.get(x['karar'], x['karar']),
                           'gerekce': x.get('neden'), 'kaynak': cikti_dosyasi.get(x['id']),
                           'not': 'Dil modeli ajanının okuması; insan incelemesi değildir.'},
            'oncelik': None,
            'aym': ({'karar': ay.get('karar'), 'aciklama': ay.get('iptal_edilen') or ay.get('gerekce'),
                     'kaynak': 'results/aym_iptal_okuma.json'} if ay else None),
            'teoremler': teoremler,
            'resmi_kaynaklar': [u for u in [
                {'ad': f'{kk} sayılı kanun (kaynak)', 'url': kanunlar.get(kk, {}).get('url')},
                {'ad': f'{hk} sayılı kanun (hedef)', 'url': kanunlar.get(hk, {}).get('url')}] if u['url']],
            'ozet': x.get('neden'),
            '_mulga_notu': x.get('alinti_mulga'),
        })
    for b in bulgular:
        satirlar = HAT_ONCESI.get(b['no'], [])
        kimlik = f'ML-H{b["no"]}'
        ilk = satirlar[0] if satirlar else (None, None, None, None, None, None, None, None)
        kn, km, kf, kb, hn, hmd, hf, hb = ilk
        kaynak = kanun_ozet(kn) if kn else {'id': None, 'no': None, 'tertip': None,
                                            'ad': 'Yakalama, Gözaltına Alma ve İfade Alma Yönetmeliği',
                                            'alan': 'usul', 'tur': 'yonetmelik'}
        hedef = kanun_ozet(hn)
        teo = [teorem_bilgi(t, 'hat_oncesi') for t in hat_teorem.get(b['no'], [])]
        for z in zaman_kayit.get(b['no'], []):
            teo += [teorem_bilgi(t, 'zaman') for t in z.get('teoremler', [])]
        ek_olay = []
        for z in zaman_kayit.get(b['no'], []):
            if z.get('mulga_gun'):
                g = str(z['mulga_gun'])
                ek_olay.append({'tarih': f'{g[:4]}-{g[4:6]}-{g[6:]}',
                                'olay': f'Hedef hükmün mülga olduğu gün ({z.get("mulga_turu") or "hüküm"})',
                                'rol': 'ilga', 'kaynak': f'results/zaman.json: {z.get("mulga_gun_kaynak")}'})
        ay = aym.get(('hat_oncesi', b['no']))
        kayitlar.append({
            'kimlik': kimlik, 'kume': 'hat_oncesi', 'bulgu_no': b['no'],
            'kaynak': {**kaynak, 'madde': madde_anahtari(km), 'madde_gosterim': madde_gosterim(km), 'fikra': kf,
                       'bent': kb, 'serbest_metin': b.get('atif_yapan')},
            'hedef': {**hedef, 'maddeler': sorted({madde_anahtari(s[5]) for s in satirlar if s[5]}),
                      'madde_gosterim': ', '.join(sorted({madde_gosterim(s[5]) for s in satirlar if s[5]})) or None,
                      'serbest_metin': b.get('atif_yapilan')},
            'ek_ciftler': [{'kaynak_no': s[0], 'kaynak_madde': madde_gosterim(s[1]), 'hedef_no': s[4],
                            'hedef_madde': madde_gosterim(s[5])} for s in satirlar[1:]],
            'tur': b.get('tur'), 'tur_ad': b.get('tur'),
            'sonuc': None, 'sonuc_ad': None, 'teorem_yok_nedeni': None,
            'yollama_var': hat_yollama_var(b.get('yollama'), b.get('tur')),
            'yollama': {'hukum': None, 'alinti': b.get('yollama')} if b.get('yollama') else None,
            'yollama_taramasi': None,
            'alinti_atif': None, 'alinti_mulga': None, 'mulga_eden': None,
            'yz_okumasi': None,
            'hat_oncesi_durum': b.get('durum'), 'belirsiz_nedeni': b.get('belirsiz_nedeni'),
            'oncelik': b.get('oncelik'),
            'aym': ({'karar': ay.get('karar'), 'aciklama': ay.get('iptal_edilen') or ay.get('gerekce'),
                     'kaynak': 'results/aym_iptal_okuma.json'} if ay else None),
            'teoremler': teo,
            'lean_ile_kanitli': b.get('lean_ile_kanitli'),
            'resmi_kaynaklar': b.get('kaynaklar') or [],
            'ozet': b.get('tespit'),
            '_ek_olay': ek_olay,
        })

    # --- Diğer ajanların dosyalarıyla zenginleştirme ---------------------------------------------------------
    def kimlik_listesi(veri):
        if veri is None:
            return []
        if isinstance(veri, list):
            return veri
        for anahtar in ('kayitlar', 'bulgular', 'records', 'kayit'):
            if isinstance(veri.get(anahtar), list):
                return veri[anahtar]
        if all(isinstance(v, dict) for v in veri.values()):
            return [{'kimlik': k, **v} for k, v in veri.items()]
        return []

    def kimlik_al(r):
        for a in ('kimlik', 'id', 'kayit_id', 'bulgu_kimlik'):
            v = r.get(a)
            if isinstance(v, str) and v.startswith('ML-'):
                return v
        return None

    kayit_sozluk = {k['kimlik']: k for k in kayitlar}
    kategori_adlari = {a: (v or {}).get('ad', a) for a, v in ((denetim or {}).get('kategori_tanimlari') or {}).items()} \
        if isinstance(denetim, dict) else {}
    birlesik_ek = {}
    for r in kimlik_listesi(birlesik):
        ki = kimlik_al(r)
        if ki:
            birlesik_ek[ki] = r
    denetim_ek = {}
    for r in kimlik_listesi(denetim):
        ki = kimlik_al(r)
        if ki:
            denetim_ek[ki] = r
    lean_ek = defaultdict(list)
    for v in kimlik_listesi(lean_teoremleri):
        ki = kimlik_al(v) if isinstance(v, dict) else None
        if ki:
            lean_ek[ki].append(v)
    # İnsan inceleme durumu: scripts/inceleme.py son_durumlar() ile aynı kural. Yalnız rol='insan' satırları sayılır;
    # rol='yz' (dil modeli) satırları insan incelemesi DEĞİLDİR ve ayrı alanda tutulur.
    inceleme_ek = {}
    if inceleme:
        sys.path.insert(0, os.path.join(ROOT, 'scripts'))
        import inceleme as inceleme_modulu  # noqa: E402
        gecerli = [dict(r, _sira=i) for i, r in enumerate(inceleme) if kimlik_al(r) and r.get('inceleyen')]
        for r in gecerli:
            r['kimlik'] = kimlik_al(r)
        sonlar = inceleme_modulu.son_durumlar(gecerli)
        for ki, d in sonlar.items():
            insan = sorted([r for r in gecerli if r['kimlik'] == ki and r.get('rol') == 'insan'],
                           key=lambda r: (r.get('tarih') or '', r['_sira']))
            son = insan[-1] if insan else {}
            inceleme_ek[ki] = {
                'durum': d['son_durum'] if d['insan_inceleme_sayisi'] else 'incelenmedi',
                'inceleyen': ', '.join(d['insan_kararlari']) or None,
                'tarih': son.get('tarih'), 'not': son.get('gerekce'),
                'gorus_ayriligi': d['gorus_ayriligi'], 'insan_inceleme_sayisi': d['insan_inceleme_sayisi'],
                'yz_son_durum': d['yz_son_durum'], 'yz_inceleme_sayisi': d['yz_inceleme_sayisi'],
            }
    for k in kayitlar:
        ki = k['kimlik']
        k['denetim'] = denetim_ozeti(denetim_ek.get(ki), kategori_adlari)
        if k['denetim'] and k['denetim'].get('oncelik'):
            if k['oncelik']:
                k['proje_onceligi'] = k['oncelik']
            k['oncelik'] = k['denetim']['oncelik'].get('duzey')
        birlesik_uygula(k, birlesik_ek.get(ki))
        yeni = []
        for t in lean_ek.get(ki, []):
            if not isinstance(t, dict) or not t.get('teorem'):
                continue
            d = teorem_dizini.get(t['teorem'], {})
            dosya = d.get('dosya') or t.get('dosya')
            satir = d.get('satir') or t.get('satir')
            yeni.append({
                'ad': t['teorem'], 'tur': f"hukuk:{t.get('teorem_turu') or 'bulgu'}", 'dosya': dosya, 'satir': satir,
                'onerme': d.get('onerme'), 'onerme_dogal': t.get('onerme'), 'aciklama': d.get('aciklama'),
                'url': lean_baglantisi(lean_ref, dosya, satir),
                'sonuc': t.get('sonuc'), 'model_varsayimlari': t.get('model_varsayimlari'),
                'kanit_disi': t.get('kanit_disi'), 'kaynak': 'results/lean_teoremleri.json',
                'not': None if d else 'Lean dosyalarında bu adla teorem bulunamadı',
            })
        if yeni:
            mevcut = {t['ad'] for t in yeni}
            k['teoremler'] = yeni + [t for t in k['teoremler'] if t['ad'] not in mevcut]
        # Genişletilmiş modelin (Mevzuat.Hukuk) hedef durumu: eski model ek/geçici maddeyi ve aralık başlığını
        # ifade edemediği için iki model farklı sonuç verebilir; ikisi de ayrı gösterilir.
        hk = None
        for t in lean_ek.get(ki, []):
            if isinstance(t, dict) and t.get('teorem_turu', 'bulgu') == 'bulgu' and t.get('kaynak_metinden_cikarilan'):
                hk = (t['kaynak_metinden_cikarilan'][0] or {}).get('hedef_durumu_metinden')
                break
        k['hukuk_hedef_durumu'] = hk
        k['hukuk_hedef_durumu_ad'] = HUKUK_DURUM_ADLARI.get(hk) if hk else None
        ins = inceleme_ek.get(ki) or {}
        k['insan_dogrulama'] = {
            'durum': ins.get('durum') or 'incelenmedi',
            'inceleyen': ins.get('inceleyen'),
            'tarih': ins.get('tarih'),
            'not': ins.get('not'),
            'gorus_ayriligi': ins.get('gorus_ayriligi', False),
            'insan_inceleme_sayisi': ins.get('insan_inceleme_sayisi', 0),
            'yz_inceleme': ({'son_durum': ins.get('yz_son_durum'), 'sayi': ins.get('yz_inceleme_sayisi'),
                             'not': 'rol=yz satırları; insan incelemesi değildir.'}
                            if ins.get('yz_inceleme_sayisi') else None),
            'kaynak': 'inceleme/kayitlar.jsonl' if ins.get('insan_inceleme_sayisi') else None,
        }
        k['alan'] = k['kaynak'].get('alan') or ALAN_DIGER[0]
        k['hedef_alan'] = k['hedef'].get('alan') or ALAN_DIGER[0]

    # --- Kanun ağı kenarları ve kayıt sayıları ---------------------------------------------------------------
    kayit_cift = Counter()
    for k in kayitlar:
        s, t = k['kaynak'].get('id'), k['hedef'].get('id')
        if s and s in kanunlar:
            kanunlar[s]['kayit_kaynak'] += 1
        if t and t in kanunlar:
            kanunlar[t]['kayit_hedef'] += 1
        if s and t and s != t:
            kayit_cift[(s, t)] += 1
        for c in k.get('ek_ciftler') or []:
            if c['kaynak_no'] and c['hedef_no'] and c['kaynak_no'] != c['hedef_no'] and (
                    c['kaynak_no'], c['hedef_no']) != (s, t):
                kayit_cift[(c['kaynak_no'], c['hedef_no'])] += 1
    # Kenarlar: külliyat atıfları + (külliyatta çıkarılamayan ama kayıtta olan) kayıt çiftleri
    kenarlar = []
    tum_cift = set(kenar_sayi) | set(kayit_cift)
    for (s, t) in sorted(tum_cift):
        if s not in kanunlar or t not in kanunlar:
            continue
        n = kenar_sayi.get((s, t), 0)
        p = kayit_cift.get((s, t), 0)
        kenarlar.append([s, t, n, p])
        kanunlar[s]['giden'] += n
        kanunlar[t]['gelen'] += n
        kanunlar[s]['giden_sorunlu'] += p
        kanunlar[t]['gelen_sorunlu'] += p
    for s, n in ic_sayi.items():
        if s in kanunlar:
            kanunlar[s]['ic_atif'] = n

    # --- Madde metinleri ---------------------------------------------------------------------------------
    # Politika (--metin):
    #   kayit   (varsayılan) kısaltma sözlüğündeki kanunların tam metni; kayıtlarda geçen öteki kanunlardan yalnız
    #           kayıtlarda geçen maddeler (dosyada kismi=true). Web paketi küçük kalır; tam metin mevzuat.gov.tr'de.
    #   bulgulu kayıtlarda geçen bütün kanunların ve kısaltma kanunlarının tam metni.
    #   tum     külliyattaki bütün kanunlar; yok: madde metni üretilmez.
    metin_tam, metin_kismi = set(), defaultdict(set)
    if args.metin != 'yok' and corpus:
        if args.metin == 'tum':
            metin_tam = set(corpus)
        else:
            for k in kayitlar:
                if k['kaynak'].get('id') and k['kaynak'].get('madde'):
                    metin_kismi[k['kaynak']['id']].add(k['kaynak']['madde'])
                if k['hedef'].get('id'):
                    metin_kismi[k['hedef']['id']].update(k['hedef'].get('maddeler') or [])
                for c in k.get('ek_ciftler') or []:
                    if c['kaynak_no'] and c['kaynak_madde']:
                        metin_kismi[c['kaynak_no']].add(madde_anahtari(c['kaynak_madde']))
                    if c['hedef_no'] and c['hedef_madde']:
                        metin_kismi[c['hedef_no']].add(madde_anahtari(c['hedef_madde']))
            metin_tam = set(KISALTMALAR.values())
            if args.metin == 'bulgulu':
                metin_tam |= set(metin_kismi)
    metin_bayt = 0
    for kimlik in sorted((metin_tam | set(metin_kismi)) - {None}):
        yol = os.path.join(CORPUS, f'{kimlik}.txt')
        if not os.path.exists(yol) or os.path.getsize(yol) <= 300:
            yol = os.path.join(CORPUS, 'mulga', f'{kimlik}.txt')
        if not os.path.exists(yol) or kimlik not in kanunlar:
            continue
        maddeler = madde_metin_onbellek(yol)
        if not maddeler:
            continue
        if kimlik not in mulga_maddeler:  # mülga kanun: kanun kalkmadan önce kaldırılmış maddeleri
            mulga_maddeler[kimlik] = mulga_listesi(maddeler)
            kanunlar[kimlik]['mulga_madde_sayisi'] = len(mulga_maddeler[kimlik])
        kismi = kimlik not in metin_tam
        secili = [m for m in maddeler if m['m'] in metin_kismi[kimlik]] if kismi else maddeler
        if not secili:
            continue
        veri = {'id': kimlik, 'kaynak': os.path.relpath(yol, ROOT), 'kismi': kismi,
                'toplam_madde': sum(m['m'] != ISLENEMEYEN for m in maddeler), 'maddeler': [{**m, 'mulga': mulga_madde_mi(m),
                                                                     **({'ayni': [{**x, 'mulga': mulga_madde_mi(x)} for x in m['ayni']]} if m.get('ayni') else {})}
                                                                    for m in secili]}
        yaz(cikti, f'metin/{kimlik}.json', veri)
        metin_bayt += os.path.getsize(os.path.join(cikti, f'metin/{kimlik}.json'))
        kanunlar[kimlik]['metin'] = True
        kanunlar[kimlik]['metin_kismi'] = kismi
        if kanunlar[kimlik]['madde_sayisi'] is None:
            kanunlar[kimlik]['madde_sayisi'] = veri['toplam_madde']

    # --- Kayıt ayrıntı dosyaları ---------------------------------------------------------------------------
    for k in kayitlar:
        s_id, t_id = k['kaynak'].get('id'), k['hedef'].get('id')
        k['kaynak_hukum'] = madde_metni(s_id, k['kaynak'].get('madde'))
        ilk_hedef = (k['hedef'].get('maddeler') or [None])[0]
        k['hedef_hukum'] = madde_metni(t_id, ilk_hedef)
        k['zaman_cizelgesi'] = zaman_cizelgesi(s_id, t_id, k.pop('_mulga_notu', None), k.get('mulga_eden'),
                                               k.pop('_ek_olay', None))
        yaz(cikti, f'kayit/{k["kimlik"]}.json', k)

    # Kayıt özeti (liste görünümleri için)
    def ozet_kayit(k):
        return {
            'kimlik': k['kimlik'], 'kume': k['kume'],
            'kaynak': {'id': k['kaynak'].get('id'), 'no': k['kaynak'].get('no'), 'ad': k['kaynak'].get('ad'),
                       'madde': k['kaynak'].get('madde_gosterim')},
            'hedef': {'id': k['hedef'].get('id'), 'no': k['hedef'].get('no'), 'ad': k['hedef'].get('ad'),
                      'madde': k['hedef'].get('madde_gosterim'), 'maddeler': k['hedef'].get('maddeler')},
            'tur': k['tur'], 'tur_ad': k['tur_ad'], 'sonuc': k['sonuc'], 'yollama_var': k['yollama_var'],
            'yz_karar': (k['yz_okumasi'] or {}).get('karar'), 'hat_oncesi_durum': k.get('hat_oncesi_durum'),
            'oncelik': k['oncelik'], 'teorem_sayisi': len(k['teoremler']),
            'insan': k['insan_dogrulama']['durum'], 'alan': k['alan'],
            'denetim_kategori': [c['ad'] for c in (k['denetim'] or {}).get('kategoriler', []) if c['durum'] in ('var', 'aday')]
            if k['denetim'] else None,
        }

    ozet_liste = [ozet_kayit(k) for k in kayitlar]
    yaz(cikti, 'kayitlar.json', ozet_liste)

    # --- Kanun ayrıntı dosyaları ----------------------------------------------------------------------------
    giden_k = defaultdict(list)
    gelen_k = defaultdict(list)
    for s, t, n, p in kenarlar:
        giden_k[s].append([t, n, p])
        gelen_k[t].append([s, n, p])
    kayit_by_kanun = defaultdict(lambda: {'kaynak': [], 'hedef': []})
    for k in kayitlar:
        if k['kaynak'].get('id'):
            kayit_by_kanun[k['kaynak']['id']]['kaynak'].append(k['kimlik'])
        if k['hedef'].get('id'):
            kayit_by_kanun[k['hedef']['id']]['hedef'].append(k['kimlik'])
        for c in k.get('ek_ciftler') or []:
            if c['kaynak_no'] and k['kimlik'] not in kayit_by_kanun[c['kaynak_no']]['kaynak']:
                kayit_by_kanun[c['kaynak_no']]['kaynak'].append(k['kimlik'])
            if c['hedef_no'] and k['kimlik'] not in kayit_by_kanun[c['hedef_no']]['hedef']:
                kayit_by_kanun[c['hedef_no']]['hedef'].append(k['kimlik'])
    aym_ozet = defaultdict(list)
    for x in (aym_okuma or {}).get('kayitlar', []):
        kid = f'ML-A{x["id"]}' if x['kume'] == 'tarama' else f'ML-H{x["id"]}'
        if kid in kayit_sozluk:
            for r in (kayit_sozluk[kid]['hedef'].get('id'),):
                if r:
                    aym_ozet[r].append({'kimlik': kid, 'karar': x.get('karar'), 'hedef': x.get('hedef'),
                                        'aciklama': x.get('iptal_edilen')})
    teorem_by_kanun = defaultdict(list)
    yollama_by_kanun = defaultdict(list)
    for k in kayitlar:
        ilgili = {k['kaynak'].get('id'), k['hedef'].get('id')} - {None}
        for r in ilgili:
            for t in k['teoremler']:
                teorem_by_kanun[r].append({'kimlik': k['kimlik'], 'ad': t['ad'], 'tur': t.get('tur'),
                                           'onerme': t.get('onerme'), 'url': t.get('url'), 'dosya': t.get('dosya'),
                                           'satir': t.get('satir')})
            if k.get('yollama') and (k['yollama'].get('hukum') or k['yollama'].get('alinti')):
                yollama_by_kanun[r].append({'kimlik': k['kimlik'], 'hukum': k['yollama'].get('hukum'),
                                            'alinti': k['yollama'].get('alinti'),
                                            'rol': 'kaynak' if r == k['kaynak'].get('id') else 'hedef'})
    ek_by_kanun = defaultdict(list)
    for r in ek_okuma['kayitlar']:
        if r['sonuc'] != 'kabul':
            continue
        if r['kaynak_tur'] == 'KANUN' and r['kaynak_no']:
            ek_by_kanun[r['kaynak_no']].append({'id': r['id'], 'rol': 'kaynak', 'karar': r['karar']})
        if r['hedef_tur'] == 'kanun' and r['hedef_no'] and r['hedef_no'] != r.get('kaynak_no'):
            ek_by_kanun[r['hedef_no']].append({'id': r['id'], 'rol': 'hedef', 'karar': r['karar']})
    for kimlik, d in kanunlar.items():
        yaz(cikti, f'kanun/{kimlik}.json', {
            'ek_okuma': ek_by_kanun.get(kimlik, []),
            'teoremler': teorem_by_kanun.get(kimlik, []),
            'yollamalar': yollama_by_kanun.get(kimlik, []),
            **d,
            'giden_kenarlar': sorted(giden_k.get(kimlik, []), key=lambda r: (-r[2], -r[1])),
            'gelen_kenarlar': sorted(gelen_k.get(kimlik, []), key=lambda r: (-r[2], -r[1])),
            'kayitlar_kaynak': kayit_by_kanun[kimlik]['kaynak'] if kimlik in kayit_by_kanun else [],
            'kayitlar_hedef': kayit_by_kanun[kimlik]['hedef'] if kimlik in kayit_by_kanun else [],
            'mulga_maddeler': mulga_maddeler.get(kimlik),
            'aym': aym_ozet.get(kimlik) or [],
            'degisiklik_gecmisi': None,
        })

    kisaltma_ters = defaultdict(list)
    for k, v in KISALTMALAR.items():
        kisaltma_ters[v].append(k)
    kanun_liste = [{
        'id': d['id'], 'no': d['no'], 'tertip': d['tertip'], 'ad': d['ad'], 'durum': d['durum'], 'alan': d['alan'],
        'kisaltma': kisaltma_ters.get(d['id'], []) if d['id'] == d['no'] else [],
        'giden': d['giden'], 'gelen': d['gelen'], 'gs': d['giden_sorunlu'], 'ks': d['gelen_sorunlu'],
        'ks_kayit': d['kayit_kaynak'], 'kh_kayit': d['kayit_hedef'], 'metin': d['metin'], 'metin_kismi': d['metin_kismi'],
        'madde_sayisi': d['madde_sayisi'],
    } for d in sorted(kanunlar.values(), key=lambda d: (int(d['no']) if str(d['no']).isdigit() else 10 ** 9, d['id']))]
    yaz(cikti, 'kanunlar.json', kanun_liste)

    # --- Ağ dosyası ----------------------------------------------------------------------------------------
    bagli = {s for s, t, _, _ in kenarlar} | {t for s, t, _, _ in kenarlar}
    yaz(cikti, 'ag.json', {
        'aciklama': ('Düğüm: kanun. Kenar: [kaynak, hedef, külliyattan çıkarılan atıf sayısı, sorunlu atıf kaydı '
                     'sayısı]. Kanun içi atıflar kenar değildir (düğümde ic_atif). Atıf çıkarımı scripts/scan.py; '
                     'kanun adıyla ya da numarasız yapılan atıfların çoğu çıkarılamaz.'),
        'dugumler': [{'id': d['id'], 'no': d['no'], 'ad': d['ad'], 'alan': d['alan'], 'durum': d['durum'],
                      'giden': d['giden'], 'gelen': d['gelen'], 'sorunlu': d['giden_sorunlu'] + d['gelen_sorunlu']}
                     for d in kanunlar.values() if d['id'] in bagli],
        'bagsiz_kanun_sayisi': len([d for d in kanunlar.values() if d['id'] not in bagli]),
        'bagsiz_durum': dict(Counter(d['durum'] for d in kanunlar.values() if d['id'] not in bagli)),
        'kenarlar': kenarlar,
    })

    def taranan_kanun(oz):
        if not oz or oz.get('indirilen_kanun') is None:
            return None
        p = os.path.join(ROOT, 'results', 'okunamayan_kanunlar.json')
        if not os.path.exists(p):
            return None
        return oz['indirilen_kanun'] - len(json.load(open(p, encoding='utf-8'))['kanun'])

    # --- Sayaçlar ve dağılımlar -----------------------------------------------------------------------------
    def sayac(deger, tanim, kaynak):
        return {'deger': deger, 'tanim': tanim, 'kaynak': kaynak}

    teorem_adlari = {t['ad'] for k in kayitlar for t in k['teoremler'] if t.get('dosya')}
    insan_sayisi = sum(1 for k in kayitlar if k['insan_dogrulama']['insan_inceleme_sayisi'] > 0)
    tarama_kayit = [k for k in kayitlar if k['kume'] == 'tarama']
    hat_bulgu = [k for k in kayitlar if k['kume'] == 'hat_oncesi' and k.get('hat_oncesi_durum') == 'bulgu']
    # Ana sayaçla dağılımlar aynı kümeden hesaplanır: tarama kayıtları + "bulgu" sayılan hat öncesi kayıtları.
    sayac_kume = tarama_kayit + hat_bulgu
    kume_disi = [k for k in kayitlar if k['kume'] == 'hat_oncesi' and k.get('hat_oncesi_durum') != 'bulgu']
    lean_bagli = [k for k in sayac_kume if any(t.get('tur') == 'hukuk:bulgu' for t in k['teoremler'])]
    lt_sayi = (lean_teoremleri or {}).get('sayilar') if isinstance(lean_teoremleri, dict) else None
    benzersiz_onerme = (lt_sayi or {}).get('benzersiz_onerme')
    yollamali = [k for k in tarama_kayit if k['yollama_var']]
    yollamasiz = [k for k in tarama_kayit if not k['yollama_var']]
    sayaclar = {
        'taranan_duzenleme': sayac(
            taranan_kanun(tarama_ozeti),
            ('Metni okunup taranan kanun sayısı. Yürürlükteki kanun listesinden metni indirilen kanunlar alınır; '
             'sayfası boş gelen (okunamayan) kanunlar çıkarılır. KHK, Cumhurbaşkanlığı kararnamesi, yönetmelik ve '
             'tüzük bu sayıya girmez; onlar "Ek katmanlar" sayfasındadır.'),
            'results/tarama_ozeti.json, results/okunamayan_kanunlar.json'),
        'incelenen_atif': sayac(
            (tarama_ozeti or {}).get('cikarilan_atif'),
            'Kanun metinlerinde kodla bulunan, başka bir maddeye ya da kanuna yapılmış atıf sayısı.',
            'results/tarama_ozeti.json'),
        'sorunlu_aday': sayac(
            len(sayac_kume),
            (f'Kaldırılmış (mülga) ya da metinde bulunmayan bir hükme yapılmış atıf: otomatik taramada bulunan '
             f'{len(tarama_kayit)} ve tarama öncesinde elle derlenen {len(hat_bulgu)} kayıt. Yapay zekâ (dil modeli) '
             'okumasıyla süzülmüştür; insan tarafından doğrulanmadıkça aday sayılır.'),
            'results/dogrulanan.json, results/bulgular.json'),
        'yollamali': sayac(
            len(yollamali),
            ('Otomatik taramadaki kayıtlardan, dil modeli okumasında atfı yeni hükümlere yönlendiren genel bir yollama '
             'hükmü bulunanlar. Yollamanın bu atfı gerçekten kapsadığı kanıtlanmadı.'),
            'results/dogrulanan.json (karar = gercek_yollamali)'),
        'yollamasiz': sayac(
            len(yollamasiz),
            ('Otomatik taramadaki kayıtlardan, dil modeli okumasında ve yollama taramasında yollama hükmü tespit '
             'edilemeyenler. Bu, yollama hükmü olmadığının kanıtlandığı anlamına gelmez.'),
            'results/dogrulanan.json (karar = gercek_yollamasiz)'),
        'lean_kayit': {**sayac(
            len(lean_bagli) if lean_teoremleri is not None or teorem_adlari else None,
            (f'Sorunlu atıf adayı {len(sayac_kume)} kaydın {len(lean_bagli)} tanesine Lean önermesi bağlandı. Önerme, '
             'kodla ayrıştırılan metne göre hedefin durumunu (mülga ya da metinde yok) ve kayıtlı bir yollama olup '
             'olmadığını kanıtlar; atfın hukuki sonucunu, yollamanın atfı kapsadığını ve yollama bulunmadığını '
             'kanıtlamaz.'
             + (f' Ad dışında aynı olanlar bir sayılırsa {benzersiz_onerme} ayrı önerme vardır.'
                if benzersiz_onerme is not None else '')
             + ' Derleme (lake build) bu sayfayı üreten betikçe denetlenmez.'),
            'results/lean_teoremleri.json'), 'payda': len(sayac_kume)},
        'insan_incelemesi': sayac(
            insan_sayisi,
            'İnsan tarafından incelenmiş kayıt sayısı. Yapay zekâ (dil modeli) okuması bu sayıya girmez.',
            'inceleme/kayitlar.jsonl' if inceleme is not None else 'inceleme/kayitlar.jsonl (henüz yok; bütün kayıtlar "incelenmedi")'),
    }
    alan_dagilim = Counter(k['alan'] for k in sayac_kume)
    sorun_dagilim = Counter()
    for k in tarama_kayit:
        sorun_dagilim[k['tur_ad']] += 1
    if hat_bulgu:
        sorun_dagilim['Tarama öncesinde elle derlenen bulgu'] = len(hat_bulgu)
    sonuc_dagilim = Counter(SONUC_ADLARI.get(k['sonuc']) for k in tarama_kayit)
    kanun_alan = Counter(d['alan'] for d in kanunlar.values() if d['durum'] == 'yururlukte')
    denetim_kat = Counter()
    oncelik_dagilim = Counter()
    for k in sayac_kume:
        if k['denetim']:
            for c in k['denetim'].get('kategoriler', []):
                if c['durum'] in ('var', 'aday'):
                    denetim_kat[c['ad']] += 1
        if k['oncelik']:
            oncelik_dagilim[k['oncelik']] += 1
    dagilim_kumesi = {
        'toplam': len(sayac_kume),
        'aciklama': ('Dağılımlar "Sorunlu atıf adayı" sayacıyla aynı kümeden hesaplanır: otomatik tarama kayıtları '
                     've tarama öncesinde elle derlenip bulgu sayılan kayıtlar.'),
        'disarida': [{'kimlik': k['kimlik'], 'neden': k.get('belirsiz_nedeni') or 'bulgu belirsiz sayıldı'}
                     for k in kume_disi],
    }

    # --- Kanun sayılarının tek tanımı (liste → indirilen → okunamayan → taranan) --------------------------------
    def ve_ile(ogeler):
        ogeler = [str(x) for x in ogeler]
        return ogeler[0] if len(ogeler) == 1 else ', '.join(ogeler[:-1]) + ' ve ' + ogeler[-1]

    def kapsam_dokumu():
        liste = len(kan) if kan else None
        farkli_no = len({str(k['no']) for k in kan}) if kan else None
        indirilen = (tarama_ozeti or {}).get('indirilen_kanun')
        p_ok = os.path.join(ROOT, 'results', 'okunamayan_kanunlar.json')
        okunamayan = len(json.load(open(p_ok, encoding='utf-8'))['kanun']) if os.path.exists(p_ok) else None
        cak = oku_json('results', 'cakisan_numaralar.json') or {}
        alinamayan = sorted((v.get('no') for v in cak.values() if v.get('t3') == 'alınamadı'),
                            key=lambda x: int(x) if str(x).isdigit() else 10 ** 9)
        fark = liste - indirilen if liste is not None and indirilen is not None else None
        return {
            'listede': liste,
            'farkli_numara': farkli_no,
            'ayni_numarali_eski': liste - farkli_no if liste is not None and farkli_no is not None else None,
            'indirilen': indirilen,
            'indirilemeyen': fark,
            # Fark yalnız çakışma kaydındaki "alınamadı" sayısıyla birebir tutuyorsa nedeni yazılır; yoksa bilinmiyor.
            'indirilemeyen_nedeni': ('Listede aynı numarayı taşıyan iki kanundan eskisinin (3. tertip) metni '
                                     'mevzuat.gov.tr\'den alınamadı. Bu eski kanunların numaraları: '
                                     + ve_ile(alinamayan) + '.')
                                    if fark is not None and fark == len(alinamayan) and fark > 0 else
                                    (None if fark == 0 else 'bilinmiyor'),
            'okunamayan': okunamayan,
            'taranan': taranan_kanun(tarama_ozeti),
            'kaynak': 'corpus/_kanunlar.json, results/tarama_ozeti.json, results/cakisan_numaralar.json, '
                      'results/okunamayan_kanunlar.json',
        }

    # --- Örnek bulgu: veriden kuralla seçilir (yollaması tespit edilemeyen, yüksek öncelikli tarama kaydı) -------
    def ornek_bulgu_sec():
        aday = [k for k in tarama_kayit if not k['yollama_var'] and k.get('oncelik') in ('Kritik', 'Yüksek')
                and any(t.get('tur') == 'hukuk:bulgu' for t in k['teoremler'])
                and kanunlar.get(k['kaynak'].get('id'), {}).get('metin') and k.get('mulga_eden')
                and (k.get('kaynak_hukum') or {}).get('baslik') and (k.get('hedef_hukum') or {}).get('baslik')]
        if not aday:
            return None
        # Kural: atfı yapan kanuna en çok atıf alan (en çok başvurulan) kanun; eşitlikte küçük aday numarası.
        k = min(aday, key=lambda k: (-kanunlar[k['kaynak']['id']]['gelen'], k.get('aday_id') or 0))
        ayni = k['kaynak'].get('id') == k['hedef'].get('id')
        return {
            'kimlik': k['kimlik'],
            'secim_kurali': ('Otomatik taramadaki, yollama hükmü tespit edilemeyen ve inceleme önceliği "Kritik" ya '
                             'da "Yüksek" olan kayıtlardan, atfı yapan kanunu en çok atıf alan kanun olanı.'),
            'kaynak_no': k['kaynak'].get('no'), 'kaynak_ad': k['kaynak'].get('ad'),
            'kaynak_madde': k['kaynak'].get('madde_gosterim'), 'kaynak_baslik': k['kaynak_hukum']['baslik'],
            'hedef_no': k['hedef'].get('no'), 'hedef_ad': k['hedef'].get('ad'), 'ayni_kanun': ayni,
            'hedef_madde': k['hedef'].get('madde_gosterim'), 'hedef_baslik': k['hedef_hukum']['baslik'],
            'tur_ad': k.get('tur_ad'), 'mulga_eden': k.get('mulga_eden'),
            'kaldirma_tarihi': (k.get('kaldirma') or {}).get('kaldirma_tarihi'),
            'oncelik': k.get('oncelik'), 'insan': k['insan_dogrulama']['durum'],
        }

    # --- Harita düğümlerinin dökümü ----------------------------------------------------------------------------
    dugum_durum = Counter(d['durum'] for d in kanunlar.values() if d['id'] in bagli)

    commit_tarihi = git('log', '-1', '--format=%cI')
    sürüm_satirlari = git('log', '-n', '25', '--format=%h%x09%cI%x09%s') or ''
    surumler = [dict(zip(('karma', 'tarih', 'ileti'), s.split('\t', 2))) for s in sürüm_satirlari.split('\n') if s]

    meta = {
        'proje': 'MevzuatLean',
        'alt_baslik': 'Türk Mevzuatı Atıf ve Yürürlük Denetimi',
        'uretim_zamani': simdi.isoformat(timespec='seconds'),
        'commit': commit, 'commit_tarihi': commit_tarihi,
        'dal': git('rev-parse', '--abbrev-ref', 'HEAD'),
        'kulliyat_tarihi': (manifest or {}).get('veri_tarihi'),
        'kulliyat_ozeti': (manifest or {}).get('ozet_sha256'),
        'github': GITHUB,
        'sayaclar': sayaclar,
        'dagilim': {
            'alan': [{'anahtar': a, 'ad': ALAN_ADLARI.get(a, a), 'sayi': n} for a, n in alan_dagilim.most_common()],
            'sorun_turu': [{'ad': a, 'sayi': n} for a, n in sorun_dagilim.most_common()],
            'lean_sonucu': [{'ad': a, 'sayi': n} for a, n in sonuc_dagilim.most_common()],
            'kanun_alani': [{'anahtar': a, 'ad': ALAN_ADLARI.get(a, a), 'sayi': n} for a, n in kanun_alan.most_common()],
            'denetim_kategori': [{'ad': a, 'sayi': n} for a, n in denetim_kat.most_common()],
            'oncelik': [{'ad': a, 'sayi': n} for a, n in oncelik_dagilim.most_common()],
        },
        'dagilim_kumesi': dagilim_kumesi,
        'kapsam': kapsam_dokumu(),
        'ornek_bulgu': ornek_bulgu_sec(),
        'alanlar': [{'anahtar': k, 'ad': a} for k, a, _ in ALAN_KURALLARI] + [
            {'anahtar': ALAN_DIGER[0], 'ad': ALAN_DIGER[1]}],
        'alan_yontemi': ALAN_YONTEMI,
        'denetim_sorulari': (denetim or {}).get('sorular') if isinstance(denetim, dict) else None,
        'denetim_aciklama': (denetim or {}).get('aciklama') if isinstance(denetim, dict) else None,
        'kisaltmalar': KISALTMALAR,
        'ag_ozeti': {'dugum': len(bagli), 'kenar': len(kenarlar), 'cikarilan_atif': len(atiflar),
                     'kanunlar_arasi_atif': sum(r[2] for r in kenarlar),
                     'dugum_disi_atif': sum(kenar_sayi.values()) - sum(r[2] for r in kenarlar),
                     'kanun_ici_atif': sum(ic_sayi.values()),
                     'atif_bicimi': dict(nasil),
                     # Düğüm: başka bir kanunla en az bir atıf bağı olan kanun. Yürürlükteki listede olanlara ek
                     # olarak bunların atıf yaptığı mülga ya da listede bulunmayan (durumu bilinmeyen) kanunlar da çizilir.
                     'dugum_durum': {'listede': dugum_durum.get('yururlukte', 0), 'mulga': dugum_durum.get('mulga', 0),
                                     'bilinmiyor': dugum_durum.get('bilinmiyor', 0)},
                     'listede_baglantisiz': sum(1 for d in kanunlar.values()
                                                if d['durum'] == 'yururlukte' and d['id'] not in bagli)},
        'kaynak_durumu': kaynak_durumu,
        'son_degisiklikler': degisiklik,
        'genis_kapsam': genis,
        'kaynak_kaydi': kaynak_kaydi,
        'karar_dagilimi': dict(Counter(x['karar'] for x in dog['kabul'] + dog['reddedilen'])),
        'okunan_aday': len(dog['kabul']) + len(dog['reddedilen']),
        'ham_aday': (tarama_ozeti or {}).get('ham_aday'),
        'surumler': surumler,
        'metin_politikasi': args.metin,
        'metin_kanun_sayisi': sum(1 for d in kanunlar.values() if d['metin']),
    }

    # --- Ek katmanlar (ana bulgu kümesine karışmaz) -----------------------------------------------------------
    yaz(cikti, 'ek_okuma.json', ek_okuma)
    yaz(cikti, 'genis.json', {**genis_aday, 'ozet': genis})
    meta['ek_katman'] = {
        'ek_okuma': {'durum': ek_okuma['durum'], 'ozet': ek_okuma.get('ozet'), 'kaynak': ek_okuma['kaynak'],
                     'aday_sayisi': ek_okuma.get('aday_sayisi'), 'cikti_dosyasi': ek_okuma.get('cikti_dosyasi')},
        'genis': {'durum': genis_aday['durum'], 'aday': genis_aday.get('toplam'),
                  'politika_sonrasi_kalan': genis_aday.get('politika_sonrasi_kalan'), 'kaynak': genis_aday['kaynak']},
    }

    # --- İndirme dosyaları ----------------------------------------------------------------------------------
    indir = os.path.join(cikti, 'indir')
    os.makedirs(indir, exist_ok=True)
    tam = [kayit_sozluk[k['kimlik']] for k in ozet_liste]
    yaz(cikti, 'indir/mevzuatlean-kayitlar.json', {'uretim_zamani': meta['uretim_zamani'], 'commit': commit,
                                                    'lisans': 'CC BY 4.0', 'kayitlar': tam})
    csv_alanlar = ['kimlik', 'kume', 'kaynak_no', 'kaynak_ad', 'kaynak_madde', 'hedef_no', 'hedef_ad', 'hedef_madde',
                   'tur', 'lean_sonucu', 'yollama_var', 'yollama_hukmu', 'mulga_eden', 'yz_karari', 'oncelik',
                   'teoremler', 'insan_dogrulama', 'alan', 'alinti_atif', 'tur_ad']
    with open(os.path.join(indir, 'mevzuatlean-kayitlar.csv'), 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f)
        w.writerow(csv_alanlar)
        for k in tam:
            w.writerow([k['kimlik'], k['kume'], k['kaynak'].get('no'), k['kaynak'].get('ad'),
                        k['kaynak'].get('madde_gosterim'), k['hedef'].get('no'), k['hedef'].get('ad'),
                        k['hedef'].get('madde_gosterim'), k['tur'], k['sonuc'], {True: 'evet', False: 'hayır'}.get(k['yollama_var'], 'bilinmiyor'),
                        (k['yollama'] or {}).get('hukum'), k['mulga_eden'], (k['yz_okumasi'] or {}).get('karar'),
                        k['oncelik'], ' '.join(t['ad'] for t in k['teoremler']), k['insan_dogrulama']['durum'],
                        ALAN_ADLARI.get(k['alan']), k['alinti_atif'], k['tur_ad']])
    with open(os.path.join(indir, 'kanun-agi-kenarlar.csv'), 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.writer(f)
        w.writerow(['kaynak', 'hedef', 'atif_sayisi', 'sorunlu_kayit_sayisi'])
        w.writerows(kenarlar)
    sq = os.path.join(indir, 'mevzuatlean.sqlite')
    if os.path.exists(sq):
        os.remove(sq)
    db = sqlite3.connect(sq)
    db.executescript('''
        CREATE TABLE kanun (id TEXT PRIMARY KEY, no TEXT, tertip TEXT, ad TEXT, durum TEXT, alan TEXT,
            kabul_tarihi TEXT, rg_tarihi TEXT, rg_sayi TEXT, madde_sayisi INTEGER, mulga_madde_sayisi INTEGER,
            giden_atif INTEGER, gelen_atif INTEGER, kanun_ici_atif INTEGER, url TEXT);
        CREATE TABLE kayit (kimlik TEXT PRIMARY KEY, kume TEXT, kaynak_id TEXT, kaynak_madde TEXT, hedef_id TEXT,
            hedef_madde TEXT, tur TEXT, lean_sonucu TEXT, yollama_var INTEGER, yollama_hukmu TEXT, yollama_alinti TEXT,
            mulga_eden TEXT, alinti_atif TEXT, alinti_mulga TEXT, yz_karari TEXT, yz_gerekcesi TEXT, oncelik TEXT,
            insan_dogrulama TEXT, ozet TEXT, tur_ad TEXT);
        CREATE TABLE teorem (kimlik TEXT, ad TEXT, tur TEXT, dosya TEXT, satir INTEGER, onerme TEXT, url TEXT);
        CREATE TABLE kenar (kaynak_id TEXT, hedef_id TEXT, atif_sayisi INTEGER, sorunlu_kayit_sayisi INTEGER);
        CREATE TABLE atif (kaynak_id TEXT, kaynak_madde TEXT, hedef_id TEXT, maddeler TEXT, bicim TEXT);
        CREATE TABLE meta (anahtar TEXT PRIMARY KEY, deger TEXT);
    ''')
    db.executemany('INSERT INTO kanun VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)', [
        (d['id'], d['no'], d['tertip'], d['ad'], d['durum'], ALAN_ADLARI.get(d['alan']), d['kunye'].get('kabul_tarihi'),
         d['kunye'].get('rg_tarihi'), d['kunye'].get('rg_sayi'), d['madde_sayisi'], d['mulga_madde_sayisi'],
         d['giden'], d['gelen'], d['ic_atif'], d['url']) for d in kanunlar.values()])
    db.executemany('INSERT INTO kayit VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)', [
        (k['kimlik'], k['kume'], k['kaynak'].get('id'), k['kaynak'].get('madde_gosterim'), k['hedef'].get('id'),
         k['hedef'].get('madde_gosterim'), k['tur'], k['sonuc'], None if k['yollama_var'] is None else int(k['yollama_var']),
         (k['yollama'] or {}).get('hukum'), (k['yollama'] or {}).get('alinti'), k['mulga_eden'], k['alinti_atif'],
         k['alinti_mulga'], (k['yz_okumasi'] or {}).get('karar'), (k['yz_okumasi'] or {}).get('gerekce'),
         k['oncelik'], k['insan_dogrulama']['durum'], k['ozet'], k['tur_ad']) for k in tam])
    db.executemany('INSERT INTO teorem VALUES (?,?,?,?,?,?,?)', [
        (k['kimlik'], t['ad'], t.get('tur'), t.get('dosya'), t.get('satir'), t.get('onerme'), t.get('url'))
        for k in tam for t in k['teoremler']])
    db.executemany('INSERT INTO kenar VALUES (?,?,?,?)', kenarlar)
    db.executemany('INSERT INTO atif VALUES (?,?,?,?,?)', [
        (r['src_law'], r['src_art'], r['target_law'], ','.join(r['nums']), r['how']) for r in atiflar])
    db.executemany('INSERT INTO meta VALUES (?,?)', [
        ('uretim_zamani', meta['uretim_zamani']), ('commit', commit or ''), ('lisans_veri', 'CC BY 4.0'),
        ('lisans_kod', 'MIT'), ('alan_yontemi', ALAN_YONTEMI),
        ('not', 'insan_dogrulama alanı "incelenmedi" ise kayıt yalnız dil modeli okumasından geçmiştir.')])
    db.commit()
    db.close()
    xlsx = os.path.join(ROOT, 'outputs', 'mevzuat-atif-denetimi.xlsx')
    if os.path.exists(xlsx):
        shutil.copy2(xlsx, os.path.join(indir, 'mevzuat-atif-denetimi.xlsx'))
    sozluk = veri_sozlugu()
    yaz(cikti, 'indir/veri-sozlugu.json', sozluk, girinti=1)
    meta['indirmeler'] = []
    for ad, aciklama, bicim in [
        ('mevzuat-atif-denetimi.xlsx', 'Projenin Excel çıktısı (outputs/ kopyası)', 'Excel'),
        ('mevzuatlean-kayitlar.csv', 'Sorunlu atıf kayıtları (ML-A, ML-H), UTF-8 BOM ile', 'CSV'),
        ('kanun-agi-kenarlar.csv', 'Kanunlar arası atıf ağı kenarları', 'CSV'),
        ('mevzuatlean-kayitlar.json', 'Kayıtların tam ayrıntısı (alıntılar, teoremler, zaman çizelgesi)', 'JSON'),
        ('mevzuatlean.sqlite', 'kanun, kayit, teorem, kenar, atif ve meta tabloları', 'SQLite'),
        ('veri-sozlugu.json', 'Alanların açıklaması', 'JSON'),
        ('../ek_okuma.json', 'Ek okuma turu (dil modeli okuması, ek tur; ana bulgulara eklenmez, insan incelemesi değil)',
         'JSON'),
        ('../genis.json', 'Kanun dışı normlarda (KHK, CBK, yönetmelik, tüzük) doğrulanmamış adaylar', 'JSON'),
    ]:
        p = os.path.join(indir, ad)
        if os.path.exists(p):
            meta['indirmeler'].append({'dosya': os.path.normpath(f'indir/{ad}'), 'aciklama': aciklama, 'bicim': bicim,
                                       'bayt': os.path.getsize(p)})
    meta['veri_sozlugu'] = sozluk
    yaz(cikti, 'meta.json', meta)

    # Boyut raporu
    toplam = 0
    dosya = 0
    for kok, _, dosyalar in os.walk(cikti):
        for f in dosyalar:
            toplam += os.path.getsize(os.path.join(kok, f))
            dosya += 1
    print(f'kanun {len(kanunlar)}, kayıt {len(kayitlar)}, kenar {len(kenarlar)}, atıf {len(atiflar)}')
    print(f'madde metni: {meta["metin_kanun_sayisi"]} kanun, {metin_bayt / 1e6:.1f} MB')
    print(f'toplam: {dosya} dosya, {toplam / 1e6:.1f} MB -> {os.path.relpath(cikti, ROOT)}')
    print('kaynak durumu:', {k: v['durum'] for k, v in kaynak_durumu.items()})


def degisiklik_ozeti(d):
    """results/degisiklik/son.json: güncel kanun listesinin tamamı (yüzlerce KB) web paketine alınmaz; yalnız
    karşılaştırma sonucu ve tarihleri."""
    if not isinstance(d, dict):
        return None
    k = d.get('karsilastirma') or {}
    return {'not_': d.get('not_'), 'kaynak': d.get('kaynak'), 'baslangic': d.get('baslangic'), 'bitis': d.get('bitis'),
            'bildirilen_toplam': d.get('bildirilen_toplam'), 'alinan': d.get('alinan'),
            'karsilastirma': {a: k.get(a) for a in ('yeni_kanunlar', 'listeden_cikanlar', 'ad_degisenler',
                                                    'guncelleme_degisenler', 'guncelleme_karsilastirmasi', 'sayilar')},
            'dosya': 'results/degisiklik/son.json'}


def _kisalt(s, n):
    s = bosluk(s) if isinstance(s, str) else s
    return s[:n] + '…' if isinstance(s, str) and len(s) > n else s


HUKUK_DURUM_ADLARI = {'mulga': 'hedef mülga', 'yok': 'hedef yok', 'iptal': 'hedef iptal edilmiş',
                      'yururlukte': 'hedef yürürlükte'}


def ek_okuma_katmani(yol):
    """results/ek_okuma/kabul.json: ana taramanın dışındaki adayların dil modeli okuması (ek tur) ve kodla kabulü.
    Ana bulgu kümesine (ML-A, ML-H; sayaçlar) KARIŞTIRILMAZ. Dosya yoksa boş durum; okunmuş ama kabul edilmemiş
    kararlar (cikti_*.json) gösterilmez, yalnız dosya sayısı verilir."""
    rel = os.path.relpath(yol, ROOT)
    klasor = os.path.dirname(yol)
    adaylar = {}
    try:
        adaylar = {x['id']: x for x in json.load(open(os.path.join(klasor, 'adaylar.json'), encoding='utf-8'))['aday']}
    except (OSError, ValueError, KeyError, TypeError):
        pass
    taban = {'kaynak': rel, 'aday_sayisi': len(adaylar) or None,
             'cikti_dosyasi': len(glob.glob(os.path.join(klasor, 'cikti_*.json'))) or None,
             'not': ('Dil modeli (yapay zekâ) okuması, ek tur. Alıntılar kodla denetlenmiştir; insan incelemesi '
                     'değildir. Ana bulgu sayılarına eklenmez. G: kanun dışı norm türleri (KHK, CBK, yönetmelik, tüzük).')}
    if not os.path.exists(yol):
        return {'durum': HENUZ, 'ozet': None, 'kayitlar': [], **taban}
    d = json.load(open(yol, encoding='utf-8'))
    kayitlar = []
    for sonuc, liste in (('kabul', d.get('kabul') or []), ('red', d.get('reddedilen') or []),
                         ('kaniti_tutmayan', d.get('kaniti_tutmayan') or [])):
        for r in liste:
            a = adaylar.get(r.get('id'), {})
            kt = r.get('kaynak_tur') or 'KANUN'
            kn = str(r.get('kaynak_kanun') or '')
            kaynak_no = kn if kt == 'KANUN' else (a.get('kaynak_no') or (kn.split(':', 1)[-1].split('_')[0] or None))
            kayitlar.append({
                'id': r.get('id'), 'kume': r.get('kume'), 'sonuc': sonuc, 'karar': r.get('karar'),
                'karar_ad': KARAR_ADLARI.get(r.get('karar'), r.get('karar')),
                'kaynak_tur': kt, 'kaynak_no': kaynak_no, 'kaynak_anahtar': kn,
                'kaynak_ad': a.get('kaynak_ad'), 'kaynak_madde': madde_gosterim(r.get('kaynak_madde')),
                'hedef_tur': r.get('hedef_tur') or 'kanun', 'hedef_no': str(r.get('hedef_kanun') or '') or None,
                'hedef_ad': a.get('hedef_ad'), 'hedef_madde': madde_gosterim(r.get('hedef_madde')),
                'tur': r.get('tur'), 'neden': r.get('neden'),
                'alinti_atif': r.get('alinti_atif'), 'alinti_mulga': r.get('alinti_mulga'),
                'mulga_eden': r.get('mulga_eden'), 'yollama': r.get('yollama'),
                'kanit_sorunu': r.get('kanit_sorunu'),
                'ikinci_okuma': r.get('ikinci_okuma'), 'iki_okuma_uyumu': r.get('iki_okuma_uyumu'),
                'yz_okumasi': True, 'insan_dogrulama': r.get('insan_dogrulama') or 'incelenmedi',
            })
    return {'durum': 'mevcut', 'ozet': d.get('ozet'), 'kayitlar': kayitlar, **taban}


def genis_adaylari(yol):
    """results/genis/adaylar.json: KHK, CBK, yönetmelik ve tüzüklerden çıkarılan DOĞRULANMAMIŞ adaylar (okunmadı)."""
    rel = os.path.relpath(yol, ROOT)
    if not os.path.exists(yol):
        return {'durum': HENUZ, 'kaynak': rel, 'adaylar': []}
    d = json.load(open(yol, encoding='utf-8'))
    kalan = set(d.get('politika_kalan_kimlikler') or [])
    adaylar = [{
        'kimlik': x.get('kimlik'), 'kaynak_tur': x.get('kaynak_tur'), 'kaynak_no': x.get('kaynak_no'),
        'kaynak_tertip': x.get('kaynak_tertip'), 'kaynak_ad': x.get('kaynak_ad'), 'kaynak_madde': x.get('kaynak_madde'),
        'hedef_tur': x.get('hedef_tur'), 'hedef_no': x.get('hedef_kanun'), 'hedef_ad': x.get('hedef_ad'),
        'hedef_madde': madde_gosterim(x.get('hedef_madde')), 'tur': x.get('tur'), 'etiketler': x.get('etiketler') or [],
        'politika_kalan': x.get('id') in kalan, 'baglam': _kisalt(x.get('baglam'), 240),
        'dogrulama': x.get('dogrulama') or 'doğrulanmadı', 'insan_dogrulama': x.get('insan_dogrulama') or 'incelenmedi',
    } for x in d.get('aday') or []]
    return {'durum': 'mevcut', 'kaynak': rel, 'not': d.get('not_'), 'uretim_zamani': d.get('uretim_zamani'),
            'toplam': len(adaylar), 'politika_sonrasi_kalan': d.get('politika_sonrasi_kalan'),
            'politika_elenen_etiketler': d.get('politika_elenen_etiketler'), 'adaylar': adaylar}


def denetim_ozeti(d, kategori_adlari):
    """results/denetim/bulgu_denetimi.json kaydının arayüzde gösterilen kısmı: kategoriler, 8 soru, öncelik."""
    if not isinstance(d, dict):
        return None
    kat = []
    for a, v in (d.get('kategoriler') or {}).items():
        if isinstance(v, dict):
            kat.append({'anahtar': a, 'ad': kategori_adlari.get(a, a), 'durum': v.get('durum'),
                        'kesinlik': v.get('kesinlik'), 'dayanak': v.get('dayanak')})
    sor = []
    for a, v in (d.get('sorular') or {}).items():
        if isinstance(v, dict):
            sor.append({'anahtar': a, 'cevap': v.get('cevap'), 'dayanak': v.get('dayanak'), 'kesinlik': v.get('kesinlik')})
    onc = d.get('oncelik') if isinstance(d.get('oncelik'), dict) else (
        {'duzey': d['oncelik']} if isinstance(d.get('oncelik'), str) else None)
    return {'kaynak': 'results/denetim/bulgu_denetimi.json', 'kategoriler': kat, 'sorular': sor, 'oncelik': onc,
            'alintilar_kodla_dogrulandi': d.get('alintilar_kodla_dogrulandi'),
            'insan_dogrulama': d.get('insan_dogrulama')}


def birlesik_uygula(k, b):
    """results/birlesik/kayitlar.json kaydından düzeltilmiş hedef, kaldırma, yeni karşılık ve düzeltme notlarını alır.
    Bütün kayıt gömülmez (boyut); yalnız arayüzde gösterilen alanlar."""
    if not isinstance(b, dict):
        return
    k['birlesik_kaynak'] = 'results/birlesik/kayitlar.json'
    at = [a for a in (b.get('atiflar') or []) if isinstance(a, dict)]
    if at:
        hm = [a.get('hedef', {}).get('madde') for a in at if a.get('hedef', {}).get('madde')]
        if hm:
            k['hedef']['maddeler'] = list(dict.fromkeys(madde_anahtari(m) for m in hm))
            k['hedef']['madde_gosterim'] = ', '.join(dict.fromkeys(hm))
        h0, k0 = at[0].get('hedef') or {}, at[0].get('kaynak') or {}
        if h0.get('tur'):
            k['hedef']['tur'] = h0['tur']
        for alan in ('tertip', 'ad'):
            if h0.get(alan) and not k['hedef'].get(alan):
                k['hedef'][alan] = h0[alan]
        k['hedef']['resmi_baglanti'] = h0.get('resmi_baglanti')
        k['kaynak']['resmi_baglanti'] = k0.get('resmi_baglanti')
        for alan in ('fikra', 'bent'):
            if k0.get(alan) and not k['kaynak'].get(alan):
                k['kaynak'][alan] = k0[alan]
    if b.get('hedef_khk'):
        k['hedef']['tur'] = 'khk'
    k['kaldirma'] = b.get('kaldirma')
    k['yeni_karsilik_hukum'] = b.get('yeni_karsilik_hukum')
    k['duzeltmeler'] = b.get('duzeltmeler') or []
    k['atif_olusturma_tarihi'] = b.get('atif_olusturma_tarihi')
    k['atif_olusturma_tarihi_notu'] = b.get('atif_olusturma_tarihi_notu')
    kal = b.get('kaldirma') or {}
    if kal.get('kaldirma_tarihi'):
        k['_ek_olay'] = (k.get('_ek_olay') or []) + [{
            'tarih': kal['kaldirma_tarihi'],
            'olay': f"Kaldırma ({kal.get('kaldirma_turu') or 'tür bilinmiyor'}): {kal.get('kaldiran_duzenleme') or ''}".strip(),
            'rol': 'ilga', 'kaynak': f"birleşik kayıt; {kal.get('tarih_turu') or 'tarih türü belirtilmemiş'}"}]


def hat_yollama_var(metin, tur=None):
    """Hat öncesi bulgu için True, False ya da None (anlaşılamıyor). Önce türdeki "(yollama var/yok)" etiketi
    (denetim_motoru._yollamasiz ile aynı kaynak), yoksa serbest metin 'yollama' alanı okunur."""
    tt = (tur or '').lower()
    if '(yollama var)' in tt:
        return True
    if '(yollama yok)' in tt:
        return False
    t = (metin or '').strip().lower()
    if not t:
        return None
    if t.startswith('yollama yok') or 'bulunamadı' in t:
        return False
    if re.search(r'sağlıyor|sayılır|geçerli', t):
        return True
    return None


def veri_sozlugu():
    return {
        'kimlik': 'Kayıt kimliği. ML-A<aday id>: tam külliyat taraması; ML-H<no>: hat öncesi elle bulunan bulgu.',
        'kume': 'tarama ya da hat_oncesi.',
        'kaynak': 'Atfı yapan kanun ve madde. madde anahtarı: "210", "14/A", "EK 3", "GEÇİCİ 2".',
        'hedef': 'Atıf yapılan kanun ve madde(ler). Kanun düzeyindeki atıflarda madde listesi boş olabilir.',
        'tur': 'Tarama aday türü: hedef mülga, mülga kanuna atıf, hedef madde yok. Ham değerdir.',
        'tur_ad': 'Sorun türünün adı. Taramadan sonra mülga olduğu anlaşılan maddelerde düzeltilmiştir; tur ile çelişirse bu esastır.',
        'mulga_notu_yeri': 'Taramanın "hedef madde yok" dediği ama mülga bulunan ek/geçici maddelerde: metin (mülga notu maddenin '
                           'kendi metninde) ya da kaldiran (maddenin metninde not yok; kaldıran hüküm maddeyi sayıyor). '
                           'Öbür kayıtlarda null. Yalnız JSON dosyasındadır.',
        'sonuc': 'Lean önermesinin sonucu: kanunMulga, maddeMulga, maddeYok; null ise teorem yok (teorem_yok_nedeni).',
        'hedef_hukum': 'Atıf yapılan hükmün metni. dipnotlar: basılı metinde sayfa altında duran, işareti '
                       'bu maddede geçen notlar. dipnotlar_belirsiz: aynı sayfadaki başka bir maddeyle ilgili '
                       'olabilecek notlar. kaynak_hukum aynı yapıdadır.',
        'yollama_var': 'Genel yollama hükmü (ör. "atıflar ... yapılmış sayılır") tespit edildi mi.',
        'yollama': 'Yollama hükmü ve alıntısı (dil modeli okuması; alıntı külliyatta kodla aranmıştır).',
        'yollama_taramasi': 'Yollamasız kayıtlarda kaldıran düzenlemelerin taranması (results/yollama_taramasi.json).',
        'alinti_atif': 'Atıf cümlesi (külliyatta birebir bulunduğu kodla denetlenmiştir).',
        'alinti_mulga': 'Hedefin mülga olduğunu gösteren metin.',
        'mulga_eden': 'Kaldıran düzenleme ve madde (ör. 6495/102).',
        'yz_okumasi': 'Dil modeli ajanının kararı ve gerekçesi. İnsan incelemesi DEĞİLDİR.',
        'insan_dogrulama': 'İnsan inceleme durumu; inceleme/kayitlar.jsonl yoksa "incelenmedi".',
        'teoremler': 'Kayda bağlı Lean teoremleri: ad, dosya, satır, önerme, GitHub bağlantısı.',
        'zaman_cizelgesi': 'Kanun künyelerinden ve mülga notlarından çıkarılan tarihler; kaynağı her olayda yazılıdır.',
        'aym': 'Anayasa Mahkemesi iptal okuması (results/aym_iptal_okuma.json).',
        'oncelik': 'İnceleme önceliği: hat öncesi bulgularda proje değeri; taramada bulgu denetimi dosyasından.',
        'alan': 'Kaynak kanunun otomatik hukuk alanı (kural tabanlı; hukuki sınıflandırma değil).',
        'kenar': '[kaynak, hedef, atıf sayısı, sorunlu kayıt sayısı]; atıflar scripts/scan.py ile çıkarılmıştır.',
        'denetim': 'Bulgu denetimi (results/denetim/bulgu_denetimi.json) kaydı; dosya yoksa null.',
    }


if __name__ == '__main__':
    main()
