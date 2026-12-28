#!/usr/bin/env python3
"""Makalede kullanılacak sayıların ve kanıtların dosyalarla uyumunu denetler (salt okunur; hiçbir dosya yazmaz).

Denetimler
  1. Karar kayıtları: her aday için tam bir karar var, yinelenen/yetim karar yok, kabul ∪ reddedilen = kararlar.
  2. Sayılar: bulgu = yollamalı + yollamasız; kabul kayıtlarındaki teorem = Lean dosyasındaki teorem; her teoremin (hedef,
     aday kimliği, madde, sonuç) kaydıyla aynı.
  3. Lean kaynağı: hiçbir .lean dosyasında `sorry`, `admit`, `native_decide` yok (yorumlar dâhil; CI ile aynı kural). `lake` varsa scripts/AksiyomDenetimi.lean ile
     bütün teoremlerin aksiyonları sınanır: `sorryAx` ve `Lean.ofReduceBool` bulunmamalı.
  4. Çıktılar: README ve rozetteki sayılar, Excel'deki bulgu satırı sayısı kayıtlarla aynı.
  5. Külliyat (corpus/ varsa): atıf, mülgalık ve yollama alıntıları metinde birebir var; her madde sonucu (mülga/yok)
     külliyat ayrıştırmasıyla yeniden türetilince aynı; TaramaHedefler.lean'deki madde ağaçları ayrıştırmayla aynı;
     külliyat manifesti (results/korpus_manifest.json) tutuyor.
  6. Kaldıran metin kaynakları: results/resmi_kaynak.json (durum, sabitlenmiş sha256, metin özeti = corpus dosyası, 2595 çapraz
     sınaması) ve results/tbmm_khk.json (KHK 560: iki TBMM kaydı aynı PDF, m. 21 / 4250 listesi Sağlık Bakanlığı sayfası ve
     külliyatla aynı) yollama taramasıyla tutarlı.

Çalıştırma: python3 scripts/tutarlilik.py          çıkış kodu 0: hepsi geçti, 1: en az biri başarısız, atlananlar yazılır.
"""
import glob
import json
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = os.path.join(ROOT, 'results')
sys.path.insert(0, os.path.join(ROOT, 'scripts'))

SONUC = []  # (durum, ad, ayrıntı)  durum: ok | HATA | atlandı


def kontrol(ad, ok, ayrinti=''):
    SONUC.append(('ok' if ok else 'HATA', ad, ayrinti))


def atla(ad, neden):
    SONUC.append(('atlandı', ad, neden))


def kayitlar():
    dog = json.load(open(os.path.join(R, 'dogrulanan.json')))
    kararlar, adaylar = {}, {}
    yinelenen = []
    for f in sorted(glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json'))):
        for r in json.load(open(f)):
            if r['id'] in kararlar:
                yinelenen.append(r['id'])
            kararlar[r['id']] = r
    for f in ('adaylar_tum.json', 'adaylar_v2.json', 'adaylar_v3.json'):
        for x in json.load(open(os.path.join(R, f)))['aday']:
            adaylar[x['id']] = x
    return dog['kabul'], dog['reddedilen'], kararlar, adaylar, yinelenen


def lean_denetimi(kabul):
    lean_yol = os.path.join(ROOT, 'MevzuatLean', 'Gen', 'TaramaTeoremler.lean')
    t = open(lean_yol, encoding='utf-8').read()
    satirlar = re.findall(r'^theorem (\S+) : sonuc t_(\w+) ⟨(\d+), (\d+)⟩ = \.(\w+) := by decide \+kernel$', t, re.M)
    kabul_teorem = [x for x in kabul if x.get('teorem')]
    kontrol('Lean: teorem sayısı = kabul kayıtlarındaki teorem sayısı',
            len(satirlar) == len(kabul_teorem) == len(re.findall(r'^theorem ', t, re.M)),
            f'Lean {len(satirlar)}, kayıt {len(kabul_teorem)}')
    lean = {a: (h, int(i), int(d), s) for a, h, i, d, s in satirlar}
    yanlis = []
    for x in kabul_teorem:
        ad = x['teorem'].split('.')[-1]
        hedef = ('khk' if x.get('hedef_tur') == 'khk' else '') + str(x['hedef_kanun'])
        if lean.get(ad) != (hedef, x['id'], x['desig'], x['sonuc']):
            yanlis.append(ad)
    kontrol('Lean: her teorem kaydın (hedef, kimlik, madde, sonuç) değeriyle aynı', not yanlis, ', '.join(yanlis[:5]))
    yasak = []
    # CI ile aynı kural (.github/workflows/lean.yml): depodaki bütün .lean dosyaları, yorumlar dâhil.
    for f in glob.glob(os.path.join(ROOT, '**', '*.lean'), recursive=True):
        if os.sep + '.lake' + os.sep in f:
            continue
        yasak += [(os.path.relpath(f, ROOT), w) for w in re.findall(r'\b(sorry|admit|native_decide)\b|\+native', open(f, encoding='utf-8').read())]
    kontrol('Lean: hiçbir .lean dosyasında sorry/admit/native_decide/+native yok (yorumlar dâhil, CI ile aynı kural)', not yasak, str(yasak[:3]))
    lake = shutil.which('lake') or os.path.expanduser('~/.elan/bin/lake')
    if not os.path.exists(lake):
        return atla('Lean: aksiyom denetimi', "lake bulunamadı (elan kurulu değil)")
    p = subprocess.run([lake, 'env', 'lean', os.path.join(ROOT, 'scripts', 'AksiyomDenetimi.lean')], cwd=ROOT,
                       capture_output=True, text=True)
    m = re.search(r'TEOREM (\d+) AKSIYONA_DAYANAN (\d+)', p.stdout)
    if not m:
        return kontrol('Lean: aksiyom denetimi çalıştı (önce lake build)', False, (p.stdout + p.stderr)[:200])
    axs = re.findall(r'AKSIYON (\S+): \[([^\]]*)\]', p.stdout)
    kotu = [n for n, a in axs if re.search(r'sorryAx|ofReduceBool|trustCompiler|_native\.', a)]
    otomatik = [n for n, a in axs if n.endswith('.injEq') and a.strip() == 'propext']
    kontrol('Lean: hiçbir teorem sorryAx ya da Lean.ofReduceBool (native_decide) kullanmıyor', not kotu and int(m.group(2)) == len(axs),
            f'{m.group(1)} teorem, aksiyona dayanan {m.group(2)}: {kotu[:3]}')
    kontrol('Lean: aksiyona dayanan tek teoremler Lean\'in ürettiği injEq (yalnız propext)', len(otomatik) == len(axs),
            f'{len(otomatik)}/{len(axs)}')
    SONUC.append(('bilgi', 'Lean: aksiyom özeti', f'{m.group(1)} teorem; {int(m.group(1)) - len(axs)} tanesi hiçbir aksiyoma dayanmıyor'))
    # Genişletilmiş model (Mevzuat.Hukuk), CBK ve yönetmelik kitaplıkları: yalnız standart aksiyomlar (propext,
    # Quot.sound, Classical.choice) serbesttir; betikler başka her aksiyomu `*_YASAK` satırıyla yazar (CI ile aynı kural).
    for betik, ozet in (('AksiyomDenetimi.lean', 'HUKUK_TEOREM'), ('AksiyomDenetimiCbk.lean', 'CBK_TEOREM'),
                        ('AksiyomDenetimiYonetmelik.lean', 'YONETMELIK_TEOREM')):
        cikti = p.stdout if betik == 'AksiyomDenetimi.lean' else subprocess.run(
            [lake, 'env', 'lean', os.path.join(ROOT, 'scripts', betik)], cwd=ROOT, capture_output=True, text=True).stdout
        mo = re.search(rf'(?m)^{ozet} (\d+) STANDART_AKSIYOMLU (\d+) AKSIYOMSUZ (\d+) YASAK (\d+)', cikti)
        yasak = re.findall(r'(?m)^\w+_YASAK (\S+)', cikti)
        kontrol(f'Lean: {ozet.split("_")[0].title()} teoremleri yalnız standart aksiyomlara dayanıyor ({betik})',
                bool(mo) and mo.group(4) == '0' and not yasak and not re.search(r'_native\.', cikti),
                f'{mo.group(1)} teorem, standart aksiyomlu {mo.group(2)}' if mo else 'özet satırı yok (önce lake build)')


def cikti_denetimi(kabul):
    n, teorem = len(kabul), sum(1 for x in kabul if x.get('teorem'))
    readme = open(os.path.join(ROOT, 'README.md'), encoding='utf-8').read()
    kontrol('README: bulgu sayısı kayıtla aynı', f'{n} bulgu, ' in readme, f'{n} bulgu')
    # README "elle düzenlemeyin" der: docs/README.sablon.md'den grafik_uret.py ile üretilir. Elle yapılan bir düzenleme
    # bir sonraki üretimde sessizce silinir; bu yüzden üretilen metin dosyadakiyle aynı olmalıdır.
    import grafik_uret
    uretilen = grafik_uret.readme(grafik_uret.veri())
    fark = [i + 1 for i, (a, b) in enumerate(zip(uretilen.splitlines(), readme.splitlines())) if a != b]
    kontrol('README: şablondan üretilen metinle aynı (elle düzenleme yok)', uretilen == readme,
            '' if uretilen == readme else f'farklı satırlar {fark[:5]}' if fark else 'satır sayısı farklı')
    rozet = open(os.path.join(ROOT, 'docs', 'img', 'rozetler-light.svg'), encoding='utf-8').read()
    kontrol('Rozet: teorem ve bulgu sayıları kayıtla aynı', f'>{teorem}<' in rozet and f'>{n}<' in rozet, f'teorem {teorem}, bulgu {n}')
    try:
        import openpyxl
    except ImportError:
        return atla('Excel: Bulgular sayfası satır sayısı', 'openpyxl yok')
    ws = openpyxl.load_workbook(os.path.join(ROOT, 'outputs', 'mevzuat-atif-denetimi.xlsx'))['Bulgular']
    kontrol('Excel: Bulgular sayfasındaki satır sayısı kayıtla aynı', ws.max_row - 1 == n, f'{ws.max_row - 1} satır')


def kulliyat_denetimi(kabul):
    if len(glob.glob(os.path.join(ROOT, 'corpus', '*.txt'))) < 100:
        return atla('Külliyat denetimleri', 'corpus/ yok (git dışıdır)')
    import dogrulanan_uret as D
    from scan import load
    atif_yok, mulga_yok, yollama_yok = [], [], []
    for x in kabul:
        qa = D.norm(x['alinti_atif'])
        if len(qa) < 25 or qa not in D.metin(str(x['kaynak_kanun'])):
            atif_yok.append(x['id'])
        if D.hicbirinde_var(x['alinti_mulga']) is None and not (
                x['tur'] == 'mülga kanuna atıf' and D.norm(x['alinti_mulga']) in D.mulga_metin(str(x['hedef_kanun']))):
            mulga_yok.append(x['id'])
        if x['karar'] == 'gercek_yollamali' and D.hicbirinde_var((x.get('yollama') or {}).get('alinti')) is None:
            yollama_yok.append(x['id'])
    kontrol('Külliyat: atıf alıntıları kaynak kanun metninde birebir var', not atif_yok, str(atif_yok[:8]))
    kontrol('Külliyat: mülgalık alıntıları metinde birebir var', not mulga_yok, str(mulga_yok[:8]))
    kontrol('Külliyat: yollama alıntıları metinde birebir var', not yollama_yok, str(yollama_yok[:8]))
    ayristirma, farkli = {}, []
    for x in kabul:
        if x['sonuc'] not in ('maddeMulga', 'maddeYok'):
            continue
        h = str(x['hedef_kanun'])
        if h not in ayristirma:
            ayristirma[h] = D.hedef_maddeleri(h)
        arts, d = ayristirma[h], x['desig']
        turetilen = 'maddeYok' if d not in arts else ('maddeMulga' if arts[d] else 'tamam')
        if turetilen != x['sonuc']:
            farkli.append((x['id'], x['sonuc'], turetilen))
    kontrol('Külliyat: madde sonuçları (mülga/yok) ayrıştırmadan yeniden türetilince aynı', not farkli, str(farkli[:5]))
    hedefler = open(os.path.join(ROOT, 'MevzuatLean', 'Gen', 'TaramaHedefler.lean'), encoding='utf-8').read()
    bozuk = []
    for ad, govde in re.findall(r'^def t_(\w+) : Kanun := Kanun\.mk false (.*) true$', hedefler, re.M):
        if ad not in ayristirma:
            ayristirma[ad] = D.hedef_maddeleri(ad)
        lean = {int(a): b == 'true' for a, b in re.findall(r'Madde\.mk (\d+) (true|false)', govde)}
        if lean != ayristirma[ad]:
            bozuk.append(ad)
    kontrol('Külliyat: TaramaHedefler.lean madde ağaçları ayrıştırmayla aynı', not bozuk, str(bozuk[:5]))
    mp = os.path.join(R, 'korpus_manifest.json')
    if not os.path.exists(mp):
        return atla('Külliyat: manifest', 'results/korpus_manifest.json yok (scripts/korpus_manifest.py)')
    import korpus_manifest as KM
    eksik, degisen, fazla = KM.dogrula()
    kontrol('Külliyat: manifestle aynı (eksik ve değişmiş dosya yok)', not eksik and not degisen,
            f'eksik {len(eksik)}, değişmiş {len(degisen)}, fazla {len(fazla)}')


def kaynak_denetimi():
    """Kaldıran metin kaynaklarının kayıtları kendi içinde, birbiriyle, yollama taramasıyla ve (corpus/ varsa) külliyat dosyalarıyla tutarlı."""
    rk_yol, tk_yol, yt_yol = (os.path.join(R, a) for a in ('resmi_kaynak.json', 'tbmm_khk.json', 'yollama_taramasi.json'))
    if not (os.path.exists(rk_yol) and os.path.exists(yt_yol)):
        return atla('Kaynaklar: kaldıran metin kayıtları', 'results/resmi_kaynak.json ya da results/yollama_taramasi.json yok')
    import hashlib
    import resmi_kaynak as RK
    rk, yt = json.load(open(rk_yol)), json.load(open(yt_yol))
    sorunlu = sorted(a for a, v in rk.items() if v.get('durum') not in ('yazildi', 'mevcut_dosyayla_ayni') or not v.get('metin_sha256'))
    kontrol('Kaynaklar: resmi_kaynak.json her kaynak için kayıtlı, yazılmış ve metin özetli', set(rk) == set(RK.KAYNAK) and not sorunlu,
            f'{len(rk)} kaynak; sorunlu: {sorunlu}')
    sabit = sorted(a for a, k in RK.KAYNAK.items() if k.get('sha256') and rk.get(a, {}).get('sha256') != k['sha256'])
    kontrol('Kaynaklar: taranmış PDF kaynaklarının sha256 değeri sabitlenmiş değerle aynı', not sabit, str(sabit))
    tb = json.load(open(os.path.join(R, 'tbmm_kanunlar.json')))
    ocr_kaydi = {no: rk.get(f'kaldiran/{no}') or tb.get(no) or {} for v in yt.values() for no in v.get('kaynaklar', {})}
    ocr_no = sorted({no for v in yt.values() for no, et in v.get('kaynaklar', {}).items() if 'OCR' in et})
    eksik = [no for no in ocr_no if not (ocr_kaydi[no].get('capraz_sinama', {}).get('sonuc') == 'ayni'
                                         and ocr_kaydi[no].get('elle_dogrulama'))]
    kontrol('Kaynaklar: OCR ile okunan her kaldıran metnin çapraz sınaması "ayni" ve elle doğrulama kaydı var', not eksik,
            f'OCR ile okunan: {ocr_no}; eksik: {eksik}')
    celiski = [(i, no) for i, v in yt.items() for no, et in v.get('kaynaklar', {}).items()
               if 'OCR' in et and v['durum'] == 'okundu_atif_yok'
               and ocr_kaydi[no].get('capraz_sinama', {}).get('yollama_kalibi_sonuc') != 'yok']
    kontrol('Kaynaklar: OCR metninde yollama kalıbı bulunan kaynak için "atıf yok" denmemiş', not celiski, str(celiski))
    if len(glob.glob(os.path.join(ROOT, 'corpus', '*.txt'))) >= 100:
        fark = []
        for a, v in rk.items():
            yol = os.path.join(ROOT, 'corpus', a + '.txt')
            if not os.path.exists(yol):
                fark.append((a, 'dosya yok'))
                continue
            govde = open(yol, encoding='utf-8', errors='ignore').read().split('\n', 1)[1]
            if hashlib.sha256(RK.norm(govde).encode('utf-8')).hexdigest() != v['metin_sha256']:
                fark.append((a, 'metin özeti farklı'))
        kontrol('Kaynaklar: corpus dosyalarının (ilk satır hariç, boşlukları sadeleştirilmiş) özeti kayıttaki metin_sha256 ile aynı', not fark, str(fark))
    else:
        atla('Kaynaklar: corpus dosyalarının metin özeti', 'corpus/ yok (git dışıdır)')
    if not os.path.exists(tk_yol):
        return atla('Kaynaklar: TBMM KHK kaydı (KHK 560)', 'results/tbmm_khk.json yok (scripts/tbmm_khk.py)')
    tk = json.load(open(tk_yol)).get('560', {})
    m = tk.get('metin', {})
    saglik = rk.get('khk/560', {}).get('capraz_sinama', {}).get('sayfa_4250_maddeleri')
    tbmm_liste = m.get('m21_4250', {}).get('maddeler')
    kontrol('Kaynaklar: KHK 560 TBMM nüshası: iki kayıt aynı PDF; m. 21 / 4250 listesi Sağlık Bakanlığı sayfasıyla aynı',
            tk.get('kayit_sayisi') == 2 and tk.get('pdf_ayni') is True and m.get('sonuc') == 'ayni' and bool(saglik) and tbmm_liste == saglik,
            f'TBMM {tbmm_liste}, Sağlık Bakanlığı {saglik}')
    kontrol('Kaynaklar: KHK 560 TBMM kaydında 22. dönem "KANUNLAŞTI" ve 5179 sayılı Kanun',
            any(k.get('donem_yasama_yili', '').startswith('22') and k.get('son_durum') == 'KANUNLAŞTI' and k.get('kanun_no') == '5179'
                for k in tk.get('kayitlar', [])))


def main():
    kabul, red, kararlar, adaylar, yinelenen = kayitlar()
    kabul_id, red_id = {x['id'] for x in kabul}, {x['id'] for x in red}
    kontrol('Kararlar: yinelenen karar yok', not yinelenen, str(yinelenen[:5]))
    kontrol('Kararlar: her aday için karar var, adaysız karar yok', set(kararlar) == set(adaylar),
            f'aday {len(adaylar)}, karar {len(kararlar)}')
    kontrol('Kararlar: kabul ∪ reddedilen = kararlar ve kesişim boş', kabul_id | red_id == set(kararlar) and not (kabul_id & red_id),
            f'{len(kabul_id)} + {len(red_id)} = {len(kabul_id | red_id)}')
    sayim = {k: sum(1 for x in kabul if x['karar'] == k) for k in ('gercek_yollamali', 'gercek_yollamasiz')}
    kontrol('Sayılar: bulgu = yollamalı + yollamasız', len(kabul) == sum(sayim.values()), f'{len(kabul)} = {sayim}')
    kontrol('Sayılar: kabul kayıtlarının kararı kararlar dosyasıyla aynı', all(kararlar[x['id']]['karar'] == x['karar'] for x in kabul))
    lean_denetimi(kabul)
    cikti_denetimi(kabul)
    kaynak_denetimi()
    kulliyat_denetimi(kabul)
    for durum, ad, ayrinti in SONUC:
        print(f'[{durum:7s}] {ad}' + (f'  ({ayrinti})' if ayrinti else ''))
    hata = sum(1 for d, _, _ in SONUC if d == 'HATA')
    print(f'\n{sum(1 for d, _, _ in SONUC if d == "ok")} geçti, {hata} başarısız, {sum(1 for d, _, _ in SONUC if d == "atlandı")} atlandı')
    sys.exit(1 if hata else 0)


if __name__ == '__main__':
    main()
