#!/usr/bin/env python3
"""Yönetmelik envanteri, eksikler ve mükerrer kayıtlar üreticisi.

Üç yönetmelik grubunu (KKY, CB_YONETMELIK, YONETMELIK) tarar:
- Her belge için kalıcı ve benzersiz kimlik üretir:
  KKY -> kky-<mevzuat_id>, CB_YONETMELIK -> cby-<mevzuat_id>, YONETMELIK -> bky-<mevzuat_id>
  (mevzuat_id boşsa <onek>-n<no>-t<tertip>).
- MevzuatNo değerini yalnızca `mevzuat_gov_no` alanında tutar (resmî yönetmelik numarası değildir).
- Mevcut kaynakları (kulliyat_genis/<TUR>/ ve results/kaynak_kaydi/<TUR>.json) okur; yalnızca
  eksik, boş, bakım/404 sayfası veya çakışma nedeniyle atlanmış belgeler için resmî kaynaklardan
  (Bedesten içerik ucu, mevzuat.gov.tr PDF/DOC ekleri) tamamlama dener.
- Çakışan (tur, mevzuat_gov_no, tertip), aynı (rg_tarih, rg_sayi, ad) ve aynı sha256_metin
  kayıtlarını tespit eder; özellikle KKY:40746_5 (mevzuat_id 223577 ve 223751) çakışmasını
  ayrıntılı inceler.
- Her yönetmelik için düzenleyen/yürütmekle görevli kurum adını, yürürlük durumunu ve
  genis_tarama.ayristir uyumlu madde sayısını çıkarır.

Çıktılar:
- results/yonetmelik/envanter.json
- results/yonetmelik/eksikler_ve_cakismalar.json

Not: Üniversite yönetmelikleri bu aşamaya dahil değildir (ikinci aşama).
"""
import argparse
import base64
import datetime as dt
import hashlib
import html
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from collections import Counter, defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import genis_tarama  # noqa: E402

GENIS = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))
KAYIT = os.path.join(ROOT, 'results', 'kaynak_kaydi')
CIKTI = os.path.join(ROOT, 'results', 'yonetmelik')

ICERIK_UCU = 'https://bedesten.adalet.gov.tr/mevzuat/getDocumentContent'
IFRAME_UCU = 'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}&MevzuatNo={no}&MevzuatTertip={ter}'
MEVZUAT_METIN_BASE = 'https://www.mevzuat.gov.tr/MevzuatMetin/'

GRUPLAR = [
    ('KKY', 'kky', 7, 'Kurum ve kuruluş yönetmeliği'),
    ('CB_YONETMELIK', 'cby', 21, 'Cumhurbaşkanlığı yönetmeliği'),
    ('YONETMELIK', 'bky', 3, 'Bakanlar Kurulu yönetmeliği'),
]
GRUP_ONEK = {tur: onek for tur, onek, _, _ in GRUPLAR}
GRUP_TUR_ID = {tur: tid for tur, _, tid, _ in GRUPLAR}
GRUP_ACIKLAMA = {tur: acik for tur, _, _, acik in GRUPLAR}

SAYFA_YOK_ISARETLERI = (
    '404 - Sayfa Bulunamad',
    'Sayfada Çalışma Yapılmaktadır',
    'Sayfada Calisma Yapilmaktadir',
)
STUB_ISARETLERI = (
    'metnini görmek için tıklayınız',
    'metnini gormek icin tiklayiniz',
    'Yönetmeliğin metni için tıklayınız',
)

KIMLIK_RE = re.compile(r'^[0-9a-z-]+$')
MADDE_VAR_RE = re.compile(r'(?m)^\s*(?:(?:EK|GEÇİCİ|GEÇICI|MÜKERRER)\s+)?[Mm][Aa][Dd][Dd][Ee]\s+\d+\b')

# Türkçe büyük/küçük harf yardımcıları
TR_LOWER_MAP = str.maketrans('IİÇĞÖŞÜ', 'ıiçğöşü')
TR_UPPER_MAP = str.maketrans('iıçğöşü', 'İIÇĞÖŞÜ')


def simdi():
    return dt.datetime.now(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()


def norm_bosluk(s: str) -> str:
    return re.sub(r'\s+', ' ', s or '').strip()


def tr_lower(s: str) -> str:
    return s.translate(TR_LOWER_MAP).lower()


def tr_title(s: str) -> str:
    """Türkçe kurum adlarını okunaklı başlık biçimine çevirir."""
    kucuk_baglaclar = {'ve', 'ile', 'veya', 'da', 'de', 'için', 'ya'}
    kisaltmalar = {'TBMM', 'TÜBİTAK', 'TSE', 'RTÜK', 'SPK', 'BDDK', 'EPDK', 'BTK', 'KVKK',
                   'TCDD', 'TRT', 'TEİAŞ', 'TEDAŞ', 'BOTAŞ', 'EÜAŞ', 'TPAO', 'TTK', 'TKİ',
                   'MKE', 'DHMİ', 'SGK', 'İŞKUR', 'AFAD', 'YÖK', 'ÖSYM', 'TÜİK', 'MASAK',
                   'TİHEK', 'KİK', 'TCMB', 'TMSF', 'PTT', 'TÜRKAK', 'TÜRKSAT', 'TİKA', 'YTB',
                   'DMO', 'DSİ', 'OGM', 'KGK', 'SEDDK', 'TSK', 'MİT', 'EGM', 'JGK', 'SGK'}
    parcalar = re.split(r'(\s+)', s.strip())
    out = []
    ilk_kelime = True
    for p in parcalar:
        if not p or p.isspace():
            out.append(p)
            continue
        temiz = p.strip('.,;:()')
        if temiz in kisaltmalar:
            out.append(p)
            ilk_kelime = False
            continue
        low = tr_lower(p)
        if not ilk_kelime and low in kucuk_baglaclar:
            out.append(low)
        else:
            # İlk harfi Türkçe büyüt
            out.append(low[0].translate(TR_UPPER_MAP).upper() + low[1:] if low else low)
        ilk_kelime = False
    return ''.join(out)


def kimlik_uret(tur: str, mevzuat_id, no, tertip) -> str:
    onek = GRUP_ONEK[tur]
    mid = str(mevzuat_id).strip() if mevzuat_id not in (None, '') else ''
    if mid:
        temiz_mid = re.sub(r'[^0-9a-z-]+', '-', mid.lower()).strip('-')
        k = f'{onek}-{temiz_mid}'
    else:
        temiz_no = re.sub(r'[^0-9a-z]+', '-', str(no).strip().lower()).strip('-')
        temiz_ter = re.sub(r'[^0-9a-z]+', '-', str(tertip).strip().lower()).strip('-')
        k = f'{onek}-n{temiz_no}-t{temiz_ter}'
    assert KIMLIK_RE.match(k), f'Geçersiz kimlik üretildi: {k}'
    return k


def metne_cevir(raw_html: bytes) -> str:
    t = raw_html.decode('utf-8', 'ignore')
    t = re.sub(r'(?s)<(script|style).*?</\1>', '', t)
    t = re.sub(r'<[^>]+>', ' ', t)
    return html.unescape(t)


def hata_sayfasi_mi(metin: str) -> str | None:
    for isaret in SAYFA_YOK_ISARETLERI:
        if isaret in metin:
            if '404' in isaret:
                return 'sayfa_yok_404'
            return 'bakim_sayfasi'
    return None


def stub_metin_mi(metin: str) -> bool:
    low = tr_lower(metin)
    for isaret in STUB_ISARETLERI:
        if tr_lower(isaret) in low:
            return True
    return False


def gecerli_yonetmelik_metni_mi(metin: str) -> bool:
    if not metin:
        return False
    if hata_sayfasi_mi(metin):
        return False
    if stub_metin_mi(metin):
        return False
    temiz = metin.strip()
    if len(temiz) >= 1500:
        return True
    # Kısa ama gerçek yönetmelikler (ör. Disiplin Amirleri Yönetmelikleri, eski talimatnameler)
    if len(temiz) >= 300 and MADDE_VAR_RE.search(temiz):
        return True
    return False


# ---------------------------------------------------------------- ağ ve tamamlama

def curl_istek(args: list[str], deneme: int = 3, bekle: float = 0.8) -> bytes:
    son = None
    for i in range(deneme):
        r = subprocess.run(['curl', '-sS', '-m', '45', *args], capture_output=True)
        if r.returncode == 0 and r.stdout:
            return r.stdout
        son = r.stderr.decode('utf-8', 'ignore')[:200]
        time.sleep(bekle * (i + 1))
    raise RuntimeError(f'curl başarısız: {son}')


def bedesten_belge_getir(mevzuat_id: str, bekle: float = 0.6):
    """Bedesten getDocumentContent ucundan belgeyi çeker.
    Dönüş: (raw_bytes | None, meta_dict)
    """
    body = json.dumps({'data': {'documentType': 'MEVZUAT', 'id': str(mevzuat_id)}, 'applicationName': 'UyapMevzuat'})
    raw = curl_istek(
        ['-X', 'POST', ICERIK_UCU, '-H', 'Content-Type: application/json',
         '-H', 'AdaletApplicationName: UyapMevzuat', '-d', body],
        bekle=bekle,
    )
    d = json.loads(raw.decode('utf-8'), strict=False)
    data = d.get('data') or {}
    if not data.get('content'):
        return None, {
            'hata': (d.get('metadata') or {}).get('FMTE') or (d.get('metadata') or {}).get('FMC') or 'icerik_bos',
            'metadata': d.get('metadata'),
        }
    icerik = base64.b64decode(data['content'])
    return icerik, {
        'mime': data.get('mimeType'),
        'surum': data.get('version'),
        'bayt_ham': len(icerik),
    }


def pdftotext_cevir(pdf_bytes: bytes) -> str | None:
    if not pdf_bytes.startswith(b'%PDF'):
        return None
    with tempfile.NamedTemporaryFile(suffix='.pdf', delete=False) as tf:
        tf.write(pdf_bytes)
        tmp_path = tf.name
    try:
        r = subprocess.run(['pdftotext', tmp_path, '-'], capture_output=True, timeout=30)
        if r.returncode == 0:
            return r.stdout.decode('utf-8', 'ignore')
        return None
    except Exception:
        return None
    finally:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)


def textutil_doc_cevir(doc_bytes: bytes, ext: str = '.doc') -> str | None:
    if len(doc_bytes) < 256:
        return None
    # HTML 404 sayfası gelmişse çevirme
    if b'<html' in doc_bytes[:500].lower() or b'<!doctype' in doc_bytes[:500].lower():
        return None
    with tempfile.NamedTemporaryFile(suffix=ext, delete=False) as tf:
        tf.write(doc_bytes)
        tmp_path = tf.name
    try:
        r = subprocess.run(['textutil', '-convert', 'txt', '-stdout', tmp_path], capture_output=True, timeout=30)
        if r.returncode == 0:
            return r.stdout.decode('utf-8', 'ignore')
        return None
    except Exception:
        return None
    finally:
        if os.path.exists(tmp_path):
            os.unlink(tmp_path)


def eksik_belge_tamamla(tur: str, tur_id: int, kimlik: str, m: dict, bekle: float = 0.6) -> dict:
    """Eksik/boş/bakım sayfası gelen belgeyi resmî kaynaklardan tamamlamayı dener."""
    denemeler = []
    hedef_goreli = f'{tur}/{kimlik}.txt'
    hedef_tam = os.path.join(GENIS, hedef_goreli)

    raw_html = None
    mid = m.get('mevzuat_id')

    # 1. Bedesten içerik ucu
    if mid:
        try:
            time.sleep(bekle)
            raw_html, meta = bedesten_belge_getir(str(mid), bekle=bekle)
            if raw_html is not None:
                metin = metne_cevir(raw_html)
                if gecerli_yonetmelik_metni_mi(metin):
                    os.makedirs(os.path.dirname(hedef_tam), exist_ok=True)
                    open(hedef_tam, 'w', encoding='utf-8').write(metin)
                    denemeler.append({
                        'kaynak': 'bedesten',
                        'sonuc': 'tamamlandi',
                        'bayt_metin': len(metin.encode('utf-8')),
                        'karakter': len(metin.strip()),
                    })
                    return {
                        'durum': 'tamam',
                        'kaynak': 'bedesten',
                        'dosya': hedef_goreli,
                        'erisim_zamani': simdi(),
                        'denemeler': denemeler,
                    }
                else:
                    denemeler.append({
                        'kaynak': 'bedesten',
                        'sonuc': 'stub_veya_yetersiz',
                        'karakter': len(metin.strip()),
                        'stub': stub_metin_mi(metin),
                        'hata_sayfasi': hata_sayfasi_mi(metin),
                        'onizleme': norm_bosluk(metin)[:180],
                    })
            else:
                denemeler.append({
                    'kaynak': 'bedesten',
                    'sonuc': 'hata',
                    'hata': str(meta.get('hata'))[:220],
                })
        except Exception as e:
            denemeler.append({'kaynak': 'bedesten', 'sonuc': 'hata', 'hata': str(e)[:220]})

    # 2. Bedesten HTML içindeki .doc/.docx/.pdf linklerini dene
    aday_ekler = []
    if raw_html:
        html_str = raw_html.decode('utf-8', 'ignore')
        for href in re.findall(r'href=["\']([^"\']+)["\']', html_str, re.I):
            low_h = href.lower()
            if any(low_h.endswith(ext) for ext in ('.pdf', '.doc', '.docx', '.rtf')):
                if href.startswith('http'):
                    aday_ekler.append(href)
                else:
                    aday_ekler.append(MEVZUAT_METIN_BASE + href.lstrip('/'))

    # 3. Standart mevzuat.gov.tr/MevzuatMetin/<tur_id>.<tertip>.<no>.pdf adresini de adaylara ekle
    std_pdf = f'{MEVZUAT_METIN_BASE}{tur_id}.{m["tertip"]}.{m["no"]}.pdf'
    if std_pdf not in aday_ekler:
        aday_ekler.append(std_pdf)

    for ek_url in aday_ekler:
        try:
            time.sleep(bekle)
            raw_ek = curl_istek(['-L', '-A', 'Mozilla/5.0 (MevzuatLean arastirma)', ek_url], deneme=2, bekle=bekle)
            metin = None
            kaynak_etiket = None
            if ek_url.lower().endswith('.pdf') or raw_ek.startswith(b'%PDF'):
                metin = pdftotext_cevir(raw_ek)
                kaynak_etiket = 'mevzuat.gov.tr_pdf'
            elif ek_url.lower().endswith(('.doc', '.docx', '.rtf')):
                ext = os.path.splitext(ek_url.lower())[1]
                metin = textutil_doc_cevir(raw_ek, ext=ext)
                kaynak_etiket = f'mevzuat.gov.tr_{ext.lstrip(".")}'
            if metin and gecerli_yonetmelik_metni_mi(metin):
                os.makedirs(os.path.dirname(hedef_tam), exist_ok=True)
                open(hedef_tam, 'w', encoding='utf-8').write(metin)
                denemeler.append({
                    'kaynak': kaynak_etiket,
                    'url': ek_url,
                    'sonuc': 'tamamlandi',
                    'bayt_metin': len(metin.encode('utf-8')),
                    'karakter': len(metin.strip()),
                })
                return {
                    'durum': 'tamam',
                    'kaynak': kaynak_etiket,
                    'dosya': hedef_goreli,
                    'erisim_zamani': simdi(),
                    'url_tamamlama': ek_url,
                    'denemeler': denemeler,
                }
            else:
                denemeler.append({
                    'kaynak': kaynak_etiket or 'mevzuat.gov.tr_ek',
                    'url': ek_url,
                    'sonuc': 'bos_veya_taranmis_pdf' if raw_ek.startswith(b'%PDF') else 'erisim_yok_veya_gecersiz',
                    'bayt_ham': len(raw_ek),
                    'karakter': len(metin.strip()) if metin else 0,
                })
        except Exception as e:
            denemeler.append({'kaynak': 'mevzuat.gov.tr_ek', 'url': ek_url, 'sonuc': 'hata', 'hata': str(e)[:200]})

    # 4. mevzuat.gov.tr iframe tekrar dene (özellikle eski bakım sayfası düzelmiş olabilir)
    iframe_url = IFRAME_UCU.format(tur=tur_id, no=m['no'], ter=m['tertip'])
    try:
        time.sleep(bekle)
        raw_if = curl_istek(['-L', '-A', 'Mozilla/5.0 (MevzuatLean arastirma)', iframe_url], deneme=2, bekle=bekle)
        metin_if = metne_cevir(raw_if)
        if gecerli_yonetmelik_metni_mi(metin_if):
            os.makedirs(os.path.dirname(hedef_tam), exist_ok=True)
            open(hedef_tam, 'w', encoding='utf-8').write(metin_if)
            denemeler.append({
                'kaynak': 'mevzuat.gov.tr',
                'url': iframe_url,
                'sonuc': 'tamamlandi',
                'bayt_metin': len(metin_if.encode('utf-8')),
                'karakter': len(metin_if.strip()),
            })
            return {
                'durum': 'tamam',
                'kaynak': 'mevzuat.gov.tr',
                'dosya': hedef_goreli,
                'erisim_zamani': simdi(),
                'denemeler': denemeler,
            }
        else:
            denemeler.append({
                'kaynak': 'mevzuat.gov.tr',
                'url': iframe_url,
                'sonuc': hata_sayfasi_mi(metin_if) or ('stub' if stub_metin_mi(metin_if) else 'yetersiz'),
                'karakter': len(metin_if.strip()),
            })
    except Exception as e:
        denemeler.append({'kaynak': 'mevzuat.gov.tr', 'url': iframe_url, 'sonuc': 'hata', 'hata': str(e)[:200]})

    # Tamamlanamadı
    son_durum = 'bos'
    if all(d.get('sonuc') == 'hata' for d in denemeler):
        son_durum = 'eksik'
    elif any(d.get('sonuc') in ('bos_veya_taranmis_pdf', 'stub_veya_yetersiz', 'stub') for d in denemeler):
        son_durum = 'eksik'
    return {
        'durum': son_durum,
        'kaynak': None,
        'dosya': None,
        'erisim_zamani': simdi(),
        'denemeler': denemeler,
    }


# ---------------------------------------------------------------- kurum adı çıkarımı

KURUM_SON_EKLERI = (
    r'Bakanlığı', r'Başkanlığı', r'Kurumu', r'Genel Müdürlüğü', r'Müsteşarlığı',
    r'Kurulu', r'Ajansı', r'Enstitüsü', r'İdaresi', r'Merkez Bankası', r'Bankası',
    r'Komutanlığı', r'Üniversitesi', r'Birliği', r'Odası', r'Vakfı', r'Teşkilatı',
    r'İşletmesi', r'Ortaklığı', r'Şirketi', r'Müdürlüğü', r'Dairesi', r'Akademisi',
)

UST_SATIR_RE = re.compile(
    r'(?m)^\s*([A-ZÇĞİÖŞÜa-zçğıöşü0-9,\s/\-]{4,140}?(?:'
    r'Bakanlığından|BAKANLIĞINDAN|Başkanlığından|BAŞKANLIĞINDAN|'
    r'Kurumundan|KURUMUNDAN|Genel\s+Müdürlüğünden|GENEL\s+MÜDÜRLÜĞÜNDEN|'
    r'Müsteşarlığından|MÜSTEŞARLIĞINDAN|Kurulundan|KURULUNDAN|'
    r'Bankasından|BANKASINDAN|Ajansından|AJANSINDAN|İdaresinden|İDARESİNDEN|'
    r'Birliğinden|BİRLİĞİNDEN|Enstitüsünden|ENSTİTÜSÜNDEN|Müdürlüğünden|MÜDÜRLÜĞÜNDEN'
    r'))\s*:'
)

YURUTME_RE = re.compile(
    r'[Bb]u\s+(?:[Yy]önetmeli(?:k|ğin)\s+hükümlerini|[Yy]önetmeliği|[Uu]sul\s+ve\s+[Ee]saslar(?:ı|\s+hükümlerini)|'
    r'[Ee]saslar(?:ı|\s+hükümlerini)|[Tt]alimatname(?:yi|\s+hükümlerini))\s+'
    r'([^\.\n;]{3,180}?)\s+(?:yürütür|tarafından\s+yürütülür|müştereken\s+yürütür|birlikte\s+yürütür)',
    re.S,
)

BASLIK_KURUM_RE = re.compile(
    r'^([A-ZÇĞİÖŞÜ0-9,\s/\-]{3,130}?(?:'
    r'BAKANLIĞI|BAŞKANLIĞI|KURUMU|GENEL\s+MÜDÜRLÜĞÜ|MÜSTEŞARLIĞI|'
    r'KURULU|AJANSI|ENSTİTÜSÜ|İDARESİ|MERKEZ\s+BANKASI|BANKASI|'
    r'KOMUTANLIĞI|ÜNİVERSİTESİ|BİRLİĞİ|TEŞKİLATI|İŞLETMESİ|AKADEMİSİ'
    r'))(?:\s|$)'
)


def _kurum_temizle(ham: str) -> str | None:
    if not ham:
        return None
    s = norm_bosluk(ham)
    # Baştaki "T.C." / "Türkiye Cumhuriyeti" gibi fazlalıkları sadece gereksizse koru; tire/nokta temizle
    s = re.sub(r'^[\-\–\—\:\.\s]+', '', s)
    s = re.sub(r'[\-\–\—\:\.\s]+$', '', s)
    # Yürütme maddesi kaynaklı "tarafından" / "müştereken" artıkları
    s = re.sub(r'\s+(?:tarafından|müştereken|birlikte)$', '', s, flags=re.I)
    # "BAKANLIĞINDAN" -> "BAKANLIĞI" vb. ayrılma hali eklerini kaldır
    ayrilma_donusum = [
        (r'Bakanlığından$', 'Bakanlığı'),
        (r'Başkanlığından$', 'Başkanlığı'),
        (r'Kurumundan$', 'Kurumu'),
        (r'Genel\s+Müdürlüğünden$', 'Genel Müdürlüğü'),
        (r'Müsteşarlığından$', 'Müsteşarlığı'),
        (r'Kurulundan$', 'Kurulu'),
        (r'Bankasından$', 'Bankası'),
        (r'Ajansından$', 'Ajansı'),
        (r'İdaresinden$', 'İdaresi'),
        (r'Birliğinden$', 'Birliği'),
        (r'Enstitüsünden$', 'Enstitüsü'),
        (r'Müdürlüğünden$', 'Müdürlüğü'),
    ]
    for pat, rep in ayrilma_donusum:
        s = re.sub(pat, rep, s, flags=re.I)

    # Kişi/makam unvanını kurum adına normalize et (yürütme maddesinden geldiyse)
    # Örn: "Sağlık Bakanı" -> "Sağlık Bakanlığı", "Kamu İhale Kurumu Başkanı" -> "Kamu İhale Kurumu"
    low = tr_lower(s)
    if low in ('cumhurbaşkanı', 'türkiye cumhuriyeti cumhurbaşkanı'):
        return 'Cumhurbaşkanlığı'
    if low == 'bakanlar kurulu':
        return 'Bakanlar Kurulu'
    if low == 'başbakan':
        return 'Başbakanlık'
    if low.endswith(' bakanı') and not low.endswith('devlet bakanı'):
        s = re.sub(r'[Bb]akanı$', 'Bakanlığı', s)
    elif re.search(r'(?:kurumu|ajansı|enstitüsü|idaresi|birliği|odası|bankası)\s+başkanı$', low):
        s = re.sub(r'\s+[Bb]aşkanı$', '', s)
    elif low.endswith(' başkanı') and 'meclis' not in low and 'tbmm' not in low and 'mahkeme' not in low:
        s = re.sub(r'[Bb]aşkanı$', 'Başkanlığı', s)
    elif low.endswith(' genel müdürü'):
        s = re.sub(r'[Gg]enel\s+[Mm]üdürü$', 'Genel Müdürlüğü', s)
    elif low.endswith(' müsteşarı'):
        s = re.sub(r'[Mm]üsteşarı$', 'Müsteşarlığı', s)

    # Tek başına belirsiz organ/unvan adlarını reddet (başlıktan gerçek kurum adı çıkarılabilsin)
    belirsiz_unvanlar = {
        'başkan', 'bakan', 'genel müdür', 'müsteşar', 'müdür', 'kurul', 'yönetim kurulu',
        'vali', 'rektör', 'başkanlık', 'genel müdürlük', 'bakanlık', 'kurum', 'idare',
        'komisyon', 'encümen', 'meclis', 'genel kurul', 'mütevelli heyeti', 'ilgili bakan',
        'ilgili bakanlık', 'yetkili makam', 'kurum başkanı', 'kurul başkanı',
    }
    if tr_lower(s) in belirsiz_unvanlar:
        return None

    # Çok uzun, çok kısa veya açıkça kurum adı olmayan ifadeleri ele
    if len(s) < 4 or len(s) > 130:
        return None
    if re.search(r'\b(madde|fıkra|bent|kanun|yönetmelik|hüküm|tarihli|sayılı|resmî\s+gazete)\b', tr_lower(s)):
        return None
    if re.search(r'\d{3,}', s):
        return None

    # Eğer tamamı büyük harfse başlık biçimine çevir
    if s == s.upper():
        s = tr_title(s)
    # Çift boşluk temizle
    s = norm_bosluk(s)
    return s if len(s) >= 4 else None


def kurum_cikar(ad: str, metin: str | None, tur: str) -> tuple[str | None, str | None]:
    """(kurum_adi, kaynak) döndürür. Kaynak: ust_satir | yurutme_maddesi | baslik | None."""
    # 1. Üst kurum satırı (ilk 1200 karakter içinde "... Bakanlığından:")
    if metin:
        bas = metin[:1200]
        m = UST_SATIR_RE.search(bas)
        if m:
            k = _kurum_temizle(m.group(1))
            if k:
                return k, 'ust_satir'

    # 2. Yürütme maddesi (metnin son 4000 karakterinde aramak daha isabetli)
    if metin:
        son = metin[-4000:] if len(metin) > 4000 else metin
        eslesmeler = list(YURUTME_RE.finditer(son))
        if eslesmeler:
            aday = eslesmeler[-1].group(1)
            # Birden fazla bakanlık ortak yürütüyorsa virgül/ve ile ayrılmış olabilir; çok uzunsa ilkini değil temiz halini al
            k = _kurum_temizle(aday)
            if k:
                return k, 'yurutme_maddesi'

    # 3. Yönetmelik başlığından
    ad_temiz = norm_bosluk(ad)
    ad_buyuk = ad_temiz.translate(TR_UPPER_MAP).upper()
    m = BASLIK_KURUM_RE.match(ad_buyuk)
    if m:
        k = _kurum_temizle(m.group(1))
        if k:
            return k, 'baslik'

    # 4. CB_YONETMELIK / YONETMELIK için metin başlığında "Cumhurbaşkanı Kararının Tarihi" / "Bakanlar Kurulu Kararının Tarihi"
    if metin:
        bas = metin[:800]
        if tur == 'CB_YONETMELIK' and re.search(r'Cumhurbaşkanı\s+Kararının\s+Tarihi', bas, re.I):
            return 'Cumhurbaşkanlığı', 'ust_satir'
        if tur == 'YONETMELIK' and re.search(r'Bakanlar\s+Kurulu\s+Kararının\s+Tarihi', bas, re.I):
            return 'Bakanlar Kurulu', 'ust_satir'

    return None, None


def yururluk_durumu_belirle(metin: str | None, metin_durumu: str) -> str:
    if metin_durumu != 'tamam' or not metin:
        return 'bilinmiyor'
    bas = norm_bosluk(metin[:1000])
    # Bütünüyle mülga olduğuna dair açık resmî şerh kontrolü
    if re.search(r'\(\s*Mülga\s+Yönetmelik\s*\)', bas, re.I):
        return 'mulga'
    return 'yururlukte'


# ---------------------------------------------------------------- ana envanter akışı

def tamamlama_onbellegi_yukle() -> dict:
    yol = os.path.join(GENIS, '_yonetmelik_tamamlama_kaydi.json')
    if os.path.exists(yol):
        return json.load(open(yol, encoding='utf-8'))
    return {}


def tamamlama_onbellegi_yaz(kayit: dict):
    yol = os.path.join(GENIS, '_yonetmelik_tamamlama_kaydi.json')
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    json.dump(kayit, open(yol, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)


def kky_40746_incele(agsiz: bool, onbellek: dict, bekle: float) -> dict:
    """KKY:40746_5 (mevzuat_id 223577 ve 223751) çakışmasını ayrıntılı inceler."""
    anahtar = '_inceleme_kky_40746_5'
    if agsiz and anahtar in onbellek:
        return onbellek[anahtar]

    yerel_yol = os.path.join(GENIS, 'KKY', '40746_5.txt')
    yerel_metin = open(yerel_yol, encoding='utf-8', errors='ignore').read() if os.path.exists(yerel_yol) else ''
    yerel_norm = norm_bosluk(yerel_metin)

    sonuc = {
        'tur': 'KKY',
        'mevzuat_gov_no': '40746',
        'tertip': 5,
        'ad': 'İL AFET VE ACİL DURUM UZMANLIĞI YÖNETMELİĞİ',
        'rg_tarih': '2024-04-03T00:00:00',
        'rg_sayi': '32509',
        'kaynak_indir_davranisi': (
            'scripts/kaynak_indir.py kayıt sözlüğünde (no, str(tertip)) anahtarını kullanır. '
            'kulliyat_genis/KKY/_liste.json içinde ("40746", "5") anahtarına sahip iki ayrı mevzuat_id '
            '(223577 ve 223751) bulunduğundan, ilk kayıt (223577) mevzuat.gov.tr iframe üzerinden '
            'KKY/40746_5.txt dosyasına indirilmiş, ikinci kayıt (223751) aynı anahtarda durum="tamam" '
            've guncelleme_tarihi=None gördüğü için atlanmıştır. Bu yüzden results/kaynak_kaydi/KKY.json '
            '4048 yerine 4047 kayıt içerir.'
        ),
        'yerel_dosya': 'KKY/40746_5.txt' if os.path.exists(yerel_yol) else None,
        'yerel_bayt': len(yerel_metin.encode('utf-8')) if yerel_metin else 0,
        'yerel_sha256': sha256_bytes(yerel_metin.encode('utf-8')) if yerel_metin else None,
        'bedesten_karsilastirma': {},
    }

    if not agsiz:
        for mid in ('223577', '223751'):
            time.sleep(bekle)
            try:
                raw, meta = bedesten_belge_getir(mid, bekle=bekle)
                if raw is not None:
                    metin = metne_cevir(raw)
                    norm = norm_bosluk(metin)
                    sonuc['bedesten_karsilastirma'][mid] = {
                        'durum': 'tamam',
                        'mime': meta.get('mime'),
                        'surum': meta.get('surum'),
                        'bayt_html': len(raw),
                        'bayt_metin': len(metin.encode('utf-8')),
                        'sha256_metin': sha256_bytes(metin.encode('utf-8')),
                        'norm_karakter': len(norm),
                        'yerel_40746_5_ile_norm_esit': (norm == yerel_norm) if yerel_norm else None,
                    }
                    # İkinci kaydın (223751) kendi dosyası yoksa kaydet
                    if mid == '223751':
                        yeni_yol = os.path.join(GENIS, 'KKY', 'kky-223751.txt')
                        os.makedirs(os.path.dirname(yeni_yol), exist_ok=True)
                        open(yeni_yol, 'w', encoding='utf-8').write(metin)
                        sonuc['bedesten_karsilastirma'][mid]['kaydedilen_dosya'] = 'KKY/kky-223751.txt'
                else:
                    sonuc['bedesten_karsilastirma'][mid] = {
                        'durum': 'hata',
                        'hata': str(meta.get('hata'))[:260],
                    }
            except Exception as e:
                sonuc['bedesten_karsilastirma'][mid] = {'durum': 'hata', 'hata': str(e)[:260]}

        # Özet yargı
        k223577 = sonuc['bedesten_karsilastirma'].get('223577', {})
        k223751 = sonuc['bedesten_karsilastirma'].get('223751', {})
        if k223577.get('durum') == 'hata' and k223751.get('durum') == 'tamam':
            esit_str = 'birebir aynıdır' if k223751.get('yerel_40746_5_ile_norm_esit') else 'farklıdır'
            sonuc['ozet_sonuc'] = (
                'Bedesten arama dizininde aynı yönetmelik için iki kayıt (223577 ve 223751) yer almaktadır. '
                'Bedesten getDocumentContent ucunda 223577 kimliği null/hata döndürmekte, aktif HTML metni '
                '223751 kimliği altında dönmektedir. 223751 metni ile mevzuat.gov.tr iframe üzerinden indirilen '
                f'KKY/40746_5.txt metni boşluk normalize edildiğinde {esit_str}. Envanterde iki kayıt da '
                'kendi benzersiz kimliğiyle (kky-223577 ve kky-223751) ayrı ayrı izlenmektedir.'
            )
        onbellek[anahtar] = sonuc
        tamamlama_onbellegi_yaz(onbellek)

    return sonuc


def envanter_olustur(agsiz: bool = False, bekle: float = 0.6):
    onbellek = tamamlama_onbellegi_yukle()
    belgeler = []
    eksik_kayitlari = []
    tamamlanan_kayitlar = []

    # KKY:40746_5 özel incelemesi
    kky_40746_rapor = kky_40746_incele(agsiz=agsiz, onbellek=onbellek, bekle=bekle)

    gorulen_kimlikler = set()
    grup_listede = {}

    for tur, onek, tur_id, aciklama in GRUPLAR:
        liste_yol = os.path.join(GENIS, tur, '_liste.json')
        kayit_yol = os.path.join(KAYIT, f'{tur}.json')

        liste_veri = json.load(open(liste_yol, encoding='utf-8'))
        kayit_veri = json.load(open(kayit_yol, encoding='utf-8'))
        grup_listede[tur] = len(liste_veri['liste'])

        # Mevcut kaynak_kaydi indeksleri: önce mevzuat_id ile, yoksa (no, tertip) ile eşleştir
        kayit_by_mid = {}
        kayit_by_nt = {}
        for r in kayit_veri['belgeler']:
            if r.get('mevzuat_id'):
                kayit_by_mid[str(r['mevzuat_id'])] = r
            kayit_by_nt[(str(r['no']), str(r['tertip']))] = r

        for m in liste_veri['liste']:
            mid = str(m['mevzuat_id']) if m.get('mevzuat_id') not in (None, '') else None
            no = str(m['no'])
            tertip = m.get('tertip')
            ad = norm_bosluk(m.get('ad', ''))
            kimlik = kimlik_uret(tur, mid, no, tertip)

            # %100 benzersizlik garantisi
            if kimlik in gorulen_kimlikler:
                raise RuntimeError(f'Yinelenen kimlik tespit edildi: {kimlik}')
            gorulen_kimlikler.add(kimlik)

            url = IFRAME_UCU.format(tur=tur_id, no=no, ter=tertip)

            # Kayıt eşleştirmesi: mevzuat_id eşleşmesini tercih et (KKY:40746_5 çakışmasını ayırmak için)
            eski = kayit_by_mid.get(mid) if mid else None
            if eski is None and mid != '223751':
                eski = kayit_by_nt.get((no, str(tertip)))

            dosya = None
            kaynak = None
            erisim_zamani = (eski or {}).get('erisim_zamani') or liste_veri.get('erisim_zamani')
            metin = None
            metin_durumu = 'eksik'
            ilk_sorun = None

            # 1) Daha önce bu betikçe tamamlanmış <kimlik>.txt dosyası var mı?
            tamamlama_dosya = f'{tur}/{kimlik}.txt'
            tamamlama_tam = os.path.join(GENIS, tamamlama_dosya)
            metin_bytes = None
            if os.path.exists(tamamlama_tam):
                ham_b = open(tamamlama_tam, 'rb').read()
                t_aday = ham_b.decode('utf-8', 'ignore')
                if gecerli_yonetmelik_metni_mi(t_aday):
                    metin = t_aday
                    metin_bytes = ham_b
                    dosya = tamamlama_dosya
                    metin_durumu = 'tamam'
                    onb = onbellek.get(kimlik) or {}
                    kaynak = onb.get('kaynak') or ('bedesten' if kimlik == 'kky-223751' else 'bedesten')
                    erisim_zamani = onb.get('erisim_zamani') or erisim_zamani
                    if onb.get('ilk_sorun'):
                        tamamlanan_kayitlar.append({
                            'kimlik': kimlik,
                            'tur': tur,
                            'mevzuat_id': mid,
                            'mevzuat_gov_no': no,
                            'tertip': tertip,
                            'ad': ad,
                            'ilk_sorun': onb.get('ilk_sorun'),
                            'yeni_kaynak': kaynak,
                            'dosya': dosya,
                            'bayt_metin': len(metin_bytes),
                            'erisim_zamani': erisim_zamani,
                        })

            # 2) Mevcut kaynak_kaydi dosyasını kontrol et
            if metin is None and eski and eski.get('durum') == 'tamam' and eski.get('dosya'):
                mevcut_tam = os.path.join(GENIS, eski['dosya'])
                if os.path.exists(mevcut_tam):
                    ham_b = open(mevcut_tam, 'rb').read()
                    t_aday = ham_b.decode('utf-8', 'ignore')
                    hata_turu = hata_sayfasi_mi(t_aday)
                    if hata_turu:
                        ilk_sorun = hata_turu
                    elif stub_metin_mi(t_aday):
                        ilk_sorun = 'stub_sayfa'
                    else:
                        metin = t_aday
                        metin_bytes = ham_b
                        dosya = eski['dosya']
                        metin_durumu = 'tamam'
                        kaynak = eski.get('kaynak') or 'mevzuat.gov.tr'
                        erisim_zamani = eski.get('erisim_zamani') or erisim_zamani
                else:
                    ilk_sorun = 'dosya_eksik'
            elif metin is None:
                if eski is None:
                    ilk_sorun = 'kayitta_atlanmis'
                else:
                    ilk_sorun = eski.get('durum') or 'eksik'

            # 3) Metin hâlâ yoksa ve ağa izin varsa (veya önbellekte sonuç varsa) tamamlamayı dene
            tamamlama_bilgi = None
            if metin is None:
                if not agsiz:
                    print(f'[tamamlama] {kimlik} ({tur} {no}_{tertip}, sorun={ilk_sorun}): {ad[:50]}', flush=True)
                    tamamlama_bilgi = eksik_belge_tamamla(tur, tur_id, kimlik, m, bekle=bekle)
                    tamamlama_bilgi['ilk_sorun'] = ilk_sorun
                    onbellek[kimlik] = tamamlama_bilgi
                    tamamlama_onbellegi_yaz(onbellek)
                elif kimlik in onbellek:
                    tamamlama_bilgi = onbellek[kimlik]

                if tamamlama_bilgi and tamamlama_bilgi.get('durum') == 'tamam' and tamamlama_bilgi.get('dosya'):
                    yol_t = os.path.join(GENIS, tamamlama_bilgi['dosya'])
                    if os.path.exists(yol_t):
                        ham_b = open(yol_t, 'rb').read()
                        metin = ham_b.decode('utf-8', 'ignore')
                        metin_bytes = ham_b
                        dosya = tamamlama_bilgi['dosya']
                        kaynak = tamamlama_bilgi.get('kaynak')
                        erisim_zamani = tamamlama_bilgi.get('erisim_zamani') or erisim_zamani
                        metin_durumu = 'tamam'
                        tamamlanan_kayitlar.append({
                            'kimlik': kimlik,
                            'tur': tur,
                            'mevzuat_id': mid,
                            'mevzuat_gov_no': no,
                            'tertip': tertip,
                            'ad': ad,
                            'ilk_sorun': ilk_sorun,
                            'yeni_kaynak': kaynak,
                            'dosya': dosya,
                            'bayt_metin': len(metin_bytes),
                            'erisim_zamani': erisim_zamani,
                        })
                else:
                    metin_durumu = (tamamlama_bilgi or {}).get('durum') or ('bos' if ilk_sorun == 'bos' else 'eksik')
                    if metin_durumu not in ('eksik', 'bos'):
                        metin_durumu = 'eksik'
                    eksik_kayitlari.append({
                        'kimlik': kimlik,
                        'tur': tur,
                        'mevzuat_id': mid,
                        'mevzuat_gov_no': no,
                        'tertip': tertip,
                        'ad': ad,
                        'rg_tarih': m.get('rg_tarih'),
                        'rg_sayi': m.get('rg_sayi'),
                        'url': url,
                        'ilk_sorun': ilk_sorun,
                        'metin_durumu': metin_durumu,
                        'erisim_zamani': (tamamlama_bilgi or {}).get('erisim_zamani') or erisim_zamani,
                        'denemeler': (tamamlama_bilgi or {}).get('denemeler', []),
                    })

            # Madde ayrıştırma, sha256, kurum adı ve yürürlük durumu
            if metin is not None and metin_durumu == 'tamam':
                ham_b = metin_bytes if metin_bytes is not None else metin.encode('utf-8')
                sha_m = sha256_bytes(ham_b)
                bayt_m = len(ham_b)
                maddeler, yontem = genis_tarama.ayristir(metin)
                madde_sayisi = len(maddeler)
            else:
                sha_m = None
                bayt_m = 0
                yontem = None
                madde_sayisi = None

            kurum, kurum_kaynagi = kurum_cikar(ad, metin, tur)
            yururluk = yururluk_durumu_belirle(metin, metin_durumu)

            belgeler.append({
                'kimlik': kimlik,
                'tur': tur,
                'tur_id': tur_id,
                'mevzuat_id': mid,
                'mevzuat_gov_no': no,
                'tertip': tertip,
                'ad': ad,
                'kurum': kurum,
                'kurum_kaynagi': kurum_kaynagi,
                'yururluk_durumu': yururluk,
                'rg_tarih': m.get('rg_tarih'),
                'rg_sayi': m.get('rg_sayi'),
                'guncelleme_tarihi': m.get('guncelleme_tarihi'),
                'erisim_zamani': erisim_zamani,
                'url': url,
                'kaynak': kaynak,
                'metin_durumu': metin_durumu,
                'dosya': dosya,
                'sha256_metin': sha_m,
                'bayt_metin': bayt_m,
                'madde_sayisi': madde_sayisi,
                'ayristirma_yontemi': yontem,
                'cakisma_bayraklari': [],
            })

    # ---------------------------------------------------------------- çakışma ve mükerrer tespiti
    by_no_tertip = defaultdict(list)
    by_rg_ad = defaultdict(list)
    by_sha = defaultdict(list)

    for b in belgeler:
        by_no_tertip[(b['tur'], b['mevzuat_gov_no'], str(b['tertip']))].append(b)
        if b.get('rg_tarih') and b.get('rg_sayi') and b.get('ad'):
            by_rg_ad[(b['rg_tarih'], str(b['rg_sayi']), tr_lower(b['ad']))].append(b)
        if b['metin_durumu'] == 'tamam' and b.get('sha256_metin'):
            by_sha[b['sha256_metin']].append(b)

    cakisan_no_tertip_list = []
    for (tur, no, ter), items in sorted(by_no_tertip.items()):
        if len(items) > 1:
            for it in items:
                it['cakisma_bayraklari'].append('no_tertip_cakismasi')
            kayit_c = {
                'tur': tur,
                'mevzuat_gov_no': no,
                'tertip': items[0]['tertip'],
                'kayit_sayisi': len(items),
                'kayitlar': [
                    {
                        'kimlik': it['kimlik'],
                        'mevzuat_id': it['mevzuat_id'],
                        'ad': it['ad'],
                        'rg_tarih': it['rg_tarih'],
                        'rg_sayi': it['rg_sayi'],
                        'metin_durumu': it['metin_durumu'],
                        'dosya': it['dosya'],
                        'kaynak': it['kaynak'],
                        'sha256_metin': it['sha256_metin'],
                    }
                    for it in items
                ],
            }
            if tur == 'KKY' and no == '40746' and str(ter) == '5':
                kayit_c['ayrintili_inceleme'] = kky_40746_rapor
            cakisan_no_tertip_list.append(kayit_c)

    cakisan_rg_ad_list = []
    for (rg_t, rg_s, _ad_low), items in sorted(by_rg_ad.items()):
        if len(items) > 1:
            for it in items:
                it['cakisma_bayraklari'].append('rg_ad_cakismasi')
            cakisan_rg_ad_list.append({
                'rg_tarih': rg_t,
                'rg_sayi': rg_s,
                'ad': items[0]['ad'],
                'kayit_sayisi': len(items),
                'gruplar': sorted({it['tur'] for it in items}),
                'kayitlar': [
                    {
                        'kimlik': it['kimlik'],
                        'tur': it['tur'],
                        'mevzuat_id': it['mevzuat_id'],
                        'mevzuat_gov_no': it['mevzuat_gov_no'],
                        'tertip': it['tertip'],
                        'metin_durumu': it['metin_durumu'],
                        'dosya': it['dosya'],
                        'sha256_metin': it['sha256_metin'],
                    }
                    for it in items
                ],
            })

    mukerrer_metinler_list = []
    for sha_m, items in sorted(by_sha.items(), key=lambda x: -len(x[1])):
        if len(items) > 1:
            for it in items:
                it['cakisma_bayraklari'].append('mukerrer_icerik')
            mukerrer_metinler_list.append({
                'sha256_metin': sha_m,
                'bayt_metin': items[0]['bayt_metin'],
                'kayit_sayisi': len(items),
                'kayitlar': [
                    {
                        'kimlik': it['kimlik'],
                        'tur': it['tur'],
                        'mevzuat_id': it['mevzuat_id'],
                        'mevzuat_gov_no': it['mevzuat_gov_no'],
                        'tertip': it['tertip'],
                        'ad': it['ad'],
                        'rg_tarih': it['rg_tarih'],
                        'rg_sayi': it['rg_sayi'],
                        'dosya': it['dosya'],
                    }
                    for it in items
                ],
            })

    # ---------------------------------------------------------------- özet ve kurum dağılımı
    grup_ozet = {}
    for tur, _, _, aciklama in GRUPLAR:
        gb = [b for b in belgeler if b['tur'] == tur]
        grup_ozet[tur] = {
            'aciklama': aciklama,
            'listede': grup_listede[tur],
            'benzersiz_kimlik': len({b['kimlik'] for b in gb}),
            'metin_erisim': sum(1 for b in gb if b['metin_durumu'] == 'tamam'),
            'eksik': sum(1 for b in gb if b['metin_durumu'] != 'tamam'),
            'ayristirilan': sum(1 for b in gb if b['ayristirma_yontemi'] is not None),
            'cakisan_no_tertip': sum(1 for b in gb if 'no_tertip_cakismasi' in b['cakisma_bayraklari']),
            'mukerrer_icerik': sum(1 for b in gb if 'mukerrer_icerik' in b['cakisma_bayraklari']),
            'kurum_tespit_edilen': sum(1 for b in gb if b['kurum'] is not None),
        }

    toplam_ozet = {
        'listede': sum(v['listede'] for v in grup_ozet.values()),
        'benzersiz_kimlik': len({b['kimlik'] for b in belgeler}),
        'metin_erisim': sum(v['metin_erisim'] for v in grup_ozet.values()),
        'eksik': sum(v['eksik'] for v in grup_ozet.values()),
        'ayristirilan': sum(v['ayristirilan'] for v in grup_ozet.values()),
        'cakisan_no_tertip': sum(v['cakisan_no_tertip'] for v in grup_ozet.values()),
        'mukerrer_icerik': sum(v['mukerrer_icerik'] for v in grup_ozet.values()),
        'kurum_tespit_edilen': sum(v['kurum_tespit_edilen'] for v in grup_ozet.values()),
    }

    kurum_sayac = Counter(b['kurum'] for b in belgeler if b['kurum'])
    kurumlar = [{'kurum': k, 'sayi': v} for k, v in kurum_sayac.most_common()]

    zaman = simdi()
    envanter = {
        'uretim_zamani': zaman,
        'not_': (
            'Bu envanter üç yönetmelik grubunu (KKY, CB_YONETMELIK, YONETMELIK) kapsar. '
            'Üniversite yönetmelikleri bu aşamaya dahil değildir (ikinci aşama olarak planlanmıştır). '
            'Belge kayıtlarındaki `mevzuat_gov_no` alanı mevzuat.gov.tr ve Bedesten sistemindeki dahili '
            'MevzuatNo değeridir; resmî yönetmelik numarası değildir. Kalıcı ve benzersiz belge kimliği '
            '`kimlik` alanında (<onek>-<mevzuat_id>) tutulur. Eksik veya boş belgeler hiçbir denetimde '
            'sıfır/sorunsuz veya mülga sayılmaz.'
        ),
        'ozet': {
            'toplam': toplam_ozet,
            'gruplar': grup_ozet,
        },
        'kurumlar': kurumlar,
        'belgeler': belgeler,
    }

    eksikler_ve_cakismalar = {
        'uretim_zamani': zaman,
        'not_': (
            'Eksik/boş kalan belgeler, bu çalıştırmada tamamlanan eksikler, (tur, mevzuat_gov_no, tertip) '
            'çakışmaları, aynı (rg_tarih, rg_sayi, ad) kayıtları ve aynı sha256_metin değerine sahip '
            'mükerrer içerikler.'
        ),
        'ozet': {
            'kalan_eksik_sayisi': len(eksik_kayitlari),
            'tamamlanan_eksik_sayisi': len(tamamlanan_kayitlar),
            'cakisan_no_tertip_grup_sayisi': len(cakisan_no_tertip_list),
            'cakisan_rg_ad_grup_sayisi': len(cakisan_rg_ad_list),
            'mukerrer_metin_grup_sayisi': len(mukerrer_metinler_list),
        },
        'eksikler': eksik_kayitlari,
        'tamamlanan_eksikler': tamamlanan_kayitlar,
        'cakisan_no_tertip': cakisan_no_tertip_list,
        'cakisan_rg_ad': cakisan_rg_ad_list,
        'mukerrer_metinler': mukerrer_metinler_list,
    }

    os.makedirs(CIKTI, exist_ok=True)
    json.dump(envanter, open(os.path.join(CIKTI, 'envanter.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump(eksikler_ve_cakismalar, open(os.path.join(CIKTI, 'eksikler_ve_cakismalar.json'), 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1)

    print(json.dumps({
        'envanter_ozet': envanter['ozet'],
        'eksik_cakisma_ozet': eksikler_ve_cakismalar['ozet'],
        'ilk_10_kurum': kurumlar[:10],
    }, ensure_ascii=False, indent=2))
    return envanter, eksikler_ve_cakismalar


def main():
    ap = argparse.ArgumentParser(description='Yönetmelik envanteri, eksik tamamlama ve çakışma raporu')
    ap.add_argument('--agsiz', action='store_true', help='Ağ isteği yapmadan yalnız yerel verilerle çalıştır')
    ap.add_argument('--bekle', type=float, default=0.6, help='Ağ istekleri arası bekleme süresi (saniye)')
    args = ap.parse_args()
    envanter_olustur(agsiz=args.agsiz, bekle=args.bekle)


if __name__ == '__main__':
    main()
