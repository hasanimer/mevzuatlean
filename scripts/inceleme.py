#!/usr/bin/env python3
"""İnsan denetimi altyapısı: inceleme kuyruğu, karar kaydı, son durum, örneklem ve ölçüm.

Veri: inceleme/kayitlar.jsonl (yalnız ekleme yapılır; satır silinmez, değiştirilmez). Her satır bir JSON nesnesidir:
  {"kimlik": "ML-A1029", "inceleyen": "<takma ad>", "tarih": "2026-12-12T10:00:00+03:00", "durum": "Doğrulandı",
   "gerekce": "...", "kaynak": "<okunan resmî kaynak: RG sayısı, mevzuat.gov.tr bağlantısı...>", "rol": "insan"}
  rol: 'insan' ya da 'yz'. Yapay zekâ (dil modeli) incelemesi 'yz' ile işaretlenir ve hiçbir sayımda insan sayılmaz.
  inceleyen: takma ad ya da kısa kimlik; ad-soyad, e-posta gibi kişisel veri yazılmaz.

Durumlar: İncelenmedi, Doğrulandı, Yanlış pozitif, Yollama bulundu, Ek araştırma gerekli, Görüş ayrılığı var.

Komutlar:
  kuyruk     İnsan incelemesi bekleyen kayıtlar, öncelik sırasıyla (ilk sıra: yollamasız tarama bulguları).
  kaydet     Bir inceleme kararını kayitlar.jsonl dosyasına ekler.
  durum      Her kayıt için son durum; farklı insanlar farklı karar verdiyse görüş ayrılığı.
  orneklem   Rastgele ya da tabakalı örneklem çeker (sabit tohum); inceleme/orneklemler/<ad>.json.
  olc        Örneklemde kesinlik (precision), Wilson ve Clopper-Pearson güven aralıkları, tabakalı ağırlıklı tahmin.
             Yeterli insan verisi yoksa sayı üretmez ('yetersiz veri: n=0'). Duyarlılık (recall) için bağımsız,
             insan eliyle doğrulanmış bir bilinen-pozitif listesi gerekir; yoksa 'ölçülemez'.
  form       Hukukçunun doldurabileceği CSV formu: inceleme/inceleme_formu.csv.
  formdan    Doldurulmuş formdaki karar satırlarını kayitlar.jsonl dosyasına ekler (rol 'insan').

Girdi: results/denetim/bulgu_denetimi.json (scripts/denetim_motoru.py üretir). Ağa çıkmaz.
"""
import argparse
import csv
import datetime
import hashlib
import json
import math
import os
import random
import re
import statistics
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DENETIM = os.path.join(ROOT, 'results', 'denetim', 'bulgu_denetimi.json')
INCELEME = os.path.join(ROOT, 'inceleme')
KAYITLAR = os.path.join(INCELEME, 'kayitlar.jsonl')
ORNEKLEMLER = os.path.join(INCELEME, 'orneklemler')
FORM = os.path.join(INCELEME, 'inceleme_formu.csv')
VARSAYILAN_TOHUM = 20261212

DURUMLAR = ('İncelenmedi', 'Doğrulandı', 'Yanlış pozitif', 'Yollama bulundu', 'Ek araştırma gerekli',
            'Görüş ayrılığı var')
KARAR_DURUMLARI = ('Doğrulandı', 'Yanlış pozitif', 'Yollama bulundu')
COZULMUS = KARAR_DURUMLARI
DURUM_KISA = {'incelenmedi': 'İncelenmedi', 'dogrulandi': 'Doğrulandı', 'yanlis_pozitif': 'Yanlış pozitif',
              'yollama_bulundu': 'Yollama bulundu', 'ek_arastirma': 'Ek araştırma gerekli',
              'gorus_ayriligi': 'Görüş ayrılığı var'}
ROLLER = ('insan', 'yz')
ONCELIK_SIRASI = ('Kritik', 'Yüksek', 'Belirsiz', 'Orta', 'Tarihsel/geçiş hükmü', 'Düşük', 'Yanlış pozitif')
TAKMA_AD = re.compile(r'^[A-Za-z0-9ÇĞİÖŞÜçğıöşü_.-]{2,40}$')


# ---------------------------------------------------------------- güven aralıkları

def z_degeri(guven):
    return statistics.NormalDist().inv_cdf(1 - (1 - guven) / 2)


def wilson(x, n, guven=0.95):
    """Wilson skor aralığı. n=0 ise None (sayı üretilmez)."""
    if n <= 0:
        return None
    z = z_degeri(guven)
    p = x / n
    payda = 1 + z * z / n
    merkez = (p + z * z / (2 * n)) / payda
    yari = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / payda
    return (max(0.0, merkez - yari), min(1.0, merkez + yari))


def _binom_cdf(k, n, p):
    """P(X <= k), X ~ Bin(n, p); log-gama ile."""
    if k < 0:
        return 0.0
    if k >= n:
        return 1.0
    if p <= 0:
        return 1.0
    if p >= 1:
        return 0.0
    lp, lq = math.log(p), math.log1p(-p)
    toplam = 0.0
    for i in range(k + 1):
        toplam += math.exp(math.lgamma(n + 1) - math.lgamma(i + 1) - math.lgamma(n - i + 1) + i * lp + (n - i) * lq)
    return min(1.0, toplam)


def _ikiye_bol(f, hedef, artan, alt=0.0, ust=1.0, tekrar=200):
    for _ in range(tekrar):
        orta = (alt + ust) / 2
        deger = f(orta)
        if (deger < hedef) == artan:
            alt = orta
        else:
            ust = orta
    return (alt + ust) / 2


def clopper_pearson(x, n, guven=0.95):
    """Clopper-Pearson (kesin) aralık. n=0 ise None."""
    if n <= 0:
        return None
    a = (1 - guven) / 2
    if x == 0:
        alt = 0.0
    else:   # P(X >= x; p) = a; p ile artar
        alt = _ikiye_bol(lambda p: 1 - _binom_cdf(x - 1, n, p), a, artan=True)
    if x == n:
        ust = 1.0
    else:   # P(X <= x; p) = a; p ile azalır
        ust = _ikiye_bol(lambda p: _binom_cdf(x, n, p), a, artan=False)
    return (alt, ust)


# ---------------------------------------------------------------- veri

def denetim_yukle(yol=DENETIM):
    if not os.path.exists(yol):
        raise SystemExit(f'{os.path.relpath(yol, ROOT)} yok; önce: python3 scripts/denetim_motoru.py')
    with open(yol, encoding='utf-8') as f:
        return json.load(f)


def sha256(yol):
    with open(yol, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def kayitlari_oku(yol=KAYITLAR):
    out = []
    if not os.path.exists(yol):
        return out
    with open(yol, encoding='utf-8') as f:
        for i, satir in enumerate(f):
            if satir.strip():
                k = json.loads(satir)
                k['_sira'] = i
                out.append(k)
    return out


def son_durumlar(kayitlar):
    """Kimlik başına son durum. Yalnız rol='insan' kayıtları sayılır; 'yz' kayıtları ayrıca raporlanır.

    Görüş ayrılığı: her insan inceleyenin son kararı alınır; KARAR_DURUMLARI içinden birbirinden farklı iki ya da
    daha çok karar varsa son durum 'Görüş ayrılığı var' olur.
    """
    gruplar = {}
    for k in kayitlar:
        gruplar.setdefault(k['kimlik'], []).append(k)
    out = {}
    for kim, ks in gruplar.items():
        ks = sorted(ks, key=lambda k: (k.get('tarih') or '', k.get('_sira', 0)))
        insan = [k for k in ks if k.get('rol') == 'insan']
        yz = [k for k in ks if k.get('rol') != 'insan']
        kisi_son = {}
        for k in insan:
            kisi_son[k['inceleyen']] = k
        kararlar = {k['durum'] for k in kisi_son.values() if k['durum'] in KARAR_DURUMLARI}
        ayrilik = len(kararlar) > 1
        son = 'Görüş ayrılığı var' if ayrilik else (insan[-1]['durum'] if insan else 'İncelenmedi')
        out[kim] = {'son_durum': son, 'gorus_ayriligi': ayrilik,
                    'insan_kararlari': {i: k['durum'] for i, k in sorted(kisi_son.items())},
                    'insan_inceleme_sayisi': len(insan),
                    'yz_son_durum': yz[-1]['durum'] if yz else None, 'yz_inceleme_sayisi': len(yz)}
    return out


def durum_coz(s):
    if s in DURUMLAR:
        return s
    k = DURUM_KISA.get((s or '').strip().lower())
    if k:
        return k
    raise ValueError(f"geçersiz durum: {s!r}; geçerli: {', '.join(DURUMLAR)} ya da {', '.join(DURUM_KISA)}")


def inceleyen_dogrula(ad):
    if not ad or not TAKMA_AD.match(ad) or '@' in ad:
        raise ValueError('inceleyen bir takma ad olmalı (2-40 karakter, boşluksuz; harf, rakam, _ . -). '
                         'Ad-soyad ya da e-posta yazmayın.')
    return ad


def kayit_olustur(kimlik, inceleyen, durum, gerekce, kaynak, rol, tarih=None, gecerli_kimlikler=None):
    if gecerli_kimlikler is not None and kimlik not in gecerli_kimlikler:
        raise ValueError(f'bilinmeyen kimlik: {kimlik}')
    if rol not in ROLLER:
        raise ValueError(f"rol 'insan' ya da 'yz' olmalı: {rol!r}")
    durum = durum_coz(durum)
    if durum == 'İncelenmedi':
        raise ValueError("'İncelenmedi' bir karar değildir; kaydedilmez.")
    if rol == 'insan':
        inceleyen_dogrula(inceleyen)
    elif not inceleyen:
        raise ValueError('yz kaydında inceleyen olarak model adı yazılmalı.')
    if not (gerekce or '').strip():
        raise ValueError('gerekçe boş olamaz.')
    if durum in ('Doğrulandı', 'Yanlış pozitif', 'Yollama bulundu') and not (kaynak or '').strip():
        raise ValueError('karar için okunan kaynak (ör. Resmî Gazete künyesi ya da mevzuat.gov.tr bağlantısı) yazılmalı.')
    return {'kimlik': kimlik, 'inceleyen': inceleyen,
            'tarih': tarih or datetime.datetime.now().astimezone().isoformat(timespec='seconds'),
            'durum': durum, 'gerekce': gerekce.strip(), 'kaynak': (kaynak or '').strip(), 'rol': rol}


def kayit_ekle(kayit, yol=KAYITLAR):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    with open(yol, 'a', encoding='utf-8') as f:
        f.write(json.dumps(kayit, ensure_ascii=False) + '\n')


# ---------------------------------------------------------------- kuyruk

def kuyruk_olustur(denetim, durumlar):
    """İnsanca çözülmemiş kayıtlar. Sıra: (1) tarama yollamasız, (2) öncelik düzeyi, (3) küme, (4) numara."""
    out = []
    for k in denetim['kayitlar']:
        d = durumlar.get(k['kimlik'], {}).get('son_durum', 'İncelenmedi')
        if d in COZULMUS:
            continue
        yollamasiz = k['proje_karari'] == 'gercek_yollamasiz'
        out.append((0 if yollamasiz else 1, ONCELIK_SIRASI.index(k['oncelik']['duzey']),
                    {'tarama_kabul': 0, 'hat_oncesi': 1, 'tarama_belirsiz': 2}[k['kume']],
                    int(re.sub(r'\D', '', k['kimlik'])), k, d))
    out.sort(key=lambda t: t[:4])
    return [(t[4], t[5], t[0] == 0) for t in out]


def hedef_yaz(k):
    h = k['hedef']
    m = h['madde']
    if isinstance(m, list):
        m = ', '.join(m) if m else 'kanun bütünü'
    return f"{h['kanun']} m. {m}" if m else str(h['kanun'])


# ---------------------------------------------------------------- örneklem

def tabaka_degeri(k, tabaka):
    if tabaka == 'karar':
        return k['proje_karari']
    if tabaka == 'tur':
        return k['tur'] or 'bilinmiyor'
    if tabaka == 'oncelik':
        return k['oncelik']['duzey']
    if tabaka == 'yok':
        return 'hepsi'
    raise ValueError(f'bilinmeyen tabaka: {tabaka}')


def paylastir(boyutlar, n):
    """Orantılı paylaştırma (en büyük kalan yöntemi); n >= tabaka sayısıysa her tabakaya en az 1."""
    N = sum(boyutlar.values())
    if n > N:
        raise ValueError(f'örneklem büyüklüğü ({n}) evren büyüklüğünü ({N}) aşıyor')
    anahtarlar = sorted(boyutlar)
    taban = {h: min(boyutlar[h], 1) if n >= len(anahtarlar) else 0 for h in anahtarlar}
    kalan_n = n - sum(taban.values())
    kalan_N = sum(boyutlar[h] - taban[h] for h in anahtarlar)
    if kalan_N == 0:
        return taban
    tam = {h: kalan_n * (boyutlar[h] - taban[h]) / kalan_N for h in anahtarlar}
    pay = {h: taban[h] + int(math.floor(tam[h])) for h in anahtarlar}
    artik = n - sum(pay.values())
    for h in sorted(anahtarlar, key=lambda h: (-(tam[h] - math.floor(tam[h])), h)):
        if artik <= 0:
            break
        if pay[h] < boyutlar[h]:
            pay[h] += 1
            artik -= 1
    return pay


def orneklem_cek(denetim, n, tabaka='yok', tohum=VARSAYILAN_TOHUM, kumeler=('tarama_kabul',)):
    """Belirlenimci (aynı girdi + tohum -> aynı örneklem) basit ya da tabakalı rastgele örneklem."""
    evren = sorted((k for k in denetim['kayitlar'] if k['kume'] in kumeler),
                   key=lambda k: (k['kume'], int(re.sub(r'\D', '', k['kimlik']))))
    gruplar = {}
    for k in evren:
        gruplar.setdefault(tabaka_degeri(k, tabaka), []).append(k['kimlik'])
    boyut = {h: len(v) for h, v in gruplar.items()}
    pay = paylastir(boyut, n)
    rng = random.Random(tohum)
    secilen = {}
    for h in sorted(gruplar):
        secilen[h] = sorted(rng.sample(gruplar[h], pay[h]), key=lambda s: int(re.sub(r'\D', '', s)))
    return {'tohum': tohum, 'tabaka': tabaka, 'kumeler': list(kumeler), 'n': n, 'evren_N': len(evren),
            'tabakalar': {h: {'N': boyut[h], 'n': pay[h], 'kimlikler': secilen[h]} for h in sorted(gruplar)}}


# ---------------------------------------------------------------- ölçüm

def olc(orneklem, durumlar, en_az=10, guven=0.95):
    """Örneklemde kesinlik: Doğrulandı / (Doğrulandı + Yanlış pozitif). Yetersiz veride sayı üretmez."""
    sayac = {d: 0 for d in DURUMLAR}
    tabaka_say = {}
    for h, t in orneklem['tabakalar'].items():
        x = y = 0
        for kim in t['kimlikler']:
            d = durumlar.get(kim, {}).get('son_durum', 'İncelenmedi')
            sayac[d] += 1
            x += d == 'Doğrulandı'
            y += d == 'Yanlış pozitif'
        tabaka_say[h] = {'N': t['N'], 'secilen': t['n'], 'dogrulandi': x, 'yanlis_pozitif': y, 'n': x + y}
    x = sum(v['dogrulandi'] for v in tabaka_say.values())
    n = sum(v['n'] for v in tabaka_say.values())
    out = {'tanim': 'kesinlik = Doğrulandı / (Doğrulandı + Yanlış pozitif); yalnız rol=insan kayıtları. '
                    "'Yollama bulundu', 'Ek araştırma gerekli', 'Görüş ayrılığı var' ve 'İncelenmedi' paydaya girmez, "
                    'ayrıca sayılır.',
           'durum_sayilari': sayac, 'n': n, 'en_az': en_az, 'guven': guven}
    if n < en_az:
        out['kesinlik'] = f'yetersiz veri: n={n}' + (f' (en az {en_az} karar gerekir)' if n else '')
    else:
        out['kesinlik'] = {'nokta': x / n, 'x': x, 'n': n, 'wilson': wilson(x, n, guven),
                           'clopper_pearson': clopper_pearson(x, n, guven)}
    if orneklem['tabaka'] != 'yok':
        bos = [h for h, v in tabaka_say.items() if v['n'] == 0]
        tek = [h for h, v in tabaka_say.items() if v['n'] == 1]
        if n < en_az or bos or tek:
            parca = ([f'n={n}'] if n < en_az else []) \
                + ([f"kararsız tabaka(lar): {', '.join(bos)} (n=0)"] if bos else []) \
                + ([f"tek kararlı tabaka(lar): {', '.join(tek)} (n=1; varyans hesaplanamaz)"] if tek else [])
            out['tabakali'] = 'yetersiz veri: ' + '; '.join(parca)
        else:
            N = sum(v['N'] for v in tabaka_say.values())
            nokta = sum(v['N'] / N * v['dogrulandi'] / v['n'] for v in tabaka_say.values())
            var = 0.0
            for v in tabaka_say.values():
                p = v['dogrulandi'] / v['n']
                fpc = max(0.0, 1 - v['n'] / v['N'])
                var += (v['N'] / N) ** 2 * fpc * p * (1 - p) / (v['n'] - 1)   # Cochran (1977), 5.6
            z = z_degeri(guven)
            se = math.sqrt(var)
            out['tabakali'] = {'nokta': nokta, 'standart_hata': se,
                               'aralik_normal_yaklasik': (max(0.0, nokta - z * se), min(1.0, nokta + z * se)),
                               'not': 'Ağırlık W_h = N_h/N; varyans sonlu evren düzeltmeli, tabaka içi varyansta payda '
                                      'n_h - 1. Tabakada p=0 ya da 1 ise standart hata sıfıra iner; aralık '
                                      'iyimserdir. n_h, tabakada karar verilmiş (Doğrulandı ya da Yanlış pozitif) '
                                      'kayıt sayısıdır.'}
        out['tabakalar'] = tabaka_say
    return out


def duyarlilik(bilinen_yol, denetim, durumlar, en_az=10, guven=0.95):
    """Bilinen-pozitif listesinden duyarlılık. Liste yoksa 'ölçülemez'."""
    if not bilinen_yol:
        return ('ölçülemez: bağımsız, insan eliyle doğrulanmış bir bilinen-pozitif listesi yok '
                '(--bilinen-pozitif ile verilmeli).')
    with open(bilinen_yol, encoding='utf-8') as f:
        liste = json.load(f)

    def anahtar(kk, km, hk, hm):
        return (str(kk), re.sub(r'\s', '', str(km or '')).upper(), str(hk), re.sub(r'\s', '', str(hm or '')).upper())

    bizde = set()
    for k in denetim['kayitlar']:
        hm = k['hedef']['madde']
        for m in (hm if isinstance(hm, list) else [hm]):
            bizde.add(anahtar(k['kaynak']['kanun'], k['kaynak']['madde'], k['hedef']['kanun'], m))
    n = len(liste)
    x = sum(anahtar(b['kaynak_kanun'], b['kaynak_madde'], b['hedef_kanun'], b.get('hedef_madde')) in bizde
            for b in liste)
    if n < en_az:
        return f'yetersiz veri: n={n}'
    return {'x': x, 'n': n, 'nokta': x / n, 'wilson': wilson(x, n, guven),
            'clopper_pearson': clopper_pearson(x, n, guven),
            'not': 'Eşleşme (kaynak kanun, kaynak madde, hedef kanun, hedef madde) üzerinden; liste bu projeden '
                   'bağımsız oluşturulmuş olmalıdır.'}


# ---------------------------------------------------------------- form

FORM_SUTUNLARI = ['sira', 'kimlik', 'oncelik', 'oncelik_gerekcesi', 'proje_karari', 'kaynak', 'hedef',
                  'atif_cumlesi', 'mulgalik_notu', 'kaldiran', 'yollama_durumu', 'model_gerekcesi_yz',
                  'karar', 'karar_gerekcesi', 'okunan_kaynak', 'inceleyen', 'tarih']


def form_satirlari(denetim, durumlar):
    satirlar = []
    for i, (k, d, _) in enumerate(kuyruk_olustur(denetim, durumlar), 1):
        kaynak = f"{k['kaynak']['kanun']} m. {k['kaynak']['madde']}" if k['kaynak']['kanun'] else (
            k.get('atif_yapan') or '')
        if k['kume'] == 'hat_oncesi':
            kaynak = k.get('atif_yapan') or kaynak
        hedef = k.get('atif_yapilan') if k['kume'] == 'hat_oncesi' else hedef_yaz(k)
        satirlar.append({
            'sira': i, 'kimlik': k['kimlik'], 'oncelik': k['oncelik']['duzey'],
            'oncelik_gerekcesi': ' '.join(k['oncelik']['gerekce'])[:500],
            'proje_karari': k['proje_karari'], 'kaynak': kaynak, 'hedef': hedef,
            'atif_cumlesi': k.get('atif_cumlesi') or '(özgün cümle kayıtlı değil; kaynak hükmü okuyun)',
            'mulgalik_notu': k.get('mulgalik_notu') or '',
            'kaldiran': k.get('mulga_eden') or '',
            'yollama_durumu': k['sorular']['s5_yollama']['cevap'],
            'model_gerekcesi_yz': (k['model_gerekcesi']['metin'] or '')[:800],
            'karar': '', 'karar_gerekcesi': '', 'okunan_kaynak': '', 'inceleyen': '', 'tarih': ''})
    return satirlar


def form_yaz(denetim, durumlar, yol=FORM):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    satirlar = form_satirlari(denetim, durumlar)
    with open(yol, 'w', encoding='utf-8-sig', newline='') as f:
        w = csv.DictWriter(f, fieldnames=FORM_SUTUNLARI)
        w.writeheader()
        w.writerows(satirlar)
    return len(satirlar)


# ---------------------------------------------------------------- komutlar

def komut_kuyruk(a):
    den = denetim_yukle(a.denetim)
    dur = son_durumlar(kayitlari_oku(a.kayitlar))
    kq = kuyruk_olustur(den, dur)
    ilk = sum(1 for _, _, y in kq if y)
    print(f'kuyruk uzunluğu: {len(kq)} (ilk sıra, yollamasız tarama bulguları: {ilk})')
    for i, (k, d, y) in enumerate(kq[:a.ilk], 1):
        print(f"{i:4} {k['kimlik']:9} {k['oncelik']['duzey']:22} {d:22} {k['kaynak']['kanun']} m. "
              f"{k['kaynak']['madde']} -> {hedef_yaz(k)}")
    if a.yaz:
        os.makedirs(INCELEME, exist_ok=True)
        with open(os.path.join(INCELEME, 'kuyruk.json'), 'w', encoding='utf-8') as f:
            json.dump({'uretim': {'denetim_sha256': sha256(a.denetim),
                                  'tarih': datetime.date.today().isoformat()},
                       'uzunluk': len(kq), 'yollamasiz_ilk_sira': ilk,
                       'sira': [{'sira': i, 'kimlik': k['kimlik'], 'oncelik': k['oncelik']['duzey'], 'durum': d,
                                 'yollamasiz': y} for i, (k, d, y) in enumerate(kq, 1)]},
                      f, ensure_ascii=False, indent=1)
            f.write('\n')
        print('yazıldı inceleme/kuyruk.json')


def komut_kaydet(a):
    den = denetim_yukle(a.denetim)
    k = kayit_olustur(a.kimlik, a.inceleyen, a.durum, a.gerekce, a.kaynak, a.rol, a.tarih,
                      {x['kimlik'] for x in den['kayitlar']})
    kayit_ekle(k, a.kayitlar)
    print('eklendi:', json.dumps(k, ensure_ascii=False))


def komut_durum(a):
    den = denetim_yukle(a.denetim)
    dur = son_durumlar(kayitlari_oku(a.kayitlar))
    from collections import Counter
    c = Counter(dur.get(k['kimlik'], {}).get('son_durum', 'İncelenmedi') for k in den['kayitlar'])
    print('kayıt', len(den['kayitlar']), {d: c.get(d, 0) for d in DURUMLAR})
    yz = sum(v['yz_inceleme_sayisi'] for v in dur.values())
    print('yapay zekâ incelemesi (insan sayılmaz):', yz)
    for kim, v in sorted(dur.items()):
        if a.hepsi or v['gorus_ayriligi']:
            print(kim, v)


def komut_orneklem(a):
    den = denetim_yukle(a.denetim)
    yol = os.path.join(a.orneklem_dizini, f'{a.ad}.json')
    if os.path.exists(yol) and not a.zorla:
        raise SystemExit(f'{yol} zaten var; örneklemler değiştirilmez (yeni ad verin).')
    kumeler = ('tarama_kabul', 'tarama_belirsiz', 'hat_oncesi') if a.kume == 'hepsi' else (a.kume,)
    o = orneklem_cek(den, a.n, a.tabaka, a.tohum, kumeler)
    o['ad'] = a.ad
    o['denetim_sha256'] = sha256(a.denetim)
    o['olusturma'] = datetime.date.today().isoformat()
    os.makedirs(a.orneklem_dizini, exist_ok=True)
    with open(yol, 'w', encoding='utf-8') as f:
        json.dump(o, f, ensure_ascii=False, indent=1)
        f.write('\n')
    print(f"örneklem {a.ad}: n={o['n']} / N={o['evren_N']}, tabaka={a.tabaka}, tohum={a.tohum}")
    for h, t in o['tabakalar'].items():
        print(f"  {h}: N={t['N']} n={t['n']}")


def _yuzde(t):
    return f'%{t * 100:.1f}'


def komut_olc(a):
    den = denetim_yukle(a.denetim)
    dur = son_durumlar(kayitlari_oku(a.kayitlar))
    if not a.orneklem:
        insan = sum(1 for v in dur.values() if v['son_durum'] in KARAR_DURUMLARI)
        print(f'İnsan kararı olan kayıt: {insan}. Kesinlik tahmini için rastgele örneklem gerekir (--orneklem <ad>); '
              'örneklem dışı incelemelerden oran hesaplanmaz.')
        print('duyarlılık:', duyarlilik(a.bilinen_pozitif, den, dur, a.en_az))
        return
    with open(os.path.join(a.orneklem_dizini, f'{a.orneklem}.json'), encoding='utf-8') as f:
        o = json.load(f)
    if o.get('denetim_sha256') != sha256(a.denetim):
        print('uyarı: bulgu_denetimi.json örneklem çekildikten sonra değişmiş; tabaka ağırlıkları eski olabilir.')
    s = olc(o, dur, a.en_az, a.guven)
    print('durumlar:', s['durum_sayilari'])
    k = s['kesinlik']
    if isinstance(k, str):
        print('kesinlik:', k)
    else:
        print(f"kesinlik: {_yuzde(k['nokta'])} ({k['x']}/{k['n']}); Wilson {_yuzde(k['wilson'][0])}-"
              f"{_yuzde(k['wilson'][1])}; Clopper-Pearson {_yuzde(k['clopper_pearson'][0])}-"
              f"{_yuzde(k['clopper_pearson'][1])} (güven {a.guven})")
    if 'tabakali' in s:
        t = s['tabakali']
        if isinstance(t, str):
            print('tabakalı tahmin:', t)
        else:
            print(f"tabakalı tahmin: {_yuzde(t['nokta'])}; yaklaşık aralık {_yuzde(t['aralik_normal_yaklasik'][0])}-"
                  f"{_yuzde(t['aralik_normal_yaklasik'][1])}")
    print('duyarlılık:', duyarlilik(a.bilinen_pozitif, den, dur, a.en_az, a.guven))
    if a.json:
        print(json.dumps(s, ensure_ascii=False, indent=1))


def komut_form(a):
    den = denetim_yukle(a.denetim)
    dur = son_durumlar(kayitlari_oku(a.kayitlar))
    n = form_yaz(den, dur, a.cikti)
    print(f'form: {os.path.relpath(a.cikti, ROOT)} ({n} satır)')


def komut_formdan(a):
    den = denetim_yukle(a.denetim)
    gecerli = {x['kimlik'] for x in den['kayitlar']}
    eklenecek = []
    with open(a.form, encoding='utf-8-sig', newline='') as f:
        for i, s in enumerate(csv.DictReader(f), 2):
            if not (s.get('karar') or '').strip():
                continue
            try:
                eklenecek.append(kayit_olustur(s['kimlik'], s['inceleyen'].strip(), s['karar'].strip(),
                                               s['karar_gerekcesi'], s['okunan_kaynak'], 'insan',
                                               (s.get('tarih') or '').strip() or None, gecerli))
            except ValueError as e:
                raise SystemExit(f'satır {i}: {e}. Hiçbir satır eklenmedi.')
    for k in eklenecek:
        kayit_ekle(k, a.kayitlar)
    print(f'{len(eklenecek)} karar eklendi.')


def main(argv=None):
    ap = argparse.ArgumentParser(description='İnsan denetimi altyapısı')
    ap.add_argument('--denetim', default=DENETIM)
    ap.add_argument('--kayitlar', default=KAYITLAR)
    ap.add_argument('--orneklem-dizini', default=ORNEKLEMLER)
    alt = ap.add_subparsers(dest='komut', required=True)
    p = alt.add_parser('kuyruk')
    p.add_argument('--ilk', type=int, default=20)
    p.add_argument('--yaz', action='store_true', help='inceleme/kuyruk.json dosyasını yaz')
    p.set_defaults(f=komut_kuyruk)
    p = alt.add_parser('kaydet')
    p.add_argument('--kimlik', required=True)
    p.add_argument('--inceleyen', required=True, help='takma ad; kişisel veri yazmayın')
    p.add_argument('--durum', required=True)
    p.add_argument('--gerekce', required=True)
    p.add_argument('--kaynak', default='')
    p.add_argument('--rol', choices=ROLLER, default='insan')
    p.add_argument('--tarih')
    p.set_defaults(f=komut_kaydet)
    p = alt.add_parser('durum')
    p.add_argument('--hepsi', action='store_true')
    p.set_defaults(f=komut_durum)
    p = alt.add_parser('orneklem')
    p.add_argument('--ad', required=True)
    p.add_argument('--n', type=int, required=True)
    p.add_argument('--tabaka', choices=('yok', 'karar', 'tur', 'oncelik'), default='yok')
    p.add_argument('--tohum', type=int, default=VARSAYILAN_TOHUM)
    p.add_argument('--kume', choices=('tarama_kabul', 'tarama_belirsiz', 'hat_oncesi', 'hepsi'),
                   default='tarama_kabul')
    p.add_argument('--zorla', action='store_true')
    p.set_defaults(f=komut_orneklem)
    p = alt.add_parser('olc')
    p.add_argument('--orneklem')
    p.add_argument('--en-az', type=int, default=10)
    p.add_argument('--guven', type=float, default=0.95)
    p.add_argument('--bilinen-pozitif')
    p.add_argument('--json', action='store_true')
    p.set_defaults(f=komut_olc)
    p = alt.add_parser('form')
    p.add_argument('--cikti', default=FORM)
    p.set_defaults(f=komut_form)
    p = alt.add_parser('formdan')
    p.add_argument('--form', default=FORM)
    p.set_defaults(f=komut_formdan)
    a = ap.parse_args(argv)
    try:
        a.f(a)
    except ValueError as e:
        raise SystemExit(f'hata: {e}')


if __name__ == '__main__':
    main()
