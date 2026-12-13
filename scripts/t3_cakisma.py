#!/usr/bin/env python3
"""Numarası iki kanunda ortak olan (1960 öncesi 'tertip 3' ve sonrası 'tertip 5') kanunların eksik sürümünü indirir.

Sorun: kanun listesinde 917 kayıt, 903 farklı numara vardır; külliyat numaraya göre tek dosya tuttuğu için 13
numarada eski (tertip 3) kanun hiç indirilmemiş, taranmamıştır (ör. 3201: Emniyet Teşkilat Kanunu, 1937).
Çözüm: eksik sürüm corpus/<no>t3.txt olarak kaydedilir; tarama bu anahtarla onu AYRI bir kaynak kanun sayar.
Hedef çözümlemesi (sayı → kanun) eskisi gibi yeni seriye gider; 'bu Kanun' atıfları kendi metnine gider.

Çıktı: corpus/<no>t3.txt (git dışı), results/cakisan_numaralar.json
"""
import collections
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

CORPUS = os.path.join(ROOT, 'corpus')


def cakisanlar():
    kan = json.load(open(os.path.join(CORPUS, '_kanunlar.json')))
    c = collections.Counter(str(k['no']) for k in kan)
    out = {}
    for n, v in c.items():
        if v > 1:
            out[n] = {str(k['tertip']): k['ad'] for k in kan if str(k['no']) == n}
    return out


def indir(n):
    for tur, ter in ((1, 3), (5, 3), (1, 4)):
        time.sleep(0.7)
        r = subprocess.run(['curl', '-sL', '-m', '90', '-A', 'Mozilla/5.0',
                            f'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}&MevzuatNo={n}&MevzuatTertip={ter}'],
                           capture_output=True)
        t = r.stdout.decode('utf-8', 'ignore')
        t = html.unescape(re.sub(r'<[^>]+>', ' ', re.sub(r'(?s)<(script|style).*?</\1>', '', t)))
        if D.gecerli_metin(t):
            return t
    return None


def main():
    sonuc = {}
    for n, tertipler in sorted(cakisanlar().items(), key=lambda x: int(x[0])):
        eski = '3' in tertipler
        durum = dict(no=n, tertipler=tertipler, elde_olan=None, eksik=None)
        t5 = os.path.join(CORPUS, f'{n}.txt')
        elde = D.gecerli_metin(open(t5, encoding='utf-8', errors='ignore').read()) if os.path.exists(t5) else False
        durum['yeni_seri_elde'] = bool(elde)
        if eski:
            yol = os.path.join(CORPUS, f'{n}t3.txt')
            if os.path.exists(yol) and D.gecerli_metin(open(yol, encoding='utf-8', errors='ignore').read()):
                durum['t3'] = 'indirilmiş'
            else:
                t = indir(n)
                if t:
                    open(yol, 'w').write(t)
                    durum['t3'] = 'indirildi'
                else:
                    durum['t3'] = 'alınamadı'
        sonuc[n] = durum
        print(n, durum.get('t3'), '| yeni seri elde:', durum['yeni_seri_elde'], '|', list(tertipler.values())[-1][:50], flush=True)
    json.dump(sonuc, open(os.path.join(ROOT, 'results', 'cakisan_numaralar.json'), 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
