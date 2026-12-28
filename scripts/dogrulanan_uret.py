"""Ajan doğrulamalarını kabul eder, Lean teoremlerine çevirir.

Kullanım: python3 scripts/dogrulanan_uret.py

Girdi : results/adaylar_tum.json, results/dogrulama/cikti_*.json, corpus/*.txt
Çıktı : results/dogrulanan.json, results/dogrulanan.csv,
        MevzuatLean/Gen/TaramaHedefler.lean, MevzuatLean/Gen/TaramaTeoremler.lean

Bir kayıt ancak şu koşulların hepsi sağlanırsa kabul edilir:
  1. Karar gercek_yollamasiz veya gercek_yollamali.
  2. `alinti_atif`, kaynak kanunun külliyat metninde birebir (boşluk farkı hariç) bulunur.
  3. `alinti_mulga`, külliyatta bir kanun metninde birebir bulunur.
  4. Yollama varsa `yollama.alinti` külliyatta birebir bulunur.
  5. Hedef madde modelde ifade edilebilir (sayı veya sayı/harf) ve külliyat ayrıştırması ajanın
     kararıyla çelişmez (hedef madde mülga ya da yok; kanun bütünüyle mülga).
Kabul edilmeyen her kayıt, nedeniyle birlikte results/dogrulanan.json içindeki `reddedilen`
listesine yazılır. Ajanın öz-bildirimine güvenilmez; yalnızca kodun yeniden bulabildiği kanıt sayılır.
"""
import csv
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS = os.path.join(ROOT, 'corpus')
os.environ['MEVZUAT_TXT'] = CORPUS
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
from scan import load  # noqa: E402

KARARLAR = {'gercek_yollamasiz', 'gercek_yollamali'}


def norm(s):
    s = (s or '').replace('\xa0', ' ')
    s = re.sub('\u00ad\\s*', '', s)           # satır sonu tiresi (TBMM PDF'leri: 'hükümle­\\nri')
    s = re.sub(r'\[\d+\]', ' ', s)          # dipnot imleri
    return re.sub(r'\s+', ' ', s).strip()


_metin = {}


def metin(no):
    if no not in _metin:
        p = os.path.join(CORPUS, f'{no}.txt')
        _metin[no] = norm(open(p, encoding='utf-8', errors='ignore').read()) if os.path.exists(p) else ''
    return _metin[no]


_hepsi = None


def tum_metin():
    global _hepsi
    if _hepsi is None:
        _hepsi = {os.path.basename(f)[:-4]: None for f in glob.glob(os.path.join(CORPUS, '*.txt'))
                  if not os.path.basename(f).startswith('_')}
    return _hepsi


_tbmm_kayit = None


def _tbmm(no):
    global _tbmm_kayit
    if _tbmm_kayit is None:
        yol = os.path.join(ROOT, 'results', 'tbmm_kanunlar.json')
        _tbmm_kayit = json.load(open(yol)) if os.path.exists(yol) else {}
    return _tbmm_kayit.get(str(no)) or {}


def tbmm_dogru(no):
    """corpus/tbmm/<no>.txt yalnız TBMM araması 'bulundu' dediyse güvenilir. Dizinde 'eslesmedi' kayıtlarının
    eski (numarası çakışan, başka seriye ait) dosyaları kalmış olabilir; onlar kanıt sayılmaz. Türkçe verisi olmadan OCR
    edilen metin (ocr.uyari) da sayılmaz: 'atıf' gibi Türkçe harfli sözcükler o metinde aranamaz."""
    k = _tbmm(no)
    return k.get('durum') == 'bulundu' and not (k.get('ocr') or {}).get('uyari')


def tbmm_ocr(no):
    """Metin PDF'in metin katmanından değil, bizim OCR okumamızdan mı geldi?"""
    return 'ocr' in _tbmm(no)


def hicbirinde_var(alinti):
    a = norm(alinti)
    if len(a) < 25:
        return None
    for no in tum_metin():
        if a in metin(no):
            return no
    for alt, etiket in (('khk', 'KHK '), ('tbmm', 'TBMM '), ('mm', 'MevzuatMetin '), ('kaldiran', 'kaldıran ')):
        for f in glob.glob(os.path.join(CORPUS, alt, '*.txt')):
            if alt == 'tbmm' and not tbmm_dogru(os.path.basename(f)[:-4]):
                continue
            if a in norm(open(f, encoding='utf-8', errors='ignore').read()):
                return etiket + os.path.basename(f)[:-4]
    return None


_mulga_liste = None


def gecerli_metin(t):
    """Gerçek kanun metni mi? (boş sayfa kabuğu/404/bakım sayfası değil): 'Madde N' başlığı ve yeterli uzunluk."""
    t = re.sub(r'\s+', ' ', t or '')
    return len(t) > 300 and re.search(r'(?i)madde\s+\d+', t) is not None  # boş sayfa kabuğunda madde başlığı yoktur


def mulga_metin(no):
    """Bütünüyle mülga bir kanunun metni (külliyatta yok): mevzuat.gov.tr'den indirilir, corpus/mulga/ altında
    önbelleğe alınır. Çöp sayfa (404, bakım, fihrist kabuğu) kabul edilmez; bulunamayan numara için `.yok`
    işareti yazılır ve tekrar denenmez."""
    global _mulga_liste
    import html
    khk = os.path.join(CORPUS, 'khk', f'{no}.txt')
    if os.path.exists(khk) and gecerli_metin(open(khk, encoding='utf-8', errors='ignore').read()):
        return norm(open(khk, encoding='utf-8', errors='ignore').read())
    import subprocess
    import time
    d = os.path.join(CORPUS, 'mulga')
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, f'{no}.txt')
    if os.path.exists(p):
        t = open(p, encoding='utf-8', errors='ignore').read()
        if gecerli_metin(t):
            return norm(t)
        os.remove(p)
    if os.path.exists(os.path.join(d, f'{no}.yok')):
        return ''
    if _mulga_liste is None:
        _mulga_liste = {str(m['no']): m['tertip'] for m in json.load(open(os.path.join(CORPUS, '_mulga.json')))}
    for tur in (5, 24):
        for ter in dict.fromkeys([_mulga_liste.get(str(no), 5), 5, 3, 4]):
            time.sleep(0.6)
            r = subprocess.run(['curl', '-sL', '-m', '60', '-A', 'Mozilla/5.0',
                                f'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}&MevzuatNo={no}&MevzuatTertip={ter}'],
                               capture_output=True)
            t = r.stdout.decode('utf-8', 'ignore')
            t = html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'(?s)<(script|style).*?</\1>', '', t)))
            if gecerli_metin(t):
                open(p, 'w').write(t)
                return norm(t)
    open(os.path.join(d, f'{no}.yok'), 'w').write('')
    return ''


def lean_ad(x):
    """Lean'deki hedef adı: KHK numarası bir kanun numarasıyla çakışabilir (KHK 90 / kanun 90), bu yüzden ayrı ad alır."""
    return f'khk{x["hedef_kanun"]}' if x.get('hedef_tur') == 'khk' else x['hedef_kanun']


def mulga_ifadesi_var(alinti):
    """Mülgalık alıntısı kaldırmayı gösteren bir ifade içeriyor mu. Ana hat, ek okuma ve kanit_kontrol aynı kuralı kullanır:
    "765 sayılı Türk Ceza Kanunu bütün ek ve değişiklikleri ile birlikte," gibi fiilsiz bir parça kaldırmayı kanıtlamaz."""
    return re.search(r'mülga|iptal|yürürlükten\s+kald|kaldırılmış|yürürlükten\s+kalk', norm(alinti), re.I) is not None


def desig(key):
    m = re.fullmatch(r'(\d+)(?:/([A-Z]))?', (key or '').strip())
    if not m:
        return None
    return int(m.group(1)) * 100 + (ord(m.group(2)) - 64 if m.group(2) else 0)


# "Madde 98 ilâ 140 – (Mülga: ...)" gibi aralık başlıkları: ayrıştırıcı (parse.HEAD) yalnız ilk numarayı da görmez;
# aradaki maddeler ağaçta hiç olmaz ve "madde yok" sonucu yanlış nedenle (numaralandırma boşluğundan) çıkardı (506 m. 140).
# Başlık biçimi gen_hukuk.ARALIK ile aynıdır (önek, tire türleri); ek ve geçici madde aralıkları düz madde sayılmaz.
ARALIK_MULGA = re.compile(r'(?m)^\s*((?:GEÇİCİ|EK|Geçici|Ek)\s+)?[Mm][Aa][Dd][Dd][Ee]\s+(\d+)\s*(?:[-–—‒]|il[âa])\s*(\d+)'
                          r'\s*[-–—‒]?\s*\(\s*(?:Mülga|İptal)\b')


def hedef_maddeleri(n):
    """{desig: mülga mı} ayrıştırmadan; aralık-mülga başlığındaki ve ayrıştırmada bulunmayan maddeler mülga eklenir."""
    arts = {desig(k): v[1] for k, v in load(n).items() if desig(k) is not None}
    for m in ARALIK_MULGA.finditer(open(os.path.join(CORPUS, f'{n}.txt'), encoding='utf-8').read()):
        if m.group(1):
            continue
        a, b = int(m.group(2)), int(m.group(3))
        if a < b <= a + 200:
            for x in range(a, b + 1):
                arts.setdefault(x * 100, True)
    return arts


def agac(items):
    if not items:
        return '.leaf'
    mid = len(items) // 2
    n, mulga = items[mid]
    return f'(.node {agac(items[:mid])} (Madde.mk {n} {"true" if mulga else "false"}) {agac(items[mid + 1:])})'


def main():
    adaylar = {}
    for dosya in ('adaylar_tum.json', 'adaylar_v2.json', 'adaylar_v3.json'):
        p = os.path.join(ROOT, 'results', dosya)
        if os.path.exists(p):
            adaylar.update({x['id']: x for x in json.load(open(p))['aday']})
    kayit = []
    for f in sorted(glob.glob(os.path.join(ROOT, 'results/dogrulama/cikti_*.json'))):
        try:
            kayit += json.load(open(f))
        except Exception as e:  # noqa: BLE001
            print('okunamadı', f, e)
    kabul, red = [], []
    gorulen = set()
    for r in kayit:
        i = r.get('id')
        a = adaylar.get(i)
        if a is None or i in gorulen:
            red.append(dict(id=i, neden='bilinmeyen veya yinelenen id'))
            continue
        gorulen.add(i)
        htur = a.get('hedef_tur', 'kanun')  # 'kanun' (varsayılan) ya da 'khk'
        k = r.get('karar')
        if k not in KARARLAR:
            red.append(dict(id=i, karar=k, neden=r.get('neden', '')))
            continue
        hata = []
        if norm(r.get('alinti_atif')) not in metin(a['kaynak_kanun']) or len(norm(r.get('alinti_atif'))) < 25:
            hata.append('alinti_atif kaynak kanun metninde bulunamadı')
        mk = hicbirinde_var(r.get('alinti_mulga'))
        if mk is None and a['tur'] == 'mülga kanuna atıf' and htur == 'kanun' and len(norm(r.get('alinti_mulga'))) >= 25:
            if norm(r.get('alinti_mulga')) in mulga_metin(a['hedef_kanun']):
                mk = 'mülga/' + a['hedef_kanun']
        if mk is None:
            hata.append('alinti_mulga külliyatta bulunamadı')
        elif not mulga_ifadesi_var(r.get('alinti_mulga')):
            hata.append('alinti_mulga mülgalık/kaldırma ifadesi içermiyor')
        y = r.get('yollama')
        if k == 'gercek_yollamali':
            if not y or hicbirinde_var(y.get('alinti')) is None:
                hata.append('yollama alıntısı külliyatta bulunamadı')
        hedef = a['hedef_kanun']
        madde = a['hedef_madde']
        tur = a['tur']
        beklenen = None
        if tur == 'mülga kanuna atıf':
            beklenen, d = 'kanunMulga', 0
        else:
            d = desig(madde)
            if htur != 'kanun':
                hata.append('hedef KHK: madde düzeyinde sonuç modelde yok (yalnız bütünüyle mülga türü desteklenir)')
            elif d is None:
                hata.append(f'hedef madde modelde ifade edilemiyor: {madde}')
            elif hedef not in tum_metin():
                hata.append('hedef kanun külliyatta yok')
            else:
                arts = hedef_maddeleri(hedef)
                if len(arts) < 2:  # boş sayfa kabuğunda madde başlığı yoktur; kısa ama gerçek kanunlar (ör. 3480) geçer
                    hata.append('hedef kanun metni külliyatta eksik veya bozuk')
                elif d not in arts:
                    beklenen = 'maddeYok'
                elif arts[d]:
                    beklenen = 'maddeMulga'
                else:
                    hata.append('külliyat ayrıştırması hedef maddeyi yürürlükte gösteriyor')
        if hata:
            red.append(dict(id=i, karar=k, neden='; '.join(hata)))
            continue
        qa = norm(r.get('alinti_atif'))
        yanlis_hedef = re.search(r'çakış|başka bir kanun|farklı bir kanun|yanlış (?:çözül|hedef|çift|kanun)|hedef yanlış|'
                                 r'hedefi yanlış|gerçek hedef|asıl hedef|aday(?:ın)? hedef|hedef_kanun düzelt|'
                                 r'numara çakış', r.get('neden') or '', re.I) is not None
        teorem_yok = None
        if beklenen != 'kanunMulga':
            nn = (madde or '').split('/')[0]
            if yanlis_hedef:
                teorem_yok = 'aday hedefi yanlış çözülmüş veya numara çakışması (teorem yanlış kanun hakkında olurdu)'
            elif re.search(rf'(?:\bek|\bgeçici|\bmükerrer|\bEK|\bGEÇİCİ|\bMÜKERRER)\s*\.?\s*(?:madde\s*)?{nn}(?!\d)', qa, re.I):
                teorem_yok = 'atıf ek/geçici/mükerrer maddeye (modelde ifade edilemez)'
            elif not re.search(rf'(?<!\d){nn}(?!\d)', qa):
                teorem_yok = 'atıf alıntısı hedef madde numarasını göstermiyor'
        cakisma = teorem_yok is not None
        # Kanun düzeyindeki bulguda (hedef kanun bütünüyle mülga) aday kaydının madde numarası yalnızca atıf alıntısında
        # gerçekten geçiyorsa gösterilir. Aksi hâlde yanıltıcıdır: 3713 m. 4'te '120' Anayasa m. 120'den, 5147 m. 19'da
        # '4', '5' kaynağın kendi maddelerinden gelmişti. Aday kaydındaki özgün değer 'aday_hedef_madde'de saklanır.
        madde_goster = madde
        if tur == 'mülga kanuna atıf':
            numaralar = madde if isinstance(madde, list) else [madde]
            kalan = [n for n in numaralar if n and re.search(rf'(?<!\d){re.escape(str(n).split("/")[0])}(?!\d)', qa)]
            if numaralar and not kalan:
                madde_goster = []
        sonuc_lean = None if cakisma else beklenen
        kabul.append(dict(id=i, kaynak_kanun=a['kaynak_kanun'], kaynak_madde=a['kaynak_madde'],
                          hedef_kanun=hedef, hedef_madde=madde_goster, tur=tur, karar=k, sonuc=sonuc_lean, desig=d, teorem_yok_nedeni=teorem_yok,
                          neden=r.get('neden'), alinti_atif=norm(r.get('alinti_atif')),
                          alinti_mulga=norm(r.get('alinti_mulga')), alinti_mulga_kanun=mk,
                          mulga_eden=r.get('mulga_eden'), yollama=y,
                          **({'aday_hedef_madde': madde} if madde_goster != madde else {}),
                          **({'hedef_tur': htur, 'hedef_ad': a.get('hedef_ad')} if htur != 'kanun' else {}),
                          **({'ekleme': 'numarasiz_atif'} if 'numarasiz_atif' in (a.get('etiketler') or []) else {})))

    # --- Lean ---
    lean_kabul = [x for x in kabul if x['sonuc'] is not None]
    hedefler = sorted({x['hedef_kanun'] for x in lean_kabul if x['sonuc'] != 'kanunMulga'})
    mulga_kanunlar = sorted({lean_ad(x) for x in lean_kabul if x['sonuc'] == 'kanunMulga'})
    ortak = set(hedefler) & set(mulga_kanunlar)
    if ortak:
        raise SystemExit(f'Aynı kanun hem bütünüyle mülga hem kısmen yürürlükte modellenmiş: {sorted(ortak)}')
    out = ['import MevzuatLean.Model', 'set_option maxRecDepth 400000', 'namespace Mevzuat.Tarama',
           'open Mevzuat', '']
    for n in mulga_kanunlar:
        ornek = next(x for x in lean_kabul if lean_ad(x) == n and x['sonuc'] == 'kanunMulga')
        kanit = ornek['alinti_mulga'].replace('-/', '- /').replace('/-', '/ -')[:240]
        baslik = f'{ornek["hedef_kanun"]} sayılı Kanun Hükmünde Kararname' if ornek.get('hedef_tur') == 'khk' else f'{n} sayılı Kanun'
        out += [f'/-- {baslik}: bütünüyle mülga ({ornek["mulga_eden"] or "?"}): "{kanit}" -/',
                f'def t_{n} : Kanun := Kanun.mk true .leaf false', '']
    for n in hedefler:
        items = sorted(hedef_maddeleri(n).items())
        out += [f'/-- {n} sayılı Kanun: {len(items)} madde, mevzuat.gov.tr güncel metninden -/',
                f'def t_{n} : Kanun := Kanun.mk false {agac(items)} true', '']
    out.append('end Mevzuat.Tarama')
    open(os.path.join(ROOT, 'MevzuatLean/Gen/TaramaHedefler.lean'), 'w').write('\n'.join(out) + '\n')

    th = ['import MevzuatLean.Gen.TaramaHedefler', 'set_option maxRecDepth 400000',
          'namespace Mevzuat.Tarama.Teoremler', 'open Mevzuat Mevzuat.Tarama', '']
    for x in lean_kabul:
        ad = f'a{x["id"]:03d}_{x["kaynak_kanun"]}_{lean_ad(x)}_{x["desig"] // 100 if x["desig"] else "k"}'
        x['teorem'] = f'Mevzuat.Tarama.Teoremler.{ad}'
        acik = f'{x["kaynak_kanun"]} m. {x["kaynak_madde"]} → {"KHK " if x.get("hedef_tur") == "khk" else ""}{x["hedef_kanun"]}' + (
            f' m. {x["hedef_madde"]}' if x['desig'] else '')
        th += [f'/-- Aday {x["id"]}: {acik} -/',
               f'theorem {ad} : sonuc t_{lean_ad(x)} ⟨{x["id"]}, {x["desig"]}⟩ = .{x["sonuc"]} := by decide +kernel', '']
    th.append('end Mevzuat.Tarama.Teoremler')
    open(os.path.join(ROOT, 'MevzuatLean/Gen/TaramaTeoremler.lean'), 'w').write('\n'.join(th) + '\n')

    json.dump(dict(kabul=kabul, reddedilen=red), open(os.path.join(ROOT, 'results/dogrulanan.json'), 'w'),
              ensure_ascii=False, indent=1)
    with open(os.path.join(ROOT, 'results/dogrulanan.csv'), 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['id', 'oncelik', 'kaynak_kanun', 'kaynak_madde', 'hedef_kanun', 'hedef_madde', 'tur', 'sonuc',
                    'neden', 'alinti_atif', 'alinti_mulga', 'mulga_eden', 'yollama', 'teorem', 'hedef_tur'])
        for x in kabul:
            hm = x['hedef_madde']
            w.writerow([x['id'], 'Yüksek' if x['karar'] == 'gercek_yollamasiz' else 'Orta/Düşük', x['kaynak_kanun'],
                        x['kaynak_madde'], x['hedef_kanun'], ', '.join(hm) if isinstance(hm, list) else hm, x['tur'], x['sonuc'], x['neden'],
                        x['alinti_atif'], x['alinti_mulga'], x['mulga_eden'],
                        (x['yollama'] or {}).get('hukum', ''), x.get('teorem') or ('teorem yok: ' + (x.get('teorem_yok_nedeni') or '')),
                        x.get('hedef_tur', 'kanun')])
    print(f'kabul {len(kabul)} (Lean teoremi {len(lean_kabul)}; teoremsiz {len(kabul) - len(lean_kabul)}); '
          f'reddedilen {len(red)}; hedef kanun {len(hedefler)}; mülga kanun {len(mulga_kanunlar)}')


if __name__ == '__main__':
    main()
