#!/usr/bin/env python3
"""Yollama taraması: 'yollamasız' bulgular için kaldıran kanunun/KHK'nin metnini okuyup atıf yollaması arar.

Neden: ajanların "yollama bulunamadı" kararı, kaldıran metin külliyatta yoksa kaynak kanunla sınırlı bir arama
olabilir. Bu betik kaldıran metni indirir (corpus/kaldiran/, git dışı), içinde kaldırılan hükümlere ya da hedef
kanuna değinen 'atıf' cümlelerini çıkarır ve results/yollama_taramasi.json'a yazar. Karar vermez; kanıt toplar.

Durumlar (kayıt başına):
  okundu_atif_yok   : tüm kaldıran metinler okundu, ilgili 'atıf' cümlesi yok (yollamasızlığı destekler)
  okundu_atif_var   : en az bir kaldıran metinde ilgili 'atıf' cümlesi var (elle bakılmalı)
  okunamadi         : kaldıran metinlerden en az biri indirilemedi/külliyatta yok
  aym_iptali        : kaldıran hüküm bir AYM iptali (kanun metni yok; yollama beklenmez)
  kayit_yok         : mülga eden alanı boş ya da çözülemedi

Çalıştırma: python3 scripts/yollama_tarama.py  (ağ gerekir; istekler arası 0,7 sn)
"""
import glob
import html
import json
import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import dogrulanan_uret as D  # noqa: E402

KALDIRAN = os.path.join(ROOT, 'corpus', 'kaldiran')


def kaldiran_numaralari(s):
    """'KHK 681/5 (7073/5 ile aynen kabul)' -> [('khk','681'), ('kanun','7073')]; AYM künyeleri atlanır."""
    s = s or ''
    s = re.sub(r'AYM[^()]*', ' ', s)
    s = re.sub(r'\b[EK]\.\s*\d{4}/\d+', ' ', s)
    out = []
    # 'NNNN/MM' ya da 'NNNN m. MM' ya da 'NNNN sayılı'; 'm. 45/1' içindeki madde numarası kanun sayılmaz.
    for m in re.finditer(r'(?<![\d/])(?<!m\. )(?<!m\.)(KHK[ \-]*)?(\d{2,4})\s*(?:/|\s*m\.|\s*sayılı)', s):
        tur = 'khk' if m.group(1) else 'kanun'
        n = m.group(2)
        if len(n) < 3 or (tur, n) in out:
            continue
        out.append((tur, n))
    return out


KAYNAK = {}  # (tür, numara) -> okunan metnin kaynağı (sonuç dosyasına yazılır)
_ETIKET = {'corpus': 'mevzuat.gov.tr (külliyat)', 'khk': 'KHK dizini (mevzuat.gov.tr ya da Resmî Gazete)',
           'mulga': 'mevzuat.gov.tr (mülga önbelleği)', 'mm': 'mevzuat.gov.tr (Word/PDF)',
           'tbmm': 'TBMM özgün metin', 'kaldiran': 'mevzuat.gov.tr (indirme)'}


def _etiket(yol):
    dizin = os.path.basename(os.path.dirname(yol))
    try:  # scripts/resmi_kaynak.py ve elle indirilen resmî metinlerin ilk satırı '<kurum> ... sayı <no> (kaynak: ...)'
        ilk = open(yol, encoding='utf-8', errors='ignore').readline()
        if ilk.startswith('Resmî Gazete'):  # taranmış arşiv PDF'i OCR metnidir (scripts/resmi_kaynak.py, tur='pdf')
            return 'Resmî Gazete (özgün metin, taranmış PDF; OCR)' if 'taranmış arşiv PDF' in ilk else 'Resmî Gazete (özgün metin)'
        if ilk.startswith('T.C. Sağlık Bakanlığı'):
            return 'T.C. Sağlık Bakanlığı sitesi (saglik.gov.tr)'
    except OSError:
        pass
    if dizin == 'tbmm' and D.tbmm_ocr(os.path.basename(yol)[:-4]):
        return 'TBMM özgün metin (taranmış PDF; OCR)'
    return _ETIKET.get(dizin, _ETIKET['corpus'])


def metin_oku(tur, no):
    """Önce külliyat, corpus/khk, corpus/mulga, corpus/mm (mevzuat.gov.tr Word/PDF), corpus/tbmm (TBMM özgün metin),
    corpus/kaldiran, en son siteden indirme. None = alınamadı. TBMM ve mm metinlerinin başlığı indirme sırasında
    kanun adıyla doğrulanmıştır; bu yüzden yalnızca uzunluk aranır ('BİRİNCİ MADDE' biçimi 'Madde 1' aramasını geçemez)."""
    import glob
    # numara iki ayrı belgeye ait olabilir (kanun N / KHK N): tür neyse yalnız o dizinlere bak
    if tur == 'khk':
        adaylar = [os.path.join(D.CORPUS, 'khk', f'{no}.txt')]
    else:
        adaylar = [os.path.join(D.CORPUS, f'{no}.txt'), os.path.join(D.CORPUS, 'mulga', f'{no}.txt')]
    adaylar += sorted(glob.glob(os.path.join(D.CORPUS, 'mm', f'{4 if tur == "khk" else 1}.*.{no}.txt')))
    if tur != 'khk' and D.tbmm_dogru(no):
        adaylar.append(os.path.join(D.CORPUS, 'tbmm', f'{no}.txt'))
    adaylar.append(os.path.join(KALDIRAN, f'{no}.txt'))
    for yol in adaylar:
        if os.path.exists(yol):
            t = open(yol, encoding='utf-8', errors='ignore').read()
            if D.gecerli_metin(t) or (os.sep + 'tbmm' + os.sep in yol and len(t) > 300 and tur != 'khk'):
                KAYNAK[(tur, no)] = _etiket(yol)
                return t
    if os.path.exists(os.path.join(KALDIRAN, f'{no}.yok')):
        return None
    os.makedirs(KALDIRAN, exist_ok=True)
    denemeler = [(4, 5), (4, 3), (1, 5), (5, 5)] if tur == 'khk' else [(1, 5), (1, 3), (5, 5), (5, 3), (4, 5)]
    for mt, ter in denemeler:
        if True:
            time.sleep(0.7)
            r = subprocess.run(['curl', '-sL', '-m', '90', '-A', 'Mozilla/5.0',
                                'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe'
                                f'?MevzuatTur={mt}&MevzuatNo={no}&MevzuatTertip={ter}'], capture_output=True)
            t = r.stdout.decode('utf-8', 'ignore')
            t = html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'(?s)<(script|style).*?</\1>', '', t)))
            if D.gecerli_metin(t):
                # Başlıkta aranan numara geçmeli (yanlış kanunu kaydetmemek için)
                if re.search(rf'(?:Kanun|Kararname)\s*Numarası\s*:\s*{no}\b', t) or re.search(rf'\b{no}\b', t[:600]):
                    open(os.path.join(KALDIRAN, f'{no}.txt'), 'w').write(t)
                    KAYNAK[(tur, no)] = _ETIKET['kaldiran']
                    return t
    open(os.path.join(KALDIRAN, f'{no}.yok'), 'w').write('')
    return None


def atif_cumleleri(t, hedef_kanun):
    t = re.sub('\u00ad\\s*', '', t)      # TBMM PDF'lerinde satır sonu tiresi
    t = re.sub(r'\s+', ' ', t)
    out = []
    for c in re.split(r'(?<=[.;:])\s+(?=[A-ZÇĞİÖŞÜ(0-9])', t):
        if re.search(r'\batıf', c, re.I) and re.search(rf'kaldırıl|yürürlükten|mülga|\b{re.escape(hedef_kanun)}\b', c, re.I):
            out.append(c.strip()[:400])
    return out


def main():
    kabul = json.load(open(os.path.join(ROOT, 'results', 'dogrulanan.json')))['kabul']
    yollamasiz = [x for x in kabul if x['karar'] == 'gercek_yollamasiz']
    sonuc = {}
    onbellek = {}
    for x in yollamasiz:
        eden = x.get('mulga_eden') or ''
        if re.match(r'\s*AYM', eden):
            sonuc[x['id']] = dict(durum='aym_iptali', kaldiran=[], cumleler=[])
            continue
        nos = kaldiran_numaralari(eden)
        if not nos:
            sonuc[x['id']] = dict(durum='kayit_yok', kaldiran=[], cumleler=[])
            continue
        okunan, okunamayan, cumleler = [], [], []
        for tur, no in nos:
            if (tur, no) not in onbellek:
                onbellek[(tur, no)] = metin_oku(tur, no)
            t = onbellek[(tur, no)]
            if t is None:
                okunamayan.append(no)
            else:
                okunan.append(no)
                cumleler += [f'[{no}] ' + c for c in atif_cumleleri(t, x['hedef_kanun'])]
        if okunamayan:
            durum = 'okunamadi'
        else:
            durum = 'okundu_atif_var' if cumleler else 'okundu_atif_yok'
        sonuc[x['id']] = dict(durum=durum, kaldiran=[n for _, n in nos], okunan=okunan, okunamayan=okunamayan,
                              kaynaklar={no: KAYNAK[(tur, no)] for tur, no in nos if (tur, no) in KAYNAK and no in okunan},
                              cumle_sayisi=len(cumleler), cumleler=cumleler[:3])
    cikti = os.path.join(ROOT, 'results', 'yollama_taramasi.json')
    json.dump(sonuc, open(cikti, 'w'), ensure_ascii=False, indent=1)
    from collections import Counter
    print('yollamasız', len(yollamasiz), dict(Counter(v['durum'] for v in sonuc.values())))
    print('yazıldı', cikti)


if __name__ == '__main__':
    main()
