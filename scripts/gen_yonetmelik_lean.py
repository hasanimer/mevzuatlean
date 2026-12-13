"""Yönetmelik bulguları için `Mevzuat.Hukuk.Yonetmelik` modelinde Lean 4 teoremleri üretir.

Kullanım: python3 scripts/gen_yonetmelik_lean.py   (ağ kullanmaz; corpus/, kulliyat_genis/, results/yonetmelik/ okur)

Girdi : results/yonetmelik/dogrulanan.json, corpus/*.txt, kulliyat_genis/*/*.txt
Çıktı : MevzuatLean/Gen/YonetmelikTeoremleri.lean, results/yonetmelik/lean_teoremleri.json

Kurallar:
  * Yalnız `alinti_dogrulandi == True` ve `okuma_durumu == "iki_okuma_uyusuyor"` olan kayıtlar
    için teorem üretilir; görüş ayrılığı olan kayıtlar teorem almaz
    (`teorem_yok_nedeni: "ikinci_okumada_gorus_ayriligi"`).
  * Hedefin durumu (`kanunMulga`, `belgeMulga`, `maddeMulga`, `maddeIptal`, `maddeYok`)
    külliyattan (`corpus/` ve `kulliyat_genis/`) bağımsız olarak doğrulanır; doğrulanamıyorsa
    teorem üretilmez ve neden kaydedilir.
  * Üretilen `.lean` dosyasında `sorry`, `admit`, `native_decide` kullanılmaz; tüm teoremler
    `decide +kernel` ile kanıtlanır.
"""
import datetime
import json
import os
import re
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS = os.path.join(ROOT, 'corpus')
KULLIYAT_GENIS = os.path.join(ROOT, 'kulliyat_genis')
os.environ['MEVZUAT_TXT'] = CORPUS
sys.path.insert(0, os.path.join(ROOT, 'scripts'))

import gen_hukuk as G  # noqa: E402
from parse import HEAD  # noqa: E402
from scan import NAMES, isrep, son_anayasa, strip_notes  # noqa: E402

VERI_GUNU = 20261212
DOGRULANAN_YOL = os.path.join(ROOT, 'results', 'yonetmelik', 'dogrulanan.json')
GEN_TEOREM = os.path.join(ROOT, 'MevzuatLean', 'Gen', 'YonetmelikTeoremleri.lean')
JSON_CIKTI = os.path.join(ROOT, 'results', 'yonetmelik', 'lean_teoremleri.json')

TUR_MAP = {
    'CB_YONETMELIK': 'cbYonetmelik',
    'YONETMELIK': 'bkYonetmelik',
    'KKY': 'kurumYonetmeligi',
    'cb_yonetmelik': 'cbYonetmelik',
    'yonetmelik': 'bkYonetmelik',
    'kky': 'kurumYonetmeligi',
    'cb_kararname': 'cbk',
    'khk': 'khk',
    'kanun': 'kanun',
    'anayasa': 'anayasa',
    'tuzuk': 'tuzuk',
}

GENIS_KLASOR = {
    'cb_kararname': 'CB_KARARNAME',
    'khk': 'KHK',
    'cb_yonetmelik': 'CB_YONETMELIK',
    'yonetmelik': 'YONETMELIK',
    'kky': 'KKY',
    'tuzuk': 'TUZUK',
}

NORM_GOSTER_MAP = {
    'anayasa': 'Anayasa',
    'kanun': '{} sayılı Kanun',
    'khk': '{} sayılı KHK',
    'cbk': '{} sayılı CBK',
    'cbYonetmelik': '{} sayılı CB Yönetmeliği',
    'bkYonetmelik': '{} sayılı Yönetmelik',
    'kurumYonetmeligi': '{} sayılı Kurum Yönetmeliği',
    'tuzuk': '{} sayılı Tüzük',
}

DURUM_TR = {
    'mulga': 'mülga',
    'iptal': 'iptal edilmiş',
    'yok': 'tam madde dizininde yok',
    'yururlukte': 'yürürlükte',
    'bilinmiyor': 'bilinmiyor',
}

OLAY = {'yururlukte': 'yrr', 'mulga': 'mlg', 'iptal': 'ipt'}

KANIT_SINIRLARI = (
    'Lean 4 teoremleri yalnızca ayrıştırılmış ve veritabanına işlenmiş yapısal veri üzerinde '
    'hesaplanan biçimsel sonucu kanıtlar: kaynak normun yönetmelik türünde olduğu, kaynak madde '
    'metninden düzenli ifadelerle çıkarılan atıf listesinde hedefin yer aldığı, veri gününde '
    'kaynak maddenin yürürlükte olduğu, hedef norm/maddenin durumu ve kayıtlı yollama çözümü. '
    'Metnin resmi yayım metniyle birebir uygunluğu, atfın hukuki anlamı, kayıtlı olmayan '
    'yollamaların yokluğu (yollamaListesiTam = false) ve hukuki geçersizlik/uygulanabilirlik '
    'yorumu kanıt dışıdır.'
)

VARSAYIMLAR = [
    'Kaynak ve hedef maddelerin durumu güncel metindeki mülga/iptal notlarından (scan.isrep ve yalnız nottan oluşan gövde) okunur; olaylar tarihsiz olarak veri gününden önce gerçekleşmiş sayılır.',
    'Kaynak hükmün atıf listesi bu betiğin düzenli ifadeleriyle çıkarılır; çıkarım hatası teoremle yakalanmaz.',
    'tamListe = true olan hedef normda madde dizini HEAD başlık ayrıştırmasından gelir; ayrıştırıcının kaçırdığı başlık varsa yokluk iddiası yanlış olabilir.',
    'Norm listesi ve yollama listesi tam değildir (normListesiTam = false, yollamaListesiTam = false).',
    'Bütünüyle mülga kanun/KHK bilgisi hedefin aktif külliyatta bulunmamasına ve kaldıran hükmün külliyatta doğrulanan alıntısına dayanır.',
]

KANIT_DISI = [
    'Atıf cümlesinin hukuken gerçekten bu hedefi kastettiği (numara çakışması, ad ile atıf, anlam kayması).',
    'Kayıtlı yollamanın bu yönetmelik atfını hukuken kapsadığı ve yeni karşılığın hangi hüküm olduğu.',
    'Kayıtlı yollama yoksa hukuken yollama bulunmadığı (yalnız mevcut tarama; kanıtlanmış değil).',
    'Yönetmelik hükmünün hukuki geçersizliği, uygulanabilirliği veya idari yargı sonucu.',
    'Fıkra ve bent düzeyi (modelde madde düzeyinde doğrulanır).',
]

_dosya_cache = {}


def parse_dosya(path):
    """Bir mevzuat metin dosyasını madde başlıklarına göre ayrıştırır ve aralık başlıklarını işler."""
    if path in _dosya_cache:
        return _dosya_cache[path]
    t = open(path, encoding='utf-8', errors='ignore').read()
    ms = list(HEAD.finditer(t))
    ham = {}
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(t)
        pre = (m.group(1) or '').strip().upper()
        num = re.sub(r'\s', '', m.group(2))
        key = (pre + ' ' if pre else '') + num
        ham.setdefault(key, t[m.end():end])
    out = {}
    for k, govde in ham.items():
        mno = G.anahtar_coz(k)
        if mno is None or mno in out:
            continue
        out[mno] = (G.madde_durumu(govde, isrep(govde)), govde)
    for m in G.ARALIK.finditer(t):
        onek = (m.group(1) or '').strip().replace('İ', 'I').upper()
        tur = 'ek' if onek == 'EK' else 'gecici' if onek.startswith('GE') else 'madde'
        a, b = int(m.group(2)), int(m.group(3))
        if not a < b <= a + 200:
            continue
        govde = t[m.end():m.end() + 400]
        durum = G.madde_durumu(govde, isrep(govde))
        for n in range(a, b + 1):
            anahtar = (tur, n, 0)
            if anahtar not in out:
                out[anahtar] = (durum, govde)
            elif n == a and out[anahtar][0] != durum:
                out[anahtar] = (durum, govde)
    _dosya_cache[path] = out
    return out


def kaynak_dosya_yolu(kaynak_kanun):
    tur, fname = kaynak_kanun.split(':', 1)
    return os.path.join(KULLIYAT_GENIS, tur, fname + '.txt')


def hedef_dosya_yolu(hedef_tur, hedef_kanun):
    if hedef_tur == 'kanun':
        p = os.path.join(CORPUS, f'{hedef_kanun}.txt')
        return p if os.path.exists(p) else None
    sub = GENIS_KLASOR.get(hedef_tur)
    if not sub:
        return None
    for cand in (f'{hedef_kanun}_5.txt', f'{hedef_kanun}.txt'):
        p = os.path.join(KULLIYAT_GENIS, sub, cand)
        if os.path.exists(p):
            return p
    return None


def norm_turu_y(no, sonra):
    if no == '2709':
        return 'anayasa'
    s = sonra[:250]
    if re.search(r'Kanun Hükmünde Kararnamenin Değiştirilerek Kabulü Hakkında Kanun', s):
        return 'kanun'
    return G.norm_turu(no, s)


def yonetmelik_atiflari_cikar(kaynak_kimlik, govde):
    """Yönetmelik maddesi gövdesinden atıfları çıkarır: [((tur, no, tertip), mno|None)]."""
    tx = re.sub(r'\s+', ' ', strip_notes(re.sub(r'\[\d+\]', ' ', govde.replace('\xa0', ' '))))
    out = []
    for lm in G.LAWNO2.finditer(tx):
        t = norm_turu_y(lm.group(1), tx[lm.end():])
        out.append(((t, int(lm.group(1)), None), None))
    for ad, no in NAMES.items():
        if no != 'AYM' and ad in tx:
            out.append((('anayasa' if no == '2709' else 'kanun', int(no), None), None))
    for m in G.REF2.finditer(tx):
        pre = tx[max(0, m.start() - 220):m.start()]
        pre = re.split(r'[.;:]\s+(?=[A-ZÇĞİÖŞÜ(])', pre)[-1]
        k = None
        lms = [
            lm for lm in G.LAWNO2.finditer(pre)
            if not re.match(r'\s+Kanunla\s+(?:eklenen|değiştirilen)', pre[lm.end():], re.I)
            and not re.match(r'\s+sayılı\s+Kanun(?:la|un\s+ile|\s+ile)\s+(?:eklenen|değiştirilen|mülga)', pre[lm.end() - 7:], re.I)
        ]
        ia = son_anayasa(pre)
        ib = None
        for bm in re.finditer(r'\bbu\s+Yönetmeli[kğ]', pre, re.I):
            ib = bm.start()
        cands = []
        if lms:
            lm = lms[-1]
            law = lm.group(1)
            tur = norm_turu_y(law, pre[lm.end():] + ' ' + tx[m.start():])
            cands.append((lm.start(), (tur, int(law), None)))
        if ia >= 0:
            cands.append((ia, ('anayasa', 2709, None)))
        if ib is not None:
            cands.append((ib, kaynak_kimlik))
        for ad, no in NAMES.items():
            if no == 'AYM':
                continue
            i = pre.rfind(ad)
            if i >= 0:
                # '6762 sayılı Türk Ticaret Kanunu' gibi hemen numara ardından gelen ad,
                # o numaranın adıdır; farklı bir kanun olarak numaranın önüne geçmesin.
                if lms and lms[-1].end() <= i <= lms[-1].end() + 5:
                    continue
                cands.append((i, ('anayasa' if no == '2709' else 'kanun', int(no), None)))
        if cands:
            cands.sort(key=lambda x: x[0])
            k = cands[-1][1]
        if k is None:
            k = kaynak_kimlik
        on_ek = re.search(r'(?i)\b(geçici|ek)\s*$', pre)
        for nm in G.NUM2.finditer(m.group(1)):
            onek = (nm.group(1) or (on_ek.group(1) if on_ek and nm.start() == 0 else '') or '').lower()
            mt = 'ek' if onek == 'ek' else 'gecici' if onek.startswith('ge') else 'mukerrer' if onek.startswith('mü') else 'madde'
            out.append((k, (mt, int(nm.group(2)), G.harf_sira(nm.group(3)))))
    tekil = []
    for x in out:
        if x not in tekil:
            tekil.append(x)
    return tekil


def kimlik_lean(k):
    tur, no, tertip = k
    t_s = 'none' if tertip is None else f'some {tertip}'
    return f'⟨.{tur}, {no}, {t_s}⟩'


def hedef_lean(h):
    k, yol = h
    return f'⟨{kimlik_lean(k)}, ' + ('none' if yol is None else f'some ⟨{G.mno_lean(yol)}, none, none⟩') + '⟩'


def norm_ad(k):
    tur, no, tertip = k
    return f'n_{tur}_{no}' + (f'_t{tertip}' if tertip is not None else '')


def norm_goster(k):
    tur, no, _ = k
    return NORM_GOSTER_MAP.get(tur, '{}').format(no)


def parse_kaynak_kimlik(kaynak_kanun):
    tur_raw, fname = kaynak_kanun.split(':', 1)
    parts = fname.split('_')
    no = int(parts[0])
    tertip = int(parts[1]) if len(parts) > 1 and parts[1].isdigit() else None
    return (TUR_MAP[tur_raw], no, tertip)


def parse_hedef_kimlik(hedef_tur, hedef_kanun, hedef_path):
    tur = TUR_MAP[hedef_tur]
    no = int(hedef_kanun)
    tertip = None
    if tur in ('cbYonetmelik', 'bkYonetmelik', 'kurumYonetmeligi') and hedef_path:
        base = os.path.splitext(os.path.basename(hedef_path))[0]
        parts = base.split('_')
        if len(parts) > 1 and parts[1].isdigit():
            tertip = int(parts[1])
    return (tur, no, tertip)


def sonuc_etiketi(hedef_tur, durum, norm_duzeyinde):
    if norm_duzeyinde and durum == 'mulga':
        return 'kanunMulga' if hedef_tur == 'kanun' else 'belgeMulga'
    if durum == 'mulga':
        return 'maddeMulga'
    if durum == 'iptal':
        return 'maddeIptal'
    if durum == 'yok':
        return 'maddeYok'
    return durum


def main(dogrulanan_yol=DOGRULANAN_YOL, gen_teorem=GEN_TEOREM, json_cikti=JSON_CIKTI):
    t0 = time.time()
    _dosya_cache.clear()
    veri = json.load(open(dogrulanan_yol, encoding='utf-8'))
    kayitlar_ham = veri['kayitlar']

    normlar = {}  # k -> dict(path=str|None, mulga=str|None, tam=bool, gereken=set())
    kaynaklar = {}  # (k, mno) -> [hedef]
    yollama_tanim = {}  # (kapsam, dayanak) -> lean str
    yollama_sira = []  # (k, yol|None, dayanak)
    kayitlar = []

    def norm_kaydi(k, path=None):
        nk = normlar.setdefault(k, dict(path=path, mulga=None, tam=False, gereken=set()))
        if path and not nk['path']:
            nk['path'] = path
        return nk

    for r in kayitlar_ham:
        kayit = dict(
            kimlik=r['kimlik'],
            yonetmelik_kimlik=r['yonetmelik_kimlik'],
            yonetmelik_ad=r.get('yonetmelik_ad'),
            kaynak_raw=dict(
                tur=r['kaynak_tur'],
                kanun=r['kaynak_kanun'],
                madde=r['kaynak_madde'],
                yonetmelik_ad=r.get('yonetmelik_ad'),
            ),
            hedef_raw=dict(
                tur=r['hedef_tur'],
                kanun=r['hedef_kanun'],
                madde=r['hedef_madde'],
            ),
            karar=r['karar'],
            tur=r['tur'],
            teorem_yok_nedeni=None,
        )
        kayitlar.append(kayit)

        if not r.get('alinti_dogrulandi'):
            kayit['teorem_yok_nedeni'] = 'alinti_dogrulanamadi'
            continue
        if r.get('okuma_durumu') != 'iki_okuma_uyusuyor':
            kayit['teorem_yok_nedeni'] = 'ikinci_okumada_gorus_ayriligi'
            continue

        # 1. Kaynak hüküm doğrulaması
        kp = kaynak_dosya_yolu(r['kaynak_kanun'])
        if not os.path.exists(kp):
            kayit['teorem_yok_nedeni'] = 'kaynak_dosya_kulliyatta_yok'
            continue
        kkim = parse_kaynak_kimlik(r['kaynak_kanun'])
        kmno = G.anahtar_coz(r['kaynak_madde'])
        if kmno is None:
            kayit['teorem_yok_nedeni'] = f'kaynak_madde_cozulemedi:{r["kaynak_madde"]}'
            continue
        kmad = parse_dosya(kp)
        if kmno not in kmad:
            kayit['teorem_yok_nedeni'] = 'kaynak_madde_metinde_yok'
            continue
        kdurum, kgovde = kmad[kmno]
        if kdurum != 'yururlukte':
            kayit['teorem_yok_nedeni'] = f'kaynak_madde_yururlukte_degil:{kdurum}'
            continue

        # 2. Hedef doğrulaması
        hp = hedef_dosya_yolu(r['hedef_tur'], r['hedef_kanun'])
        hkim = parse_hedef_kimlik(r['hedef_tur'], r['hedef_kanun'], hp)
        hm_list = r['hedef_madde'] if isinstance(r['hedef_madde'], list) else [r['hedef_madde']]
        hm_list = [m for m in hm_list if m]

        hedefler = []
        hata_h = None
        for hm in hm_list:
            hmno = G.anahtar_coz(hm)
            if hmno is None:
                hata_h = f'hedef_madde_cozulemedi:{hm}'
                break
            hedefler.append((hkim, hmno))
        if not hedefler and not hata_h:
            hedefler = [(hkim, None)]
        if hata_h:
            kayit['teorem_yok_nedeni'] = hata_h
            continue

        norm_mulga = r['tur'] in ('mülga kanuna atıf', 'mülga belgeye atıf')
        if norm_mulga:
            if hp is not None:
                kayit['teorem_yok_nedeni'] = 'mulga_hedef_aktif_kulliyatta_bulundu'
                continue
            if not r.get('alinti_dogrulama_detay', {}).get('alinti_mulga'):
                kayit['teorem_yok_nedeni'] = 'mulga_alinti_dogrulanamadi'
                continue
            kaldiran = r.get('mulga_eden') or '?'
            nk = norm_kaydi(hkim)
            nk['mulga'] = nk['mulga'] or kaldiran
        else:
            if hp is None:
                kayit['teorem_yok_nedeni'] = 'hedef_dosya_kulliyatta_yok'
                continue
            hmad = parse_dosya(hp)
            nk = norm_kaydi(hkim, path=hp)
            celiski = False
            for _, hmno in hedefler:
                if hmno is None:
                    celiski = True
                    break
                if hmno in hmad:
                    dur = hmad[hmno][0]
                    if dur == 'yururlukte':
                        celiski = True
                        break
                    nk['gereken'].add(hmno)
                elif G.dizin_kesintisiz(hmad):
                    # Yokluk iddiası için tam dizin gerekli; numaralandırma boşluğu varsa iddia verilmez
                    nk['tam'] = True
            if celiski:
                kayit['teorem_yok_nedeni'] = 'hedef_guncel_metinde_yururlukte'
                continue

        # 3. Kaynak atıf listesinde hedef doğrulaması
        kanahtar = (kkim, kmno)
        if kanahtar not in kaynaklar:
            kaynaklar[kanahtar] = yonetmelik_atiflari_cikar(kkim, kgovde)
        if any(h not in kaynaklar[kanahtar] for h in hedefler):
            kayit['teorem_yok_nedeni'] = 'kaynak_atif_listesinde_hedef_yok'
            continue

        norm_kaydi(kkim, path=kp)['gereken'].add(kmno)

        # 4. Yollama kaydı
        yol_obj = r.get('yollama') if r['karar'] == 'gercek_yollamali' else None
        yol_hukum = yol_obj.get('hukum') if isinstance(yol_obj, dict) else None
        yol_alinti = yol_obj.get('alinti') if isinstance(yol_obj, dict) else ''
        if yol_hukum:
            dayanak = G.dayanak_duzelt(yol_hukum)
            for h in hedefler:
                hk, hyol = h
                kapsam = f'.norm {kimlik_lean(hk)}' if (norm_mulga or hyol is None) else f'.hukum {kimlik_lean(hk)} ⟨{G.mno_lean(hyol)}, none, none⟩'
                ytur = '.genel' if (re.search(r'yapılmış sayılır', yol_alinti or '') and not re.search(r'\d+\s*(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü)\s+madde', yol_alinti or '')) else '.belirtilmedi'
                anahtar = (kapsam, dayanak)
                if anahtar not in yollama_tanim:
                    yollama_tanim[anahtar] = f'⟨{ytur}, {kapsam}, none, {G.lean_str(dayanak)}, none, veriGunu⟩'
                    yollama_sira.append((hk, None if kapsam.startswith('.norm') else hyol, dayanak))

        kayit.update(
            _kaynak=kanahtar,
            _hedefler=hedefler,
            _norm_mulga=norm_mulga,
            _yollama=G.dayanak_duzelt(yol_hukum) if yol_hukum else None,
        )

    def ilk_yollama(h):
        for k, yol, dy in yollama_sira:
            if k == h[0] and (yol is None or yol == h[1]):
                return dy
        return None

    def hedef_durumu_py(h):
        k, yol = h
        nk = normlar[k]
        if nk['mulga'] is not None:
            return ('mulga', True)
        mad = parse_dosya(nk['path'])
        if yol is None:
            return ('yururlukte', True)
        if yol in mad:
            return (mad[yol][0], False)
        return ('yok', False) if nk['tam'] else ('bilinmiyor', False)

    # --- Lean dosyası yazımı -----------------------------------------------------------------------------------
    lines = [
        '-- Bu dosya scripts/gen_yonetmelik_lean.py tarafından üretilir; elle düzenlemeyin.',
        'import MevzuatLean.Hukuk.Yonetmelik',
        'set_option maxRecDepth 400000',
        'set_option synthInstance.maxSize 8192',
        'set_option synthInstance.maxHeartbeats 1000000',
        'namespace Mevzuat.Hukuk.Yonetmelik.Teorem',
        'open Mevzuat.Hukuk Mevzuat.Hukuk.Yonetmelik',
        '',
        '/-! Yönetmelik bulguları için biçimsel doğrulama verisi ve teoremleri.',
        'Yalnız `alinti_dogrulandi = true` ve `okuma_durumu = "iki_okuma_uyusuyor"` olan,',
        'hedef durumu külliyattan bağımsız olarak doğrulanabilen kayıtlar teorem alır.',
        'Görüş ayrılığı olan kayıtlar (ML-Y10, ML-Y52) teorem dışındadır. -/',
        '',
        f'def veriGunu : Gun := {VERI_GUNU}',
        'def yrr : List Olay := [.yururlugeGiris none]',
        'def mlg : List Olay := [.yururlugeGiris none, .ilga none "güncel metindeki mülga notu"]',
        'def ipt : List Olay := [.yururlugeGiris none, .iptal none none]',
        '',
    ]

    norm_sirasi = sorted(normlar, key=lambda k: (k[0], k[1], k[2] or 0))
    veri_teoremleri = []
    for k in norm_sirasi:
        nk = normlar[k]
        if nk['mulga'] is not None:
            lines += [
                f'/-- {norm_goster(k)}: bütünüyle mülga (kaldıran: {nk["mulga"]}). -/',
                f'def {norm_ad(k)} : NormVerisi := ⟨{kimlik_lean(k)}, [.yururlugeGiris none, .ilga none {G.lean_str(nk["mulga"])}], .bos, false, veriGunu⟩',
                '',
            ]
            continue
        mad = parse_dosya(nk['path'])
        secilen = sorted(mad) if nk['tam'] else sorted(m for m in nk['gereken'] if m in mad)
        items = sorted((G.kod(m), f'⟨{G.mno_lean(m)}, {OLAY[mad[m][0]]}, [], false⟩') for m in secilen)
        assert all(m[1] < 10000 and m[2] < 32 for m in secilen)
        aciklama = (
            f'{len(secilen)} madde, tam madde dizini'
            if nk['tam']
            else f'{len(secilen)} madde (yalnız gereken maddeler; dizin tam değil)'
        )
        lines += [
            f'/-- {norm_goster(k)}: {aciklama}. -/',
            f'def {norm_ad(k)} : NormVerisi := ⟨{kimlik_lean(k)}, yrr, {G.agac(items)}, {"true" if nk["tam"] else "false"}, veriGunu⟩',
            '',
        ]
        if nk['tam']:
            ad = f'{norm_ad(k)}_dizin'
            lines += [
                f'/-- {norm_goster(k)}: madde ağacı sıralı ve anahtarlar tutarlı. -/',
                f'theorem {ad} : {norm_ad(k)}.maddeler.sirali = true ∧',
                f'    {norm_ad(k)}.maddeler.elemanlar.all (fun p => p.1 == p.2.no.kod && p.2.no.gecerli) = true := by decide +kernel',
                '',
            ]
            veri_teoremleri.append(f'Mevzuat.Hukuk.Yonetmelik.Teorem.{ad}')

    lines += [
        '/-- Kayıtlı yollamalar (liste tam değildir: kayıt bulunmaması yollama yokluğunu kanıtlamaz). -/',
        'def yollamalar : List Yollama := [',
    ]
    y_vals = list(yollama_tanim.values())
    for i, yt in enumerate(y_vals):
        lines.append('  ' + yt + (',' if i < len(y_vals) - 1 else ''))
    lines += [']', '']

    lines += [
        '/-- Yönetmelik doğrulama veritabanı (normListesiTam = false, yollamaListesiTam = false). -/',
        'def db : Veritabani := ⟨[' + ', '.join(norm_ad(k) for k in norm_sirasi) + '], false, yollamalar, false, []⟩',
        '',
    ]

    def kh_ad(kaynak):
        k, mno = kaynak
        return f'kh_{k[0]}_{k[1]}_{G.mno_ad(mno)}'

    for (k, mno), atiflar in sorted(kaynaklar.items(), key=lambda t: (t[0][0][0], t[0][0][1], G.kod(t[0][1]))):
        ad = kh_ad((k, mno))
        hl = ', '.join(hedef_lean(h) for h in atiflar)
        lines += [
            f'/-- {norm_goster(k)} {G.mno_goster(mno)}: çıkarılan {len(atiflar)} atıf. -/',
            f'def {ad} : KaynakHukum := ⟨⟨{kimlik_lean(k)}, ⟨{G.mno_lean(mno)}, none, none⟩⟩, [{hl}]⟩',
            '',
        ]

    # Teoremler
    for x in kayitlar:
        if x['teorem_yok_nedeni'] is not None:
            continue
        kaynak = x['_kaynak']
        hedefler = x['_hedefler']
        parcalar = []
        metinler = []
        sonuclar_etiket = []
        atif_sonuclari = []
        for h in hedefler:
            durum, nd = hedef_durumu_py(h)
            hl = hedef_lean(h)
            kg = f'{norm_goster(kaynak[0])} {G.mno_goster(kaynak[1])}'
            hg = f'{norm_goster(h[0])}' + (f' {G.mno_goster(h[1])}' if h[1] else '')
            dy = ilk_yollama(h)
            if dy is not None:
                if not x['_yollama']:
                    raise SystemExit(f'{x["kimlik"]}: yollamasız kayıt başka yollamayla eşleşti ({dy})')
                yc = f'.cozuldu {G.lean_str(dy)} none'
                sonuc = f'.yollamaylaCozuldu {G.lean_str(dy)} none'
                atif_sonuclari.append('yollamaylaCozuldu')
                yol_tr = f'kayıtlı yollama ({dy}) hedefi kapsıyor'
            else:
                yc = '.kayitYok'
                sonuc = f'.kopuk .{durum} {"true" if nd else "false"} false'
                atif_sonuclari.append('kopuk')
                yol_tr = 'kayıtlı yollama yok (yollama yokluğu kanıtlı değil)'
            beklenen = (
                f'⟨true, true, .yururlukte, .{durum}, {"true" if nd else "false"}, '
                f'{yc}, {sonuc}⟩'
            )
            parcalar.append(f'degerlendir db {kh_ad(kaynak)} {hl} veriGunu = {beklenen}')
            metinler.append(
                f'{kg} (yürürlükte yönetmelik maddesi) atıf listesinde {hg} var; '
                f'hedef veri gününde {DURUM_TR[durum]}'
                + (' (norm bütünüyle)' if nd and h[1] else '')
                + f'; {yol_tr}'
            )
            sonuclar_etiket.append(sonuc_etiketi(x['hedef_raw']['tur'], durum, nd))

        no = x['kimlik'][4:]  # "ML-Y1" -> "1"
        ad = f'ml_y{no}'
        x['_ad'] = ad
        x['_parcalar'] = parcalar
        x['_onerme_tr'] = ' ∧ '.join(metinler)
        x['_sonuc'] = sonuclar_etiket[0] if len(set(sonuclar_etiket)) == 1 else '+'.join(sorted(set(sonuclar_etiket)))
        x['_atif_sonucu'] = atif_sonuclari[0] if len(set(atif_sonuclari)) == 1 else '+'.join(sorted(set(atif_sonuclari)))
        lines.append(f'/-- {x["kimlik"]} ({x["yonetmelik_kimlik"]}): {x["_onerme_tr"]}. -/')
        lines.append(f'theorem {ad} :')
        for i, p in enumerate(parcalar):
            lines.append('    ' + p + (' ∧' if i < len(parcalar) - 1 else ' := by decide +kernel'))
        lines.append('')

    lines.append('end Mevzuat.Hukuk.Yonetmelik.Teorem')
    os.makedirs(os.path.dirname(gen_teorem), exist_ok=True)
    open(gen_teorem, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')

    # Satır numaralarını gerçek dosyadan oku
    dosya_satirlari = open(gen_teorem, encoding='utf-8').read().split('\n')
    satir_no = {}
    for idx, line in enumerate(dosya_satirlari, 1):
        m = re.match(r'^theorem (\S+) :', line)
        if m:
            satir_no[m.group(1)] = idx

    # JSON çıktısı
    dosya_rel = os.path.relpath(GEN_TEOREM, ROOT)
    teorem_kayitlari = []
    sonuc_dagilimi = {}
    atif_sonucu_dagilimi = {}
    neden_dagilimi = {}
    benzersiz_onermeler = set()

    for x in kayitlar:
        ad = x.get('_ad')
        if ad:
            sonuc_dagilimi[x['_sonuc']] = sonuc_dagilimi.get(x['_sonuc'], 0) + 1
            atif_sonucu_dagilimi[x['_atif_sonucu']] = atif_sonucu_dagilimi.get(x['_atif_sonucu'], 0) + 1
            benzersiz_onermeler.add(' ∧ '.join(x['_parcalar']))
            rec = dict(
                kimlik=x['kimlik'],
                yonetmelik_kimlik=x['yonetmelik_kimlik'],
                teorem_adi=f'Mevzuat.Hukuk.Yonetmelik.Teorem.{ad}',
                dosya=dosya_rel,
                satir=satir_no[ad],
                onerme_tr=x['_onerme_tr'],
                sonuc=x['_sonuc'],
                atif_sonucu=x['_atif_sonucu'],
                kaynak=x['kaynak_raw'],
                hedef=x['hedef_raw'],
                varsayimlar=VARSAYIMLAR,
                kanit_disi=KANIT_DISI,
            )
        else:
            neden = x['teorem_yok_nedeni']
            neden_dagilimi[neden] = neden_dagilimi.get(neden, 0) + 1
            rec = dict(
                kimlik=x['kimlik'],
                yonetmelik_kimlik=x['yonetmelik_kimlik'],
                teorem_adi=None,
                dosya=None,
                satir=None,
                onerme_tr=None,
                sonuc=None,
                atif_sonucu=None,
                kaynak=x['kaynak_raw'],
                hedef=x['hedef_raw'],
                varsayimlar=None,
                kanit_disi=None,
                teorem_yok_nedeni=neden,
            )
        teorem_kayitlari.append(rec)

    ozet = dict(
        toplam_kayit=len(kayitlar),
        teoremli_bulgu=sum(1 for x in kayitlar if x.get('_ad')),
        teoremsiz_bulgu=sum(1 for x in kayitlar if not x.get('_ad')),
        veri_butunlugu_teoremi=len(veri_teoremleri),
        benzersiz_onerme=len(benzersiz_onermeler),
        sonuc_dagilimi=dict(sorted(sonuc_dagilimi.items())),
        atif_sonucu_dagilimi=dict(sorted(atif_sonucu_dagilimi.items())),
        teorem_yok_nedenleri=dict(sorted(neden_dagilimi.items())),
    )

    cikti = dict(
        uretim_zamani=datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
        veri_gunu=VERI_GUNU,
        kanit_sinirlari=KANIT_SINIRLARI,
        veri_butunlugu_teoremleri=veri_teoremleri,
        ozet=ozet,
        teoremler=teorem_kayitlari,
    )
    os.makedirs(os.path.dirname(json_cikti), exist_ok=True)
    open(json_cikti, 'w', encoding='utf-8').write(json.dumps(cikti, ensure_ascii=False, indent=2) + '\n')
    print(json.dumps(ozet, ensure_ascii=False, indent=2))
    print(f'süre {time.time() - t0:.1f} sn; {os.path.getsize(gen_teorem)} bayt')
    return ozet


if __name__ == '__main__':
    main()
