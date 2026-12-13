#!/usr/bin/env python3
"""Kanun külliyatının güncelliğini denetler: Bedesten'den güncel KANUN listesini alır ve `corpus/_kanunlar.json`
(10-11 Aralık 2026 görüntüsü) ile karşılaştırır.

Raporlanan:
- yeni_kanunlar: Bedesten listesinde olup külliyat listesinde olmayan (no, tertip)
- listeden_cikanlar: külliyat listesinde olup Bedesten listesinde olmayan (mülga olmuş ya da listeden kaldırılmış olabilir;
  hangisi olduğu bu betikle belirlenmez)
- ad_degisenler: aynı (no, tertip) için adı farklı olanlar
- guncelleme_degisenler: Bedesten `guncellemeTarihi` alanı önceki çalıştırmadakinden (results/degisiklik/son.json)
  farklı olanlar. `corpus/_kanunlar.json` bu alanı tutmadığı için ilk çalıştırmada karşılaştırma yapılamaz.
- isteğe bağlı `--metin`: seçilen kanunların güncel metnini indirip `results/korpus_manifest.json` içindeki sha256 ile
  karşılaştırır (külliyata yazmaz). Varsayılan kapalıdır.

Liste isteği `scripts/kaynak_indir.py` içindeki `liste_sayfa` işleviyle yapılır (~46 sayfa, istekler arası en az
`--bekle` saniye). Bu betik `kulliyat_genis/` ya da `corpus/` altına hiçbir şey yazmaz.

Çıktı: results/degisiklik/<YYYY-MM-DD>.json ve results/degisiklik/son.json (aynı içerik).

Kullanım:
  python3 scripts/degisiklik_kontrol.py                        (yalnız liste karşılaştırması)
  python3 scripts/degisiklik_kontrol.py --metin                (yeni ve güncellemesi değişen kanunların metni, en çok --sinir)
  python3 scripts/degisiklik_kontrol.py --metin --kanun 5237 6100
  python3 scripts/degisiklik_kontrol.py --degisiklikte-hata    (değişiklik varsa çıkış kodu 1, karşılaştırma yapılamadıysa
                                                               ya da liste eksik alındıysa 2; CI için)
"""
import argparse
import datetime as dt
import hashlib
import json
import os
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import kaynak_indir as K  # noqa: E402

CORPUS = os.path.join(ROOT, 'corpus')
MANIFEST = os.path.join(ROOT, 'results', 'korpus_manifest.json')
CIKTI = os.path.join(ROOT, 'results', 'degisiklik')


def simdi():
    return dt.datetime.now(dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')


def bedesten_liste(bekle, sayfa_isle=None):
    """Bedesten KANUN listesinin tamamı. `sayfa_isle` testte ağ yerine kullanılabilir."""
    sayfa_isle = sayfa_isle or (lambda s: K.liste_sayfa('KANUN', s, bekle))
    out, sayfa, toplam, istek = [], 1, None, 0
    while toplam is None or len(out) < toplam:
        d = sayfa_isle(sayfa)
        istek += 1
        toplam = d['total']
        if not d['mevzuatList']:
            break
        for m in d['mevzuatList']:
            out.append(dict(no=str(m['mevzuatNo']), tertip=m.get('mevzuatTertip'), ad=' '.join(m['mevzuatAdi'].split()),
                            mevzuat_id=m.get('mevzuatId'), rg_tarih=m.get('resmiGazeteTarihi'),
                            rg_sayi=m.get('resmiGazeteSayisi'), guncelleme_tarihi=m.get('guncellemeTarihi')))
        sayfa += 1
        if bekle:
            time.sleep(bekle)
    return dict(bildirilen_toplam=toplam, alinan=len(out), istek=istek, liste=out)


def _anahtar(x):
    return (str(x['no']), str(x['tertip']))


def karsilastir(kulliyat, guncel, onceki=None):
    """Saf karşılaştırma (ağ yok). kulliyat: corpus/_kanunlar.json listesi; guncel: bedesten_liste()['liste'];
    onceki: önceki son.json içindeki liste ya da None."""
    k = {_anahtar(x): x for x in kulliyat}
    g = {_anahtar(x): x for x in guncel}
    yeni = [g[a] for a in sorted(set(g) - set(k), key=lambda a: (a[0].zfill(6), a[1]))]
    cikan = [k[a] for a in sorted(set(k) - set(g), key=lambda a: (a[0].zfill(6), a[1]))]
    ad = [dict(no=a[0], tertip=a[1], kulliyattaki_ad=' '.join(k[a]['ad'].split()), guncel_ad=g[a]['ad'])
          for a in sorted(set(k) & set(g), key=lambda a: (a[0].zfill(6), a[1]))
          if ' '.join(k[a]['ad'].split()) != g[a]['ad']]
    sonuc = dict(yeni_kanunlar=yeni, listeden_cikanlar=cikan, ad_degisenler=ad, guncelleme_degisenler=None,
                 guncelleme_karsilastirmasi='önceki çalıştırma yok; corpus/_kanunlar.json güncelleme tarihi tutmuyor')
    dolu_g = sum(1 for x in guncel if x.get('guncelleme_tarihi'))
    dolu_o = sum(1 for x in onceki or [] if x.get('guncelleme_tarihi'))
    if onceki is not None and not (dolu_g and dolu_o):
        # Alan iki listenin birinde bütünüyle boşsa "değişen yok" denemez: karşılaştırma yapılamamıştır.
        sonuc['guncelleme_karsilastirmasi'] = (f'yapılamadı: guncellemeTarihi alanı dolu kayıt sayısı önceki listede '
                                               f'{dolu_o}, güncel listede {dolu_g}')
    elif onceki is not None:
        o = {_anahtar(x): x for x in onceki}
        sonuc['guncelleme_degisenler'] = [
            dict(no=a[0], tertip=a[1], onceki=o[a].get('guncelleme_tarihi'), guncel=g[a].get('guncelleme_tarihi'))
            for a in sorted(set(o) & set(g), key=lambda a: (a[0].zfill(6), a[1]))
            if o[a].get('guncelleme_tarihi') != g[a].get('guncelleme_tarihi')]
        sonuc['guncelleme_karsilastirmasi'] = 'önceki çalıştırmanın listesiyle'
    sonuc['sayilar'] = dict(kulliyat_listesi=len(k), guncel_liste=len(g), yeni=len(yeni), cikan=len(cikan),
                            ad_degisen=len(ad), guncelleme_degisen=None if sonuc['guncelleme_degisenler'] is None
                            else len(sonuc['guncelleme_degisenler']),
                            guncelleme_tarihi_dolu=dolu_g)
    return sonuc


def metin_karsilastir(kanunlar, manifest, bekle, getir=None):
    """Seçilen kanunların güncel metnini indirir, sha256'yı manifestle karşılaştırır. Külliyata yazmaz."""
    getir = getir or (lambda no, ter: K.metne(K.curl(['-L', '-A', 'Mozilla/5.0 (MevzuatLean arastirma)',
                                                         K.IFRAME.format(tur=1, no=no, ter=ter)], bekle=bekle)))
    out = []
    for x in kanunlar:
        no, ter = str(x['no']), x.get('tertip') or 5
        kayit = dict(no=no, tertip=ter, erisim_zamani=simdi())
        try:
            t = getir(no, ter)
            b = t.encode('utf-8')
            kayit.update(bayt=len(b), sha256=hashlib.sha256(b).hexdigest())
            eski = (manifest or {}).get('dosyalar', {}).get(f'{no}.txt')
            if K.sayfa_yok_mu(t):
                kayit['durum'] = 'sayfa_yok'  # 404 sayfası: metin değişikliği sayılmaz
            elif len(t.strip()) < K.ASGARI_METIN:
                kayit['durum'] = 'bos'
            elif eski is None:
                kayit['durum'] = 'manifestte_yok'
            else:
                kayit.update(manifest_sha256=eski['sha256'], durum='ayni' if eski['sha256'] == kayit['sha256'] else 'farkli')
        except Exception as e:  # ağ hatası: kayda yaz
            kayit.update(durum='hata', hata=str(e)[:300])
        out.append(kayit)
        if bekle:
            time.sleep(bekle)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--bekle', type=float, default=1.0)
    ap.add_argument('--metin', action='store_true', help='seçilen kanunların metnini indirip manifestle karşılaştır')
    ap.add_argument('--kanun', nargs='*', default=None, help='--metin için kanun numaraları (varsayılan: yeni + güncellemesi değişen)')
    ap.add_argument('--sinir', type=int, default=20, help='--metin için en çok kanun sayısı')
    ap.add_argument('--cikti', default=CIKTI)
    ap.add_argument('--degisiklikte-hata', action='store_true')
    a = ap.parse_args()
    if a.bekle < 0.5:
        sys.exit('--bekle en az 0.5 saniye olmalı')
    os.makedirs(a.cikti, exist_ok=True)
    son_p = os.path.join(a.cikti, 'son.json')
    onceki = json.load(open(son_p)).get('guncel_liste') if os.path.exists(son_p) else None
    kp = os.path.join(CORPUS, '_kanunlar.json')
    kulliyat = json.load(open(kp)) if os.path.exists(kp) else None
    taban = 'corpus/_kanunlar.json'
    if kulliyat is None and onceki:
        # CI: külliyat depoda yoktur; depodaki son kontrolün listesi taban alınır.
        kulliyat, taban = onceki, 'results/degisiklik/son.json (önceki kontrolün listesi)'
    baslangic = simdi()
    g = bedesten_liste(a.bekle)
    sonuc = dict(not_=('Kanun külliyatının (corpus/_kanunlar.json, 10-11 Aralık 2026) Bedesten güncel listesiyle '
                       'karşılaştırması. Listeden çıkan bir kanunun mülga olduğu bu betikle doğrulanmaz.'),
                 kaynak=K.BEDESTEN, baslangic=baslangic, bitis=simdi(), bildirilen_toplam=g['bildirilen_toplam'],
                 alinan=g['alinan'], istek_sayisi=g['istek'], bekleme_saniye=a.bekle)
    if g['alinan'] != g['bildirilen_toplam']:
        sonuc['uyari'] = f'liste eksik alındı: {g["alinan"]}/{g["bildirilen_toplam"]}'
    if kulliyat is None:
        sonuc['karsilastirma'] = None
        sonuc['uyari_kulliyat'] = 'corpus/_kanunlar.json ve önceki kontrol listesi yok; karşılaştırma yapılamadı'
    else:
        sonuc['karsilastirma'] = karsilastir(kulliyat, g['liste'], onceki)
        sonuc['karsilastirma_tabani'] = taban
    if a.metin:
        manifest = json.load(open(MANIFEST)) if os.path.exists(MANIFEST) else None
        if a.kanun:
            gl = {str(x['no']): x for x in g['liste']}
            secilen = [gl.get(n, dict(no=n, tertip=5)) for n in a.kanun]
        else:
            k = sonuc['karsilastirma'] or {}
            gl = {(str(x['no']), str(x['tertip'])): x for x in g['liste']}
            secilen = list(k.get('yeni_kanunlar') or []) + [gl[(d['no'], d['tertip'])] for d in (k.get('guncelleme_degisenler') or [])]
        sonuc['metin_karsilastirmasi'] = metin_karsilastir(secilen[:a.sinir], manifest, a.bekle)
        sonuc['metin_secilen_toplam'] = len(secilen)
    sonuc['guncel_liste'] = g['liste']
    gun = dt.datetime.now(dt.timezone.utc).strftime('%Y-%m-%d')
    for p in (os.path.join(a.cikti, f'{gun}.json'), son_p):
        json.dump(sonuc, open(p, 'w'), ensure_ascii=False, indent=1)
    print(json.dumps({k: v for k, v in sonuc.items() if k not in ('guncel_liste', 'karsilastirma')}, ensure_ascii=False, indent=1))
    if sonuc.get('karsilastirma'):
        print(json.dumps(sonuc['karsilastirma']['sayilar'], ensure_ascii=False))
    s = (sonuc.get('karsilastirma') or {}).get('sayilar') or {}
    if a.degisiklikte_hata and (sonuc.get('karsilastirma') is None or 'uyari' in sonuc):
        # Karşılaştırma yapılamadı ya da liste eksik: "değişiklik yok" diye geçmesin.
        sys.exit(2)
    if a.degisiklikte_hata and (s.get('yeni') or s.get('cikan') or s.get('ad_degisen') or s.get('guncelleme_degisen')):
        sys.exit(1)


if __name__ == '__main__':
    main()
