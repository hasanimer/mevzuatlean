#!/usr/bin/env python3
"""README için grafikleri (SVG, açık ve koyu tema) ve README.md'yi üretir.

Girdi : results/dogrulanan.json, results/dogrulama/cikti_*.json, results/yollama_taramasi.json,
        results/yollama_notlari.json, results/okunamayan_kanunlar.json, results/tarama_ozeti.json
        (results/adaylar_ham.json varsa özet yeniden yazılır), scripts/duyarlilik.py ölçümü,
        corpus/_kanunlar.json ve corpus/_mulga.json (kanun adları, varsa)
Çıktı : docs/img/*-light.svg, docs/img/*-dark.svg, README.md (docs/README.sablon.md içindeki {{anahtar}} alanları doldurulur)

Bütün sayılar sonuç dosyalarından okunur; README'ye elle sayı yazılmaz. Bağımlılık yok (yalnızca standart kütüphane).
Çalıştırma: python3 scripts/grafik_uret.py
"""
import glob
import json
import os
import re
import sys
import textwrap
from collections import Counter
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = os.path.join(ROOT, 'results')
IMG = os.path.join(ROOT, 'docs', 'img')
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import duyarlilik as DU  # noqa: E402

SANS = "-apple-system,BlinkMacSystemFont,'Segoe UI',Helvetica,Arial,sans-serif"
MONO = "ui-monospace,SFMono-Regular,Menlo,Consolas,monospace"

TEMALAR = {
    'light': dict(zemin='#ffffff', kart='#f6f8fa', cizgi='#d0d7de', yazi='#1f2328', soluk='#59636e', beyaz='#ffffff',
                  sahte='#8c959f', yollamali='#0969da', yollamasiz='#cf222e', belirsiz='#bf8700', iyi='#1a7f37',
                  mor='#8250df', turuncu='#bc4c00', turkuaz='#0a7f8c', kod='#eef1f4'),
    'dark': dict(zemin='#0d1117', kart='#151b23', cizgi='#30363d', yazi='#e6edf3', soluk='#9198a1', beyaz='#ffffff',
                 sahte='#6e7681', yollamali='#4493f8', yollamasiz='#f85149', belirsiz='#d29922', iyi='#3fb950',
                 mor='#ab7df8', turuncu='#db6d28', turkuaz='#39c5cf', kod='#0d1117'),
}


def tr_say(n):
    return f'{n:,}'.replace(',', '.')


def tr_yuzde(x, basamak=1):
    return f'%{x:.{basamak}f}'.replace('.', ',')


def en_say(n):
    return f'{n:,}'


def en_yuzde(x, basamak=1):
    return f'{x:.{basamak}f}%'


def lean_surum():
    """lean-toolchain dosyasındaki sürüm (ör. 'leanprover/lean4:v4.36.0' → '4.36.0')."""
    p = os.path.join(ROOT, 'lean-toolchain')
    if not os.path.exists(p):
        return 'unknown'
    return open(p, encoding='utf-8').read().strip().rsplit(':', 1)[-1].lstrip('v')


class Svg:
    def __init__(self, w, h, tema):
        self.w, self.h, self.t = w, h, TEMALAR[tema]
        self.parca = []

    def renk(self, ad):
        return self.t.get(ad, ad)

    def rect(self, x, y, w, h, fill, rx=0, stroke=None, sw=1, dash=None):
        s = f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{self.renk(fill)}"'
        if stroke:
            s += f' stroke="{self.renk(stroke)}" stroke-width="{sw}"'
        if dash:
            s += f' stroke-dasharray="{dash}"'
        self.parca.append(s + '/>')

    def text(self, x, y, s, size=13, fill='yazi', weight=400, anchor='start', mono=False):
        fam = MONO if mono else SANS
        self.parca.append(
            f'<text x="{x:.1f}" y="{y:.1f}" font-family="{fam}" font-size="{size}" font-weight="{weight}" '
            f'fill="{self.renk(fill)}" text-anchor="{anchor}">{escape(s)}</text>')

    def line(self, x1, y1, x2, y2, stroke='cizgi', sw=1, dash=None):
        s = (f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{self.renk(stroke)}" '
             f'stroke-width="{sw}"')
        if dash:
            s += f' stroke-dasharray="{dash}"'
        self.parca.append(s + '/>')

    def path(self, d, fill='none', stroke=None, sw=1.6):
        s = f'<path d="{d}" fill="{self.renk(fill)}"'
        if stroke:
            s += f' stroke="{self.renk(stroke)}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"'
        self.parca.append(s + '/>')

    def pill(self, x, y, s, fill, size=10.5, yazi='beyaz', h=18, pad=8):
        w = len(s) * size * 0.58 + 2 * pad
        self.rect(x, y, w, h, fill, rx=h / 2)
        self.text(x + w / 2, y + h / 2 + size * 0.35, s, size=size, fill=yazi, weight=600, anchor='middle')
        return w

    def ok(self, x, y, renk='yazi'):
        self.path(f'M{x},{y} l3.4,3.6 l6.6,-7.6', stroke=renk, sw=2)

    def baslik(self, baslik, alt=None):
        self.text(24, 36, baslik, size=17, weight=700)
        if alt:
            self.text(24, 56, alt, size=12.5, fill='soluk')

    def render(self):
        arka = f'<rect x="0.5" y="0.5" width="{self.w - 1}" height="{self.h - 1}" rx="12" fill="{self.t["kart"]}" stroke="{self.t["cizgi"]}"/>'
        return (f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" '
                f'height="{self.h}" viewBox="0 0 {self.w} {self.h}" role="img">\n' + arka + '\n' +
                '\n'.join(self.parca) + '\n</svg>\n')


def yigin(s, x, y, w, parcalar, h=26, minw=0):
    """Yatay yığılmış çubuk. parcalar: [(değer, renk, etiket)] ; toplam genişliğe orantılanır."""
    top = sum(p[0] for p in parcalar)
    cx = x
    for i, (v, renk, etiket) in enumerate(parcalar):
        pw = w * v / top
        s.rect(cx, y, max(pw - 1.5, 1), h, renk, rx=3)
        if etiket and pw > 34:
            s.text(cx + pw / 2, y + h / 2 + 4.5, etiket, size=12.5, fill='beyaz', weight=700, anchor='middle')
        cx += pw
    return cx


# ---------------------------------------------------------------- veri
def adlar():
    ad = {}
    for dosya in ('_kanunlar.json', '_mulga.json'):
        p = os.path.join(ROOT, 'corpus', dosya)
        if os.path.exists(p):
            for k in json.load(open(p)):
                ad.setdefault(str(k['no']), k['ad'])
    return ad


KISA = {
    '506': 'Sosyal Sigortalar Kanunu', '5434': 'Emekli Sandığı Kanunu', '1086': 'Hukuk Usulü Muhakemeleri Kanunu',
    '6762': 'Türk Ticaret Kanunu (1956)', '5237': 'Türk Ceza Kanunu (765 madde numaraları)', '298': 'Seçimlerin Temel Hükümleri K.',
    '765': 'Türk Ceza Kanunu (1926)', '1111': 'Askerlik Kanunu', '2499': 'Sermaye Piyasası Kanunu (1981)',
    '2821': 'Sendikalar Kanunu (1983)', '4077': 'Tüketicinin Korunması K. (1995)', '4250': 'İspirto ve Spirtolu İçkiler K.',
    '5510': 'Sosyal Sigortalar ve Genel Sağlık Sigortası K.', '5252': 'TCK Yürürlük ve Uygulama Şekli K.',
    '6100': 'Hukuk Muhakemeleri Kanunu', '6102': 'Türk Ticaret Kanunu', 'KHK 703': 'KHK 703 (2018)',
    '6362': 'Sermaye Piyasası Kanunu', '7179': 'Askeralma Kanunu', '5320': 'CMK Yürürlük ve Uygulama Şekli K.',
    '6356': 'Sendikalar ve Toplu İş Sözleşmesi K.', '6502': 'Tüketicinin Korunması Hakkında Kanun',
    '5411': 'Bankacılık Kanunu', '6112': 'Radyo ve Televizyon Kanunu', '4926': 'Kaçakçılıkla Mücadele Kanunu',
    'AYM iptali': 'Anayasa Mahkemesi iptal kararı',
}


def kisa_ad(no, ad):
    if no in KISA:
        return f'{no} · {KISA[no]}' if not no.startswith(('KHK', 'AYM')) else KISA[no]
    n = ad.get(no)
    if not n:
        return f'{no} sayılı Kanun'
    n = re.sub(r'\s*YÜRÜRLÜKTEN KALDIRIL\w+ HÜKÜMLERİ$', '', n)
    n = re.sub(r'KANUNUNUN$', 'KANUNU', n)
    n = re.sub(r'KANUNUN$', 'KANUNU', n)
    n = n.replace('I', 'ı').replace('İ', 'i').lower()
    n = ' '.join({'i': 'İ', 'ı': 'I'}.get(w[0], w[0].upper()) + w[1:] for w in n.split())
    return f'{no} · {n[:46]}'


# tarama_v2.ELE ile aynı küme (eleme politikası).
ELE = {'degistiren_kanun', 'yururluk_baglami', 'bilincli_mulga_ifadesi', 'uygulama_kanunu'}


def veri():
    from yollama_tarama import kaldiran_numaralari
    kabul = json.load(open(os.path.join(R, 'dogrulanan.json')))['kabul']
    karar = {}
    for f in glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json')):
        for r in json.load(open(f)):
            karar[r['id']] = r['karar']
    kc = Counter(karar.values())
    ozet_yol = os.path.join(R, 'tarama_ozeti.json')
    ham_yol = os.path.join(R, 'adaylar_ham.json')
    if os.path.exists(ham_yol):
        h = json.load(open(ham_yol))
        oz = dict(indirilen_kanun=h['indirilen_kanun'], cikarilan_atif=h['cikarilan_atif'],
                  mulga_kanun_sayisi=h['mulga_kanun_sayisi'], ham_aday=len(h['aday']),
                  ham_tur=dict(Counter(a['tur'] for a in h['aday'])),
                  degistiren_etiketli=sum('degistiren_kanun' in a['etiketler'] for a in h['aday']),
                  degistiren_yalniz=sum(a['etiketler'] == ['degistiren_kanun'] for a in h['aday']),
                  # Değiştiren kanun süzgeci kalksa okumaya girecek adaylar: eleyen tek etiketi bu olan ve
                  # "aynı kanun içi + hedef madde yok" kuralına da takılmayanlar (tarama_v2.politika ile aynı kural).
                  degistiren_sirf=sum(set(a['etiketler']) & ELE == {'degistiren_kanun'}
                                      and not ('ayni_kanun' in a['etiketler'] and a['tur'] == 'hedef madde yok')
                                      for a in h['aday']))
        json.dump(oz, open(ozet_yol, 'w'), ensure_ascii=False, indent=1)
    oz = json.load(open(ozet_yol))
    okunamayan = len(json.load(open(os.path.join(R, 'okunamayan_kanunlar.json')))['kanun'])
    yt = json.load(open(os.path.join(R, 'yollama_taramasi.json')))
    yn = json.load(open(os.path.join(R, 'yollama_notlari.json')))
    yc = Counter(v['durum'] for v in yt.values())
    kald = Counter()
    for x in kabul:
        nos = kaldiran_numaralari(x.get('mulga_eden') or '')
        if nos:
            kald[('KHK ' if nos[0][0] == 'khk' else '') + nos[0][1]] += 1
        elif (x.get('mulga_eden') or '').startswith('AYM'):
            kald['AYM iptali'] += 1
    teorem = [x for x in kabul if x.get('teorem')]
    ok_no = {str(k['no']) for k in json.load(open(os.path.join(R, 'okunamayan_kanunlar.json')))['kanun']}
    tp, cp = os.path.join(R, 'tbmm_kanunlar.json'), os.path.join(R, 'cakisan_numaralar.json')
    tb = json.load(open(tp)) if os.path.exists(tp) else {}
    ck = json.load(open(cp)) if os.path.exists(cp) else {}
    t3_id = [x['id'] for x in json.load(open(os.path.join(R, 'adaylar_v3.json')))['aday']
             if str(x['kaynak_kanun']).endswith('t3')]
    cakisma = dict(tbmm_bulundu=sum(1 for n, r in tb.items() if n in ok_no and r['durum'] == 'bulundu'),
                   cakisan=len(ck), cakisan_indirilen=sum(1 for v in ck.values() if v.get('t3') in ('indirildi', 'indirilmiş')),
                   cakisan_alinamayan=sum(1 for v in ck.values() if v.get('t3') == 'alınamadı'),
                   cakisan_aday=len(t3_id), cakisan_aday_sahte=sum(1 for i in t3_id if karar.get(i) == 'sahte'))
    # Anayasa (2709): kapsam ölçümü (scripts/anayasa_kapsam.py)
    ap = os.path.join(R, 'anayasa_kapsam.json')
    an = {}
    if os.path.exists(ap):
        aj = json.load(open(ap))
        aday_tum = {}
        for ad_ in ('adaylar_tum.json', 'adaylar_v2.json', 'adaylar_v3.json'):
            for x in json.load(open(os.path.join(R, ad_)))['aday']:
                aday_tum[x['id']] = x
        ilgili = [i for i, x in aday_tum.items() if '2709' in (str(x['kaynak_kanun']), str(x['hedef_kanun']))
                  and x.get('hedef_tur', 'kanun') == 'kanun']
        ac = Counter(karar.get(i) for i in ilgili)
        cs, ay, ad_ = aj['capraz_sinama'], aj['anayasaya_atif'], aj['anayasadan_atif']
        an = dict(an_madde=aj['anayasa']['madde'], an_gecici=aj['anayasa']['gecici_madde'],
                  an_mulga=cs['anayasa_mulga_madde_sayisi'], an_6771=len(cs['anayasa_6771_16_notlu']),
                  an_diger_mulga=len(cs['diger_mulga_notlari']), an_atif=ay['toplam_atif'], an_atif_madde=ay['madde_numarasi_atfi'],
                  an_atif_kaynak=ay['kaynak_kanun_sayisi'], an_mulga_atif=ay['mulga_madde'], an_dan_atif=ad_['toplam_atif'],
                  an_ic_atif=ad_['hedef_kanunlar'].get('2709', 0), an_ilgili_aday=len(ilgili),
                  an_regex=aj['bagimsiz_regex']['regex_eslesme'], an_regex_tarama=aj['bagimsiz_regex']['tarayicida_olan'],
                  an_bulgu=ac['gercek_yollamasiz'] + ac['gercek_yollamali'], an_belirsiz=ac['belirsiz'], an_sahte=ac['sahte'])
    mp = os.path.join(R, 'korpus_manifest.json')
    km = json.load(open(mp)) if os.path.exists(mp) else {}
    kor = dict(korpus_ozeti=km.get('ozet_sha256', '')[:16], korpus_dosya=km.get('dosya_sayisi', 0),
               korpus_mb=round(km.get('toplam_bayt', 0) / 1e6))
    nap = os.path.join(R, 'numarasiz_atif_arama.json')
    na = {}
    if os.path.exists(nap):
        nj = json.load(open(nap))['hedefler']
        na = dict(na_yer_3226=nj['3226']['yer'], na_yer_khk90=nj['KHK 90']['yer'], na_bulgu=sum(h['bulgu'] for h in nj.values()))
    el = json.load(open(os.path.join(R, 'bulgular.json')))
    zk = json.load(open(os.path.join(R, 'zaman.json')))['kayitlar']
    katman1 = dict(katman1_bulgu=sum(x.get('durum', 'bulgu') == 'bulgu' for x in el), katman1_kayit=len(el),
                   katman1_belirsiz=sum(x.get('durum') == 'belirsiz' for x in el), katman1_lean=sum(1 for x in el if x['lean_ile_kanitli']),
                   katman1_teorem=len(json.load(open(os.path.join(R, 'teoremler.json')))),
                   zaman_bulgu=len({k['bulgu'] for k in zk if k['teoremler']}),
                   zaman_teorem=sum(len(k['teoremler']) for k in zk))
    hp, akp = os.path.join(R, 'hat_oncesi_kapsam.json'), os.path.join(R, 'dogrulama', 'ajan_kayitlari.json')
    ho = json.load(open(hp))['ozet'] if os.path.exists(hp) else {}
    aj = json.load(open(akp)) if os.path.exists(akp) else {}
    sinif = [g for pt in aj.get('partiler', []) if pt['tur'] == 'siniflandirma' for g in pt['gorevler']]
    kdp = os.path.join(R, 'dogrulama', 'karar_degisiklikleri.json')
    kd = json.load(open(kdp))['ozet'] if os.path.exists(kdp) else {}
    kayit = dict(kd_kayit=kd.get('karar_degisen_kayit', 0), kd_degisiklik=kd.get('karar_degisikligi', 0),
                 kd_metin=kd.get('metin_degisen_kayit', 0), kd_metin_ana=kd.get('metin_degisen_ana_oturum_ayrilan', 0),
                 lg_cagri=aj.get('legaluga_cagrilari', {}).get('tekil_cagri', 0),
                 ho_kanun=ho.get('kanun', 0), ho_dolu=ho.get('dolu', 0), ho_bos=ho.get('bos', 0), ho_yonetmelik=ho.get('yonetmelik', 0),
                 ak_arac=aj.get('ana_oturum', {}).get('arac', ''), ak_model=aj.get('ana_oturum', {}).get('model', ''),
                 ak_ajan=len(sinif), ak_ajan_model=', '.join(sorted({g['model'] for g in sinif})),
                 ak_duzey=', '.join(sorted({g['akil_yurutme'] for g in sinif})))
    ap1, ap2 = os.path.join(R, 'aym_iptal_denetimi.json'), os.path.join(R, 'aym_iptal_okuma.json')
    if os.path.exists(ap1) and os.path.exists(ap2):
        a1, a2 = json.load(open(ap1))['ozet'], json.load(open(ap2))
        kayit.update(aym_isaretli=a1['isaretli'], aym_hat=a1['hat_oncesi_isaretli'], aym_dosya=a1['dipnotlu_dosya'],
                     aym_karar=len(a1['kararlar']), aym_okunan=a2['ozet']['okunan'],
                     aym_kapsam_disi=a2['ozet']['karar'].get('kapsam_disi', 0), aym_ikinci=a2['ozet']['ikinci_okuma'],
                     aym_uyusmayan=len(a2['ozet']['uyusmayan']))
    return dict(katman1=katman1, kayit=kayit, cakisma=cakisma, na=na, an=an, kor=kor,
        dk=dict(dk_etiketli=oz.get('degistiren_etiketli', 0), dk_yalniz=oz.get('degistiren_yalniz', 0),
                dk_sirf=oz.get('degistiren_sirf', 0)),
        bulgu_cift=len({(str(x['kaynak_kanun']), str(x['kaynak_madde']), str(x['hedef_kanun']), str(x['hedef_madde']))
                        for x in kabul}),
        # Ana oturumun okuduğu tur (cikti_25..29) ve 13 Aralık 2026 turu (cikti_30..31, alt ajan) çıktılardan sayılır.
        son_tur_aday=sum(len(json.load(open(os.path.join(R, 'dogrulama', f'cikti_{k}.json')))) for k in range(25, 30)),
        yeni_tur_aday=sum(len(json.load(open(os.path.join(R, 'dogrulama', f'cikti_{k}.json')))) for k in (30, 31)),
        teorem_onerme=len({(x.get('hedef_tur'), str(x['hedef_kanun']), x['desig'], x['sonuc']) for x in teorem}),
        teorem_hedef_kanun=len({(x.get('hedef_tur'), str(x['hedef_kanun'])) for x in teorem if x['sonuc'] == 'kanunMulga'}),
        kabul=kabul, kanun=oz['indirilen_kanun'], okunamayan=okunamayan, okunabilen=oz['indirilen_kanun'] - okunamayan,
        atif=oz['cikarilan_atif'], ham=oz['ham_aday'], okunan=len(karar), sahte=kc['sahte'],
        yollamali=kc['gercek_yollamali'], yollamasiz=kc['gercek_yollamasiz'], belirsiz=kc['belirsiz'],
        bulgu=len(kabul), teorem=len(teorem), teoremsiz=len(kabul) - len(teorem),
        tur=Counter(x['tur'] for x in kabul), sonuc=Counter(x['sonuc'] for x in teorem),
        hedef=Counter(x['hedef_kanun'] for x in kabul).most_common(10), kaldiran=kald.most_common(10),
        kaynak_kanun=len({x['kaynak_kanun'] for x in kabul}), hedef_kanun=len({x['hedef_kanun'] for x in kabul}),
        yol_okundu_yok=yc['okundu_atif_yok'], yol_aym=yc['aym_iptali'], yol_okunamadi=yc['okunamadi'] + yc['kayit_yok'],
        yol_incelendi=yc['okundu_atif_var'], yol_not=len(yn), olc=DU.olc(), mulga_kanun=oz['mulga_kanun_sayisi'],
        yol_okunan=len(yt) - yc['okunamadi'] - yc['kayit_yok'] - yc['aym_iptali'],
        yol_kaldiran_tbmm=len({no for v in yt.values() for no, k in v.get('kaynaklar', {}).items() if k.startswith('TBMM')}),
        yol_okunamayan_no=okunamayan_etiket(kabul, yt))


# ---------------------------------------------------------------- grafikler
def g_hat(S, tema):
    s = Svg(880, 228, tema)
    s.baslik(f'Hat: {tr_say(S["kanun"])} kanundan {S["teorem"]} Lean teoremine',
             'Her adım bir öncekini daraltır. Sayılar gerçek koşudan; üstteki etiket işi kimin yaptığını gösterir.')
    kutular = [
        ('Python', 'mavi', tr_say(S['kanun']), 'kanun metni', f'{tr_say(S["okunabilen"])} tanesi okundu'),
        ('Python', 'mavi', tr_say(S['atif']), 'madde atfı', 'metinlerden çıkarıldı'),
        ('Python', 'mavi', tr_say(S['ham']), 'ham aday', 'hedefi mülga ya da yok'),
        ('Model okur', 'turuncu', tr_say(S['okunan']), 'aday okundu', 'süzgeçten geçenler'),
        ('Kod doğrular', 'iyi', tr_say(S['bulgu']), 'bulgu', 'alıntılar birebir bulundu'),
        ('Lean kanıtlar', 'mor', tr_say(S['teorem']), 'teorem', 'derlendi, sorry yok'),
    ]
    s.t['mavi'] = s.t['yollamali']
    w, bosluk, x0, y0, h = 122, 20, 24, 76, 116
    for i, (kim, renk, sayi, c1, c2) in enumerate(kutular):
        x = x0 + i * (w + bosluk)
        s.rect(x, y0, w, h, 'zemin', rx=9, stroke='cizgi')
        s.pill(x + 9, y0 + 9, kim, renk, size=10)
        s.text(x + w / 2, y0 + 68, sayi, size=27, weight=800, anchor='middle')
        s.text(x + w / 2, y0 + 88, c1, size=12.5, weight=600, anchor='middle')
        s.text(x + w / 2, y0 + 104, c2, size=10.5, fill='soluk', anchor='middle')
        if i < len(kutular) - 1:
            cx = x + w + bosluk / 2
            s.path(f'M{cx - 3},{y0 + h / 2 - 6} l6,6 l-6,6', stroke='soluk', sw=2)
    s.text(24, 216, f'Aday sayısı {tr_say(S["okunan"])}: {tr_say(S["ham"])} ham adaydan etiket politikasıyla seçilenler. '
                    f'Teoremsiz {S["teoremsiz"]} bulgu: hedef yanlış çözülmüş ya da ek/geçici madde.', size=11, fill='soluk')
    return s.render()


def g_karar(S, tema):
    s = Svg(880, 318, tema)
    s.baslik('Ne bulundu', f'{tr_say(S["okunan"])} aday metinden okundu; {S["bulgu"]} tanesi gerçek bulgu.')
    top = S['okunan']
    s.text(24, 92, f'Okunan {tr_say(top)} adayın kararı', size=13, weight=600)
    yigin(s, 24, 102, 832, [(S['sahte'], 'sahte', tr_say(S['sahte'])), (S['yollamali'], 'yollamali', str(S['yollamali'])),
                            (S['yollamasiz'], 'yollamasiz', str(S['yollamasiz'])), (S['belirsiz'], 'belirsiz', '')])
    leg = [('sahte', f'sahte pozitif · {S["sahte"]} ({tr_yuzde(100 * S["sahte"] / top)})'),
           ('yollamali', f'bulgu, yollama var · {S["yollamali"]} ({tr_yuzde(100 * S["yollamali"] / top)})'),
           ('yollamasiz', f'bulgu, yollama yok · {S["yollamasiz"]} ({tr_yuzde(100 * S["yollamasiz"] / top)})'),
           ('belirsiz', f'belirsiz · {S["belirsiz"]} ({tr_yuzde(100 * S["belirsiz"] / top)})')]
    xs = [24, 238, 482, 700]
    for (renk, et), x in zip(leg, xs):
        s.rect(x, 144, 11, 11, renk, rx=2)
        s.text(x + 17, 154, et, size=11.5, fill='soluk')
    t = S['tur']
    s.text(24, 202, f'{S["bulgu"]} bulgunun türü', size=13, weight=600)
    yigin(s, 24, 212, 832, [(t['mülga kanuna atıf'], 'yollamali', str(t['mülga kanuna atıf'])),
                            (t['hedef mülga'], 'turkuaz', str(t['hedef mülga'])),
                            (t['hedef madde yok'], 'turuncu', str(t['hedef madde yok']))])
    sut = [('yollamali', 'Mülga kanuna atıf', 'kanunun tamamı kalkmış (ör. HUMK 1086)'),
           ('turkuaz', 'Mülga maddeye atıf', 'kanun duruyor, madde mülga'),
           ('turuncu', 'Var olmayan maddeye atıf', 'numara artık kanunda yok')]
    for (renk, b, a), x in zip(sut, [24, 306, 588]):
        s.rect(x, 254, 11, 11, renk, rx=2)
        s.text(x + 17, 264, b, size=12, weight=600)
        s.text(x + 17, 281, a, size=11, fill='soluk')
    return s.render()


def g_siralama(S, tema, anahtar, baslik, alt, dipnot=None):
    s = Svg(880, 112 + 28 * 10 + (22 if dipnot else 0), tema)
    s.baslik(baslik, alt)
    ad = adlar()
    satirlar = S[anahtar]
    mx = max(v for _, v in satirlar)
    for i, (no, v) in enumerate(satirlar):
        y = 84 + i * 28
        s.text(24, y + 15, kisa_ad(no, ad), size=12.5)
        bw = 330 * v / mx
        s.rect(430, y + 2, bw, 18, 'yollamali', rx=3)
        s.text(430 + bw + 8, y + 16, str(v), size=12.5, weight=700)
    if dipnot:
        s.text(24, 84 + 28 * 10 + 14, dipnot, size=11, fill='soluk')
    return s.render()


def g_yollama(S, tema):
    # Sıfır değerli dilim ve açıklaması çizilmez (yigin() sıfırı 1 piksellik çizgi olarak çizerdi); yükseklik açıklama sayısına uyar.
    girdi = [(S['yol_okundu_yok'], 'iyi', 'kaldıran metin okundu, ilgili atıf cümlesi yok'),
             (S['yol_aym'], 'yollamali', 'Anayasa Mahkemesi iptali: kanun metni yok, yollama beklenmez'),
             (S['yol_incelendi'], 'turkuaz', 'atıf cümlesi çıktı, elle okundu: yollama değil'),
             (S['yol_okunamadi'], 'turuncu', 'kaldıran metin hiçbir kaynaktan alınamadı: arama kaynak kanunla sınırlı')]
    girdi = [g for g in girdi if g[0] > 0]
    s = Svg(880, 166 + 22 * (len(girdi) - 1), tema)
    top = S['yollamasiz']
    s.baslik(f'"Yollama bulunamadı" ne kadar sağlam? ({top} bulgu)',
             'Yollama yok iddiası bir yokluk iddiasıdır; dayanağı kaldıran metnin okunabilmesine bağlı.')
    yigin(s, 24, 80, 832, [(n, renk, str(n)) for n, renk, _ in girdi], h=30)
    for i, (n, renk, et) in enumerate(girdi):
        y = 142 + i * 22
        s.rect(24, y, 11, 11, renk, rx=2)
        s.text(43, y + 10, f'{n} · {et}', size=12)
    return s.render()


def g_duyarlilik(S, tema):
    o = S['olc']
    s = Svg(880, 392, tema)
    s.baslik('Ne kadarını yakalıyor?',
             f'Hat öncesi bulunmuş {o["cift"]} atıf çiftiyle ölçüldü ({o["bulgu"]} bulgu). Her kutu bir çift; numara bulgu numarasıdır.')
    kategori = {
        'tamam': ('iyi', 'doğrulanan bulguya ulaştı'),
        'yari': ('belirsiz', 'aday oldu, doğrulamadan geçemedi'),
        'a': ('yollamasiz', 'madde numarası yeniden kullanılmış (CMK 250), mülga işareti yok'),
        'b': ('turuncu', 'kanun numarası var, madde numarası yok'),
        'c': ('mor', 'kanun yalnızca adıyla anılıyor, sayı yok'),
    }

    def tur(c):
        if c['dogrulandi']:
            return 'tamam'
        if c['aday']:
            return 'yari'
        return c['nedeni'] or 'c'
    sira = {'tamam': 0, 'yari': 1, 'a': 2, 'b': 3, 'c': 4}
    ciftler = sorted(o['ciftler'], key=lambda c: (sira[tur(c)], c['bulgu']))
    kw, kh, gx, gy, x0, y0 = 54, 40, 10, 10, 24, 80
    for i, c in enumerate(ciftler):
        r, k = divmod(i, 13)
        x, y = x0 + k * (kw + gx), y0 + r * (kh + gy)
        s.rect(x, y, kw, kh, kategori[tur(c)][0], rx=6)
        s.text(x + kw / 2, y + kh / 2 + 4.5, f'#{c["bulgu"]}', size=12.5, fill='beyaz', weight=700, anchor='middle')
    sayim = Counter(tur(c) for c in ciftler)
    ly = y0 + 3 * (kh + gy) + 14
    s.text(24, ly, f'Aday listesine {o["aday"]}/{o["cift"]} ({tr_yuzde(100 * o["aday"] / o["cift"], 0)}) çift girdi, '
                   f'doğrulanan bulguya {o["dogrulanan"]}/{o["cift"]} ({tr_yuzde(100 * o["dogrulanan"] / o["cift"], 0)}) çift ulaştı. '
                   f'Bulgu düzeyinde: {o["bulgu_dogrulanan"]}/{o["bulgu"]}.', size=12.5, weight=600)
    for i, k in enumerate(['tamam', 'yari', 'a', 'b', 'c']):
        y = ly + 22 + i * 22
        s.rect(24, y, 11, 11, kategori[k][0], rx=2)
        s.text(43, y + 10, f'{sayim[k]} · {kategori[k][1]}', size=12)
    return s.render()


def g_lean(S, tema):
    s = Svg(880, 338, tema)
    s.baslik('Kanıt nasıl işliyor', 'Teorem, metindeki mülgalık işaretini Lean çekirdeğine hesaplatır. Yanlış iddia derlenmez.')
    kutu = [('mevzuat.gov.tr', 'kanun metni'), ('Python', 'başlıklar ve (Mülga …) notları'),
            ('Lean verisi', 'Kanun, Madde, mülga bayrağı'), ('Lean çekirdeği', 'sonuc t ⟨id, madde⟩ hesaplanır')]
    w, bos, x0, y0, h = 190, 24, 24, 76, 70
    for i, (b, a) in enumerate(kutu):
        x = x0 + i * (w + bos)
        s.rect(x, y0, w, h, 'zemin', rx=9, stroke='cizgi')
        s.text(x + w / 2, y0 + 30, b, size=14, weight=700, anchor='middle')
        s.text(x + w / 2, y0 + 50, a, size=10.5, fill='soluk', anchor='middle')
        if i < 3:
            cx = x + w + bos / 2
            s.path(f'M{cx - 3},{y0 + h / 2 - 6} l6,6 l-6,6', stroke='soluk', sw=2)
    ornek = next(x for x in S['kabul'] if x.get('teorem') and x['sonuc'] == 'maddeMulga')
    tn = ornek['teorem'].split('.')[-1]
    madde_kodu = int(re.sub(r'\D', '', str(ornek['desig'])) or 0)
    # sol panel: kabul
    px, py, pw, ph = 24, 172, 408, 138
    s.rect(px, py, pw, ph, 'zemin', rx=9, stroke='iyi', sw=1.6)
    s.text(px + 16, py + 28, 'Doğru iddia: derlenir', size=13, weight=700, fill='iyi')
    s.rect(px + 12, py + 40, pw - 24, 52, 'kod', rx=6)
    s.text(px + 22, py + 60, f'theorem {tn} :', size=11, mono=True)
    s.text(px + 22, py + 78, f'  sonuc t_{ornek["hedef_kanun"]} ⟨{ornek["id"]}, {ornek["desig"]}⟩ = .maddeMulga := by decide +kernel', size=10.2, mono=True)
    s.text(px + 16, py + 112, f'{ornek["kaynak_kanun"]} m. {ornek["kaynak_madde"]} → {ornek["hedef_kanun"]} m. {ornek["hedef_madde"]}, '
                              f'{ornek["mulga_eden"]} ile mülga', size=11, fill='soluk')
    # sağ panel: ret
    px2 = 448
    s.rect(px2, py, pw, ph, 'zemin', rx=9, stroke='yollamasiz', sw=1.6)
    s.text(px2 + 16, py + 28, 'Yanlış iddia: Lean reddeder', size=13, weight=700, fill='yollamasiz')
    s.rect(px2 + 12, py + 40, pw - 24, 52, 'kod', rx=6)
    s.text(px2 + 22, py + 60, 'theorem neg1 :  -- 5510 m. 1 yürürlükte', size=11, mono=True)
    s.text(px2 + 22, py + 78, '  sonuc t_5510 ⟨20, 100⟩ = .maddeMulga := by decide +kernel', size=10.2, mono=True)
    s.text(px2 + 16, py + 108, 'error: Tactic `decide` proved that the proposition', size=10, fill='yollamasiz', mono=True)
    s.text(px2 + 16, py + 124, '  sonuc t_5510 { id := 20, madde := 100 } = Sonuc.maddeMulga is false', size=8.9, fill='yollamasiz', mono=True)
    return s.render()


def g_ornek(S, tema):
    x = next((x for x in S['kabul'] if x['id'] == 360), None) or next(x for x in S['kabul'] if x['karar'] == 'gercek_yollamasiz')
    s = Svg(880, 300, tema)
    s.baslik('Örnek bulgu', f'{x["kaynak_kanun"]} sayılı Kanun, yürürlükteki bir hükümde mülga bir maddeye gönderme yapıyor.')
    cw = 392
    # sol kart
    s.rect(24, 76, cw, 156, 'zemin', rx=9, stroke='cizgi')
    s.pill(36, 86, 'ATIF YAPAN', 'sahte', size=9.5)
    s.text(36, 130, f'{x["kaynak_kanun"]} sayılı Kanun m. {x["kaynak_madde"]}', size=15, weight=700)
    satirlar = textwrap.wrap('“' + x['alinti_atif'] + '”', 54)[:5]
    for i, l in enumerate(satirlar):
        s.text(36, 152 + i * 16, l + ('…' if i == 4 and len(textwrap.wrap(x['alinti_atif'], 54)) > 5 else ''), size=11.5, fill='soluk')
    # ok
    s.path('M424,154 l32,0 m-8,-8 l8,8 l-8,8', stroke='yollamasiz', sw=2.4)
    # sağ kart
    x2 = 24 + cw + 72
    s.rect(x2, 76, cw, 156, 'zemin', rx=9, stroke='yollamasiz', sw=1.6)
    s.pill(x2 + 12, 86, 'ATIF YAPILAN', 'yollamasiz', size=9.5)
    s.text(x2 + 12, 130, f'{x["hedef_kanun"]} sayılı Kanun m. {madde_str(x["hedef_madde"])}', size=15, weight=700)
    s.rect(x2 + 12, 142, cw - 24, 30, 'kod', rx=6)
    s.text(x2 + 22, 162, x['alinti_mulga'][:56], size=11.5, mono=True, fill='yollamasiz')
    s.text(x2 + 12, 194, f'Mülga eden: {x["mulga_eden"]}', size=11.5, fill='soluk')
    s.text(x2 + 12, 212, 'Yeni hükme yönlendiren yollama hükmü bulunamadı.' if x['karar'] == 'gercek_yollamasiz' else
           f'Yollama: {(x.get("yollama") or {}).get("hukum", "")}', size=11.5, fill='soluk')
    # etiketler
    px = 24
    px += s.pill(px, 252, 'yollama bulunamadı' if x['karar'] == 'gercek_yollamasiz' else 'yollama var', 'yollamasiz' if x['karar'] == 'gercek_yollamasiz' else 'yollamali', size=10.5) + 8
    px += s.pill(px, 252, 'alıntılar kodla doğrulandı', 'iyi', size=10.5) + 8
    if x.get('teorem'):
        s.pill(px, 252, 'Lean: ' + x['teorem'].split('.')[-1], 'mor', size=10.5)
    return s.render()


def madde_str(m):
    return ', '.join(m) if isinstance(m, (list, tuple)) else str(m)


def g_rozet(S, tema):
    oge = [('Lean', '4.36.0', 'mor'), ('teorem', str(S['teorem']), 'iyi'), ('sorry', '0', 'iyi'),
           ('bulgu', str(S['bulgu']), 'yollamali'), ('kanun', tr_say(S['okunabilen']), 'yollamali'),
           ('veri', '11 Ara 2026', 'sahte')]
    s = Svg(1, 1, tema)
    x = 0
    parca = []
    for et, de, renk in oge:
        w1 = len(et) * 6.9 + 16
        w2 = len(de) * 6.9 + 16
        parca.append(f'<g><rect x="{x}" y="0" width="{w1 + 1:.1f}" height="22" rx="4" fill="{s.t["sahte"] if tema == "light" else "#484f58"}"/>'
                     f'<rect x="{x + w1:.1f}" y="0" width="{w2:.1f}" height="22" rx="4" fill="{s.t[renk]}"/>'
                     f'<rect x="{x + w1 - 4:.1f}" y="0" width="8" height="22" fill="{s.t[renk]}"/>'
                     f'<text x="{x + w1 / 2:.1f}" y="15" font-family="{SANS}" font-size="11.5" font-weight="600" fill="#ffffff" text-anchor="middle">{escape(et)}</text>'
                     f'<text x="{x + w1 + w2 / 2:.1f}" y="15" font-family="{SANS}" font-size="11.5" font-weight="600" fill="#ffffff" text-anchor="middle">{escape(de)}</text></g>')
        x += w1 + w2 + 8
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="{x - 8:.0f}" height="22" '
            f'viewBox="0 0 {x - 8:.0f} 22" role="img">\n' + '\n'.join(parca) + '\n</svg>\n')


GRAFIKLER = {
    'rozetler': g_rozet, 'hat': g_hat, 'karar': g_karar, 'ornek': g_ornek, 'yollama': g_yollama,
    'duyarlilik': g_duyarlilik, 'lean': g_lean,
    'hedefler': lambda S, t: g_siralama(S, t, 'hedef', 'En çok kopuk atıf alan kanunlar',
                                          'Hedef kanuna göre bulgu sayısı (ilk 10).',
                                          '5237: eski 765 sayılı Türk Ceza Kanununun madde numaraları 5237\'ye çözülmüş atıflar (11 kaydın hepsi).'),
    'kaldiran': lambda S, t: g_siralama(S, t, 'kaldiran', 'Kopukluğu en çok doğuran kanunlar',
                                          'Hedefi yürürlükten kaldıran kanun ya da karara göre bulgu sayısı (ilk 10).'),
}


def resim(ad, alt):
    """Açık/koyu temaya göre değişen <picture> (GitHub site temasına uyar)."""
    alt = alt.replace('"', "'")
    return (f'<picture>\n  <source media="(prefers-color-scheme: dark)" srcset="docs/img/{ad}-dark.svg">\n'
            f'  <img alt="{alt}" src="docs/img/{ad}-light.svg">\n</picture>')


def okunamayan_etiket(kabul, yt):
    """Okunamayan kaldıran metinleri tür belirterek yazar: 'KHK 560 ve 2595 sayılı Kanun' (okunamayan kaldıran metinlerin biçimi)."""
    from yollama_tarama import kaldiran_numaralari
    etiket = {}
    for x in kabul:
        v = yt.get(str(x['id']))
        if not v or v['durum'] != 'okunamadi':
            continue
        for tur, no in kaldiran_numaralari(x.get('mulga_eden') or ''):
            if no in v['okunamayan']:
                etiket[(tur, no)] = f'KHK {no}' if tur == 'khk' else f'{no} sayılı Kanun'
    parcalar = [e for _, e in sorted(etiket.items(), key=lambda kv: (kv[0][0] != 'khk', int(kv[0][1])))]
    return ' ve '.join(parcalar) if len(parcalar) < 3 else ', '.join(parcalar[:-1]) + ' ve ' + parcalar[-1]


def readme(S, ad='README'):
    """docs/<ad>.sablon.md şablonunu sayılarla doldurur (README ve docs/YONTEM.md aynı sayıları kullanır).

    ad 'README.en' ise sayılar İngilizce biçimde yazılır (15,618; 52%); öteki şablonlar Türkçe biçimdedir (15.618; %52).
    """
    sablon = open(os.path.join(ROOT, 'docs', ad + '.sablon.md'), encoding='utf-8').read()
    ingilizce = ad == 'README.en'
    say, yuzde = (en_say, en_yuzde) if ingilizce else (tr_say, tr_yuzde)
    o = S['olc']
    deger = dict(
        kanun=say(S['kanun']), okunabilen=say(S['okunabilen']), okunamayan=S['okunamayan'], atif=say(S['atif']),
        ham=say(S['ham']), okunan=say(S['okunan']), sahte=S['sahte'], yollamali=S['yollamali'],
        yollamasiz=S['yollamasiz'], belirsiz=S['belirsiz'], bulgu=S['bulgu'], teorem=S['teorem'], teoremsiz=S['teoremsiz'],
        kaynak_kanun=S['kaynak_kanun'], hedef_kanun=S['hedef_kanun'], yol_okundu_yok=S['yol_okundu_yok'],
        yol_aym=S['yol_aym'], yol_okunamadi=S['yol_okunamadi'], yol_incelendi=S['yol_incelendi'],
        yol_okunan=S['yol_okunan'], yol_kaldiran_tbmm=S['yol_kaldiran_tbmm'], yol_okunamayan_no=S['yol_okunamayan_no'],
        yol_okunamadi_cumle=(f'; {S["yol_okunamadi"]} tanesinde kaldıran metin hiçbir kaynaktan alınamadı ({S["yol_okunamayan_no"]}); '
                             'orada arama kaynak kanunla sınırlıdır' if S['yol_okunamadi']
                             else '; kaldıran metni hiçbir kaynaktan alınamayan kayıt kalmadı'),
        cift=o['cift'], cift_bulgu=o['bulgu'], cift_aday=o['aday'], cift_dogrulanan=o['dogrulanan'],
        yuzde_aday=yuzde(100 * o['aday'] / o['cift'], 0), yuzde_dogrulanan=yuzde(100 * o['dogrulanan'] / o['cift'], 0),
        bulgu_aday=o['bulgu_aday'], bulgu_dogrulanan=o['bulgu_dogrulanan'],
        son_tur_aday=S['son_tur_aday'], yeni_tur_aday=S['yeni_tur_aday'], bulgu_cift=S['bulgu_cift'], bulgu_yinelenen=S['bulgu'] - S['bulgu_cift'], teorem_onerme=S['teorem_onerme'],
        teorem_hedef_kanun=S['teorem_hedef_kanun'], kanun_numara=say(S['kanun'] - S['cakisma']['cakisan_indirilen']),
        sonuc_kanun=S['sonuc']['kanunMulga'], sonuc_madde=S['sonuc']['maddeMulga'], sonuc_yok=S['sonuc']['maddeYok'],
        lean_surum=lean_surum())
    deger.update(S['katman1'])
    deger.update(S['kayit'])
    deger.update(S['cakisma'])
    deger.update(S['na'])
    deger.update(S['an'])
    deger.update(S['dk'])
    deger.update(S['kor'])
    deger['korpus_dosya'] = say(S['kor']['korpus_dosya'])
    if ingilizce:
        # Ham tamsayılar da İngilizce binlik ayırıcıyla yazılır (bool tamsayı sayılmaz).
        deger = {k: en_say(v) if isinstance(v, int) and not isinstance(v, bool) else v for k, v in deger.items()}
    for k, v in deger.items():
        sablon = sablon.replace('{{' + k + '}}', str(v))
    sablon = re.sub(r'\[\[(\w+)\|([^\]]+)\]\]', lambda m: resim(m.group(1), m.group(2)), sablon)
    kalan = re.findall(r'\{\{(\w+)\}\}', sablon)
    if kalan:
        raise SystemExit(f'Doldurulmayan alanlar: {sorted(set(kalan))}')
    if ingilizce:
        açık = (f'<!-- Generated from docs/{ad}.sablon.md by scripts/grafik_uret.py; do not edit by hand. '
                'Numbers come from the files in results/. -->\n')
    else:
        açık = f'<!-- Bu dosya docs/{ad}.sablon.md dosyasından scripts/grafik_uret.py ile üretilir; elle düzenlemeyin. -->\n'
    return açık + sablon


def main():
    os.makedirs(IMG, exist_ok=True)
    S = veri()
    for ad, f in GRAFIKLER.items():
        for tema in ('light', 'dark'):
            open(os.path.join(IMG, f'{ad}-{tema}.svg'), 'w', encoding='utf-8').write(f(S, tema))
    print(f'{len(GRAFIKLER) * 2} SVG yazıldı: docs/img/')
    if os.path.exists(os.path.join(ROOT, 'docs', 'README.sablon.md')):
        open(os.path.join(ROOT, 'README.md'), 'w', encoding='utf-8').write(readme(S))
        print('README.md yazıldı')
    if os.path.exists(os.path.join(ROOT, 'docs', 'README.en.sablon.md')):
        open(os.path.join(ROOT, 'README.en.md'), 'w', encoding='utf-8').write(readme(S, 'README.en'))
        print('README.en.md yazıldı')
    if os.path.exists(os.path.join(ROOT, 'docs', 'YONTEM.sablon.md')):
        open(os.path.join(ROOT, 'docs', 'YONTEM.md'), 'w', encoding='utf-8').write(readme(S, 'YONTEM'))
        print('docs/YONTEM.md yazıldı')


if __name__ == '__main__':
    main()
