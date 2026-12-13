#!/usr/bin/env python3
"""Ek okuma turu: ana taramanın dışında kalan adayları aynı yöntemle okutur ve kodla kabul eder.

Aday kaynağı:
- G<n>: kanun dışı norm türlerinden (KHK, CBK, yönetmelik, tüzük) çıkarılan adaylar; eleme politikasından
  geçenler (`results/genis/adaylar.json`, `scripts/genis_tarama.py` üretir).

Okumayı dil modeli ajanları yapar (`results/dogrulama/TALIMAT.md` kuralları; `results/ek_okuma/TALIMAT_EK.md`).
Kabulü kod yapar: atıf alıntısı kaynak metinde, mülgalık alıntısı bir metinde, yollama alıntısı bir metinde birebir
(boşluk ve dipnot imleri normalleştirilerek) bulunmalıdır. Ana bulgu kümesine (results/dogrulanan.json) KARIŞTIRILMAZ;
sonuçlar ayrı bir katman olarak `results/ek_okuma/` altında durur. İnsan incelemesi değildir.

Kullanım:
  python3 scripts/ek_okuma.py hazirla [--parti 24]   adaylar.json ve girdi_<k>.json dosyalarını yazar (var olanı ezmez)
  python3 scripts/ek_okuma.py kontrol results/ek_okuma/cikti_<k>.json
  python3 scripts/ek_okuma.py kabul                  kabul.json ve ozet.json yazar
"""
import glob
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dogrulanan_uret as D  # noqa: E402

ROOT = D.ROOT
KLASOR = os.path.join(ROOT, 'results', 'ek_okuma')
GENIS = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))
KARARLAR = ('gercek_yollamasiz', 'gercek_yollamali', 'sahte', 'belirsiz')
# genis_tarama hedef türü -> kulliyat_genis klasörü
HEDEF_KLASOR = {'khk': 'KHK', 'cb_kararname': 'CB_KARARNAME', 'cb_yonetmelik': 'CB_YONETMELIK',
                'yonetmelik': 'YONETMELIK', 'tuzuk': 'TUZUK', 'kky': 'KKY'}


def genis_metin(tur, no, tertip=None):
    """kulliyat_genis/<TUR>/<no>_<tertip>.txt; tertip verilmezse o numaranın ilk dosyası."""
    desen = f'{no}_{tertip}.txt' if tertip not in (None, '') else f'{no}_*.txt'
    for f in sorted(glob.glob(os.path.join(GENIS, tur, desen))):
        return D.norm(open(f, encoding='utf-8', errors='ignore').read())
    return ''


_genis_hepsi = None


def genis_tum():
    global _genis_hepsi
    if _genis_hepsi is None:
        _genis_hepsi = {}
        for f in glob.glob(os.path.join(GENIS, '*', '*.txt')):
            _genis_hepsi[os.path.relpath(f, GENIS)] = D.norm(open(f, encoding='utf-8', errors='ignore').read())
    return _genis_hepsi


def herhangi_metinde(alinti):
    """Alıntıyı kanun külliyatında, kaldıran/KHK/TBMM metinlerinde ve geniş külliyatta arar; bulunduğu yeri döndürür."""
    a = D.norm(alinti)
    if len(a) < 25:
        return None
    yer = D.hicbirinde_var(a)
    if yer:
        return yer
    for ad, t in genis_tum().items():
        if a in t:
            return 'genis:' + ad
    return None


def kaynak_metni(a):
    if a.get('kaynak_tur'):  # geniş aday
        return genis_metin(a['kaynak_tur'], a['kaynak_no'], a.get('kaynak_tertip'))
    return D.metin(a['kaynak_kanun'])


def adaylari_yukle():
    p = os.path.join(KLASOR, 'adaylar.json')
    return {x['id']: x for x in json.load(open(p))['aday']} if os.path.exists(p) else {}


def hazirla(parti=24):
    os.makedirs(KLASOR, exist_ok=True)
    p = os.path.join(KLASOR, 'adaylar.json')
    if os.path.exists(p):
        sys.exit('results/ek_okuma/adaylar.json zaten var; kimlikler donmuştur, ezilmez.')
    out = []
    g = json.load(open(os.path.join(ROOT, 'results', 'genis', 'adaylar.json')))
    kalan = set(g['politika_kalan_kimlikler'])
    for x in g['aday']:
        if x['id'] in kalan:
            out.append(dict({k: v for k, v in x.items() if k != 'id'}, id=f'G{x["id"]}', kume='genis', genis_id=x['id']))
    # aynı hedefe gidenler aynı partide okunur (verimlilik)
    out.sort(key=lambda x: (x['kume'], str(x.get('hedef_tur') or 'kanun'), str(x['hedef_kanun']), str(x['kaynak_kanun'])))
    json.dump(dict(not_='DOĞRULANMAMIŞ ek adaylar (okuma turu). Kimlikler donmuştur.', toplam=len(out), aday=out),
              open(p, 'w'), ensure_ascii=False, indent=1)
    for k in range(0, len(out), parti):
        json.dump(out[k:k + parti], open(os.path.join(KLASOR, f'girdi_{k // parti + 1}.json'), 'w'), ensure_ascii=False, indent=1)
    print('aday', len(out), 'parti', (len(out) + parti - 1) // parti)


def denetle(r, a):
    """Bir kararın kanıtlarını denetler; sorun listesi döndürür (boş = kabul edilebilir)."""
    hata = []
    if r.get('karar') not in KARARLAR:
        return [f'geçersiz karar {r.get("karar")!r}']
    if r['karar'] in ('sahte', 'belirsiz'):
        return [] if (r.get('neden') or '').strip() else ['neden boş']
    qa = D.norm(r.get('alinti_atif'))
    if len(qa) < 25 or qa not in kaynak_metni(a):
        hata.append('alinti_atif kaynak metinde birebir yok')
    qm = D.norm(r.get('alinti_mulga'))
    if len(qm) < 25:
        hata.append('alinti_mulga 25 karakterden kısa')
    elif herhangi_metinde(qm) is None:
        mulga_ok = a.get('tur') in ('mülga kanuna atıf',) and (a.get('hedef_tur') in (None, 'kanun')) \
            and qm in D.mulga_metin(str(a['hedef_kanun']))
        if not mulga_ok:
            hata.append('alinti_mulga hiçbir metinde yok')
    if len(qm) >= 25 and not D.mulga_ifadesi_var(qm):
        hata.append('alinti_mulga mülgalık/kaldırma ifadesi içermiyor')
    if r['karar'] == 'gercek_yollamali':
        y = r.get('yollama') or {}
        if herhangi_metinde(y.get('alinti')) is None:
            hata.append('yollama.alinti hiçbir metinde yok')
    return hata


def kontrol(yol):
    adaylar = adaylari_yukle()
    kayit = json.load(open(yol))
    sorun, sayac = 0, {}
    for r in kayit:
        sayac[r.get('karar')] = sayac.get(r.get('karar'), 0) + 1
        a = adaylar.get(r.get('id'))
        if a is None:
            print('BİLİNMEYEN id', r.get('id'))
            sorun += 1
            continue
        h = denetle(r, a)
        if h:
            sorun += 1
            print('id', r['id'], '|', '; '.join(h))
    print('karar dağılımı:', sayac, '| sorunlu kayıt:', sorun)
    return 1 if sorun else 0


def kabul():
    adaylar = adaylari_yukle()
    kararlar = {}
    for f in sorted(glob.glob(os.path.join(KLASOR, 'cikti_*.json'))):
        for r in json.load(open(f)):
            if r.get('id') in kararlar:
                sys.exit(f'yinelenen karar: {r.get("id")}')
            kararlar[r['id']] = dict(r, _dosya=os.path.basename(f))
    ip = os.path.join(KLASOR, 'ikinci_okuma.json')
    ikinci = {g['id']: g for g in json.load(open(ip))['gorusler']} if os.path.exists(ip) else {}

    def uyum(karar, g):
        if g is None:
            return 'ikinci_okuma_yok'
        return 'uyusuyor' if karar.startswith('gercek') == g['ikinci_karar'].startswith('gercek') else 'gorus_ayriligi'

    kabul_, red, reddedilen_kanit = [], [], []
    for i, a in adaylar.items():
        r = kararlar.get(i)
        if r is None:
            continue
        h = denetle(r, a)
        temel = dict(id=i, kume=a['kume'], kaynak_tur=a.get('kaynak_tur') or 'KANUN', kaynak_kanun=a['kaynak_kanun'],
                     kaynak_madde=a['kaynak_madde'], hedef_tur=a.get('hedef_tur') or 'kanun', hedef_kanun=a['hedef_kanun'],
                     hedef_madde=a['hedef_madde'], tur=a['tur'], karar=r['karar'], neden=r.get('neden'),
                     yz_okumasi=True, insan_dogrulama='incelenmedi',
                     ikinci_okuma=({k: ikinci[i][k] for k in ('ikinci_karar', 'gerekce')} if i in ikinci else None),
                     iki_okuma_uyumu=uyum(r['karar'], ikinci.get(i)))
        if r['karar'] in ('gercek_yollamasiz', 'gercek_yollamali'):
            if h:
                reddedilen_kanit.append(dict(temel, kanit_sorunu=h))
                continue
            kabul_.append(dict(temel, alinti_atif=r.get('alinti_atif'), alinti_mulga=r.get('alinti_mulga'),
                               mulga_eden=r.get('mulga_eden'), yollama=r.get('yollama')))
        else:
            red.append(temel)
    # Dağılımlar okunan bütün kayıtları sayar (kanıtı tutmayanlar dâhil): toplamı `okunan` ile aynıdır.
    say = {}
    for x in kabul_ + red + reddedilen_kanit:
        k = (x['kume'], x['karar'])
        say['/'.join(k)] = say.get('/'.join(k), 0) + 1
    iki = {}
    for x in kabul_ + red + reddedilen_kanit:
        durum = 'kabul' if x in kabul_ else 'kanit_tutmadi' if x in reddedilen_kanit else 'red'
        k = f"{x['kume']}/{durum}/{x['iki_okuma_uyumu']}"
        iki[k] = iki.get(k, 0) + 1
    ozet = dict(aday=len(adaylar), okunan=len(kararlar), kabul=len(kabul_), red=len(red),
                kaniti_tutmayan=len(reddedilen_kanit), dagilim=dict(sorted(say.items())),
                iki_okumada_gercek=sum(1 for x in kabul_ if x['iki_okuma_uyumu'] == 'uyusuyor'),
                gorus_ayriligi_kabulde=sum(1 for x in kabul_ if x['iki_okuma_uyumu'] == 'gorus_ayriligi'),
                gorus_ayriligi_redde=sum(1 for x in red if x['iki_okuma_uyumu'] == 'gorus_ayriligi'),
                ikinci_okuma_dagilimi=dict(sorted(iki.items())),
                ikinci_okuma_kapsami='İkinci okuyucu ilk okumada gerçek denen bütün kayıtları ve her partiden rastgele 4 sahte kaydı okudu.',
                not_='Dil modeli okuması, kodla alıntı denetimi. İnsan incelemesi değildir. Ana bulgu sayılarına eklenmez.')
    json.dump(dict(ozet=ozet, kabul=kabul_, reddedilen=red, kaniti_tutmayan=reddedilen_kanit),
              open(os.path.join(KLASOR, 'kabul.json'), 'w'), ensure_ascii=False, indent=1)
    json.dump(ozet, open(os.path.join(KLASOR, 'ozet.json'), 'w'), ensure_ascii=False, indent=1)
    print(json.dumps(ozet, ensure_ascii=False, indent=1))


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    if sys.argv[1] == 'hazirla':
        hazirla(int(sys.argv[3]) if len(sys.argv) > 3 and sys.argv[2] == '--parti' else 24)
    elif sys.argv[1] == 'kontrol':
        sys.exit(kontrol(sys.argv[2]))
    elif sys.argv[1] == 'kabul':
        kabul()
    else:
        sys.exit(__doc__)
