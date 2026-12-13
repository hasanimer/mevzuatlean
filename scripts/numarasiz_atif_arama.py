#!/usr/bin/env python3
"""Madde numarası verilmeyen atıfların hedefli araması: 3226 sayılı Finansal Kiralama Kanunu ve 90 sayılı
Ödünç Para Verme İşleri Hakkında Kanun Hükmünde Kararname.

Neden: tarama (tarama_tum.py, tarama_v2.py) yalnızca "N sayılı Kanunun M inci maddesi" gibi madde numarası verilen
atıfları aday yapar. "3226 sayılı Kanun kapsamında" gibi numarasız atıflar ve KHK'lere yapılan atıflar aday olmaz.
İki metin de 6361 m. 52/1 ile birlikte kaldırılmıştır; m. 52/2 ikisine yapılan atıfları 6361'in ilgili maddelerine
yönlendirir. Bu betik külliyatta ikisini de numara ve adla arar, her eşleşmenin bulunduğu maddeyi çıkarır ve KARAR
sözlüğündeki elle yazılmış kararı yanına koyar. Sözlükte karşılığı olmayan bir eşleşme çıkarsa betik hata verir
(karar verilmemiş bir yer sessizce geçmesin).

Kapsam: külliyattaki kanun metinleri. KHK, Cumhurbaşkanlığı kararnamesi ve yönetmelik metinleri külliyatta yoktur.

Çıktı: results/numarasiz_atif_arama.json
Çalıştırma: python3 scripts/numarasiz_atif_arama.py
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CORPUS = os.path.join(ROOT, 'corpus')

HEDEFLER = {
    '3226': dict(
        ad='Finansal Kiralama Kanunu', tur='kanun',
        desen=r'\b3226\s+say[ıi]l[ıi]|Finansal\s+Kiralama\s+Kanun'),
    'KHK 90': dict(
        ad='Ödünç Para Verme İşleri Hakkında Kanun Hükmünde Kararname', tur='khk',
        desen=r'\b90\s+say[ıi]l[ıi]\s+(?:[^.;]{0,90}?)(?:Kanun\s+H[üu]km[üu]nde\s+Kararname|KHK)'
              r'|KHK\s*[/\-]?\s*90\b|[Öö]d[üu]n[çc]\s+Para\s+Verme\s+[İI][şs]leri'),
}

# (kanun, madde) -> (sonuç, gerekçe). Sonuç: 'bulgu' ya da 'bulgu değil'. Gerekçeler metin okunarak yazıldı.
KARAR = {
    '3226': {
        ('2809', 'geçici 1'): ('bulgu değil', 'Rastlantı: "2012/3226 sayılı Bakanlar Kurulu Kararı"; kanun atfı değil.'),
        ('4842', '31'): ('bulgu değil', 'Kaldırma listesi notu ("ile ilgili olup yerine işlenmiştir").'),
        ('4842', 'geçici 2'): ('bulgu değil', 'Tarihsel atıf: "bu Kanun ile değiştirilmeden önceki 28 inci madde" (aday 758, sahte).'),
        ('5411', '168'): ('bulgu değil', 'Kaldırma listesi notu ("ile ilgili olup yerine işlenmiştir").'),
        ('5411', 'geçici 9'): ('bulgu değil', 'Tek seferlik geçici madde: yürürlük tarihindeki personelin devri.'),
        ('5520', '12'): ('bulgu', 'Aday 1151: m. 12/6-ç, 3226 kapsamındaki finansal kiralama şirketlerini sayar.'),
        ('6361', '52'): ('bulgu değil', 'Kaldıran hüküm (m. 52/1) ve yollama (m. 52/2).'),
        ('6361', 'geçici 3'): ('bulgu değil', 'Kaldıran kanunun kendi geçici maddesi: geçiş hükmü.'),
        ('6361', 'geçici 4'): ('bulgu değil', 'Kaldıran kanunun kendi geçici maddesi: geçiş hükmü.'),
        ('6802', '28'): ('bulgu', 'Aday 1153: birinci fıkra, 3226 kapsamındaki işlemleri hariç tutar.'),
    },
    'KHK 90': {
        ('4004', 'başlık'): ('bulgu değil', '1994 tarihli yetki kanunu: atıf, çıkarılacak KHK\'nin kapsamını tarif eder (tarihsel).'),
        ('4004', '2'): ('bulgu değil', '1994 tarihli yetki kanunu: atıf, çıkarılacak KHK\'nin kapsamını tarif eder (tarihsel).'),
        ('4059', '11'): ('bulgu değil', 'Numarasız genel ifade ("ödünç para verme işleri"); KHK 90 anılmıyor.'),
        ('5411', '8'): ('bulgu değil', 'Numarasız genel ifade ("ödünç para verme işleri hakkında mevzuat"); KHK 90 anılmıyor.'),
        ('5411', '168'): ('bulgu değil', 'Kaldırma listesi notu ("ile ilgili olup yerine işlenmiştir").'),
        ('5411', 'geçici 9'): ('bulgu değil', 'Tek seferlik geçici madde: yürürlük tarihindeki personelin devri.'),
        ('5520', '12'): ('bulgu', 'Aday 1152: m. 12/6-ç, KHK 90 kapsamındaki finansman ve faktoring şirketlerini sayar.'),
        ('6102', '4'): ('bulgu değil', 'Numarasız genel ifade ("ödünç para verme işlerine ilişkin düzenlemeler"); KHK 90 anılmıyor.'),
        ('6361', '6'): ('bulgu değil', 'Numarasız genel ifade ("ödünç para verme işleri hakkında mevzuat"); KHK 90 anılmıyor.'),
        ('6361', '52'): ('bulgu değil', 'Kaldıran hüküm (m. 52/1) ve yollama (m. 52/2).'),
        ('6361', 'geçici 5'): ('bulgu değil', 'Kaldıran kanunun kendi geçici maddesi: geçiş hükmü.'),
        ('6802', '28'): ('bulgu', 'Aday 1154: üçüncü fıkra, KHK 90\'a göre ikraz işiyle uğraşanları banker sayar.'),
    },
}

MADDE = re.compile(r'(?i)((?:geçici|ek)\s+)?madde\s+(\d+(?:/[A-Z])?)\s*\.?\s*[-–—]')


def norm(s):
    s = s.replace('\xa0', ' ')
    s = re.sub('\u00ad\\s*', '', s)
    s = re.sub(r'\[\d+\]', ' ', s)
    return re.sub(r'\s+', ' ', s).strip()


def madde_etiketi(t, konum):
    """Eşleşmeden önceki son 'Madde N' başlığı: '12', 'geçici 9', 'ek 3' ya da (hiç yoksa) 'başlık'."""
    son = None
    for m in MADDE.finditer(t[:konum]):
        son = m
    if son is None:
        return 'başlık'
    ham = (son.group(1) or '').strip().upper()  # 'GEÇİCİ'.lower() Python'da bozuk çıkar; önek harfe bakılarak çözülür
    onek = 'geçici' if ham.startswith('GE') else ('ek' if ham else '')
    return (onek + ' ' if onek else '') + son.group(2)


def main():
    sonuc = {}
    eksik = []
    for hedef, tanim in HEDEFLER.items():
        desen = re.compile(tanim['desen'], re.I)
        yerler = {}
        for f in sorted(glob.glob(os.path.join(CORPUS, '*.txt')), key=lambda p: os.path.basename(p)):
            kanun = os.path.basename(f)[:-4]
            if kanun.startswith('_') or not kanun.isdigit():
                continue
            t = norm(open(f, encoding='utf-8', errors='ignore').read())
            for m in desen.finditer(t):
                anahtar = (kanun, madde_etiketi(t, m.start()))
                yerler.setdefault(anahtar, t[max(0, m.start() - 110):m.end() + 140])
        kayit = []
        for (kanun, madde), baglam in sorted(yerler.items(), key=lambda kv: (int(kv[0][0]), kv[0][1])):
            karar = KARAR[hedef].get((kanun, madde))
            if karar is None:
                eksik.append((hedef, kanun, madde))
                karar = ('karar yok', '')
            kayit.append(dict(kanun=kanun, madde=madde, sonuc=karar[0], gerekce=karar[1], baglam=baglam))
        sozluk_fazla = sorted(set(KARAR[hedef]) - set(yerler))
        if sozluk_fazla:
            eksik += [(hedef, k, m, 'sözlükte var, külliyatta bulunamadı') for k, m in sozluk_fazla]
        sonuc[hedef] = dict(ad=tanim['ad'], tur=tanim['tur'], yer=len(kayit),
                            bulgu=sum(1 for k in kayit if k['sonuc'] == 'bulgu'), kayitlar=kayit)
    if eksik:
        raise SystemExit(f'Kararı olmayan ya da tutarsız eşleşme: {eksik}')
    cikti = dict(
        aciklama='Madde numarası verilmeyen atıflar için hedefli arama. Tarama bunları aday yapmaz; bu dosya aramanın '
                 'tüm eşleşmelerini ve her birinin kararını gösterir.',
        kapsam='Külliyattaki kanun metinleri (911 dosya). KHK, Cumhurbaşkanlığı kararnamesi ve yönetmelik metinleri külliyatta yoktur.',
        kaldiran_hukum='6361 m. 52/1 (ikisini ek ve değişiklikleriyle birlikte kaldırır); yollama: 6361 m. 52/2',
        hedefler=sonuc)
    json.dump(cikti, open(os.path.join(ROOT, 'results', 'numarasiz_atif_arama.json'), 'w'), ensure_ascii=False, indent=1)
    for hedef, s in sonuc.items():
        print(f'{hedef}: {s["yer"]} yer, {s["bulgu"]} bulgu')
    print('yazıldı results/numarasiz_atif_arama.json')


if __name__ == '__main__':
    sys.exit(main())
