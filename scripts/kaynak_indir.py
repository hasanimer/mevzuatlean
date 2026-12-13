#!/usr/bin/env python3
"""Kanun dışındaki norm türlerini (KHK, Cumhurbaşkanlığı kararnamesi ve yönetmeliği, Bakanlar Kurulu yönetmeliği, tüzük,
kurum yönetmeliği) mevzuat.gov.tr'den aşamalı olarak indirir ve her belge için kaynak kaydı tutar.

Neden ayrı: kanun külliyatı (`corpus/`) 10-11 Aralık 2026 anlık görüntüsüdür ve bütün sayılar ona dayanır
(`results/korpus_manifest.json`). Genişletme o görüntüyü değiştirmez; ayrı bir klasöre (`kulliyat_genis/`, git dışı)
yazar, kaydını `results/kaynak_kaydi/` altında tutar.

Kaynaklar:
- Liste: Adalet Bakanlığı Bedesten mevzuat servisi (`bedesten.adalet.gov.tr/mevzuat/searchDocuments`), türe göre sayfalı.
  `scripts/tarama_tum.py` kanun listesini aynı servisten alır.
- Metin: `www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur=<id>&MevzuatNo=<no>&MevzuatTertip=<t>`;
  kanun külliyatıyla aynı uç ve aynı HTML -> metin dönüşümü (etiketler atılır, HTML varlıkları çözülür).

Davranış:
- Önbellek: metni zaten olan ve Bedesten `guncellemeTarihi` değeri kayıttakiyle aynı olan belge yeniden indirilmez.
- Artımlı güncelleme: `guncellemeTarihi` değişmişse (ya da `--yenile`) yeniden indirilir; eski sha256 kayıtta
  `onceki_sha256` olarak kalır.
- Hız sınırı: istekler arasında en az `--bekle` saniye (varsayılan 1.0); hata olursa artan bekleme ile 4 deneme.
- Eksikler: indirilemeyen ya da boş gelen (1500 karakterden kısa) metinler `durum` alanıyla kayda yazılır ve
  `results/kaynak_kaydi/eksikler.json` özetine girer. Boş gelen belge hiçbir denetimde "yok" ya da "mülga" sayılmaz.

Kayıt alanları (her belge): tur, tur_id, no, tertip, ad, mevzuat_id, rg_tarih, rg_sayi, guncelleme_tarihi, url,
erisim_zamani (UTC), durum (tamam|bos|hata), bayt_html, sha256_html, bayt_metin, sha256_metin, dosya, onceki_sha256.

Kullanım:
  python3 scripts/kaynak_indir.py liste KHK CB_KARARNAME           (yalnız listeyi günceller)
  python3 scripts/kaynak_indir.py indir KHK CB_KARARNAME --bekle 1.0
  python3 scripts/kaynak_indir.py ozet                             (kayıtlardan eksikler.json ve özet üretir)
Türler: KHK, CB_KARARNAME, CB_YONETMELIK, YONETMELIK, TUZUK, KKY (ayrıca KANUN ve MULGA yalnız liste için).
"""
import argparse
import datetime as dt
import hashlib
import html
import json
import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEDEF = os.environ.get('KULLIYAT_GENIS', os.path.join(ROOT, 'kulliyat_genis'))
KAYIT = os.path.join(ROOT, 'results', 'kaynak_kaydi')
BEDESTEN = 'https://bedesten.adalet.gov.tr/mevzuat/searchDocuments'
IFRAME = 'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}&MevzuatNo={no}&MevzuatTertip={ter}'
ASGARI_METIN = 1500
ICERIK = 'https://bedesten.adalet.gov.tr/mevzuat/getDocumentContent'
# mevzuat.gov.tr bazı belgeler için metin yerine site kabuğu içinde 404 sayfası döndürür (yaklaşık 15 KB).
SAYFA_YOK = '404 - Sayfa Bulunamad'

# Bedesten tür adı -> mevzuat.gov.tr MevzuatTur kimliği (Bedesten yanıtındaki mevzuatTur.id ile denetlenir)
TURLER = {
    'KANUN': 1, 'TUZUK': 2, 'YONETMELIK': 3, 'KHK': 4, 'KKY': 7,
    'CB_KARARNAME': 19, 'CB_YONETMELIK': 21, 'MULGA': None,
}
ACIKLAMA = {
    'KANUN': 'Kanun', 'TUZUK': 'Tüzük', 'YONETMELIK': 'Bakanlar Kurulu yönetmeliği', 'KHK': 'Kanun hükmünde kararname',
    'KKY': 'Kurum ve kuruluş yönetmeliği', 'CB_KARARNAME': 'Cumhurbaşkanlığı kararnamesi',
    'CB_YONETMELIK': 'Cumhurbaşkanlığı yönetmeliği', 'MULGA': 'Mülga mevzuat listesi',
}


def simdi():
    return dt.datetime.now(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


def sha(b):
    return hashlib.sha256(b).hexdigest()


def curl(args, deneme=4, bekle=1.0):
    son = None
    for i in range(deneme):
        r = subprocess.run(['curl', '-sS', '-m', '60', *args], capture_output=True)
        if r.returncode == 0 and r.stdout:
            return r.stdout
        son = r.stderr.decode('utf-8', 'ignore')[:200]
        time.sleep(bekle * (2 ** i))
    raise RuntimeError(f'curl başarısız: {son}')


def liste_sayfa(tur, sayfa, bekle):
    body = json.dumps({'data': {'pageSize': 20, 'pageNumber': sayfa, 'mevzuatTurList': [tur],
                                'sortFields': ['RESMI_GAZETE_TARIHI'], 'sortDirection': 'desc'},
                       'applicationName': 'UyapMevzuat', 'paging': True})
    raw = curl(['-X', 'POST', BEDESTEN, '-H', 'Content-Type: application/json',
                '-H', 'AdaletApplicationName: UyapMevzuat', '-d', body], bekle=bekle)
    d = json.loads(raw.decode('utf-8'), strict=False)
    if not d.get('data'):
        raise RuntimeError(f'Bedesten yanıtı boş: {str(d.get("metadata"))[:200]}')
    return d['data']


def liste(tur, bekle):
    """Türün bütün listesini çeker; `kulliyat_genis/<TUR>/_liste.json` dosyasına yazar."""
    out, sayfa, toplam = [], 1, None
    while toplam is None or len(out) < toplam:
        d = liste_sayfa(tur, sayfa, bekle)
        toplam = d['total']
        if not d['mevzuatList']:
            break
        for m in d['mevzuatList']:
            out.append(dict(no=str(m['mevzuatNo']), tertip=m.get('mevzuatTertip'), ad=re.sub(r'\s+', ' ', m['mevzuatAdi']).strip(),
                            mevzuat_id=m.get('mevzuatId'), tur_id=(m.get('mevzuatTur') or {}).get('id'),
                            tur_ad=(m.get('mevzuatTur') or {}).get('name'),
                            rg_tarih=m.get('resmiGazeteTarihi'), rg_sayi=m.get('resmiGazeteSayisi'),
                            guncelleme_tarihi=m.get('guncellemeTarihi'), mukerrer=m.get('mukerrer')))
        sayfa += 1
        time.sleep(bekle)
    os.makedirs(os.path.join(HEDEF, tur), exist_ok=True)
    kayit = dict(tur=tur, kaynak=BEDESTEN, erisim_zamani=simdi(), bildirilen_toplam=toplam, alinan=len(out), liste=out)
    json.dump(kayit, open(os.path.join(HEDEF, tur, '_liste.json'), 'w'), ensure_ascii=False, indent=1)
    print(f'{tur}: liste {len(out)}/{toplam}', flush=True)
    return kayit


def metne(raw):
    t = raw.decode('utf-8', 'ignore')
    return html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'(?s)<(script|style).*?</\1>', '', t)))


def sayfa_yok_mu(t):
    return SAYFA_YOK in t


def gecerli_dosya(yol):
    if not os.path.exists(yol):
        return False
    return not sayfa_yok_mu(open(yol, encoding='utf-8', errors='ignore').read())


def bedesten_icerik(mevzuat_id, bekle):
    """Bedesten içerik ucu: belgeyi (base64 HTML) ve sürüm bilgisini döndürür. mevzuat.gov.tr sayfası 404 verirse yedek."""
    import base64
    body = json.dumps({'data': {'documentType': 'MEVZUAT', 'id': str(mevzuat_id)}, 'applicationName': 'UyapMevzuat'})
    raw = curl(['-X', 'POST', ICERIK, '-H', 'Content-Type: application/json',
                '-H', 'AdaletApplicationName: UyapMevzuat', '-d', body], bekle=bekle)
    d = json.loads(raw.decode('utf-8'), strict=False).get('data') or {}
    if not d.get('content'):
        raise RuntimeError('Bedesten içerik yanıtı boş')
    return base64.b64decode(d['content']), d.get('version'), d.get('mimeType')


def kayit_yukle(tur):
    p = os.path.join(KAYIT, f'{tur}.json')
    return {(r['no'], str(r['tertip'])): r for r in json.load(open(p))['belgeler']} if os.path.exists(p) else {}


def kayit_yaz(tur, kayitlar):
    os.makedirs(KAYIT, exist_ok=True)
    belgeler = sorted(kayitlar.values(), key=lambda r: (r['no'].zfill(12), str(r['tertip'])))
    json.dump(dict(tur=tur, aciklama=ACIKLAMA.get(tur), metin_ucu=IFRAME.split('?')[0], liste_ucu=BEDESTEN,
                   klasor=f'kulliyat_genis/{tur}', belge_sayisi=len(belgeler), belgeler=belgeler),
              open(os.path.join(KAYIT, f'{tur}.json'), 'w'), ensure_ascii=False, indent=1)


def indir(tur, bekle, yenile=False, sinir=None):
    lp = os.path.join(HEDEF, tur, '_liste.json')
    lst = json.load(open(lp))['liste'] if os.path.exists(lp) else liste(tur, bekle)['liste']
    tid = TURLER[tur]
    kay = kayit_yukle(tur)
    sayac = dict(atlandi=0, indirildi=0, bos=0, hata=0)
    for i, m in enumerate(lst):
        if sinir and i >= sinir:
            break
        if m.get('tur_id') not in (None, tid):
            raise SystemExit(f'{tur}: beklenmeyen tür kimliği {m.get("tur_id")} (beklenen {tid})')
        anahtar = (m['no'], str(m['tertip']))
        eski = kay.get(anahtar)
        dosya = f'{tur}/{m["no"]}_{m["tertip"]}.txt'
        tam = os.path.join(HEDEF, dosya)
        if (not yenile and eski and eski['durum'] == 'tamam' and gecerli_dosya(tam)
                and eski.get('guncelleme_tarihi') == m.get('guncelleme_tarihi')):
            sayac['atlandi'] += 1
            continue
        url = IFRAME.format(tur=tid, no=m['no'], ter=m['tertip'])
        r = dict(tur=tur, tur_id=tid, no=m['no'], tertip=m['tertip'], ad=m['ad'], mevzuat_id=m.get('mevzuat_id'),
                 rg_tarih=m.get('rg_tarih'), rg_sayi=m.get('rg_sayi'), guncelleme_tarihi=m.get('guncelleme_tarihi'),
                 url=url, erisim_zamani=simdi(), dosya=None, onceki_sha256=(eski or {}).get('sha256_metin'))
        try:
            raw = curl(['-L', '-A', 'Mozilla/5.0 (MevzuatLean arastirma)', url], bekle=bekle)
            t = metne(raw)
            r.update(bayt_html=len(raw), sha256_html=sha(raw), kaynak='mevzuat.gov.tr')
            if (sayfa_yok_mu(t) or len(t.strip()) < ASGARI_METIN) and m.get('mevzuat_id'):
                # yedek: Bedesten içerik ucu (aynı Adalet Bakanlığı veri tabanı)
                ilk = 'sayfa_yok' if sayfa_yok_mu(t) else 'bos'
                time.sleep(bekle)
                raw, surum, mime = bedesten_icerik(m['mevzuat_id'], bekle)
                t = metne(raw)
                r.update(bayt_html=len(raw), sha256_html=sha(raw), kaynak='bedesten', mevzuat_gov_tr_durumu=ilk,
                         bedesten_surum=surum, bedesten_mime=mime,
                         url_yedek=f'{ICERIK} (id={m["mevzuat_id"]})')
            if sayfa_yok_mu(t):
                r.update(durum='sayfa_yok', bayt_metin=len(t.encode()), sha256_metin=sha(t.encode()))
                sayac['bos'] += 1
            elif len(t.strip()) < ASGARI_METIN:
                r.update(durum='bos', bayt_metin=len(t.encode()), sha256_metin=sha(t.encode()))
                sayac['bos'] += 1
            else:
                os.makedirs(os.path.dirname(tam), exist_ok=True)
                open(tam, 'w', encoding='utf-8').write(t)
                r.update(durum='tamam', dosya=dosya, bayt_metin=len(t.encode()), sha256_metin=sha(t.encode()))
                sayac['indirildi'] += 1
        except Exception as e:  # ağ hatası: kayda yaz, devam et
            r.update(durum='hata', hata=str(e)[:300])
            sayac['hata'] += 1
        kay[anahtar] = r
        if (i + 1) % 25 == 0:
            kayit_yaz(tur, kay)
            print(f'{tur}: {i + 1}/{len(lst)} {sayac}', flush=True)
        time.sleep(bekle)
    kayit_yaz(tur, kay)
    print(f'{tur}: bitti {sayac}', flush=True)
    return sayac


def ozet():
    out, eksik = {}, []
    for f in sorted(os.listdir(KAYIT)) if os.path.isdir(KAYIT) else []:
        if not f.endswith('.json') or f in ('eksikler.json', 'ozet.json'):
            continue
        d = json.load(open(os.path.join(KAYIT, f)))
        say = {}
        for b in d['belgeler']:
            say[b['durum']] = say.get(b['durum'], 0) + 1
            if b['durum'] != 'tamam':
                eksik.append({k: b.get(k) for k in ('tur', 'no', 'tertip', 'ad', 'durum', 'url', 'erisim_zamani', 'hata')})
        lp = os.path.join(HEDEF, d['tur'], '_liste.json')
        bildirilen = json.load(open(lp))['bildirilen_toplam'] if os.path.exists(lp) else None
        out[d['tur']] = dict(aciklama=d.get('aciklama'), listede=bildirilen, kayitli=d['belge_sayisi'], durum=say)
    json.dump(dict(uretim_zamani=simdi(), turler=out), open(os.path.join(KAYIT, 'ozet.json'), 'w'), ensure_ascii=False, indent=1)
    json.dump(dict(not_='İndirilemeyen ya da boş gelen belgeler. Bunlar hiçbir denetimde mülga ya da yok sayılmaz.',
                   sayi=len(eksik), belgeler=eksik), open(os.path.join(KAYIT, 'eksikler.json'), 'w'), ensure_ascii=False, indent=1)
    print(json.dumps(out, ensure_ascii=False, indent=1))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('eylem', choices=['liste', 'indir', 'ozet'])
    ap.add_argument('turler', nargs='*')
    ap.add_argument('--bekle', type=float, default=1.0)
    ap.add_argument('--yenile', action='store_true')
    ap.add_argument('--sinir', type=int, default=None, help='tür başına en çok belge (deneme için)')
    a = ap.parse_args()
    for t in a.turler:
        if t not in TURLER:
            sys.exit(f'bilinmeyen tür: {t}')
    if a.bekle < 0.5:
        sys.exit('--bekle en az 0.5 saniye olmalı')
    if a.eylem == 'liste':
        for t in a.turler:
            liste(t, a.bekle)
    elif a.eylem == 'indir':
        for t in a.turler:
            if TURLER[t] is None:
                sys.exit(f'{t} yalnız liste içindir')
            indir(t, a.bekle, a.yenile, a.sinir)
        ozet()
    else:
        ozet()


if __name__ == '__main__':
    main()
