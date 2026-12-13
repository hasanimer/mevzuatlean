"""Tam külliyat taraması, v2: aday üretir ve her adaya süzgeç etiketlerini yazar (eleme yapmaz).

Kullanım: python3 scripts/tarama_v2.py
Çıktı  : results/adaylar_ham.json  (her aday için `etiketler` listesi)

v1 (`tarama_tum.py`) aynı kanun içi atıfların tamamını eliyordu. O gün ana oturumun elle yazdığı 31 satırlık
(kaynak kanun, hedef kanun, madde) kontrol listesinden 3'ünü yakalıyordu; liste sonra `duyarlilik.py` içinde 39 atıf
çiftine (28 bulgu) oturtuldu ve bu ölçümde v1 2 çifti yakalar. Burada etiketler ayrı tutulur; hangi etiketin hangi bilinen bulguyu elediği ölçülür.
"""
import glob
import json
import os
import pickle
import re
import sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS = os.path.join(ROOT, 'corpus')
os.environ['MEVZUAT_TXT'] = CORPUS
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import scan  # noqa: E402


def yukle():
    onbellek = os.path.join(CORPUS, '_ayristirma.pkl')
    kan = json.load(open(os.path.join(CORPUS, '_kanunlar.json')))
    if os.path.exists(onbellek):
        return kan, pickle.load(open(onbellek, 'rb'))
    corpus = {}
    for k in kan:
        n = str(k['no'])
        f = os.path.join(CORPUS, f'{n}.txt')
        if os.path.exists(f) and os.path.getsize(f) > 300:
            corpus[n] = scan.load(n)
    # Numarası iki kanunda ortak olanların 1960 öncesi sürümü (scripts/t3_cakisma.py): anahtar '<no>t3'.
    # Bu anahtar yalnızca KAYNAK olarak taranır; sayıyla yapılan atıflar eskisi gibi yeni seriye çözülür.
    for f in sorted(glob.glob(os.path.join(CORPUS, '*t3.txt'))):
        n = os.path.basename(f)[:-4]
        if os.path.getsize(f) > 300:
            corpus[n] = scan.load(n)
    pickle.dump(corpus, open(onbellek, 'wb'))
    return kan, corpus


def mulga_kanunlar(kan, corpus):
    """Bütünüyle mülga kanun numaraları: sabit küme + Bedesten MULGA listesi + külliyatta kaldırma cümlesi."""
    cur = {str(k['no']) for k in kan}
    mul = json.load(open(os.path.join(CORPUS, '_mulga.json'))) if os.path.exists(
        os.path.join(CORPUS, '_mulga.json')) else []
    s = set(scan.MULGA_LAW) | ({str(m['no']) for m in mul} - cur)
    # "N sayılı ... Kanun ... yürürlükten kaldırılmıştır" cümlesi olup yürürlükteki listede olmayan numaralar
    kaldirilan = Counter()
    for n in corpus:
        t = re.sub(r'\s+', ' ', open(os.path.join(CORPUS, f'{n}.txt'), encoding='utf-8', errors='ignore').read())
        for m in re.finditer(r'(\d{3,4}) sayılı ([^.;]{0,120}?)Kanun[^.;]{0,160}?yürürlükten kaldırılmıştır', t):
            if m.group(1) not in cur and 'Kararname' not in m.group(2):
                kaldirilan[m.group(1)] += 1
    return s | set(kaldirilan), kaldirilan


def etiketle(c, corpus, kan, degistiren, uygulama):
    """Bir adaya süzgeç etiketleri ver (eleme yapma)."""
    e = []
    ctx = c['ctx']
    s = c['src_art']
    ayni = c['target_law'] == c['src_law']
    if ayni:
        e.append('ayni_kanun')
    if s.upper().startswith(('GEÇİCİ', 'GEÇICI', 'EK')):  # Python 'Geçici'.upper() = 'GEÇICI' (noktasız I)
        e.append('gecici_ek_kaynak')
    if re.search(r'yürürlüğe\s+gir|yürütür', ctx, re.I):
        e.append('yururluk_baglami')
    # bilinçli mülga/yürürlükte iken kalıbı: atıf rakamından hemen önce
    if re.search(r'(mülga|yürürlükten\s+kaldırılan|yürürlükteki|yürürlükte\s+iken|yürürlükte\s+bulunan)[^.]{0,50}$',
                 ctx[:ctx.find(' ') if False else 150], re.I):
        e.append('bilincli_mulga_ifadesi')
    if c['src_law'] in degistiren:
        e.append('degistiren_kanun')
    if c['src_law'] in uygulama:
        e.append('uygulama_kanunu')
    return e


ELE = {'degistiren_kanun', 'yururluk_baglami', 'bilincli_mulga_ifadesi', 'uygulama_kanunu'}


def politika(out):
    """Elenecek etiketler: `duyarlilik.py` listesindeki 39 atıf çiftinin (28 bulgu) hiçbirinde yok. `ayni_kanun` ve `gecici_ek_kaynak` ELENMEZ
    (listedeki bulguların 12'sinde var); yalnızca aynı kanun içi `hedef madde yok` ayrıştırma gürültüsüdür.

    Kimlik sürekliliği: v1 ve v2 dosyaları donmuştur (ajan çıktıları bu kimliklere bağlıdır). Yeni adaylar,
    mevcut en büyük kimliğin ardından `adaylar_v3.json` dosyasına eklenir; mevcut v3 kimlikleri değişmez."""
    def anahtar(x):
        return (x['kaynak_kanun'], x['kaynak_madde'], x['hedef_kanun'], str(x['hedef_madde']), x['tur'])

    def oku(ad):
        p = os.path.join(ROOT, 'results', ad)
        return json.load(open(p))['aday'] if os.path.exists(p) else None

    v1 = oku('adaylar_tum.json')
    v2 = oku('adaylar_v2.json')
    v3 = oku('adaylar_v3.json') or []
    kimlik = {anahtar(x): i for i, x in enumerate(v1)}
    for x in (v2 or []) + v3:
        kimlik[anahtar(x)] = x['id']
    sonraki = max([len(v1) - 1] + [x['id'] for x in (v2 or []) + v3]) + 1
    kalan = [x for x in out if not (set(x['etiketler']) & ELE)
             and not ('ayni_kanun' in x['etiketler'] and x['tur'] == 'hedef madde yok')]
    yeni = []
    sira = {'hedef mülga': 0, 'mülga kanuna atıf': 1, 'hedef madde yok': 2}
    for x in sorted(kalan, key=lambda x: (sira[x['tur']], x['hedef_kanun'], x['kaynak_kanun'], x['kaynak_madde'])):
        if anahtar(x) in kimlik:
            continue
        yeni.append(dict(id=sonraki, **x))
        sonraki += 1
    hedef = 'adaylar_v3.json' if v2 is not None else 'adaylar_v2.json'
    liste = (v3 + yeni) if v2 is not None else yeni
    ekler = {}
    p_eski = os.path.join(ROOT, 'results', hedef)
    if os.path.exists(p_eski):  # betiğin yazmadığı anahtarlar (elle eklenenlerin açıklaması) silinmesin
        ekler = {k: v for k, v in json.load(open(p_eski)).items()
                 if k not in ('not_', 'politika_elenen_etiketler', 'politika_kalan', 'yeni_adet', 'toplam_adet', 'aday')}
    json.dump(dict(not_='DOĞRULANMAMIŞ ADAYLAR (v2 süzgeci; önceki listelerde olmayanlar, kimlikler önceki listelerin sonundan devam eder)',
                   politika_elenen_etiketler=sorted(ELE), politika_kalan=len(kalan), yeni_adet=len(yeni),
                   toplam_adet=len(liste), aday=liste, **ekler),
              open(os.path.join(ROOT, 'results', hedef), 'w'), ensure_ascii=False, indent=1)
    print('politika sonrası', len(kalan), f'; {hedef} içinde yeni', len(yeni), Counter(y['tur'] for y in yeni))


DEGISTIREN_GUCLU = r'DEĞİŞİKLİK YAPILMASINA|DEĞİŞTİRİLMESİNE|DAİR (?:BAZI )?KANUNLARDA|YÜRÜRLÜKTEN KALDIR'


def degistiren_mi(ad):
    """Kanun, başka kanunları değiştiren/kaldıran bir kanun mu? (adayları 'degistiren_kanun' etiketiyle elenir)

    Adında 'KANUN HÜKMÜNDE KARARNAME' geçen kanunlardan yalnız KHK'yi KABUL eden kanunlar ('…KARARNAMENİN [DEĞİŞTİRİLEREK]
    KABUL EDİLMESİNE DAİR KANUN') bu etiketi almaz: metinleri KHK'nin özgün hükümleridir, değiştirme komutu değil
    (7075 m. 1, 4539 m. 3). Önceki sürümde bu kanunların hepsi elenmişti. Adında değişiklik/kaldırma ifadesi de olan
    karma adlar (…KABULÜ İLE BAZI KANUNLARDA DEĞİŞİKLİK YAPILMASINA DAİR) önceki gibi etiketlenir."""
    ad = ad.upper()
    if re.search(DEGISTIREN_GUCLU, ad):
        return True
    if 'KANUN HÜKMÜNDE KARARNAME' not in ad:
        return False
    # KHK'yi kabul eden kanun: adında başka bir değiştirme ifadesi de yoksa özgün hüküm sayılır (3670 ve 3520 gibi
    # '…KANUNLARDA DEĞİŞİKLİK YAPILMASI HAKKINDA KHK'nin kabulü' adları önceki gibi etiketli kalır).
    return 'KABUL' not in ad or re.search(r'DEĞİŞİKLİK YAPILMASI|DEĞİŞTİRİLMESİ|KANUNLARDA DEĞİŞİK', ad) is not None


def main():
    kan, corpus = yukle()
    mulga, kaldirilan = mulga_kanunlar(kan, corpus)
    scan.MULGA_LAW = set(scan.MULGA_LAW) | mulga
    degistiren = {str(k['no']) for k in kan if degistiren_mi(k['ad'])}
    uygulama = {str(k['no']) for k in kan if re.search(
        r'YÜRÜRLÜK VE UYGULAMA|UYGULAMA ŞEKLİ|YÜRÜRLÜĞE KONULMASI|UYGULAMA KANUNU', k['ad'].upper())}
    refs = scan.scan(corpus)
    cand = []
    for r in refs:
        L = r['target_law']
        if L in scan.MULGA_LAW and L not in corpus:
            cand.append({**r, 'kind': 'mülga kanuna atıf'})
            continue
        if L in corpus:
            for x in r['nums']:
                if x not in corpus[L]:
                    cand.append({**r, 'kind': 'hedef madde yok', 'num': x})
                elif corpus[L][x][1]:
                    cand.append({**r, 'kind': 'hedef mülga', 'num': x})
    out = []
    seen = set()
    for c in cand:
        key = (c['src_law'], c['src_art'], c['target_law'], c.get('num'), c['kind'], c['ctx'][:80])
        if key in seen:
            continue
        seen.add(key)
        out.append(dict(kaynak_kanun=c['src_law'], kaynak_madde=c['src_art'], hedef_kanun=c['target_law'],
                        hedef_madde=c.get('num') or c['nums'], tur=c['kind'], atif_biçimi=c['how'],
                        baglam=c['ctx'], etiketler=etiketle(c, corpus, kan, degistiren, uygulama)))
    politika(out)
    json.dump(dict(indirilen_kanun=len(corpus), cikarilan_atif=len(refs), mulga_kanun_sayisi=len(scan.MULGA_LAW),
                   turetilen_mulga=sorted(kaldirilan, key=int), aday=out),
              open(os.path.join(ROOT, 'results', 'adaylar_ham.json'), 'w'), ensure_ascii=False, indent=1)
    print('kanun', len(corpus), 'atıf', len(refs), 'ham aday', len(out), 'mülga kanun', len(scan.MULGA_LAW))
    print(Counter(o['tur'] for o in out))
    print(Counter(t for o in out for t in o['etiketler']))


if __name__ == '__main__':
    main()
