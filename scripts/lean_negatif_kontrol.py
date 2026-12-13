"""Lean negatif kontrolleri: üretilmiş veri bozulunca ve bilerek yanlış iddia yazılınca derleme reddetmeli.

Kullanım: python3 scripts/lean_negatif_kontrol.py [--json <çıktı.json>]
Önkoşul: `lake build` (MevzuatLean.Hukuk derlenmiş olmalı) ve corpus/ (gen_hukuk.py girdisi). Ağ kullanmaz;
depoya yazmaz (bütün geçici dosyalar sistemin geçici klasöründe).

Yöntem:
  1. gen_hukuk.main() bozulmamış veriyle geçici klasöre çalıştırılır: V0 (veri), T0 (teoremler).
  2. Her mutasyon için gen_hukuk.main() bir kancayla yeniden çalıştırılır ve yalnız verisi (V1) alınır.
     V1 + T0 tek bir geçici dosyada `lake env lean` ile derlenir. Beklenen: derleme REDDEDER ve reddedilen
     teoremler arasında mutasyonun hedeflediği teorem bulunur.
  3. Değiştirilmemiş kontrol (V0 + T0) derlenmelidir.
  4. Bilerek yanlış iddialar (elle yazılmış) reddedilmeli; aynı dosyadaki doğru karşılıkları derlenmelidir.
"""
import argparse
import copy
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))


def lake_yolu():
    yol = shutil.which('lake') or os.path.expanduser('~/.elan/bin/lake')
    return yol if os.path.exists(yol) else None


def derle(metin, klasor, ad):
    """Geçici Lean dosyasını derler. (başarılı mı, hatalı teorem adları, çıktı, süre)."""
    yol = os.path.join(klasor, ad + '.lean')
    open(yol, 'w', encoding='utf-8').write(metin)
    t0 = time.time()
    p = subprocess.run([lake_yolu(), 'env', 'lean', '-DmaxErrors=100000', yol], cwd=ROOT, capture_output=True, text=True)
    cikti = p.stdout + p.stderr
    satirlar = metin.split('\n')
    hatali = set()
    for m in re.finditer(r':(\d+):\d+: error', cikti):
        no = int(m.group(1))
        for i in range(no - 1, -1, -1):
            mt = re.match(r'(?:theorem|example) ?(\S*)', satirlar[i])
            if mt:
                hatali.add(mt.group(1) or f'example@{i + 1}')
                break
    return p.returncode == 0 and ' error' not in cikti, sorted(hatali), cikti, round(time.time() - t0, 1)


DECIDE_RET = 'proved that the proposition'


def ret_nedeni(cikti, metin, beklenen):
    """Mutasyonun doğru nedenle reddedildiğini sınar: veri bölümünde (ilk `theorem` satırından önce) hata olmamalı
    (bozuk sözdizimi ya da tür hatası "reddedildi" sayılmaz) ve hedef teoremin hatası `decide`ın önermeyi yanlış
    bulmasından gelmelidir. (doğru nedenle mi, açıklama)"""
    satirlar = metin.split('\n')
    ilk_teorem = next((i + 1 for i, s in enumerate(satirlar) if s.startswith('theorem ')), len(satirlar) + 1)
    hatalar = [(int(m.group(1)), m.group(2)) for m in re.finditer(r':(\d+):\d+: error: ([^\n]*)', cikti)]
    veri_hatasi = [h for h in hatalar if h[0] < ilk_teorem]
    if veri_hatasi:
        return False, f'veri bölümünde hata (satır {veri_hatasi[0][0]}): {veri_hatasi[0][1][:120]}'
    bas = next((i + 1 for i, s in enumerate(satirlar) if re.match(rf'theorem {re.escape(beklenen)}\b', s)), None)
    if bas is None:
        return False, f'{beklenen} metinde yok'
    son = next((i + 1 for i in range(bas, len(satirlar)) if satirlar[i].startswith('theorem ')), len(satirlar) + 1)
    hedef = [h for h in hatalar if bas <= h[0] < son]
    if not any(DECIDE_RET in h[1] for h in hedef):
        return False, f'{beklenen} reddi decide sonucundan gelmiyor: {hedef[:1]}'
    return True, ''


def birlestir(veri, teorem):
    """HukukVeri + HukukTeoremleri metnini tek dosyada birleştirir (içe aktarma satırları ayıklanır)."""
    v = [s for s in veri.split('\n') if not s.startswith('import ')]
    t = [s for s in teorem.split('\n') if not s.startswith('import ')]
    return 'import MevzuatLean.Hukuk\n' + '\n'.join(v) + '\n' + '\n'.join(t) + '\n'


def uret(klasor, ad, degistir=None):
    import gen_hukuk
    gen_hukuk._kanun.clear()
    v = os.path.join(klasor, ad + '_veri.lean')
    t = os.path.join(klasor, ad + '_teorem.lean')
    j = os.path.join(klasor, ad + '.json')
    import contextlib
    import io
    with contextlib.redirect_stdout(io.StringIO()):
        gen_hukuk.main(gen_veri=v, gen_teorem=t, json_cikti=j, degistir=degistir)
    return open(v, encoding='utf-8').read(), open(t, encoding='utf-8').read(), json.load(open(j, encoding='utf-8'))


def bul(kayitlar, kosul):
    for k in kayitlar:
        if k.get('teorem_turu') == 'bulgu' and kosul(k):
            return k
    raise SystemExit('negatif kontrol için uygun kayıt bulunamadı')


def mutasyonlar(json0):
    """(ad, açıklama, degistir kancası, beklenen reddedilecek teorem)"""
    import gen_hukuk as G
    kay = json0['kayitlar']
    mm = bul(kay, lambda k: k['sonuc'][0]['durum'] == 'mulga' and not k['sonuc'][0]['norm_duzeyinde']
             and k['kimlik'].startswith('ML-A'))
    yk = bul(kay, lambda k: k['sonuc'][0]['durum'] == 'yok')
    km = bul(kay, lambda k: k['sonuc'][0]['norm_duzeyinde'] and k['sonuc'][0]['sonuc'].startswith('kopuk'))
    yz = bul(kay, lambda k: k['sonuc'][0]['sonuc'].startswith('kopuk') and not k['sonuc'][0]['norm_duzeyinde'])
    yl = bul(kay, lambda k: k['sonuc'][0]['sonuc'].startswith('yollama'))
    ad = lambda k: k['teorem'].split('.')[-1]  # noqa: E731

    def hedef_anahtari(k):
        """Kaydın ilk hedefi: (kimlik, mno) — gen_hukuk iç biçimi."""
        m = re.match(r'(\d+) sayılı (Kanun|KHK)(?: (.*))?$', k['sonuc'][0]['hedef'])
        no, tur, md = m.group(1), m.group(2), m.group(3)
        kim = ('kanun' if tur == 'Kanun' else 'khk', int(no))
        if not md:
            return kim, None
        t = {'m.': 'madde', 'ek m.': 'ek', 'geçici m.': 'gecici'}
        on, sayi = md.rsplit(' ', 1)
        harf = 0
        if '/' in sayi:
            sayi, h = sayi.split('/')
            harf = G.harf_sira(h)
        return kim, (t[on], int(sayi), harf)

    def madde_durum_cevir(k, yeni):
        kim, mno = hedef_anahtari(k)

        def f(normlar, kaynaklar):
            mad = G.kanun_maddeleri(str(kim[1]))
            mad[mno] = (yeni, mad[mno][1])
        return f

    def madde_sil(k):
        kim, mno = hedef_anahtari(k)

        def f(normlar, kaynaklar):
            del G.kanun_maddeleri(str(kim[1]))[mno]
        return f

    def madde_ekle(k):
        kim, mno = hedef_anahtari(k)

        def f(normlar, kaynaklar):
            G.kanun_maddeleri(str(kim[1]))[mno] = ('yururlukte', False)
        return f

    def tam_kaldir(k):
        kim, _ = hedef_anahtari(k)

        def f(normlar, kaynaklar):
            normlar[kim]['tam'] = False
        return f

    def norm_mulga_kaldir(k):
        kim, _ = hedef_anahtari(k)

        def f(normlar, kaynaklar):
            normlar[kim]['mulga'] = None
            normlar[kim]['gereken'] = set()
            G._kanun.setdefault(str(kim[1]), {})  # mülga normun külliyatta güncel metni yok
        return f

    def yollama_ekle(k):
        kim, mno = hedef_anahtari(k)

        def f(tanim, sira):
            kap = f'.norm {G.kimlik_lean(kim)}'
            tanim[(kap, 'SAHTE YOLLAMA')] = f'⟨.genel, {kap}, none, "SAHTE YOLLAMA", none, veriGunu⟩'
            # Sahte kayıt listenin başına: Lean ilk eşleşeni alır.
            ilk = {(kap, 'SAHTE YOLLAMA'): tanim.pop((kap, 'SAHTE YOLLAMA'))}
            ilk.update(tanim)
            tanim.clear()
            tanim.update(ilk)
        return f

    def yollama_sil(tanim, sira):
        tanim.clear()

    def atif_sil(k):
        kim, mno = hedef_anahtari(k)

        def f(normlar, kaynaklar):
            for anahtar, liste in kaynaklar.items():
                kaynaklar[anahtar] = [h for h in liste if not (h[0] == kim and (h[1] == mno or mno is None))]
        return f

    return [
        ('mulga_bayragi_cevir', f'{mm["kimlik"]} hedef maddesi mülga -> yürürlükte', {'normlar': madde_durum_cevir(mm, 'yururlukte')}, ad(mm)),
        ('madde_sil', f'{mm["kimlik"]} hedef maddesi veriden silindi (dizin tam değil -> bilinmiyor)', {'normlar': madde_sil(mm)}, ad(mm)),
        ('tam_dizine_madde_ekle', f'{yk["kimlik"]} için olmayan madde yürürlükte olarak eklendi', {'normlar': madde_ekle(yk)}, ad(yk)),
        ('tam_liste_bayragini_kaldir', f'{yk["kimlik"]} hedef normunun tam dizin bayrağı kaldırıldı', {'normlar': tam_kaldir(yk)}, ad(yk)),
        ('kanun_mulga_bayragini_kaldir', f'{km["kimlik"]} hedef normu bütünüyle mülga değil sayıldı', {'normlar': norm_mulga_kaldir(km)}, ad(km)),
        ('yollama_ekle', f'{yz["kimlik"]} hedef normuna sahte genel yollama eklendi', {'yollamalar': yollama_ekle(yz)}, ad(yz)),
        ('yollama_sil', 'bütün yollama kayıtları silindi', {'yollamalar': yollama_sil}, ad(yl)),
        ('kaynak_atif_sil', f'{mm["kimlik"]} hedefi kaynak hükümlerin atıf listesinden silindi', {'normlar': atif_sil(mm)}, ad(mm)),
    ]


def tarih_kaydir(teorem):
    """Bütün bulgu teoremlerinde değerlendirme günü veri gününden bir gün önceye alınır."""
    return teorem.replace(' veriGunu', ' (veriGunu - 1)').replace('veriGunu⟩', '(veriGunu - 1)⟩')


YANLIS_IDDIALAR = r'''
/-! Bilerek yanlış iddialar (her biri reddedilmeli) ve doğru karşılıkları (derlenmeli). -/
open Mevzuat.Hukuk Mevzuat.Hukuk.Veri

def tck : NormKimligi := ⟨.kanun, 5237, none⟩
def hYok : Hedef := ⟨tck, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩
def hVar : Hedef := ⟨tck, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩
def hBilinmeyen : Hedef := ⟨⟨.kanun, 9998, none⟩, none⟩

-- Y1 yanlış: tam dizinde olmayan madde yürürlükte değildir.
theorem yanlis_yok_madde_yururlukte : (hedefTespiti db hYok veriGunu).1 = .yururlukte := by decide +kernel
theorem dogru_yok_madde : (hedefTespiti db hYok veriGunu).1 = .yok := by decide +kernel
-- Y2 yanlış: veride olmayan norm kopuk sayılmaz.
theorem yanlis_bilinmeyen_norm_kopuk : (atifSonucu db ⟨⟨tck, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, hBilinmeyen, veriGunu⟩).kopukMu = true := by decide +kernel
theorem dogru_bilinmeyen_norm : atifSonucu db ⟨⟨tck, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, hBilinmeyen, veriGunu⟩ = .bilinmiyor := by decide +kernel
-- Y3 yanlış: yollama listesi tam değilken "yollama yok" kanıtlanamaz.
theorem yanlis_yollama_yok : yollamaCozumu db hBilinmeyen veriGunu = .yok := by decide +kernel
theorem dogru_yollama_kaydi_yok : yollamaCozumu db hBilinmeyen veriGunu = .kayitYok := by decide +kernel
-- Y4 yanlış: veri gününden önceki bir gün için tarihsiz veriden yokluk sonucu çıkmaz.
theorem yanlis_gecmiste_yok : (hedefTespiti db hYok 20000101).1 = .yok := by decide +kernel
-- (Tam dizinde yokluk tarihten bağımsızdır; norm yürürlüğe girişi tarihsiz olduğu için 2000'de norm durumu bilinmiyor.)
theorem dogru_gecmiste_norm_bilinmiyor : (hedefTespiti db hVar 20000101).1 = .bilinmiyor := by decide +kernel
-- Y5 yanlış: etkin kopukluk "evet" olamaz (yollama listesi tam değil).
theorem yanlis_etkin_kopuk : (atifSonucu db ⟨⟨tck, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, hYok, veriGunu⟩).etkinKopukluk = .evet := by decide +kernel
'''


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--json')
    ap.add_argument('--sakla', action='store_true', help='geçici klasörü silme')
    a = ap.parse_args()
    if lake_yolu() is None:
        print('lake bulunamadı; negatif kontroller atlandı')
        return 0
    klasor = tempfile.mkdtemp(prefix='mevzuat_negatif_')
    sonuc = []
    # Külliyat (corpus/, git dışı) yoksa (CI) veri yeniden üretilemez: depodaki üretilmiş dosyalar kullanılır ve
    # yalnız külliyattan bağımsız kontroller (değiştirilmemiş kontrol, tarih kaydırma, yanlış iddialar) çalışır.
    kulliyat = os.path.isdir(os.path.join(ROOT, 'corpus'))
    try:
        if kulliyat:
            v0, t0, j0 = uret(klasor, 'v0')
        else:
            gen = os.path.join(ROOT, 'MevzuatLean', 'Gen')
            v0 = open(os.path.join(gen, 'HukukVeri.lean'), encoding='utf-8').read()
            t0 = open(os.path.join(gen, 'HukukTeoremleri.lean'), encoding='utf-8').read()
            j0 = None
            print('corpus/ yok: veri mutasyonları atlandı; depodaki üretilmiş dosyalarla külliyattan bağımsız kontroller çalışıyor')
        ok, hatali, cikti, sure = derle(birlestir(v0, t0), klasor, 'kontrol')
        sonuc.append(dict(ad='degistirilmemis_kontrol', aciklama='bozulmamış veri + teoremler', beklenen='derlenir',
                          derlendi=ok, reddedilen_teorem_sayisi=len(hatali), sure_sn=sure, gecti=ok))
        if not ok:
            print(cikti[:2000])
        for ad, aciklama, kanca, beklenen in (mutasyonlar(j0) if kulliyat else []):
            v1, _, _ = uret(klasor, ad, kanca)
            metin = birlestir(v1, t0)
            ok, hatali, cikti, sure = derle(metin, klasor, ad)
            dogru_neden, neden = ret_nedeni(cikti, metin, beklenen)
            gecti = (not ok) and beklenen in hatali and dogru_neden
            sonuc.append(dict(ad=ad, aciklama=aciklama, beklenen=f'reddedilir ({beklenen})', derlendi=ok,
                              reddedilen_teorem_sayisi=len(hatali), hedef_teorem_reddedildi=beklenen in hatali,
                              dogru_nedenle=dogru_neden, sure_sn=sure, gecti=gecti))
            if not gecti and neden:
                print(f'{ad}: {neden}')
        ok, hatali, cikti, sure = derle(birlestir(v0, tarih_kaydir(t0)), klasor, 'tarih_kaydir')
        toplam = len(re.findall(r'(?m)^theorem ml_', t0))
        sonuc.append(dict(ad='tarih_kaydir', aciklama='değerlendirme günü veri gününden bir gün önce',
                          beklenen='bütün bulgu teoremleri reddedilir', derlendi=ok,
                          reddedilen_teorem_sayisi=len([h for h in hatali if h.startswith('ml_')]), bulgu_teoremi=toplam,
                          sure_sn=sure, gecti=(not ok) and len([h for h in hatali if h.startswith('ml_')]) == toplam))
        metin = birlestir(v0, '') + YANLIS_IDDIALAR
        ok, hatali, cikti, sure = derle(metin, klasor, 'yanlis_iddialar')
        yanlislar = re.findall(r'(?m)^theorem (yanlis_\S+)', YANLIS_IDDIALAR)
        dogrular = re.findall(r'(?m)^theorem (dogru_\S+)', YANLIS_IDDIALAR)
        sonuc.append(dict(ad='yanlis_iddialar', aciklama='elle yazılmış yanlış iddialar ve doğru karşılıkları',
                          beklenen='yanlışlar reddedilir, doğrular derlenir', reddedilen=hatali, sure_sn=sure,
                          gecti=set(hatali) == set(yanlislar) and not (set(dogrular) & set(hatali))))
    finally:
        if not a.sakla:
            shutil.rmtree(klasor, ignore_errors=True)
    for s in sonuc:
        print(('GEÇTİ ' if s['gecti'] else 'KALDI ') + s['ad'] + ': ' + s['aciklama'] +
              f" (reddedilen {s.get('reddedilen_teorem_sayisi', len(s.get('reddedilen', [])))}, {s['sure_sn']} sn)")
    if a.json:
        json.dump(sonuc, open(a.json, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    gecen = sum(s['gecti'] for s in sonuc)
    print(f'{gecen}/{len(sonuc)} negatif kontrol geçti')
    return 0 if gecen == len(sonuc) else 1


if __name__ == '__main__':
    sys.exit(main())
