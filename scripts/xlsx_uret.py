#!/usr/bin/env python3
"""Doğrulanan bulguları Excel'e döker: outputs/mevzuat-atif-denetimi.xlsx

Girdi : results/dogrulanan.json (kod kanıt kontrolünden geçmiş bulgular), results/dogrulama/cikti_*.json
        (belirsiz kararlar), results/okunamayan_kanunlar.json, results/bulgular.json (hat öncesi bulgular),
        corpus/_kanunlar.json ve corpus/_mulga.json (kanun adları)
Çıktı : outputs/mevzuat-atif-denetimi.xlsx
Gereksinim: openpyxl (proje dışı kurulum yapmayın; bir .venv içinde kurun).
"""
import glob
import json
import os
import re
import sys

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = os.path.join(ROOT, 'results')
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import duyarlilik as DU  # noqa: E402  (BILINEN ve eslesir)
from web_veri_uret import kanun_adi  # noqa: E402

OKUNAMAZ = re.compile(r'[\x00-\x08\x0b\x0c\x0e-\x1f]')


def temiz(x):
    return OKUNAMAZ.sub('', x) if isinstance(x, str) else x


KUCUK = {'ve', 'ile', 'dair', 'hakkında', 'ait', 'için', 'veya', 'ya', 'da'}


def tr_baslik(s):
    """BÜYÜK HARFLİ kanun adını Türkçe kurallarıyla Başlık Biçimine çevirir (str.title() 'İ' harfini bozar)."""
    s = s.replace('I', 'ı').replace('İ', 'i').lower()
    out = []
    for w in s.split():
        if out and w in KUCUK:
            out.append(w)
            continue
        c = {'i': 'İ', 'ı': 'I'}.get(w[0], w[0].upper())
        out.append(c + w[1:])
    return ' '.join(out)


def kisalt(s, n=80):
    if len(s) <= n:
        return s
    return s[:n].rsplit(' ', 1)[0] + '…'


def metinden_adlar(gerekli):
    """Adı JSON listelerinde olmayan kanunlar için adı külliyatın kendisinden bulur: diğer kanunlarda
    'NNN sayılı <ad> Kanunu' biçiminde en sık geçen ifade. En az iki sözcüklü ad değilse numara olarak bırakılır."""
    import collections
    oy = {n: collections.Counter() for n in gerekli}
    for f in glob.glob(os.path.join(ROOT, 'corpus', '*.txt')):
        if os.path.basename(f).startswith('_'):
            continue
        t = re.sub(r'\s+', ' ', open(f, encoding='utf-8', errors='ignore').read())
        for n in gerekli:
            for m in re.finditer(r'(?<!\d)' + n + r' sayılı ((?:[A-ZÇĞİÖŞÜ][\wçğıöşüâîû\'’\.\-]*\s+){1,8}?'
                                 r'(?:Kanunu?|Kanun Hükmünde Kararname\w*|Kararname\w*))', t):
                ad = m.group(1).strip()
                oy[n][ad[:-1] if ad.endswith('Kanunu') else ad] += 1
    def baslik(ad):
        # Regex'in isteğe bağlı 'u'su "Kanunun/Kanununa" çekimlerinde iyelik 'u'sunu da yakalar; sayarken atılır. Modern kanun
        # başlıkları iyeliklidir ("Finansal Kiralama Kanunu"); eski "hakkında/dair Kanun" başlıkları değildir.
        if ad.endswith('Kanun') and not re.search(r'(?i)\b(hakkında|dair|hk\.)\b', ad):
            return ad + 'u'
        return ad
    return {n: baslik(c.most_common(1)[0][0]) for n, c in oy.items() if c and len(c.most_common(1)[0][0].split()) >= 2}


def adlar(gerekli):
    ad = {}
    for dosya in ('_kanunlar.json', '_mulga.json'):
        p = os.path.join(ROOT, 'corpus', dosya)
        if os.path.exists(p):
            for k in json.load(open(p)):
                ad.setdefault(str(k['no']), tr_baslik(kanun_adi(k['ad'])))
    eksik = sorted(n for n in gerekli if n not in ad)
    ad.update(metinden_adlar(eksik))
    return ad


def madde(m):
    if isinstance(m, (list, tuple)):
        return ', '.join(str(x) for x in m)
    return str(m)


def kanun(no, ad):
    return f'{no} sayılı Kanun' + (f' ({kisalt(ad[no])})' if no in ad else '')


def hedef_etiket(x, ad):
    """Atıf yapılan kanun/KHK: KHK ise numara ve adıyla ('90 sayılı Ödünç Para Verme İşleri Hakkında Kanun Hükmünde
    Kararname'), değilse 'N sayılı Kanun (kısa ad)'. KHK numarası kanun numarasıyla çakışabilir; ad kanun listesinden aranmaz."""
    if x.get('hedef_tur') == 'khk':
        return f"{x['hedef_kanun']} sayılı {x.get('hedef_ad') or 'Kanun Hükmünde Kararname'}"
    return kanun(x['hedef_kanun'], ad)


def tablo(ws, baslik, satirlar, genislik):
    ws.append(baslik)
    for c in ws[1]:
        c.font = Font(bold=True, color='FFFFFF')
        c.fill = PatternFill('solid', fgColor='1F3864')
        c.alignment = Alignment(wrap_text=True, vertical='center')
    for s in satirlar:
        ws.append([temiz(x) for x in s])
    for i, w in enumerate(genislik, 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    for row in ws.iter_rows(min_row=2):
        for c in row:
            c.alignment = Alignment(wrap_text=True, vertical='top')
    ws.freeze_panes = 'A2'
    ws.auto_filter.ref = ws.dimensions


def kaynak_notu(v):
    """Yollama taramasının hangi kaynaktan okuduğunu hücreye yazar (TBMM özgün metni mi, mevzuat.gov.tr mi)."""
    k = v.get('kaynaklar') or {}
    ok = (' | Okunan: ' + ', '.join(f'{no} ({et})' for no, et in k.items())) if k else ''
    return ok + ((' | Okunamayan: ' + ', '.join(v['okunamayan'])) if v.get('okunamayan') else '')


def main():
    d = json.load(open(os.path.join(R, 'dogrulanan.json')))
    kabul = d['kabul']
    ad = adlar({x['kaynak_kanun'] for x in kabul} | {x['hedef_kanun'] for x in kabul if x.get('hedef_tur') != 'khk'})
    bilinen = DU.BILINEN
    yp = os.path.join(R, 'yollama_taramasi.json')
    yt = {int(k): v for k, v in json.load(open(yp)).items()} if os.path.exists(yp) else {}
    np_ = os.path.join(R, 'yollama_notlari.json')
    yn = {int(k): v for k, v in json.load(open(np_)).items()} if os.path.exists(np_) else {}
    DURUM = {
        'okundu_atif_yok': ('Yüksek (yollama bulunamadı)',
                            "Kaldıran metin okundu; kaldırılan hükümlere ya da hedef kanuna değinen 'atıf' cümlesi yok"),
        'aym_iptali': ('Yüksek (yollama bulunamadı)', 'Kaldıran hüküm AYM iptali: kanun metni yok, yollama beklenmez'),
        'okundu_atif_var': ('Yüksek (ajan: yollama yok; kaldıran metinde atıf cümlesi var, elle bakın)',
                            "Kaldıran metin okundu; 'atıf' geçen cümle var (örnekler yanda), elle bakılmalı"),
        'okunamadi': ('Yüksek (kaldıran metin okunamadı; yollama araması eksik)',
                      'Kaldıran metin hiçbir kaynaktan alınamadı: yollama araması kaynak kanunla sınırlı (ajan web\'den okumuş olabilir, kayıt yok)'),
        'kayit_yok': ('Yüksek (mülga eden kaydı çözülemedi)', 'Mülga eden alanı çözülemedi'),
    }
    oz = json.load(open(os.path.join(R, 'tarama_ozeti.json')))
    # Öncelik sitedeki ile aynı kaynaktan gelir: denetim motorunun öncelik kuralları (O0-O6). Yollamaya dayalı eski sınıf
    # ayrı sütunda kalır. Denetim kaydı olmayan bulgu yoktur; olursa üretim durur (iki ürün ayrışmasın).
    den = {x['kimlik']: x['oncelik'] for x in json.load(open(os.path.join(R, 'denetim', 'bulgu_denetimi.json')))['kayitlar']}

    def oncelik(kimlik):
        if kimlik not in den or not den[kimlik]:
            raise SystemExit(f'{kimlik}: denetim kaydında öncelik yok; önce scripts/denetim_motoru.py çalıştırın')
        o = den[kimlik]
        return f"{o['duzey']} ({o['kural']})"

    wb = Workbook()

    # --- Bulgular
    def bilinen_no(x):
        for b in bilinen:
            if DU.eslesir(x, b):
                return f'#{b[0]}'
        return ''

    def sira(x):
        return (0 if x['karar'] == 'gercek_yollamasiz' else 1, x['hedef_kanun'], x['kaynak_kanun'], x['id'])

    satirlar = []
    for n, x in enumerate(sorted(kabul, key=sira), 1):
        yol = x.get('yollama') or {}
        satirlar.append([
            n,
            oncelik(f'ML-A{x["id"]}'),
            ('Yüksek (yollama bulunamadı; kaldıran metindeki atıf cümlesi incelendi, yollama değil)'
             if x['karar'] == 'gercek_yollamasiz' and x['id'] in yn
             else DURUM[yt[x['id']]['durum']][0] if x['karar'] == 'gercek_yollamasiz' and x['id'] in yt
             else 'Yüksek (yollama bulunamadı)' if x['karar'] == 'gercek_yollamasiz' else 'Orta/Düşük (yollama var)'),
            kanun(x['kaynak_kanun'], ad), x['kaynak_madde'],
            x['alinti_atif'],
            hedef_etiket(x, ad), madde(x['hedef_madde']),
            x['alinti_mulga'], x.get('mulga_eden') or '',
            yol.get('hukum', ''), yol.get('alinti', ''),
            x['neden'],
            ((DURUM[yt[x['id']]['durum']][1] + kaynak_notu(yt[x['id']]) + (' | Not: ' + yn[x['id']] if x['id'] in yn else ''))
             if x['karar'] == 'gercek_yollamasiz' and x['id'] in yt
             else 'Yollama hükmü bulundu ve metinde doğrulandı' if x['karar'] == 'gercek_yollamali' else 'Taranmadı'),
            '\n'.join(yt[x['id']].get('cumleler', [])) if x['id'] in yt else '',
            x['tur'] + (' (madde numarasız; hedefli arama)' if x.get('ekleme') == 'numarasiz_atif' else ''),
            ('Evet: ' + x['teorem']) if x.get('teorem') else 'Hayır: ' + (x.get('teorem_yok_nedeni') or ''),
            bilinen_no(x),
            x['id'],
        ])
    ws = wb.active
    ws.title = 'Bulgular'
    tablo(ws, ['No', 'Öncelik (denetim)', 'Yollama sınıfı', 'Atıf yapan kanun', 'Atıf yapan madde', 'Atıf cümlesi (metinden birebir)',
               'Atıf yapılan kanun', 'Atıf yapılan madde', 'Mülgalık kaydı (metinden birebir)', 'Mülga eden',
               'Yollama hükmü', 'Yollama metni (birebir)', 'Açıklama', 'Yollama taraması', "Kaldıran metinde 'atıf' cümlesi (örnek)",
               'Aday türü', 'Lean kanıtı',
               'Hat öncesi bulgu', 'Aday kimliği'],
          satirlar, [5, 14, 22, 30, 11, 60, 30, 11, 50, 14, 16, 50, 60, 40, 60, 16, 32, 12, 9])

    # --- Belirsiz
    bel = []
    for f in sorted(glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json'))):
        for r in json.load(open(f)):
            if r['karar'] == 'belirsiz':
                bel.append(r)
    adaylar = {}
    for dosya in ('adaylar_tum.json', 'adaylar_v2.json', 'adaylar_v3.json'):
        for a in json.load(open(os.path.join(R, dosya)))['aday']:
            adaylar[a['id']] = a
    satir = []
    for r in sorted(bel, key=lambda r: r['id']):
        a = adaylar[r['id']]
        satir.append([r['id'], kanun(a['kaynak_kanun'], ad), a['kaynak_madde'], hedef_etiket(a, ad),
                      madde(a['hedef_madde']), a['tur'], r['neden'], r.get('alinti_atif', '')])
    tablo(wb.create_sheet('Belirsiz'),
          ['Aday kimliği', 'Atıf yapan kanun', 'Madde', 'Atıf yapılan kanun', 'Madde', 'Aday türü',
           'Neden belirsiz', 'Atıf cümlesi'], satir, [9, 30, 10, 30, 10, 16, 80, 60])

    # --- Hat öncesi bulgular (ceza ve ilgili mevzuat taraması, kanun metni okunarak)
    p = os.path.join(R, 'bulgular.json')
    el = json.load(open(p)) if os.path.exists(p) else []
    tablo(wb.create_sheet(f"Hat öncesi ({sum(b.get('durum', 'bulgu') == 'bulgu' for b in el)})"),
          ['No', 'Durum', 'Öncelik (denetim)', 'Proje önceliği (eski)', 'Atıf yapan', 'Atıf yapılan', 'Tespit', 'Yollama', 'Kaynaklar', 'Lean kanıtı'],
          [[b['no'], b.get('belirsiz_nedeni') or b.get('durum', 'bulgu'), oncelik(f'ML-H{b["no"]}'), b['oncelik'], b['atif_yapan'], b['atif_yapilan'], b['tespit'], b['yollama'],
            '\n'.join(f"{k['ad']}: {k['url']}" if isinstance(k, dict) else str(k) for k in b['kaynaklar']),
            'Evet' if b.get('lean_ile_kanitli') else 'Hayır'] for b in el],
          [5, 30, 14, 16, 40, 45, 80, 60, 40, 10])

    # --- Okunamayan kanunlar
    p = os.path.join(R, 'okunamayan_kanunlar.json')
    ok = json.load(open(p))['kanun'] if os.path.exists(p) else []
    tp = os.path.join(R, 'tbmm_kanunlar.json')
    tb = json.load(open(tp)) if os.path.exists(tp) else {}
    DURUM_TBMM = {'bulundu': 'özgün metin TBMM\'den alındı', 'eslesmedi': 'TBMM adresi bulunamadı',
                  'belirsiz': 'birden fazla belge, elle seçilmeli', 'bulunamadi': 'TBMM\'de bulunamadı'}
    tablo(wb.create_sheet('Okunamayan kanunlar'),
          ['Kanun no', 'Adı', 'Tertip', 'TBMM durumu', 'Kabul tarihi (özgün)', 'Madde sayısı (özgün)', 'TBMM bağlantısı'],
          [[k['no'], k['ad'], k['tertip'], DURUM_TBMM.get(tb.get(str(k['no']), {}).get('durum'), 'denenmedi'),
            tb.get(str(k['no']), {}).get('kabul') or '', tb.get(str(k['no']), {}).get('madde_sayisi') or '',
            tb.get(str(k['no']), {}).get('kaynak') or ''] for k in ok], [10, 70, 8, 28, 16, 14, 90])

    # --- Numara çakışmaları
    cp = os.path.join(R, 'cakisan_numaralar.json')
    ck = json.load(open(cp)) if os.path.exists(cp) else {}
    satir = []
    for n, v in sorted(ck.items(), key=lambda x: int(x[0])):
        t = v['tertipler']
        satir.append([n, t.get('3', ''), t.get('5', '') or t.get('4', ''),
                      v.get('t3', 'gerekmedi'), 'evet' if v.get('yeni_seri_elde') else 'hayır'])
    if satir:
        tablo(wb.create_sheet('Numara çakışmaları'),
              ['Kanun no', 'Eski seri (tertip 3) adı', 'Yeni seri adı', 'Eski sürüm (tarama)', 'Yeni sürüm elde'],
              satir, [10, 70, 70, 20, 14])

    # --- Anayasa (2709): mülga maddeler ve Anayasa ile ilgili adayların hepsi
    ap = os.path.join(R, 'anayasa_kapsam.json')
    if os.path.exists(ap):
        aj = json.load(open(ap))
        cs = aj['capraz_sinama']
        karar_k = {}
        for f in sorted(glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json'))):
            for r in json.load(open(f)):
                karar_k[r['id']] = r
        ilgili = {i: a for i, a in adaylar.items() if '2709' in (str(a['kaynak_kanun']), str(a['hedef_kanun']))
                  and a.get('hedef_tur', 'kanun') == 'kanun'}
        ad.update(adlar({str(a['kaynak_kanun']) for a in ilgili.values()} | {str(a['hedef_kanun']) for a in ilgili.values()}))
        KARAR_AD = {'gercek_yollamasiz': 'Bulgu (yollama yok)', 'gercek_yollamali': 'Bulgu (yollama var)',
                    'sahte': 'Sahte pozitif', 'belirsiz': 'Belirsiz'}
        satir = []
        for m in cs['ayristirma_mulga_isaretli']:
            six = m.isdigit() and int(m) in cs['anayasa_6771_16_notlu']
            kim = [f'{i} ({KARAR_AD.get(karar_k.get(i, {}).get("karar"), "okunmadı")})' for i, a in sorted(ilgili.items())
                   if str(a['hedef_kanun']) == '2709' and str(a['hedef_madde']).strip("[]'") == m]
            satir.append([m, '21/1/2017-6771/16 md.' if six else cs['diger_mulga_notlari'].get(m, ''),
                          'evet' if six and int(m) in cs['kanun_6771_m16E_listesi'] else ('başka kanun' if not six else 'hayır'),
                          '; '.join(kim) or '—'])
        tablo(wb.create_sheet('Anayasa mülga maddeler'),
              ['Anayasa maddesi', 'Mülga eden (Anayasa metnindeki not)', '6771 m. 16/E listesinde (Resmî Gazete 11/2/2017)',
               'Bu maddeye atıf yapan adaylar (kimlik, karar)'], satir, [16, 36, 34, 70])
        satir = []
        for i, a in sorted(ilgili.items()):
            r = karar_k.get(i, {})
            satir.append([i, kanun(a['kaynak_kanun'], ad), a['kaynak_madde'], hedef_etiket(a, ad), madde(a['hedef_madde']),
                          KARAR_AD.get(r.get('karar'), 'okunmadı'), r.get('neden', ''), r.get('alinti_atif', '')])
        tablo(wb.create_sheet('Anayasa adayları'),
              ['Aday kimliği', 'Atıf yapan kanun', 'Madde', 'Atıf yapılan kanun', 'Madde', 'Karar', 'Gerekçe', 'Atıf cümlesi'],
              satir, [9, 34, 12, 34, 10, 20, 90, 70])

    # --- Numarasız atıf araması (3226 ve KHK 90)
    na_yol = os.path.join(R, 'numarasiz_atif_arama.json')
    if os.path.exists(na_yol):
        na = json.load(open(na_yol))
        satir = []
        for hedef, h in na['hedefler'].items():
            for k in h['kayitlar']:
                satir.append([f"{h['ad']} ({hedef})", kanun(k['kanun'], ad), k['madde'], k['sonuc'], k['gerekce'], k['baglam']])
        tablo(wb.create_sheet('Numarasız atıf araması'),
              ['Aranan metin', 'Metnin geçtiği kanun', 'Madde', 'Sonuç', 'Gerekçe', 'Bağlam (metinden)'],
              satir, [44, 34, 12, 14, 60, 90])

    # --- Yöntem ve sınırlar
    ws = wb.create_sheet('Yöntem ve sınırlar', 0)
    ozet = [
        ['Mevzuat atıf denetimi (Lean 4 ile kanıtlı)'],
        [''],
        ['Ne yapıldı'],
        [f'1. mevzuat.gov.tr üzerindeki yürürlükteki {oz["indirilen_kanun"]} kanun metni düz metne çevrildi (8\'i numarası çakışan eski kanunların ayrı sürümü; {len(ok)} kanunun sayfası siteden boş geldi, özgün metinleri TBMM\'den alındı; bkz. "Okunamayan kanunlar" ve "Numara çakışmaları").'],
        ['2. Metinlerdeki madde atıfları ve mülga kanun atıfları ayrıştırıldı; hedefi mülga, iptal edilmiş ya da bulunamayan atıflar aday sayıldı.'],
        ['3. Her aday bir model tarafından kaynak ve hedef metni okunarak sınıflandırıldı (sahte / gerçek yollamasız / gerçek yollamalı / belirsiz).'],
        ['4. Gerçek diye işaretlenen her kaydın atıf, mülgalık ve yollama alıntıları kodla metinde birebir arandı; bulunmayanlar reddedildi.'],
        ['5. Kabul edilen kayıtlar için Lean 4 teoremi üretildi; teorem, kayıtlı hedefin metindeki mülgalık işaretini kanıtlar.'],
        [''],
        ['Sayılar'],
        [f'Doğrulanan bulgu: {len(kabul)} (yollamasız {sum(1 for x in kabul if x["karar"] == "gercek_yollamasiz")}, yollamalı {sum(1 for x in kabul if x["karar"] == "gercek_yollamali")}).'],
        [f'Lean teoremi üretilen: {sum(1 for x in kabul if x.get("teorem"))}; üretilmeyen {sum(1 for x in kabul if not x.get("teorem"))} (nedeni "Lean kanıtı" sütununda).'],
        [f'Belirsiz: {len(bel)}.'],
        ['Yollamasız bulguların yollama taraması (scripts/yollama_tarama.py): ' + (', '.join(
            f'{ad}: {sayi}' for ad, sayi in sorted(
                __import__('collections').Counter(v['durum'] for v in yt.values()).items())) if yt else 'yapılmadı') + '.'],
        [''],
        ['Sınırlar (önemli)'],
        ['- Bu liste bir ALT SINIRDIR, tam liste değildir. Hat öncesi 39 atıf çiftinden yaklaşık yarısı otomatik aday aşamasına bile girdi (scripts/duyarlilik.py).'],
        ['- Kaçanlar: (a) numarası yeni içerikle yeniden kullanılan maddeler (ör. CMK m. 250: eski hüküm mülga, aynı numara başka içerikle yeniden düzenlendi); (b) kanuna numarasız, yalnız adıyla yapılan atıflar; (c) "Türk Ceza Kanunu" gibi eski ve yeni kanunun aynı adı taşıdığı atıflar (765 / 5237).'],
        ['- "Karşılığı değişmiş ama mülga işareti olmayan" hükümler bu yöntemle yakalanmaz.'],
        ['- Tarama yalnızca madde numarası verilen atıfları aday yapar ve hedefi kanun olan atıflara bakar: madde numarasız atıflar ("3226 sayılı Kanun kapsamında") ve KHK\'lere yapılan atıflar taranmadı. Tek istisna: 6361 m. 52 ile kaldırılan 3226 ve KHK 90 için külliyatta numara ve ad araması yapıldı ("Numarasız atıf araması" sayfası); yürürlükteki 4 atıf (aday kimliği 1151-1154) listeye elle eklendi.'],
        ['- Anayasa (2709) hem kaynak hem hedef olarak taranır ("Anayasa mülga maddeler" ve "Anayasa adayları" sayfaları). Yalnızca "Anayasanın N inci maddesi" biçimli atıflar yakalanır; maddesiz anmalar ve AYM kararlarına atıflar taranmadı. Sabitlenmiş atıflar (m. 174) ve tarihsel olguya atıflar (7075 m. 1) belirsiz sayıldı.'],
        ['- Adında "değişiklik yapılmasına" gibi ifadeler geçen (başka kanunları değiştiren) kanunların atıfları süzgeçte elenir ve okunmadı; özgün hükümler orada da olabilir. KHK\'yi kabul eden 28 kanun bu süzgeçten muaftır: adayları okundu (25 aday: 1 bulgu, 1 belirsiz, 23 sahte).'],
        ['- Süreli ve tarihî geçiş hükümleri (kaldıran kanunun kendi geçici maddeleri, belirli tarihe kadar uygulanan hükümler) kapsam dışı sayıldı; ilgili kararlar results/dogrulama/cikti_*.json içinde "sahte" olarak ve gerekçesiyle durur.'],
        ['- Aynı numaralı farklı kanunlar (3392: 1938/1987, 4749: 1945/2002, 6326: 1954/2012 gibi) hedefi yanlış çözebilir; bu kayıtlarda Lean teoremi üretilmez.'],
        ['- Yönetmelik, tebliğ ve Cumhurbaşkanlığı kararnameleri taranmadı (yalnız üç ceza yönetmeliği elle tarandı: Ceza İnfaz Kurumları, Adli Kolluk, Yakalama-Gözaltı-İfade Alma; bulguları "Hat öncesi (29)" sayfasında).'],
        ['- Lean teoremi hukuki sonucu değil, metindeki mülgalık işaretini kanıtlar. Yollama hükmünün hedefi gerçekten karşılayıp karşılamadığı ayrıca değerlendirilmelidir.'],
        ['- Bir avukatın gözden geçirmesi olmadan dilekçeye ya da görüşe taşınmamalıdır.'],
    ]
    for s in ozet:
        ws.append(s)
    ws['A1'].font = Font(bold=True, size=14)
    for r in (3, 10, 15):
        ws.cell(row=r, column=1).font = Font(bold=True)
    ws.column_dimensions['A'].width = 160
    for row in ws.iter_rows():
        for c in row:
            c.alignment = Alignment(wrap_text=True, vertical='top')

    os.makedirs(os.path.join(ROOT, 'outputs'), exist_ok=True)
    cikti = os.path.join(ROOT, 'outputs', 'mevzuat-atif-denetimi.xlsx')
    wb.save(cikti)
    print('yazıldı', cikti, f'(bulgu {len(kabul)}, belirsiz {len(bel)}, okunamayan kanun {len(ok)})')


if __name__ == '__main__':
    main()
