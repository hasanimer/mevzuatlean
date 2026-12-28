#!/usr/bin/env python3
"""Bulgu denetim motoru: her kayıt için atıf kategorisi, sekiz soru ve gerekçeli inceleme önceliği.

Kapsam (kimlik kuralı ortaktır):
  ML-A<id>  tarama kayıtları: results/dogrulanan.json `kabul` (277) + `reddedilen` içinde karar=belirsiz (21)
  ML-H<no>  hat öncesi kayıtlar: results/bulgular.json (29)

Ne yapar:
  1. 17 kategorinin her birini her kayıt için ayrı ayrı sınar. Her kategori sonucu şu durumlardan biridir:
       var               proje verisinden (kodla doğrulanmış alan) doğrudan çıkıyor
       aday              kural ya da model (dil modeli) okumasıyla işaret var; insan doğrulaması gerekir
       yok               yöntem bu kayıtta uygulanabildi ve kayıt kategori dışında kalıyor (veriden ya da kuraldan)
       isaret_bulunmadi  yöntem uygulandı, işaret çıkmadı; yokluk KANITLANMADI
       tespit_edilemedi  veri yetersiz; yöntem bu kayıtta uygulanamadı
     'yok' ile 'isaret_bulunmadi' ve 'tespit_edilemedi' arasındaki fark bilinçlidir: yanlış negatif riski olan her
     sonuç 'yok' sayılmaz.
  2. Her kayıt için sekiz soruyu yanıtlar: cevap + dayanak + kesinlik (veriden / kural / model_okumasi /
     insan_incelemesi / bilinmiyor).
  3. Gerekçeli inceleme önceliği verir (Kritik, Yüksek, Orta, Düşük, Tarihsel/geçiş hükmü, Belirsiz, Yanlış
     pozitif). Kurallar ONCELIK_KURALLARI içinde ve METHODOLOGY.md'de yazılıdır. Bu bir hukuki kesinlik değildir.
  4. İnsan doğrulama durumu inceleme/kayitlar.jsonl dosyasından okunur (scripts/inceleme.py yazar). Kayıt yoksa
     durum "İncelenmedi"dir. Yapay zekâ (rol 'yz') incelemesi insan doğrulaması sayılmaz.

Ağa çıkmaz, külliyata ve proje sonuç dosyalarına yazmaz, belirlenimcidir. Külliyat (corpus/, git dışı) yoksa
külliyat gerektiren kategoriler 'tespit_edilemedi' olur.

Çalıştırma: python3 scripts/denetim_motoru.py [--cikti results/denetim/bulgu_denetimi.json]
"""
import argparse
import glob
import hashlib
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = os.path.join(ROOT, 'results')
CORPUS = os.path.join(ROOT, 'corpus')
VARSAYILAN_CIKTI = os.path.join(R, 'denetim', 'bulgu_denetimi.json')
INCELEME_KAYITLARI = os.path.join(ROOT, 'inceleme', 'kayitlar.jsonl')

DURUMLAR = ('var', 'aday', 'yok', 'isaret_bulunmadi', 'tespit_edilemedi')
KESINLIKLER = ('veriden', 'kural', 'model_okumasi', 'insan_incelemesi', 'bilinmiyor')
ONCELIKLER = ('Kritik', 'Yüksek', 'Orta', 'Düşük', 'Tarihsel/geçiş hükmü', 'Belirsiz', 'Yanlış pozitif')

KATEGORILER = [
    ('mulga_madde', 'Mülga maddeye atıf'),
    ('mulga_kanun', 'Tamamen yürürlükten kaldırılmış kanuna atıf'),
    ('mulga_fikra', 'Mülga fıkraya atıf (madde yürürlükte)'),
    ('mulga_bent', 'Mülga bende atıf (madde yürürlükte)'),
    ('olmayan_madde', 'Mevcut olmayan maddeye atıf'),
    ('olmayan_fikra_bent', 'Mevcut olmayan fıkra ya da bende atıf'),
    ('aym_iptal_hukum', 'Anayasa Mahkemesince iptal edilen hükme atıf'),
    ('kaldirma_sonradan_iptal', 'Kaldırma işlemi sonradan iptal edilen hükme atıf'),
    ('eski_kanun_adi', 'Eski kanun adıyla atıf'),
    ('degisen_kurum_adi', 'Değişen kurum adına atıf'),
    ('ad_numara_uyusmazligi', 'Kanun adı ile numarası arasında uyuşmazlık'),
    ('belirsiz_ayni_kanun', "Belirsiz 'aynı Kanun' atfı"),
    ('madde_numarasi_degismis', 'Madde numarası değişmiş hüküm'),
    ('anlam_kaymasi', 'Anlam kayması (aynı numara başka içerikle yeniden düzenlenmiş)'),
    ('gecis_hukmu', 'Geçiş hükmü nedeniyle bilinçli korunmuş olabilecek atıf'),
    ('yollamali_eski_kanun', 'Yollama hükmü bulunan eski kanun atfı'),
    ('yollama_zinciri', 'Çok aşamalı yollama zinciri'),
]

SORULAR = [
    ('s1_atif_tarihinde_hedef', 'Atıf yapıldığı tarihte hedef mevcut muydu?'),
    ('s2_kaldirma', 'Hedef ne zaman, hangi işlemle kaldırıldı?'),
    ('s3_kaldirma_iptali', 'Kaldırma işlemi sonradan iptal edildi mi?'),
    ('s4_iptal_yururluk', 'İptal kararının yürürlük tarihi nedir?'),
    ('s5_yollama', 'Genel ya da özel yollama hükmü var mı?'),
    ('s6_karsilik_hukum', 'Yeni karşılık hüküm belirlenebiliyor mu?'),
    ('s7_tarihsel_gecis', 'Atıf tarihsel ya da geçiş hükmü niteliğinde mi?'),
    ('s8_uygulama_belirsizligi', 'Güncel uygulamada belirsizlik ihtimali nedir?'),
]

# Hat öncesi kayıtların (bulgular.json, serbest metin) yapılandırılmış hâli:
# (kaynak_kanun, kaynak_madde, kaynak_fikra, kaynak_bent, hedef_kanun, hedef_madde, hedef_fikra, hedef_bent).
# Ortak dönüştürücüden (anlama/betikler/mevzuatlean_donustur.py) alındı; bulgular.json ile birebir sınanır.
HAT_ONCESI = {
    1: [('3713', '20', '1', None, '5271', '250', None, None)],
    2: [('5271', '85', '1', None, '5271', '250', '1', None)],
    3: [('2803', 'EK 5', None, None, '5271', '250', '1', '(a),(b),(c)')],
    4: [('5271', '331', '3', None, '3005', None, None, None)],
    5: [('5271', m, f, 'c', '4389', '22', '3-4', None) for m, f in (('100', '3'), ('128', '2'), ('133', '4'),
                                                                  ('135', '8'), ('248', '2'))],
    6: [('5271', m, f, 'd', '4926', None, None, None) for m, f in (('100', '3'), ('128', '2'), ('133', '4'),
                                                                 ('135', '8'), ('248', '2'))]
       + [('3713', '4', None, 'ç', '4926', None, None, None)],
    7: [('3628', '17', None, None, '4389', None, None, None)],
    8: [('6136', '16', None, None, '1918', None, None, None)],
    9: [('4483', '2', 'son', None, '765', '243', None, None), ('4483', '2', 'son', None, '765', '245', None, None),
        ('4483', '2', 'son', None, '1412', '154', '4', None)],
    10: [('2559', '14', None, None, '765', '546', None, None)],
    11: [('5651', '5', '2', None, '5651', '9', None, None), ('5651', 'EK 4', '9', None, '5651', '9', None, None),
         ('5395', '41/G', None, None, '5651', '9', None, None)],
    12: [('5549', '27', '1', None, '5549', '19', None, None), ('5549', '27', '1', None, '5549', '20', None, None)],
    13: [('5846', '67', '3', None, '5846', '39', None, None)],
    14: [('2911', '23', None, 'k', '2911', '21', None, None)],
    15: [('5846', '7', None, None, '5680', '3', None, None), ('5846', '36', None, None, '5680', '14', None, None),
         ('5846', '83', None, None, '5680', '15', None, None)],
    16: [(None, '3', None, None, '2253', None, None, None)],
    17: [('2004', '311', '1', None, '765', '522', None, None)],
    18: [('2918', '83', '1', None, '765', '565', None, None)],
    19: [('2004', '50', 'son', None, '1086', '25', None, None)],
    20: [('6362', '30', '4', None, '6102', '428', None, None)],
    21: [('6362', '86', None, None, '6102', '341', None, None)],
    22: [('5411', '78', None, None, '5411', '72', None, None)],
    23: [('6831', '106', None, None, '6831', '73', None, None)],
    24: [('6831', '69', None, None, '6831', '71', None, None)],
    25: [('657', '147', None, 'Ç', '657', '123', None, None), ('657', '233', None, None, '657', '136', None, None)],
    26: [('4857', '55', '1', 'k', '4857', '65', None, None)],
    27: [('2820', '48', None, None, '2820', '38', None, None), ('2820', '51', None, None, '2820', '38', None, None)],
    28: [('1136', '121', '11', None, '1136', '31', None, None)],
    29: [('2863', '54', None, None, '2863', '53', None, None)],
}

# Ceza hukuku çekirdek kanunları (yürürlükteki ve mülga): 765 (eski TCK), 5237 (TCK), 1412 (CMUK), 5271 (CMK),
# 647 (Cezaların İnfazı), 5275 (Ceza ve Güvenlik Tedbirlerinin İnfazı), 3005 (Meşhut Suçlar).
SAYILI_KANUN_ADI = re.compile(r'\d+\s+sayılı\s+[^.;]*?(?:Kanun|Kararname)\w*')   # 'N sayılı <ad> Kanunun'
CEZA_KANUNLARI = {'765', '5237', '1412', '5271', '647', '5275', '3005'}
# 'ceza' bütün çekim ekleriyle (cezaların, cezalardan, cezai ...) sayılır; 'cezaevi' kurum adıdır, sayılmaz.
YAPTIRIM = re.compile(r'\b(?:suç\w*|ceza(?!ev)\w*|hapis\w*|kovuşturma\w*|müsadere\w*|'
                      r'güvenlik tedbir\w*|idari para ceza\w*|adli para ceza\w*)\b', re.I)
KANUN_ADINDA_CEZA = re.compile(r'(?:Türk\s+Ceza\s+Kanun\w*|Ceza\s+Muhakemes\w*\s+Kanun\w*|Ceza\s+Muhakemeleri\s+'
                               r'Usulü\s+Kanun\w*|Ceza\s+ve\s+Güvenlik\s+Tedbirlerinin\s+İnfazı\s+Hakkında\s+Kanun\w*|'
                               r'Cezaların\s+İnfazı\s+Hakkında\s+Kanun\w*|Askeri\s+Ceza\s+Kanun\w*|'
                               r'Meşhut\s+Suçlar\w*\s+Muhakeme\w*\s+Usulü\s+Kanun\w*)', re.I)
# Yaptırım anlamı taşımayan kurum adları: 'Ceza İnfaz Kurumları', 'Ceza ve Tevkifevleri'.
KURUM_ADINDA_CEZA = re.compile(r'Ceza\s+İnfaz\s+Kurum\w*|Ceza\s+ve\s+Tevkif\w*', re.I)

# Değişen kurum adları: her girdi, adın değiştiğini ya da atıfların aktarıldığını söyleyen bir külliyat cümlesine
# bağlıdır. Motor dayanak ifadesini çalışırken külliyatta arar; bulamazsa girdiyi kullanmaz ve çıktıda bildirir.
KURUM_LISTESI = [
    {'ad': 'Başbakanlık', 'desen': r'\bBaşbakanlı[kğ]\w*',
     'dayanak_dosya': 'khk/703.txt', 'dayanak_ifade': 'Başbakanlığa yapılan atıflar Cumhurbaşkanlığına'},
    {'ad': 'Emekli Sandığı / Sosyal Sigortalar Kurumu / Bağ-Kur',
     'desen': r'\b(?:Emekli Sandığı\w*|Sosyal Sigortalar Kurum\w*|Bağ-Kur\w*)',
     'dayanak_dosya': '5510.txt',
     'dayanak_ifade': 'Emekli Sandığına, Sosyal Sigortalar Kurumuna, Bağ-Kur’a yapılmış atıflar Kuruma yapılmış sayılır'},
    {'ad': 'Millî İstihbarat Teşkilatı Müsteşarlığı', 'desen': r'\b(?:Mil[lî]i İstihbarat Teşkilatı|MİT) Müsteşar\w*',
     'dayanak_dosya': '2937.txt', 'dayanak_ifade': 'MİT Müsteşarlığına yapılmış atıflar Milli İstihbarat Teşkilatına'},
    {'ad': 'Posta ve Telgraf Teşkilatı Genel Müdürlüğü', 'desen': r'\bPosta ve Telgraf Teşkilatı Genel Müdürlü\w*',
     'dayanak_dosya': '6475.txt',
     'dayanak_ifade': 'Posta ve Telgraf Teşkilatı Genel Müdürlüğüne yapılan atıflar PTT’ye yapılmış sayılır'},
    {'ad': 'Türkiye Atom Enerjisi Kurumu', 'desen': r'\bTürkiye Atom Enerjisi Kurum\w*',
     'dayanak_dosya': '7381.txt', 'dayanak_ifade': 'kapatılan Türkiye Atom Enerjisi Kurumuna yapılan atıflar'},
    {'ad': 'Makina ve Kimya Endüstrisi Kurumu', 'desen': r'\bMakina ve Kimya Endüstrisi Kurum\w*',
     'dayanak_dosya': '7330.txt', 'dayanak_ifade': 'Makina ve Kimya Endüstrisi Kurumuna yapılan atıflar Şirkete'},
    {'ad': 'Maliye ve Gümrük Bakanlığı', 'desen': r'\bMaliye ve Gümrük Bakanlı\w*',
     'dayanak_dosya': '4458.txt', 'dayanak_ifade': 'Maliye ve Gümrük Bakanlığı\'na yapılan atıflar Gümrük Müsteşarlığı\'na'},
]

SIRA_SAYI = {'birinci': 1, 'ikinci': 2, 'üçüncü': 3, 'dördüncü': 4, 'beşinci': 5, 'altıncı': 6, 'yedinci': 7,
             'sekizinci': 8, 'dokuzuncu': 9, 'onuncu': 10, 'yirminci': 20, 'otuzuncu': 30}
ONLAR = {'on': 10, 'yirmi': 20, 'otuz': 30}
TR_HARFLER = 'abcçdefgğhıijklmnoöprsştuüvyz'
TARIH = re.compile(r'(\d{1,2})\s*/\s*(\d{1,2})\s*/\s*(\d{4})')
HEAD = re.compile(r'(?m)(?:^|(?<=\s))((?:GEÇİCİ|EK|Geçici|Ek)\s+)?[Mm][Aa][Dd][Dd][Ee]\s+(\d+(?:\s*/\s*[A-ZÇĞİÖŞÜ])?)'
                  r'\s*\.?\s*[-–—]')


# ---------------------------------------------------------------- yardımcılar

def norm(s):
    s = (s or '').replace('\xa0', ' ').replace('\r', '')
    s = re.sub('­\\s*', '', s)
    return re.sub(r'\s+', ' ', s).strip()


def tarih_ayir(s):
    """'12/7/2013' -> (2013, 7, 12); bulunamazsa None."""
    m = TARIH.search(s or '')
    if not m:
        return None
    g, a, y = int(m.group(1)), int(m.group(2)), int(m.group(3))
    if not (1 <= a <= 12 and 1 <= g <= 31):
        return None
    return (y, a, g)


def tarih_yaz(t):
    return f'{t[2]}/{t[1]}/{t[0]}' if t else None


def madde_anahtari(m):
    """Proje madde gösterimini ayrıştırıcı anahtarına çevirir: 'GEÇICI 4' -> 'GEÇİCİ 4', '14/A' -> '14/A'."""
    if m is None:
        return None
    m = str(m).strip().replace('GEÇICI', 'GEÇİCİ')
    m = re.sub(r'^(?:Geçici|geçici)\s+', 'GEÇİCİ ', m)
    m = re.sub(r'^(?:Ek|ek)\s+', 'EK ', m)
    return re.sub(r'\s*/\s*', '/', m)


def maddeler(metin):
    """Normalleştirilmemiş ya da normalleştirilmiş metinden {anahtar: gövde}; ilk görülen başlık kazanır."""
    ms = list(HEAD.finditer(metin or ''))
    out = {}
    for i, m in enumerate(ms):
        son = ms[i + 1].start() if i + 1 < len(ms) else len(metin)
        on = (m.group(1) or '').strip().upper().replace('GEÇICI', 'GEÇİCİ')
        no = re.sub(r'\s', '', m.group(2))
        out.setdefault((on + ' ' if on else '') + no, metin[m.end():son])
    return out


def govde_mulga_mi(govde):
    """Madde gövdesi bütünüyle mülga/iptal mi.

    Ölçüt: gövde bir parantez notuyla başlar, notun son işlemi 'Mülga' ya da 'İptal'dir ve nottan sonra kalan
    metinde cümle bitiren bir nokta yoktur (yalnız sonraki bölüm başlıkları ya da dipnot imleri kalabilir).
    """
    g = norm(govde)
    g = re.sub(r'^(?:\[\d+\]\s*)+', '', g)
    m = re.match(r'\(\s*(?:\d+\s*\)\s*\()?([^()]*(?:\([^()]*\)[^()]*)*)\)', g)
    if not m:
        return False
    son_islem = m.group(1).split(';')[-1].strip()
    if not re.match(r'(?:Mülga|İptal)', son_islem, re.I):
        return False
    kalan = re.sub(r'\[\d+\]', '', g[m.end():]).strip()
    return len(kalan) < 25 or (len(kalan) < 300 and not re.search(r'[a-zçğıöşü]{3,}\.(?:\s|$)', kalan))


def fikralar(govde):
    """Numaralı fıkralar: {n: metin}. (1)'den başlayan artan dizi aranır; numarasız eski metinlerde {}."""
    g = norm(govde)
    isaretler = [(int(m.group(1)), m.start(), m.end()) for m in re.finditer(r'(?:^|(?<=\s))\(\s*(\d{1,2})\s*\)', g)]
    dizi, bekl = [], 1
    for n, bas, son in isaretler:
        if n == bekl:
            dizi.append((n, bas, son))
            bekl += 1
    if len(dizi) < 2:      # tek '(1)' işareti numaralı fıkra yapısı için yeterli kanıt değil
        return {}
    out = {}
    for i, (n, bas, son) in enumerate(dizi):
        bitis = dizi[i + 1][1] if i + 1 < len(dizi) else len(g)
        out[n] = g[son:bitis]
    return out


def bentler(metin):
    """'a) ...', 'b) ...' biçimli bentler: {harf: metin}. a'dan başlayan Türk alfabesi sırası aranır."""
    g = norm(metin)
    isaretler = [(m.group(1), m.start(), m.end()) for m in re.finditer(r'(?:^|(?<=\s))\(?([a-zçğıöşü])\)\s', g)]
    dizi, i = [], 0
    for h, bas, son in isaretler:
        if i < len(TR_HARFLER) and h == TR_HARFLER[i]:
            dizi.append((h, bas, son))
            i += 1
    out = {}
    for j, (h, bas, son) in enumerate(dizi):
        bitis = dizi[j + 1][1] if j + 1 < len(dizi) else len(g)
        out[h] = g[son:bitis]
    return out


def mulga_baslar(parca):
    return bool(re.match(r'\s*\(\s*(?:Mülga|İptal)', parca or '', re.I))


def sira_sayi(s):
    """'birinci' -> 1, 'on ikinci' -> 12, 'son' -> 'son', '3' -> 3."""
    s = (s or '').strip().lower()
    if s == 'son':
        return 'son'
    if s.isdigit():
        return int(s)
    if s in SIRA_SAYI:
        return SIRA_SAYI[s]
    m = re.fullmatch(r'(on|yirmi|otuz)\s*(\w+)', s)
    if m and m.group(2) in SIRA_SAYI and SIRA_SAYI[m.group(2)] < 10:
        return ONLAR[m.group(1)] + SIRA_SAYI[m.group(2)]
    return None


SIRA_DESEN = (r'(?:(?:on|yirmi|otuz)\s*)?(?:birinci|ikinci|üçüncü|dördüncü|beşinci|altıncı|yedinci|sekizinci|'
              r'dokuzuncu)|onuncu|yirminci|otuzuncu|son|\d{1,2}\s*(?:’|\')?\s*(?:inci|ıncı|nci|ncı|üncü|uncu|ncü|ncu)')


def fikra_bent_ayikla(alinti, hedef_madde):
    """Atıf cümlesinden hedef maddeye bağlı fıkra ve bent göndermesini çıkarır.

    Dönen: {'fikra': int|'son'|None, 'bent': harf|None, 'madde_bulundu': bool}. Yalnız hedef madde numarasının
    hemen ardından gelen 'N inci maddesinin X fıkrasının (y) bendi' kalıbı okunur (kural tabanlı; yanlış eşleşme
    olabilir, sonuç yalnız ADAY işaretlemede kullanılır).
    """
    out = {'fikra': None, 'bent': None, 'madde_bulundu': False}
    if not alinti or hedef_madde is None:
        return out
    a = norm(alinti)
    no = re.escape(str(hedef_madde).split('/')[0].split()[-1])
    m = re.search(r'(?<![\d/])' + no + r'(?![\d])\s*(?:’|\')?\s*(?:inci|ıncı|nci|ncı|üncü|uncu|ncü|ncu)?\s*'
                  r'madde\w*(?P<kuyruk>.{0,120})', a, re.I)
    if not m:
        return out
    out['madde_bulundu'] = True
    k = m.group('kuyruk')
    mf = re.match(r'\s*(?:nin\s+)?(?:(?P<sira>' + SIRA_DESEN + r')\s+fıkra\w*|\(\s*(?P<no>\d{1,2})\s*\)\s*'
                  r'(?:numaralı\s+)?fıkra\w*)', k, re.I)
    if mf:
        sira = mf.group('sira')
        if sira and sira.strip()[0].isdigit():     # '3 üncü' -> '3'; 'birinci' olduğu gibi kalır
            sira = re.sub(r'\s*(?:’|\')?\s*(?:inci|ıncı|nci|ncı|üncü|uncu|ncü|ncu)$', '', sira.strip())
        out['fikra'] = sira_sayi(sira) if sira else int(mf.group('no'))
        k = k[mf.end():]
    mb = re.match(r'\s*(?:nın|nin)?\s*\(\s*(?P<harf>[a-zçğıöşü])\s*\)\s*bend\w*', k, re.I)
    if mb:
        out['bent'] = mb.group('harf').lower()
    return out


def mulga_eden_ayristir(s):
    """mulga_eden alanını ayrıştırır.

    Örnekler: '6495/102', '5252 m. 12', 'KHK-703/85', 'KHK 681/5 (7073/5 ile aynen kabul)',
    'AYM E.2020/76 K.2023/172', 'AYM 23/1/2002 E.2001/382 K.2002/21', '703 m. 125 (AYM E.2021/125 K.2023/213 ile iptal)'.
    Dönen: {'islem': 'kanun'|'khk'|'aym_iptali'|None, 'no', 'madde', 'esas', 'karar', 'tarih', 'not', 'ham'}.
    """
    out = {'islem': None, 'no': None, 'madde': None, 'esas': None, 'karar': None, 'tarih': None, 'not': None,
           'ham': s}
    if not s:
        return out
    s = s.strip()
    ek = re.search(r'\((.*)\)\s*$', s)
    if ek:
        out['not'] = ek.group(1).strip()
        govde = s[:ek.start()].strip()
    else:
        govde = s
    if govde.upper().startswith('AYM'):
        out['islem'] = 'aym_iptali'
        me = re.search(r'E\s*\.?\s*:?\s*(\d{4}/\d+)', govde)
        mk = re.search(r'K\s*\.?\s*:?\s*(\d{4}/\d+)', govde)
        out['esas'] = me.group(1) if me else None
        out['karar'] = mk.group(1) if mk else None
        t = tarih_ayir(govde)
        out['tarih'] = tarih_yaz(t) if t else None
        return out
    khk = re.match(r'KHK\s*[-\s]?\s*(\d+)\s*(?:/|\s+m\.\s*)\s*(.+)$', govde, re.I)
    if khk:
        out.update(islem='khk', no=khk.group(1), madde=khk.group(2).strip())
        return out
    k = re.match(r'(\d+)\s*(?:/|\s+m\.\s*)\s*(.+)$', govde)
    if k:
        out.update(islem='kanun', no=k.group(1), madde=k.group(2).strip())
    if out['not'] and 'AYM' in out['not']:
        me = re.search(r'E\s*\.?\s*:?\s*(\d{4}/\d+)', out['not'])
        mk = re.search(r'K\s*\.?\s*:?\s*(\d{4}/\d+)', out['not'])
        out['esas'] = me.group(1) if me else None
        out['karar'] = mk.group(1) if mk else None
    return out


def not_tarihi(alinti_mulga):
    """(Mülga: 12/7/2013-6495/102 md.) ya da (İptal: Anayasa Mahkemesinin 11/10/2023 tarihli ...) notundaki tarih."""
    a = norm(alinti_mulga)
    m = re.search(r'\((?:Mülga|İptal)[^)]*?(\d{1,2}\s*/\s*\d{1,2}\s*/\s*\d{4})', a, re.I)
    return tarih_ayir(m.group(1)) if m else None


def sha256(yol):
    h = hashlib.sha256()
    with open(yol, 'rb') as f:
        for p in iter(lambda: f.read(1 << 16), b''):
            h.update(p)
    return h.hexdigest()


def yukle(*p):
    with open(os.path.join(R, *p), encoding='utf-8') as f:
        return json.load(f)


# ---------------------------------------------------------------- külliyat erişimi

class Kulliyat:
    """corpus/ dizinine salt okunur erişim. Testler `metinler` sözlüğü vererek dosyasız çalışabilir."""

    def __init__(self, kok=CORPUS, metinler=None):
        self.kok = kok
        self.metinler = metinler
        self._onbellek = {}
        self.var = metinler is not None or os.path.isdir(kok)

    def oku(self, goreli):
        if goreli in self._onbellek:
            return self._onbellek[goreli]
        if self.metinler is not None:
            t = self.metinler.get(goreli)
        else:
            try:
                with open(os.path.join(self.kok, goreli), encoding='utf-8', errors='ignore') as f:
                    t = f.read()
            except OSError:
                t = None
        self._onbellek[goreli] = t
        return t

    def kanun_yolu(self, no, tur=None):
        """Okunabilir (en az iki madde başlığı olan) metnin göreli yolu; yoksa None."""
        if no is None:
            return None
        adaylar = [f'khk/{no}.txt'] if tur == 'khk' else [f'{no}.txt', f'mulga/{no}.txt', f'kaldiran/{no}.txt',
                                                          f'khk/{no}.txt']
        for y in adaylar:
            t = self.oku(y)
            if t and len(HEAD.findall(t)) >= 2:
                return y
        return None

    def kanun(self, no, tur=None):
        y = self.kanun_yolu(no, tur)
        return (y, self.oku(y)) if y else (None, None)

    def kabul_tarihi(self, no, tur=None):
        y, t = self.kanun(no, tur)
        if not t:
            return None
        m = re.search(r'Kabul\s+Tarihi\s*:\s*(\d{1,2}/\d{1,2}/\d{4})', t[:3000])
        return tarih_ayir(m.group(1)) if m else None


# ---------------------------------------------------------------- kayıtların toplanması

def kayitlari_topla(root=ROOT):
    """Bizim kayıtlarımızı (ML-A kabul + belirsiz, ML-H hat öncesi) ortak bir sözlük biçiminde döndürür."""
    global R
    R = os.path.join(root, 'results')
    dog = yukle('dogrulanan.json')
    aday = {}
    for f in ('adaylar_tum', 'adaylar_v2', 'adaylar_v3'):
        for a in yukle(f + '.json')['aday']:
            aday[a['id']] = a
    cikti = {}
    for f in sorted(glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json'))):
        with open(f, encoding='utf-8') as fh:
            for r in json.load(fh):
                cikti[r['id']] = r
    yt = yukle('yollama_taramasi.json')
    yn = yukle('yollama_notlari.json')
    kayitlar = []
    for x in dog['kabul']:
        a = aday.get(x['id'], {})
        kayitlar.append({
            'kimlik': f"ML-A{x['id']}", 'kume': 'tarama_kabul', 'id': x['id'],
            'kaynak_dosya': 'results/dogrulanan.json', 'kaynak_anahtar': f"kabul id={x['id']}",
            'karar': x['karar'], 'tur': x['tur'], 'sonuc': x.get('sonuc'), 'teorem': x.get('teorem'),
            'teorem_yok_nedeni': x.get('teorem_yok_nedeni'),
            'kaynak_kanun': x['kaynak_kanun'], 'kaynak_madde': x['kaynak_madde'],
            'hedef_kanun': x['hedef_kanun'], 'hedef_madde': x['hedef_madde'],
            'hedef_tur': x.get('hedef_tur'),
            'atif_bicimi': a.get('atif_biçimi'),
            'alinti_atif': x.get('alinti_atif'), 'alinti_mulga': x.get('alinti_mulga'),
            'alinti_mulga_kanun': x.get('alinti_mulga_kanun'),
            'alintilar_kodla_dogrulandi': True,
            'mulga_eden': x.get('mulga_eden'), 'yollama': x.get('yollama'),
            'model_gerekcesi': x.get('neden'),
            'yollama_taramasi': yt.get(str(x['id'])), 'yollama_notu': yn.get(str(x['id'])),
        })
    for x in dog['reddedilen']:
        if x['karar'] != 'belirsiz':
            continue
        a = aday.get(x['id'], {})
        c = cikti.get(x['id'], {})
        kayitlar.append({
            'kimlik': f"ML-A{x['id']}", 'kume': 'tarama_belirsiz', 'id': x['id'],
            'kaynak_dosya': 'results/dogrulanan.json', 'kaynak_anahtar': f"reddedilen id={x['id']} (karar=belirsiz)",
            'karar': 'belirsiz', 'tur': a.get('tur'), 'sonuc': None, 'teorem': None, 'teorem_yok_nedeni': None,
            'kaynak_kanun': a.get('kaynak_kanun'), 'kaynak_madde': a.get('kaynak_madde'),
            'hedef_kanun': a.get('hedef_kanun'), 'hedef_madde': a.get('hedef_madde'),
            'hedef_tur': a.get('hedef_tur'),
            'atif_bicimi': a.get('atif_biçimi'),
            'alinti_atif': c.get('alinti_atif'), 'alinti_mulga': c.get('alinti_mulga'), 'alinti_mulga_kanun': None,
            'alintilar_kodla_dogrulandi': False,
            'mulga_eden': c.get('mulga_eden'), 'yollama': c.get('yollama'),
            'model_gerekcesi': x.get('neden'),
            'yollama_taramasi': None, 'yollama_notu': None,
        })
    bulgular = yukle('bulgular.json')
    if {b['no'] for b in bulgular} != set(HAT_ONCESI):
        raise SystemExit('HAT_ONCESI tablosu results/bulgular.json ile uyuşmuyor')
    for b in bulgular:
        ciftler = [dict(zip(('kaynak_kanun', 'kaynak_madde', 'kaynak_fikra', 'kaynak_bent', 'hedef_kanun',
                             'hedef_madde', 'hedef_fikra', 'hedef_bent'), s)) for s in HAT_ONCESI[b['no']]]
        ilk = ciftler[0]
        kayitlar.append({
            'kimlik': f"ML-H{b['no']}", 'kume': 'hat_oncesi', 'id': b['no'],
            'kaynak_dosya': 'results/bulgular.json', 'kaynak_anahtar': f"no={b['no']}",
            'karar': b['durum'], 'tur': b['tur'], 'sonuc': None,
            'teorem': b.get('lean_teoremleri') or None, 'teorem_yok_nedeni': None,
            'kaynak_kanun': ilk['kaynak_kanun'], 'kaynak_madde': ilk['kaynak_madde'],
            'hedef_kanun': ilk['hedef_kanun'], 'hedef_madde': ilk['hedef_madde'], 'hedef_tur': None,
            'atif_ciftleri': ciftler, 'atif_yapan': b['atif_yapan'], 'atif_yapilan': b['atif_yapilan'],
            'atif_bicimi': None, 'alinti_atif': None, 'alinti_mulga': None, 'alinti_mulga_kanun': None,
            'alintilar_kodla_dogrulandi': False,
            'mulga_eden': None, 'yollama_metni': b.get('yollama'), 'yollama': None,
            'model_gerekcesi': b.get('tespit'), 'belirsiz_nedeni': b.get('belirsiz_nedeni'),
            'proje_onceligi': b.get('oncelik'),
            'yollama_taramasi': None, 'yollama_notu': None,
        })
    return kayitlar


# ---------------------------------------------------------------- bağlam (projenin diğer sonuçları)

MULGA_HUKUMLER = re.compile(r'YÜRÜRLÜKTEN\s+KALDIRIL\w*\s+HÜKÜMLER', re.I)
MULGA_HUKUMLER_EKI = re.compile(r'\s*YÜRÜRLÜKTEN\s+KALDIRIL\w*\s+HÜKÜMLERİ\s*$', re.I)


class Baglam:
    """Projenin yardımcı sonuç dosyaları ve mülga kanun kümeleri."""

    def __init__(self, kayitlar, kulliyat, aym_denetim=None, aym_okuma=None, zaman=None, mulga_liste=None,
                 kanun_adlari=None, insan=None, yururlukteki_nolar=None):
        self.k = kulliyat
        self.aym_denetim = aym_denetim or {'kayitlar': [], 'regresyon': [], 'hat_oncesi_cozulemeyen': []}
        self.aym_isaret = {(r['kume'], r['id']): r for r in self.aym_denetim.get('kayitlar', [])}
        self.aym_cozulemeyen = {r['no'] for r in self.aym_denetim.get('hat_oncesi_cozulemeyen', [])}
        self.aym_okuma = {(r['kume'], r['id']): r for r in (aym_okuma or {}).get('kayitlar', [])}
        self.zaman = {z['bulgu']: z for z in (zaman or {}).get('kayitlar', []) if z.get('bulgu') is not None}
        # _mulga.json kanunun kendisini değil yalnız yürürlükten kaldırılmış hükümlerini toplayan girdiler de içerir
        # (ör. 'TÜRK CEZA KANUNUN YÜRÜRLÜKTEN KALDIRILAN HÜKÜMLERİ', no 5237); bunlar mülga kanun sayılmaz. Numarası
        # yürürlükteki listede (_kanunlar.json) de geçen girdi, numara tek başına kanunu belirlemediği için sayılmaz.
        ml = [m for m in (mulga_liste or []) if not MULGA_HUKUMLER.search(m['ad'])]
        yururlukte = {str(n) for n in (yururlukteki_nolar or ())}
        self.mulga_kanun = {str(m['no']) for m in ml if 'KANUN HÜKMÜNDE' not in m['ad'].upper()
                            and 'CUMHURBAŞKANLIĞI' not in m['ad'].upper() and str(m['no']) not in yururlukte}
        self.mulga_khk = {str(m['no']) for m in ml if 'KANUN HÜKMÜNDE' in m['ad'].upper()}
        # Kodla doğrulanmış "kanun bütünüyle mülga" hedefleri de mülga kümesine eklenir.
        for r in kayitlar:
            if r.get('sonuc') == 'kanunMulga' and r.get('hedef_tur') != 'khk':
                self.mulga_kanun.add(str(r['hedef_kanun']))
        self.kanun_adlari = kanun_adlari or {}
        self.insan = insan or {}
        self.kurumlar, self.kurum_dogrulanamayan = self._kurumlari_dogrula()

    def _kurumlari_dogrula(self):
        tamam, olmayan = [], []
        for g in KURUM_LISTESI:
            t = self.k.oku(g['dayanak_dosya']) if self.k.var else None
            if t and norm(g['dayanak_ifade']) in norm(t):
                tamam.append(g)
            else:
                olmayan.append(g['ad'])
        return tamam, olmayan


# ---------------------------------------------------------------- kategori kuralları

def S(durum, kesinlik, dayanak):
    assert durum in DURUMLAR and kesinlik in KESINLIKLER
    return {'durum': durum, 'kesinlik': kesinlik, 'dayanak': dayanak}


def _hat_tur(r):
    return (r.get('tur') or '').lower()


def _hedef_madde_duzeyi(r):
    """Hedef madde düzeyinde mi (dizge) yoksa kanun düzeyinde mi (liste ya da None)."""
    return isinstance(r.get('hedef_madde'), str)


def _kesinlik_kayit(r):
    if r['kume'] == 'tarama_kabul':
        return 'veriden'
    return 'kural' if r['kume'] == 'tarama_belirsiz' else 'model_okumasi'


def etiketi_mulga(r):
    """Taramanın "hedef madde yok" dediği, ama mülgalık alıntısı doğrudan hedef kanunun bu maddesiyle ilgili olan kayıt mı?

    Tarama 'ek 24', 'geçici 19' gibi hedefleri düz numara (24, 19) diye çözdüğü için maddeyi bulamaz; madde vardır ve mülgadır.
    Alıntı başka bir kanunla ilgiliyse hedef kanun yanlış çözülmüştür (ör. 6326, 3392); o kayıtların türü burada düzeltilmez."""
    return (r.get('tur') == 'hedef madde yok' and not r.get('sonuc') and bool(r.get('alinti_mulga'))
            and str(r.get('alinti_mulga_kanun')) == str(r.get('hedef_kanun')))


def k_mulga_madde(r, b):
    if r['kume'] == 'hat_oncesi':
        t = _hat_tur(r)
        if 'hedef madde mülga' in t:
            return S('aday', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}' (dil modeli okuması).")
        return S('yok', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}'.")
    if etiketi_mulga(r):
        return S('var' if r['kume'] == 'tarama_kabul' else 'aday', 'model_okumasi',
                 "Tarama türü 'hedef madde yok', ama madde hedef kanunda var ve kaldırılmış: mülgalık alıntısı kodla külliyatta "
                 'bulundu (tarama ek ya da geçici maddeyi düz numara diye aradığı için eski modelde teoremi yok).')
    if r.get('sonuc') == 'maddeMulga' or r.get('tur') == 'hedef mülga':
        if r['kume'] == 'tarama_kabul':
            ek = '' if r.get('sonuc') else ' (teoremsiz kayıt: ' + (r.get('teorem_yok_nedeni') or '') + ')'
            kes = 'veriden' if r.get('sonuc') == 'maddeMulga' else 'model_okumasi'
            neden = ("Lean sonucu 'maddeMulga' (tarama türü '" + str(r.get('tur')) + "')" if r.get('sonuc') == 'maddeMulga'
                     else "Tarama türü 'hedef mülga'")
            return S('var', kes, neden + '; mülgalık notu kodla külliyatta bulundu' + ek + '.')
        return S('aday', 'kural', "Tarama türü 'hedef mülga'; karar belirsiz (dil modeli).")
    return S('yok', _kesinlik_kayit(r), f"Kayıt türü '{r.get('tur')}', sonuç '{r.get('sonuc')}'.")


def k_mulga_kanun(r, b):
    if r['kume'] == 'hat_oncesi':
        if 'mülga kanuna atıf' in _hat_tur(r):
            return S('aday', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}' (dil modeli okuması).")
        return S('yok', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}'.")
    if r.get('sonuc') == 'kanunMulga' or r.get('tur') == 'mülga kanuna atıf':
        if r['kume'] == 'tarama_kabul':
            kes = 'veriden' if r.get('sonuc') == 'kanunMulga' else 'model_okumasi'
            return S('var', kes, "Tarama türü 'mülga kanuna atıf'; kaldıran hüküm alıntısı kodla külliyatta bulundu.")
        return S('aday', 'kural', "Tarama türü 'mülga kanuna atıf'; karar belirsiz (dil modeli).")
    return S('yok', _kesinlik_kayit(r), f"Kayıt türü '{r.get('tur')}', sonuç '{r.get('sonuc')}'.")


def _hedef_ciftleri(r):
    """(hedef_kanun, hedef_madde, fikra, bent, kaynak) listesi. Tarama kaydında fıkra/bent atıf cümlesinden çıkarılır."""
    if r['kume'] == 'hat_oncesi':
        out = []
        for c in r['atif_ciftleri']:
            f = c['hedef_fikra']
            fno = None
            if f and re.fullmatch(r'\d+', f):
                fno = int(f)
            elif f and re.fullmatch(r'\d+-\d+', f):
                fno = int(f.split('-')[0])
            bent = None
            if c['hedef_bent']:
                bent = re.findall(r'\(([a-zçğıöşü])\)', c['hedef_bent'])[0]
            out.append((c['hedef_kanun'], c['hedef_madde'], fno, bent, 'hat öncesi tablo (dil modeli tespitinden)'))
        return out
    hm = r.get('hedef_madde')
    if not isinstance(hm, str):
        return [(r['hedef_kanun'], None, None, None, 'kanun düzeyi')]
    fb = fikra_bent_ayikla(r.get('alinti_atif'), hm)
    return [(r['hedef_kanun'], hm, fb['fikra'], fb['bent'], 'atıf cümlesi (kural)')]


def _fikra_bent_sina(r, b, duzey):
    """duzey: 'fikra_mulga', 'bent_mulga' ya da 'olmayan'. Ortak külliyat sınaması."""
    if r['kume'] != 'hat_oncesi' and r.get('sonuc') in ('maddeMulga', 'kanunMulga', 'maddeYok'):
        return S('yok', 'veriden', f"Hedef madde düzeyinde sınıflandı (sonuç {r['sonuc']}); madde/kanun bütünüyle "
                                   'mülga ya da yok olduğundan fıkra/bent düzeyi ayrı bir kategori oluşturmuyor.')
    if r['kume'] != 'hat_oncesi' and not r.get('alinti_atif'):
        return S('tespit_edilemedi', 'bilinmiyor', 'Atıf cümlesi yok.')
    if not b.k.var:
        return S('tespit_edilemedi', 'bilinmiyor', 'Külliyat (corpus/) bulunamadı.')
    bulgular, gorulen, eksik = [], [], []
    for hk, hm, fno, bent, kaynak in _hedef_ciftleri(r):
        if hm is None:
            eksik.append(f'{hk}: kanun düzeyi atıf')
            continue
        if str(hk) in b.mulga_kanun:
            gorulen.append(f'{hk}: kanun bütünüyle mülga (fıkra/bent ayrı kategori değil)')
            continue
        yol, metin = b.k.kanun(hk)
        if not metin:
            eksik.append(f'{hk}: külliyatta okunabilir metin yok')
            continue
        g = maddeler(metin).get(madde_anahtari(hm))
        if g is None:
            eksik.append(f'{hk} m. {hm}: madde külliyatta ayrıştırılamadı')
            continue
        if govde_mulga_mi(g):
            gorulen.append(f'{hk} m. {hm}: madde bütünüyle mülga (fıkra/bent ayrı kategori değil)')
            continue
        if fno is None and bent is None:
            gorulen.append(f'{hk} m. {hm}: madde yürürlükte; atıfta fıkra/bent göndermesi okunamadı')
            continue
        fk = fikralar(g)
        hedef_metin = g
        if fno is not None:
            if not fk:
                eksik.append(f'{hk} m. {hm}: fıkralar numarasız, sayılamadı')
                continue
            if fno == 'son':
                fno = max(fk)
            if fno not in fk:
                if duzey == 'olmayan':
                    bulgular.append(f'{yol}: m. {hm} numaralı {len(fk)} fıkra içeriyor; atıf {fno}. fıkraya')
                else:
                    gorulen.append(f'{hk} m. {hm}: {fno}. fıkra yok (mevcut olmayan fıkra kategorisi)')
                continue
            hedef_metin = fk[fno]
            if duzey == 'fikra_mulga' and mulga_baslar(hedef_metin):
                bulgular.append(f'{yol}: m. {hm} fıkra {fno} "(Mülga/İptal" notuyla başlıyor')
                continue
        if bent is not None:
            bt = bentler(hedef_metin)
            if not bt:
                eksik.append(f'{hk} m. {hm}: bent listesi ayrıştırılamadı')
                continue
            if bent not in bt:
                if duzey == 'olmayan':
                    bulgular.append(f'{yol}: m. {hm} bentleri {"".join(bt)}; atıf ({bent}) bendine')
                continue
            if duzey == 'bent_mulga' and mulga_baslar(bt[bent]):
                bulgular.append(f'{yol}: m. {hm} ({bent}) bendi "(Mülga/İptal" notuyla başlıyor')
                continue
        gorulen.append(f'{hk} m. {hm}: atıf yapılan fıkra/bent mevcut ve mülga notu yok')
    bulgular, gorulen, eksik = (list(dict.fromkeys(x)) for x in (bulgular, gorulen, eksik))
    if bulgular:
        return S('aday', 'kural', '; '.join(bulgular) + '. Kural tabanlı; insan doğrulaması gerekir.')
    if gorulen and not eksik:
        return S('isaret_bulunmadi', 'kural', '; '.join(gorulen) + '.')
    if gorulen:
        return S('isaret_bulunmadi', 'kural', '; '.join(gorulen + eksik) + '.')
    return S('tespit_edilemedi', 'bilinmiyor', '; '.join(eksik) + '.' if eksik else 'Uygun hedef yok.')


def k_mulga_fikra(r, b):
    return _fikra_bent_sina(r, b, 'fikra_mulga')


def k_mulga_bent(r, b):
    return _fikra_bent_sina(r, b, 'bent_mulga')


def k_olmayan_fikra_bent(r, b):
    return _fikra_bent_sina(r, b, 'olmayan')


def madde_boslugu(b, kanun, madde):
    """Hedef numara, külliyattaki düz madde numaralarında en az 3 numaralık bir boşluğun içindeyse açıklama döner."""
    if not b.k.var or not isinstance(madde, str) or not re.fullmatch(r'\d+', madde.strip()):
        return None
    yol, t = b.k.kanun(kanun)
    if not t:
        return None
    nolar = sorted({int(x) for x in maddeler(t) if re.fullmatch(r'\d+', x)})
    n = int(madde)
    if not nolar or n > nolar[-1]:
        return None
    alt = max([x for x in nolar if x < n], default=0)
    ust = min(x for x in nolar if x > n)
    if ust - alt - 1 >= 3:
        return (f'{yol}: düz madde numaraları {alt} ile {ust} arasında kesintili ({ust - alt - 1} numara yok); '
                f'm. {madde} bu boşlukta.')
    return None


def k_olmayan_madde(r, b):
    if r['kume'] == 'hat_oncesi':
        return S('yok', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}'.")
    # Sonuç varsa tarama türüne üstündür: "hedef madde yok" diye aday olup aralık başlığıyla mülga bulunan madde (506 m. 140)
    # olmayan madde değildir.
    # Ek, geçici ya da mükerrer maddeyi tarama düz numara diye aramış ve mülgalık notu bulunmuşsa da değildir (506 ek m. 24).
    if etiketi_mulga(r):
        return S('yok', 'model_okumasi', 'Hedef madde var ve mülga (tarama ek/geçici maddeyi düz numara diye aramış).')
    if r.get('sonuc') == 'maddeYok' or (not r.get('sonuc') and r.get('tur') == 'hedef madde yok'):
        bosluk = madde_boslugu(b, r['hedef_kanun'], r.get('hedef_madde'))
        if bosluk:
            return S('aday', 'kural', bosluk + ' Madde mülga olup metinden çıkarılmış olabilir; "madde yok" sonucu '
                                      'ayrıştırma/kısmi metin kaynaklı olabilir.')
        if r['kume'] == 'tarama_kabul':
            kes = 'veriden' if r.get('sonuc') == 'maddeYok' else 'model_okumasi'
            return S('var', kes, 'Hedef madde ayrıştırılan madde listesinde yok. Ayrıştırıcı mükerrer, aralıklı ya da '
                                 'Türkçe harfli başlığı kaçırmış olabilir.')
        return S('aday', 'kural', "Tarama türü 'hedef madde yok'; karar belirsiz.")
    return S('yok', _kesinlik_kayit(r), f"Kayıt türü '{r.get('tur')}'.")


def k_aym_iptal_hukum(r, b):
    if r['kume'] == 'hat_oncesi':
        if 'iptal' in _hat_tur(r):
            return S('aday', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}' (dil modeli okuması).")
        return S('yok', 'model_okumasi', f"Hat öncesi tür: '{r['tur']}'.")
    me = mulga_eden_ayristir(r.get('mulga_eden'))
    yt = r.get('yollama_taramasi') or {}
    notu = norm(r.get('alinti_mulga'))
    iptal_notu = bool(re.search(r'\(\s*İptal', notu))
    if me['islem'] == 'aym_iptali' or yt.get('durum') == 'aym_iptali' or iptal_notu:
        kes = 'veriden' if r['alintilar_kodla_dogrulandi'] and iptal_notu else 'model_okumasi'
        return S('var' if kes == 'veriden' else 'aday', kes,
                 'Hedefin kaldırılış notu "(İptal: Anayasa Mahkemesinin ...)" ya da mulga_eden bir AYM kararı.')
    if not r.get('alinti_mulga') and not r.get('mulga_eden'):
        return S('tespit_edilemedi', 'bilinmiyor', 'Mülgalık notu ve kaldıran işlem kaydı yok.')
    return S('yok', 'veriden' if r['alintilar_kodla_dogrulandi'] else 'model_okumasi',
             f"Kaldırma notu bir yasama işlemi: {r.get('mulga_eden')}.")


def _aym_kume(r):
    return 'hat_oncesi' if r['kume'] == 'hat_oncesi' else 'tarama'


def k_kaldirma_sonradan_iptal(r, b):
    anahtar = (_aym_kume(r), r['id'])
    ok = b.aym_okuma.get(anahtar)
    if r['kume'] == 'hat_oncesi' and r.get('belirsiz_nedeni') and 'iptal' in r['belirsiz_nedeni'].lower():
        return S('aday', 'model_okumasi', 'Kaydın belirsiz nedeni: ' + r['belirsiz_nedeni'][:300])
    if ok:
        karar = ok.get('karar')
        ikinci = (ok.get('ikinci_okuma') or {}).get('karar')
        if karar == 'iptal_kapsaminda' or ikinci == 'iptal_kapsaminda' or karar == 'belirsiz':
            return S('aday', 'model_okumasi', f"AYM iptali okuması: birinci '{karar}', ikinci '{ikinci}'.")
        return S('yok', 'model_okumasi', f"Dipnot sinyali vardı; okuma (dil modeli) iptalin başka hükme ait olduğunu "
                                         f"söyledi (karar '{karar}'" + (f", ikinci okuma '{ikinci}'" if ikinci else '')
                 + '). Gerekçe: ' + (ok.get('gerekce') or '')[:200])
    if r['kume'] == 'tarama_belirsiz':
        reg = {x['id']: x for x in b.aym_denetim.get('regresyon', [])}
        if r['id'] in reg and reg[r['id']].get('isaretli'):
            return S('aday', 'kural', f"AYM denetimi regresyon kaydı işaretli (sinyaller {reg[r['id']]['sinyaller']}); "
                                      'okunmadı.')
        return S('tespit_edilemedi', 'bilinmiyor', 'AYM iptali denetimi yalnız kabul edilmiş ve hat öncesi kayıtları '
                                                   'taradı; bu belirsiz kayıt taranmadı.')
    if r['kume'] == 'hat_oncesi' and r['id'] in b.aym_cozulemeyen:
        return S('tespit_edilemedi', 'bilinmiyor', 'AYM iptali denetimi bu hat öncesi kaydın hedefini çözemedi.')
    if r['kume'] == 'tarama_kabul' and r.get('sonuc') == 'kanunMulga':
        return S('isaret_bulunmadi', 'kural', 'AYM denetimi madde notu dipnotlarını tarar; kanun bütünüyle mülga '
                                              'kayıtlarda kaldıran kanunun iptali ayrıca okunmadı.')
    if not b.k.var or not b.k.kanun_yolu(r['hedef_kanun'], r.get('hedef_tur')):
        return S('tespit_edilemedi', 'bilinmiyor', 'Hedef kanun metni külliyatta yok; dipnot sinyali aranamaz.')
    return S('isaret_bulunmadi', 'kural', 'scripts/aym_iptal_denetimi.py hedef dosyada iptal dipnotu sinyali bulmadı. '
                                          'Dipnot sinyali yokluğu iptal yokluğunun kanıtı değildir.')


def _kanun_adi_cikar(alinti, no):
    """'... tarihli ve 3984 sayılı Radyo ve ... Hakkında Kanunun 4 üncü ...' -> 'Radyo ve ... Hakkında Kanun'."""
    a = norm(alinti)
    m = re.search(r'(?<!\d)' + re.escape(str(no)) + r'\s+sayılı\s+(?!Kanun|Kararname)([A-ZÇĞİÖŞÜ][^.;:]{2,180}?'
                  r'(?:Kanun|Kararname))', a)
    return m.group(1) if m else None


def _koklar(ad):
    ad = ad.replace('İ', 'i').replace('I', 'ı').lower()
    ad = re.sub(r'[^\wçğıöşü ]', ' ', ad)
    bos = {'ve', 'ile', 'hakkında', 'dair', 'ilişkin', 'kanun', 'kanunu', 'kanunun', 'kanuna', 'kararname',
           'kararnamesi', 'hükmünde', 'bazı', 'ilgili', 'değişiklik', 'yapılması', 'yapılmasına', 'olarak'}
    return {w[:5] for w in ad.split() if w not in bos and len(w) > 2}


ESIK_AD = 0.6


def k_ad_numara_uyusmazligi(r, b):
    if r['kume'] == 'hat_oncesi' or not r.get('alinti_atif'):
        return S('tespit_edilemedi', 'bilinmiyor', 'Atıf cümlesi yok.')
    if r.get('atif_bicimi') != 'sayılı':
        return S('yok', 'kural', f"Atıf numarayla yapılmamış (biçim '{r.get('atif_bicimi')}').")
    ad_atif = _kanun_adi_cikar(r['alinti_atif'], r['hedef_kanun'])
    ad_kayit = b.kanun_adlari.get(str(r['hedef_kanun']))
    if not ad_atif:
        return S('isaret_bulunmadi', 'kural', "Atıf cümlesinde 'N sayılı <ad> Kanun' kalıbı okunamadı.")
    if not ad_kayit:
        return S('tespit_edilemedi', 'bilinmiyor', 'Hedef numaranın resmî adı (_kanunlar.json/_mulga.json) yok.')
    a, k = _koklar(ad_atif), _koklar(ad_kayit)
    if not a or not k:
        return S('tespit_edilemedi', 'bilinmiyor', 'Ad karşılaştırması için yeterli sözcük yok.')
    ortak = len(a & k) / len(a)
    if ortak < ESIK_AD:
        return S('aday', 'kural', f"Atıftaki ad '{ad_atif}' ile {r['hedef_kanun']} numaralı metnin listedeki adı "
                                  f"'{ad_kayit}' örtüşmüyor: atıftaki ad köklerinin %{ortak * 100:.0f} kadarı listedeki "
                                  f"adda var (eşik %{ESIK_AD * 100:.0f}). Kanunun adı sonradan değişmiş ya da numara "
                                  'başka kanuna ait olabilir.')
    return S('yok', 'kural', f"Atıftaki ad köklerinin %{ortak * 100:.0f} kadarı listedeki adda var.")


def k_eski_kanun_adi(r, b):
    if r['kume'] == 'hat_oncesi':
        return S('tespit_edilemedi', 'bilinmiyor', 'Hat öncesi kayıtta atıf cümlesi ve atıf biçimi tutulmamış.')
    bic = r.get('atif_bicimi')
    if bic is None:
        return S('tespit_edilemedi', 'bilinmiyor', 'Atıf biçimi kaydı yok.')
    if bic == 'ad':
        mulga = r.get('sonuc') == 'kanunMulga' or str(r['hedef_kanun']) in b.mulga_kanun
        if mulga:
            return S('aday', 'kural', 'Atıf numarasız, yalnız kanun adıyla yapılmış ve tarayıcı adı bütünüyle mülga bir '
                                      'kanuna çözmüş. Ad bugün başka (yeni) bir kanunu da çağrıştırabilir.')
        return S('isaret_bulunmadi', 'kural', 'Atıf adla yapılmış; çözülen kanun mülga kümesinde değil (küme eksiktir; '
                                              'yokluk kanıtlanmadı).')
    return S('yok', 'kural', f"Atıf biçimi '{bic}' (numaralı ya da kanun içi); kanun numarası hedefi belirliyor.")


def k_degisen_kurum_adi(r, b):
    if r['kume'] == 'hat_oncesi' or not r.get('alinti_atif'):
        return S('tespit_edilemedi', 'bilinmiyor', 'Atıf cümlesi yok.')
    if not b.kurumlar:
        return S('tespit_edilemedi', 'bilinmiyor', 'Kurum listesinin külliyat dayanağı doğrulanamadı.')
    a = norm(r['alinti_atif'])
    bul = [g for g in b.kurumlar if re.search(g['desen'], a)]
    if bul:
        return S('aday', 'kural', '; '.join(f"'{g['ad']}' geçiyor (dayanak: corpus/{g['dayanak_dosya']}: "
                                            f"\"{g['dayanak_ifade']}\")" for g in bul) + '.')
    return S('isaret_bulunmadi', 'kural', f'Atıf cümlesinde {len(b.kurumlar)} kurum adından hiçbiri yok '
                                          '(liste sınırlıdır; yokluk kanıtı değildir).')


def k_belirsiz_ayni_kanun(r, b):
    if r['kume'] == 'hat_oncesi' or not r.get('alinti_atif'):
        return S('tespit_edilemedi', 'bilinmiyor', 'Atıf cümlesi yok.')
    if re.search(r'\baynı\s+kanun', norm(r['alinti_atif']), re.I):
        return S('aday', 'kural', "Atıf cümlesinde 'aynı Kanun' ifadesi var; hangi kanunu kastettiği önceki cümleye "
                                  'bağlıdır.')
    return S('isaret_bulunmadi', 'kural', "Alıntıda 'aynı Kanun' ifadesi yok (alıntı cümlenin bir parçası olabilir).")


def teselsul_anar(metin, madde):
    """Metindeki bir 'teselsül' notunun 300 karakter öncesinde madde numarası anılıyor mu."""
    anahtar = madde_anahtari(madde)
    on = 'ek' if anahtar.startswith('EK ') else ('geçici' if anahtar.startswith('GEÇİCİ ') else '')
    no = re.escape(anahtar.split('/')[0].split()[-1])
    sira = r'\s*(?:’|\')?\s*(?:inci|ıncı|nci|ncı|üncü|uncu|ncü|ncu)?\s*madde'
    if on:
        desenler = [on + r'\s+madde\s+' + no + r'(?!\d)', on + r'\s+' + no + r'(?!\d)' + sira]
    else:   # düz madde: önünde 'Ek'/'Geçici' olan eşleşmeler sayılmaz
        desenler = [r'(?<!ek )(?<!geçici )madde\s+' + no + r'(?!\d)',
                    r'(?<!ek )(?<!geçici )(?<![\d/])' + no + r'(?!\d)' + sira]
    for m in re.finditer('teselsül', metin):
        pencere = metin[max(0, m.start() - 300):m.start()]
        if any(re.search(d, pencere, re.I) for d in desenler):
            return True
    return False


def k_madde_numarasi_degismis(r, b):
    if r['kume'] != 'hat_oncesi' and r.get('sonuc') == 'kanunMulga':
        return S('yok', 'veriden', 'Hedef kanun bütünüyle mülga; madde numaralandırması bulguyu değiştirmez.')
    if not b.k.var:
        return S('tespit_edilemedi', 'bilinmiyor', 'Külliyat yok.')
    bulgu, eksik, gorulen = [], [], []
    for hk, hm, _, _, _ in _hedef_ciftleri(r):
        if hm is None:
            continue
        yol, metin = b.k.kanun(hk)
        if not metin:
            eksik.append(f'{hk}: metin yok')
            continue
        g = maddeler(metin).get(madde_anahtari(hm))
        if g is not None and 'teselsül' in norm(g):
            bulgu.append(f'{yol}: m. {hm} gövdesinde "teselsül" notu var')
        elif g is None and teselsul_anar(norm(metin), hm):
            bulgu.append(f'{yol}: m. {hm} külliyatta yok ve bu numarayı anan bir "teselsül" notu var')
        else:
            gorulen.append(f'{hk} m. {hm}')
    if bulgu:
        return S('aday', 'kural', '; '.join(bulgu) + '. Atıf eski numaraya yapılmış olabilir.')
    if gorulen:
        return S('isaret_bulunmadi', 'kural', 'Hedef maddede/kanunda teselsül (yeniden numaralandırma) notu yok: '
                 + ', '.join(gorulen) + '. Numaralandırma notsuz da değişmiş olabilir.')
    return S('tespit_edilemedi', 'bilinmiyor', '; '.join(eksik) or 'Madde düzeyinde hedef yok.')


def k_anlam_kaymasi(r, b):
    isaret = []
    metin = ' '.join(x for x in (r.get('model_gerekcesi'), r.get('belirsiz_nedeni')) if x)
    if re.search(r'yeniden düzenlen|aynı numara|başka bir hüküm|farklı bir (?:hüküm|konu)', metin, re.I):
        isaret.append(('model_okumasi', 'Model gerekçesi aynı numaranın yeniden düzenlendiğini söylüyor.'))
    gorulen = False
    if b.k.var:
        for hk, hm, _, _, _ in _hedef_ciftleri(r):
            if hm is None:
                continue
            yol, t = b.k.kanun(hk)
            if not t:
                continue
            g = maddeler(t).get(madde_anahtari(hm))
            if g is None:
                continue
            gorulen = True
            if re.search(r'\(\s*Yeniden düzenleme', g) and not govde_mulga_mi(g):
                isaret.append(('kural', f'{yol}: m. {hm} "(Yeniden düzenleme" notlu ve yürürlükte'))
    if isaret:
        kes = 'kural' if any(k == 'kural' for k, _ in isaret) else 'model_okumasi'
        return S('aday', kes, '; '.join(d for _, d in isaret) + '.')
    if gorulen or metin:
        return S('isaret_bulunmadi', 'kural', 'Hedef maddede "(Yeniden düzenleme" notu ve gerekçede yeniden düzenleme '
                                              'ifadesi yok.')
    return S('tespit_edilemedi', 'bilinmiyor', 'Hedef madde metni ve gerekçe yok.')


def k_gecis_hukmu(r, b):
    isaret = []
    km = r.get('kaynak_madde') or ''
    if re.match(r'GEÇ[İI]C[İI]', str(km).upper()):
        isaret.append(('kural', f'Kaynak hüküm geçici madde ({km}).'))
    if r['kume'] == 'hat_oncesi':
        for c in r['atif_ciftleri']:
            if re.match(r'GEÇ', str(c['kaynak_madde'] or '').upper()):
                isaret.append(('kural', f"Kaynak hüküm geçici madde ({c['kaynak_madde']})."))
    metin = r.get('model_gerekcesi') or ''
    if re.search(r'geçiş hükm|geçici madde kalıntı|tarihe sabitlen|süreli geçici|tarihsel|uygulama alanı kalma|'
                 r'işlevini yitir|kalıntı', metin, re.I):
        isaret.append(('model_okumasi', 'Model gerekçesi atfın tarihsel/geçiş niteliğine değiniyor.'))
    if isaret:
        kes = 'kural' if any(k == 'kural' for k, _ in isaret) else 'model_okumasi'
        return S('aday', kes, ' '.join(d for _, d in isaret))
    if not km and not metin:
        return S('tespit_edilemedi', 'bilinmiyor', 'Kaynak madde ve gerekçe yok.')
    return S('isaret_bulunmadi', 'kural', 'Kaynak hüküm geçici madde değil; gerekçede geçiş niteliği ifadesi yok.')


def k_yollamali_eski_kanun(r, b):
    if r['kume'] == 'hat_oncesi':
        y = (r.get('yollama_metni') or '').strip()
        if 'yollama var' in _hat_tur(r) or (y and not y.lower().startswith('yollama yok')
                                             and 'bulunamadı' not in y.lower()):
            return S('aday', 'model_okumasi', 'Hat öncesi kayıt yollama hükmü gösteriyor: ' + y[:200])
        return S('isaret_bulunmadi', 'model_okumasi', 'Hat öncesi kayıt: ' + (y[:200] or 'yollama bilgisi yok'))
    if r['kume'] == 'tarama_kabul':
        if r['karar'] == 'gercek_yollamali':
            return S('var', 'veriden', f"Yollama hükmü {r['yollama']['hukum']}; alıntısı kodla külliyatta bulundu. "
                                       'Yollamanın bu atfı gerçekten karşıladığı dil modeli okumasıdır.')
        yt = r.get('yollama_taramasi') or {}
        d = yt.get('durum')
        if d == 'aym_iptali':
            return S('tespit_edilemedi', 'bilinmiyor', 'Hedef AYM iptaliyle düştü; okunacak kaldıran metin yok.')
        if d == 'okundu_atif_var':
            return S('isaret_bulunmadi', 'model_okumasi', 'Kaldıran metinde atıf cümlesi bulundu ama bu atfı '
                     'karşılamadığı okundu: ' + (r.get('yollama_notu') or ''))
        if d == 'okundu_atif_yok':
            return S('isaret_bulunmadi', 'kural', 'Kaldıran metin(ler) ' + ', '.join(yt.get('okunan') or [])
                     + ' okundu, atıf cümlesi bulunmadı. Başka kanunlardaki dağınık yollamalar aranmadı.')
        return S('tespit_edilemedi', 'bilinmiyor', 'Yollama taraması kaydı yok.')
    if r.get('yollama'):
        return S('aday', 'model_okumasi', f"Model okuması yollama gösteriyor: {r['yollama'].get('hukum')} "
                                          '(alıntı kodla doğrulanmadı).')
    return S('isaret_bulunmadi', 'model_okumasi', 'Model okumasında yollama yok; kaldıran metin taranmadı.')


def _yollama_kanun_no(r):
    y = r.get('yollama') or {}
    m = re.match(r'\s*(?:KHK\s*[-\s]?)?(\d+)', y.get('hukum') or '')
    return m.group(1) if m else None


def k_yollama_zinciri(r, b):
    if r['kume'] == 'hat_oncesi':
        y = r.get('yollama_metni') or ''
        nolar = re.findall(r'\b(\d{3,4})\s+(?:m\.|sayılı)', y)
        zincir = [n for n in nolar if n in b.mulga_kanun]
        if zincir:
            return S('aday', 'model_okumasi', f"Yollama metninde anılan {', '.join(sorted(set(zincir)))} de mülga "
                                              'kümesinde.')
        if not y:
            return S('tespit_edilemedi', 'bilinmiyor', 'Yollama metni yok.')
        return S('isaret_bulunmadi', 'model_okumasi', 'Yollama metninde anılan kanunlar mülga kümesinde değil.')
    me = mulga_eden_ayristir(r.get('mulga_eden'))
    isaret = []
    if me['islem'] == 'kanun' and me['no'] in b.mulga_kanun and me['no'] != str(r['hedef_kanun']):
        isaret.append(f"Kaldıran kanun da bütünüyle mülga kümesinde: {me['no']}.")
    if me['islem'] == 'khk' and me['no'] in b.mulga_khk:
        isaret.append(f"Kaldıran KHK da mülga kümesinde: {me['no']}.")
    yk = _yollama_kanun_no(r)
    if yk and yk in b.mulga_kanun:
        isaret.append(f'Yollama hükmünün kanunu da bütünüyle mülga kümesinde: {yk}.')
    if isaret:
        return S('aday', 'kural', ' '.join(isaret) + ' Yollama birden çok aşamadan geçiyor olabilir.')
    if me['islem'] is None and not yk:
        return S('tespit_edilemedi', 'bilinmiyor', 'Kaldıran işlem ayrıştırılamadı ve yollama hükmü yok.')
    return S('isaret_bulunmadi', 'kural', 'Kaldıran işlem ve yollama hükmünün kanunu mülga kümesinde değil '
                                          '(küme _mulga.json ve kodla doğrulanmış mülga hedeflerle sınırlıdır).')


YONTEMLER = {
    'mulga_madde': "Tarama: tür 'hedef mülga' ya da Lean sonucu maddeMulga (kabulde 'var', belirsizde 'aday'). Tür 'hedef madde "
                   "yok' olsa da mülgalık alıntısı hedef kanunun kendi maddesiyle ilgiliyse (tarama ek/geçici maddeyi düz numara "
                   "diye aramış) yine bu kategoridir. "
                   "Hat öncesi: tür metninde 'Hedef madde mülga' (model okuması, 'aday').",
    'mulga_kanun': "Tarama: tür 'mülga kanuna atıf' ya da Lean sonucu kanunMulga. Hat öncesi: tür metni.",
    'mulga_fikra': 'Atıf cümlesinden hedef maddeye bağlı fıkra numarası kuralla çıkarılır; hedef madde külliyatta '
                   'yürürlükteyse numaralı fıkra "(Mülga" notuyla başlıyor mu bakılır. Madde/kanun bütünüyle mülga '
                   'ya da yoksa kategori dışıdır. Numarasız fıkralı eski metinlerde tespit edilemez.',
    'mulga_bent': 'Fıkra kuralıyla aynı; bent harfi "(x) bendi" kalıbından çıkarılır, "x)" ile başlayan bent '
                  '"(Mülga" notuyla başlıyor mu bakılır.',
    'olmayan_madde': "Tarama: tür 'hedef madde yok' ya da Lean sonucu maddeYok; mülga bulunan maddeler hariç. Hedef numara külliyattaki düz madde "
                     "numaralarında en az 3 numaralık bir boşluğun içindeyse (kısmi metin işareti) 'aday'a indirilir.",
    'olmayan_fikra_bent': 'Hedef madde yürürlükte ve fıkraları numaralıysa atıf yapılan fıkra numarası en büyük '
                          'numarayı aşıyor mu; bent harfi bent listesinde var mı.',
    'aym_iptal_hukum': 'Hedefin kaldırılış notu "(İptal: Anayasa Mahkemesinin ...)" ya da mulga_eden bir AYM kararı; '
                       'yollama taramasında durum aym_iptali.',
    'kaldirma_sonradan_iptal': 'results/aym_iptal_okuma.json (dipnot sinyalli 47 kaydın dil modeli okuması) ve '
                               'aym_iptal_denetimi.json (sinyal taraması). Sinyal yoksa "isaret_bulunmadi".',
    'eski_kanun_adi': "Aday kaydındaki atıf biçimi 'ad' (numarasız, adla atıf) ve çözülen kanun bütünüyle mülga.",
    'degisen_kurum_adi': 'Atıf cümlesinde, adı değişen ya da kapatılan kurumlar listesinden bir ad geçiyor mu. '
                         'Listenin her girdisi külliyatta bir aktarma cümlesine bağlıdır ve çalışırken doğrulanır.',
    'ad_numara_uyusmazligi': "Atıftaki 'N sayılı <ad> Kanun' adının sözcük köklerinin (ilk 5 harf, bağlaçlar "
                             "hariç) %60'tan azı N numarasının _kanunlar.json/_mulga.json adında geçiyor mu.",
    'belirsiz_ayni_kanun': "Atıf cümlesinde 'aynı Kanun' ifadesi var mı.",
    'madde_numarasi_degismis': 'Hedef madde gövdesinde "teselsül" (yeniden numaralandırma) notu var mı; madde '
                               'bulunamadıysa hedef kanunda, 300 karakter öncesinde bu numarayı anan bir teselsül '
                               'notu var mı.',
    'anlam_kaymasi': 'Hedef madde yürürlükte ve "(Yeniden düzenleme" notlu mu; model gerekçesi aynı numaranın '
                     'yeniden düzenlendiğini söylüyor mu.',
    'gecis_hukmu': 'Kaynak hüküm geçici madde mi; model gerekçesinde geçiş/kalıntı/tarihe sabitlenme ifadesi var mı.',
    'yollamali_eski_kanun': "Tarama: karar gercek_yollamali (yollama alıntısı kodla doğrulandı). Yollamasızlarda "
                            'yollama_taramasi.json durumu (okundu_atif_yok / okundu_atif_var -> isaret_bulunmadi; '
                            'aym_iptali -> tespit_edilemedi).',
    'yollama_zinciri': 'Kaldıran kanun/KHK ya da yollama hükmünün kanunu da bütünüyle mülga kümesinde mi '
                       '(küme: _mulga.json + kodla doğrulanmış kanunMulga hedefleri; _mulga.json\'daki "yürürlükten '
                       'kaldırılmış hükümleri" girdileri ve numarası yürürlükteki listede de geçen girdiler hariç).',
}

KATEGORI_KURALLARI = {
    'mulga_madde': k_mulga_madde, 'mulga_kanun': k_mulga_kanun, 'mulga_fikra': k_mulga_fikra,
    'mulga_bent': k_mulga_bent, 'olmayan_madde': k_olmayan_madde, 'olmayan_fikra_bent': k_olmayan_fikra_bent,
    'aym_iptal_hukum': k_aym_iptal_hukum, 'kaldirma_sonradan_iptal': k_kaldirma_sonradan_iptal,
    'eski_kanun_adi': k_eski_kanun_adi, 'degisen_kurum_adi': k_degisen_kurum_adi,
    'ad_numara_uyusmazligi': k_ad_numara_uyusmazligi, 'belirsiz_ayni_kanun': k_belirsiz_ayni_kanun,
    'madde_numarasi_degismis': k_madde_numarasi_degismis, 'anlam_kaymasi': k_anlam_kaymasi,
    'gecis_hukmu': k_gecis_hukmu, 'yollamali_eski_kanun': k_yollamali_eski_kanun,
    'yollama_zinciri': k_yollama_zinciri,
}


# ---------------------------------------------------------------- sekiz soru

def C(cevap, dayanak, kesinlik):
    assert kesinlik in KESINLIKLER
    return {'cevap': cevap, 'dayanak': dayanak, 'kesinlik': kesinlik}


def kaldirma_bilgisi(r, b):
    """(tarih tuple|None, açıklama, kesinlik)."""
    if r['kume'] == 'hat_oncesi':
        z = b.zaman.get(r['id'])
        if z and z.get('mulga_gun'):
            g = str(z['mulga_gun'])
            t = (int(g[:4]), int(g[4:6]), int(g[6:]))
            return t, (f"{tarih_yaz(t)} (mülga edici hükmün yürürlük günü; elle yazılmış tablo, results/zaman.json: "
                       f"{z.get('mulga_gun_kaynak')})"), 'veriden'
        if z and z.get('not'):
            return None, 'results/zaman.json: ' + z['not'], 'veriden'
        return None, 'Hat öncesi kayıtta kaldırma tarihi yapılandırılmamış.', 'bilinmiyor'
    me = mulga_eden_ayristir(r.get('mulga_eden'))
    kes = 'veriden' if r['alintilar_kodla_dogrulandi'] else 'model_okumasi'
    t = not_tarihi(r.get('alinti_mulga'))
    if me['islem'] == 'aym_iptali':
        t = t or tarih_ayir(me.get('tarih') or '')
        return t, (f"Anayasa Mahkemesi iptali (E.{me['esas']}, K.{me['karar']}); karar tarihi {tarih_yaz(t) or 'okunamadı'}"
                   '. Kararın yürürlüğe girdiği gün ayrıca doğrulanmalı.'), kes
    if me['islem'] in ('kanun', 'khk'):
        ad = 'KHK' if me['islem'] == 'khk' else 'Kanun'
        kaynak_t = 'mülgalık notu'
        if t is None and b.k.var:
            t = b.k.kabul_tarihi(me['no'], 'khk' if me['islem'] == 'khk' else None)
            kaynak_t = 'kaldıran metnin başlığındaki kabul tarihi'
        aciklama = (f"{me['no']} sayılı {ad}, {me['madde']}" + (f" ({me['not']})" if me['not'] else '')
                    + (f"; tarih {tarih_yaz(t)} ({kaynak_t}; kabul tarihidir, yürürlük tarihi farklı olabilir)"
                       if t else '; tarih okunamadı'))
        if r['alintilar_kodla_dogrulandi'] and r.get('alinti_mulga') and me['no'] not in norm(r['alinti_mulga']) \
                and me['no'] != str(r.get('alinti_mulga_kanun')):
            kes = 'model_okumasi'
            aciklama += '. Kaldıran numara alıntıda geçmiyor; mulga_eden dil modelinin yazdığı alandır.'
        return t, aciklama, kes
    if r.get('mulga_eden'):
        return t, f"Kaldıran işlem ayrıştırılamadı: '{r['mulga_eden']}'", 'model_okumasi'
    return None, 'Kaldıran işlem kaydı yok.', 'bilinmiyor'


def s1(r, b, kald):
    t_k = kald[0]
    if r['kume'] != 'hat_oncesi' and r.get('sonuc') == 'maddeYok':
        return C('Bilinmiyor: hedef madde külliyatta yok; hiç var olup olmadığı veriden çıkmıyor.',
                 'Ayrıştırılan madde listesi.', 'bilinmiyor')
    if t_k is None:
        return C('Bilinmiyor: hedefin kaldırılış tarihi okunamadı.', kald[1], 'bilinmiyor')
    if not b.k.var or r.get('kaynak_kanun') is None:
        return C('Bilinmiyor: kaynak kanun metni yok.', 'Külliyat ya da kaynak numarası yok.', 'bilinmiyor')
    kaynak = str(r['kaynak_kanun'])
    t_s = b.k.kabul_tarihi(kaynak)
    yol, metin = b.k.kanun(kaynak)
    if t_s is None or not metin:
        return C('Bilinmiyor: kaynak kanunun kabul tarihi okunamadı.', f'corpus/{kaynak}.txt başlığı.', 'bilinmiyor')
    g = maddeler(metin).get(madde_anahtari(r.get('kaynak_madde')))
    sonra = []
    if g is not None:
        for m in re.finditer(r'\((?:Ek|Değişik|Yeniden düzenleme|İlave)[^:()]{0,30}:\s*(\d{1,2}\s*/\s*\d{1,2}\s*/'
                             r'\s*\d{4})', norm(g)):
            t = tarih_ayir(m.group(1))
            if t and t >= t_k:
                sonra.append(tarih_yaz(t))
    if t_s >= t_k:
        return C('Büyük olasılıkla hayır: kaynak kanun hedef kaldırıldıktan sonra kabul edilmiş; atıf baştan kopuk '
                 'doğmuş olabilir.', f'Kaynak kabul {tarih_yaz(t_s)}, hedefin kaldırılışı {tarih_yaz(t_k)}.', 'kural')
    if sonra:
        return C('Belirsiz: kaynak maddede hedefin kaldırılmasından sonraki tarihli ek/değişiklik notu var; atıf bu '
                 'değişiklikle yazılmış olabilir.',
                 f"Kaynak kabul {tarih_yaz(t_s)}, kaldırılış {tarih_yaz(t_k)}, sonraki notlar: {', '.join(sonra)}.",
                 'kural')
    if g is None:
        return C('Büyük olasılıkla evet, ancak kaynak madde ayrıştırılamadığı için değişiklik notları okunamadı.',
                 f'Kaynak kabul {tarih_yaz(t_s)} < kaldırılış {tarih_yaz(t_k)}.', 'kural')
    return C('Büyük olasılıkla evet: kaynak kanun hedef kaldırılmadan önce kabul edilmiş ve kaynak maddede '
             'kaldırmadan sonraki tarihli ek/değişiklik notu yok.',
             f'Kaynak kabul {tarih_yaz(t_s)} < kaldırılış {tarih_yaz(t_k)}. Notlar kabul tarihi gösterir; atfın ilk '
             'yazıldığı metin okunmadı.', 'kural')


def s3(r, b, kat):
    k = kat['kaldirma_sonradan_iptal']
    if k['durum'] == 'aday':
        return C('Belirsiz ya da olası: işaret var.', k['dayanak'], k['kesinlik'])
    if k['durum'] == 'yok':
        return C('Hayır (okuma sonucu).', k['dayanak'], k['kesinlik'])
    if k['durum'] == 'isaret_bulunmadi':
        return C('İşaret bulunmadı; iptal yokluğu kanıtlanmadı.', k['dayanak'], 'kural')
    return C('Bilinmiyor.', k['dayanak'], 'bilinmiyor')


def s4(r, b, kat):
    if kat['aym_iptal_hukum']['durum'] in ('var', 'aday') or kat['kaldirma_sonradan_iptal']['durum'] == 'aday':
        for metin, ad in ((norm(r.get('alinti_mulga') or ''), 'mülgalık notu'),
                          (' '.join(x for x in (r.get('belirsiz_nedeni'), r.get('model_gerekcesi')) if x),
                           'kayıt gerekçesi (dil modeli)')):
            m = re.search(r'[^.;(]{0,80}\d{1,2}/\d{1,2}/\d{4}[^.;]{0,40}yürürlüğe gir\w*|yürürlüğe gir\w*[^.;]{0,60}'
                          r'\d{1,2}/\d{1,2}/\d{4}', metin)
            if m:
                return C('Metinde yürürlük ifadesi var: "' + m.group(0).strip() + '". İnsan doğrulaması gerekir.',
                         ad, 'model_okumasi')
        return C('Bilinmiyor: iptal kararının yürürlük tarihi veride yok (dipnot ve karar metni okunmadı).',
                 'Projenin AYM denetimi karar metnini okumaz.', 'bilinmiyor')
    return C('Uygulanmaz: bu kayıtta iptal işareti yok.', 'Soru 3 ve AYM iptali kategorisi.', 'kural')


def insan_yollama_buldu(insan):
    """İnsan incelemesinin son durumu "Yollama bulundu" mu? Yapay zekâ incelemesi ve görüş ayrılığı sayılmaz."""
    return bool(insan) and insan.get('son_durum') == 'Yollama bulundu' and not insan.get('gorus_ayriligi')


def s5(r, b, kat, insan=None):
    k = kat['yollamali_eski_kanun']
    yt = r.get('yollama_taramasi') or {}
    if k['durum'] not in ('var', 'aday') and insan_yollama_buldu(insan):
        return C('Var: hukukçu incelemesi yollama hükmü buldu; otomatik taramada tespit edilememişti.',
                 'inceleme/kayitlar.jsonl; hüküm ve kaynak inceleme gerekçesindedir. Tarama: ' + k['dayanak'],
                 'insan_incelemesi')
    if k['durum'] == 'var':
        return C(f"Var: {r['yollama']['hukum']} (yollama hükmü tespit edildi).", k['dayanak'], 'veriden')
    if k['durum'] == 'aday':
        return C('Olası: model okuması yollama gösteriyor.', k['dayanak'], 'model_okumasi')
    if yt.get('durum') == 'okundu_atif_yok':
        return C('Yollama hükmü tespit edilemedi: kaldıran metin okundu, okunan metinde atıf cümlesi yok. Bu, '
                 'yollama hükmünün bulunmadığının kanıtı değildir.', k['dayanak'], 'kural')
    if yt.get('durum') == 'okundu_atif_var':
        return C('Yollama hükmü tespit edilemedi: okunan metinde atıf cümlesi bulundu ama bu atfı karşılamadığı '
                 'okundu.', k['dayanak'], 'model_okumasi')
    if yt.get('durum') == 'aym_iptali':
        return C('Yollama hükmü tespit edilemedi: hedef AYM iptaliyle düştü, okunacak kaldıran metin yok.',
                 k['dayanak'], 'bilinmiyor')
    if r['kume'] == 'hat_oncesi':
        return C('Yollama hükmü tespit edilemedi (dil modeli okuması): ' + (r.get('yollama_metni') or ''),
                 'results/bulgular.json yollama alanı.', 'model_okumasi')
    return C('Yollama hükmü tespit edilemedi; sistematik tarama yapılmadı.', k['dayanak'], 'bilinmiyor')


KARSILIK_YOK = re.compile(r'karşılı\w*[^.]{0,80}(?:tespit edilemedi|anlaşılmı\w*|gösterilmedi|belirlenemedi|'
                          r'bulunamadı|yönlendirmez)|(?:tespit edilemedi|anlaşılmıyor|gösterilmedi)[^.]{0,40}karşılı',
                          re.I)


def s6(r, b, kat):
    metin = ' '.join(x for x in (r.get('model_gerekcesi'), r.get('yollama_metni')) if x)
    if KARSILIK_YOK.search(metin):
        return C('Hayır: karşılık hüküm belirlenemedi (yollama varsa yalnız kanun düzeyinde).',
                 'Model gerekçesi: "' + KARSILIK_YOK.search(metin).group(0)[:160] + '"', 'model_okumasi')
    m = re.search(r'karşılı\w*[^.]{0,60}(?:m\.\s*\d+|\d+\s*(?:inci|ıncı|nci|ncı|üncü|uncu)\s+madde)', metin, re.I)
    if m:
        return C('Olası: model okuması bir karşılık madde anıyor; insan doğrulaması gerekir.',
                 'Model gerekçesi: "' + m.group(0)[:160] + '"', 'model_okumasi')
    return C('Bilinmiyor: karşılık hüküm araştırılmadı.', 'Veride karşılık hüküm alanı yok.', 'bilinmiyor')


def s7(r, b, kat):
    k = kat['gecis_hukmu']
    if k['durum'] == 'aday':
        return C('Olası: tarihsel/geçiş niteliği işareti var.', k['dayanak'], k['kesinlik'])
    if k['durum'] == 'isaret_bulunmadi':
        return C('İşaret yok.', k['dayanak'], 'kural')
    return C('Bilinmiyor.', k['dayanak'], 'bilinmiyor')


def s8(oncelik):
    harita = {'Kritik': 'yüksek', 'Yüksek': 'yüksek', 'Orta': 'orta', 'Düşük': 'düşük',
              'Tarihsel/geçiş hükmü': 'düşük olabilir (uygulama alanı daralmış olabilir)',
              'Belirsiz': 'bilinmiyor', 'Yanlış pozitif': 'yok (insan incelemesi yanlış pozitif dedi)'}
    return C(harita[oncelik['duzey']], 'Öncelik kuralı: ' + oncelik['kural'], 'kural')


# ---------------------------------------------------------------- öncelik

ONCELIK_KURALLARI = [
    ('O0', 'Yanlış pozitif', 'İnsan incelemesinin son durumu "Yanlış pozitif" ve görüş ayrılığı yok.'),
    ('O1', 'Belirsiz', 'Projenin kararı belirsiz ya da kaldırmanın sonradan iptali kategorisi aday.'),
    ('O2', 'Tarihsel/geçiş hükmü', 'Geçiş hükmü kategorisi aday (kaynak geçici madde ya da gerekçede geçiş niteliği).'),
    ('O7', 'Düşük', 'Yollama taramada tespit edilemedi; insan incelemesinin son durumu "Yollama bulundu" ve görüş '
                    'ayrılığı yok (O3 ve O4\'ten önce uygulanır).'),
    ('O3', 'Kritik', 'Yollama tespit edilemedi; atıf cümlesi kodla doğrulandı; atıf cümlesinde (kanun adları dışında) '
                     'suç/ceza/yaptırım sözcüğü geçiyor ya da hedef bir ceza hukuku çekirdek kanunu.'),
    ('O4', 'Yüksek', 'Yollama tespit edilemedi (O3 dışında).'),
    ('O5', 'Orta', 'Yollama var; ama karşılık hüküm belirlenemedi ya da yollama zinciri adayı var.'),
    ('O6', 'Düşük', 'Yollama var ve O5 koşulları yok.'),
]


def _yollamasiz(r):
    if r['kume'] == 'tarama_kabul':
        return r['karar'] == 'gercek_yollamasiz'
    if r['kume'] == 'hat_oncesi':
        return 'yollama yok' in _hat_tur(r) or (r.get('yollama_metni') or '').lower().startswith('yollama yok') \
            or ('(yollama' not in _hat_tur(r) and 'bulunamadı' in (r.get('yollama_metni') or '').lower())
    return False


def oncelik_belirle(r, kat, insan):
    gerekce, sinir = [], []
    sinir.append('Bu derecelendirme hukuki kesinlik değildir; inceleme sırasını belirlemek içindir.')
    if not r['alintilar_kodla_dogrulandi']:
        sinir.append('Atıf ve mülgalık alıntıları kodla doğrulanmadı (dil modeli okuması).')
    if r.get('teorem_yok_nedeni'):
        sinir.append('Teoremsiz kayıt: ' + r['teorem_yok_nedeni'] + '.')
    if r['kume'] == 'hat_oncesi':
        sinir.append('Hat öncesi kayıtta özgün atıf cümlesi tutulmamış; Kritik düzeyi uygulanamaz.')
    if insan and insan.get('son_durum') == 'Yanlış pozitif' and not insan.get('gorus_ayriligi'):
        return {'duzey': 'Yanlış pozitif', 'kural': 'O0', 'gerekce': [ONCELIK_KURALLARI[0][2]], 'sinirlilik': sinir}
    if r['karar'] == 'belirsiz' or kat['kaldirma_sonradan_iptal']['durum'] == 'aday':
        g = []
        if r['karar'] == 'belirsiz':
            g.append('Projenin kararı belirsiz: ' + (r.get('belirsiz_nedeni') or r.get('model_gerekcesi') or '')[:300])
        if kat['kaldirma_sonradan_iptal']['durum'] == 'aday':
            g.append('Kaldırmanın sonradan iptali olası: ' + kat['kaldirma_sonradan_iptal']['dayanak'][:300])
        return {'duzey': 'Belirsiz', 'kural': 'O1', 'gerekce': g, 'sinirlilik': sinir}
    if kat['gecis_hukmu']['durum'] == 'aday':
        return {'duzey': 'Tarihsel/geçiş hükmü', 'kural': 'O2', 'gerekce': [kat['gecis_hukmu']['dayanak']],
                'sinirlilik': sinir}
    if _yollamasiz(r) and insan_yollama_buldu(insan):
        return {'duzey': 'Düşük', 'kural': 'O7',
                'gerekce': ['Taramada yollama hükmü tespit edilememişti; hukukçu incelemesi yollama hükmü buldu.'],
                'sinirlilik': sinir}
    if _yollamasiz(r):
        yaptirim = []
        if r['alintilar_kodla_dogrulandi'] and r.get('alinti_atif'):
            temiz = KURUM_ADINDA_CEZA.sub(' ', KANUN_ADINDA_CEZA.sub(' ', SAYILI_KANUN_ADI.sub(' ', norm(r['alinti_atif']))))
            yaptirim = sorted({m.group(0).lower() for m in YAPTIRIM.finditer(temiz)})
        ceza_hedef = str(r.get('hedef_kanun')) in CEZA_KANUNLARI
        if r['alintilar_kodla_dogrulandi'] and (yaptirim or ceza_hedef):
            g = ['Yollama hükmü tespit edilemedi.']
            if yaptirim:
                g.append('Atıf cümlesinde yaptırım sözcükleri: ' + ', '.join(yaptirim) + '.')
            if ceza_hedef:
                g.append(f"Hedef ceza hukuku çekirdek kanunu ({r['hedef_kanun']}).")
            g.append('Suç ve cezada kanunilik ilkesi bakımından kopuk atıf belirsizliği ağırlaşabilir.')
            return {'duzey': 'Kritik', 'kural': 'O3', 'gerekce': g, 'sinirlilik': sinir}
        return {'duzey': 'Yüksek', 'kural': 'O4', 'gerekce': ['Yollama hükmü tespit edilemedi.'], 'sinirlilik': sinir}
    g = ['Yollama hükmü var.']
    orta = False
    if KARSILIK_YOK.search(' '.join(x for x in (r.get('model_gerekcesi'), r.get('yollama_metni')) if x)):
        g.append('Model gerekçesine göre karşılık hüküm belirlenemedi.')
        orta = True
    if kat['yollama_zinciri']['durum'] == 'aday':
        g.append('Yollama zinciri adayı: ' + kat['yollama_zinciri']['dayanak'])
        orta = True
    if orta:
        return {'duzey': 'Orta', 'kural': 'O5', 'gerekce': g, 'sinirlilik': sinir}
    return {'duzey': 'Düşük', 'kural': 'O6', 'gerekce': g, 'sinirlilik': sinir}


# ---------------------------------------------------------------- insan inceleme kayıtları
# Okuma ve son durum kuralları tek yerde: scripts/inceleme.py.
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
from inceleme import kayitlari_oku as inceleme_kayitlari, son_durumlar  # noqa: E402


# ---------------------------------------------------------------- ana akış

def kaydi_denetle(r, b):
    kat = {kod: KATEGORI_KURALLARI[kod](r, b) for kod, _ in KATEGORILER}
    insan = b.insan.get(r['kimlik'])
    onc = oncelik_belirle(r, kat, insan)
    kald = kaldirma_bilgisi(r, b)
    sor = {
        's1_atif_tarihinde_hedef': s1(r, b, kald),
        's2_kaldirma': C(kald[1], 'mulga_eden ve alinti_mulga alanları' if r['kume'] != 'hat_oncesi'
                         else 'results/zaman.json', kald[2]),
        's3_kaldirma_iptali': s3(r, b, kat),
        's4_iptal_yururluk': s4(r, b, kat),
        's5_yollama': s5(r, b, kat, insan),
        's6_karsilik_hukum': s6(r, b, kat),
        's7_tarihsel_gecis': s7(r, b, kat),
        's8_uygulama_belirsizligi': s8(onc),
    }
    hedef = {'kanun': r['hedef_kanun'], 'madde': r['hedef_madde'], 'tur': r.get('hedef_tur') or 'kanun'}
    out = {
        'kimlik': r['kimlik'], 'kume': r['kume'],
        'kaynak_kayit': {'dosya': r['kaynak_dosya'], 'anahtar': r['kaynak_anahtar']},
        'proje_karari': r['karar'], 'tur': r['tur'], 'lean_sonucu': r.get('sonuc'),
        'kaynak': {'kanun': r['kaynak_kanun'], 'madde': r['kaynak_madde']}, 'hedef': hedef,
        'atif_cumlesi': r.get('alinti_atif'), 'mulgalik_notu': r.get('alinti_mulga'),
        'alintilar_kodla_dogrulandi': r['alintilar_kodla_dogrulandi'],
        'mulga_eden': r.get('mulga_eden'), 'mulga_eden_ayristirma': mulga_eden_ayristir(r.get('mulga_eden')),
        'yollama': r.get('yollama') or r.get('yollama_metni'),
        'model_gerekcesi': {'metin': r.get('model_gerekcesi'), 'kaynak': 'dil modeli okuması (insan doğrulaması değil)'},
        'kategoriler': kat, 'sorular': sor, 'oncelik': onc,
        'insan_dogrulama': insan or {'son_durum': 'İncelenmedi', 'gorus_ayriligi': False, 'insan_kararlari': {},
                                     'insan_inceleme_sayisi': 0, 'yz_son_durum': None, 'yz_inceleme_sayisi': 0},
    }
    if r['kume'] == 'hat_oncesi':
        out['atif_ciftleri'] = r['atif_ciftleri']
        out['atif_yapan'] = r['atif_yapan']
        out['atif_yapilan'] = r['atif_yapilan']
        out['proje_onceligi_hat_oncesi'] = r.get('proje_onceligi')
    return out


def ozet_say(kayitlar):
    from collections import Counter
    kat = {}
    for kod, ad in KATEGORILER:
        c = Counter(k['kategoriler'][kod]['durum'] for k in kayitlar)
        kat[kod] = {'ad': ad, **{d: c.get(d, 0) for d in DURUMLAR},
                    'tespit_edilen': c.get('var', 0) + c.get('aday', 0)}
    onc = Counter(k['oncelik']['duzey'] for k in kayitlar)
    kume = Counter(k['kume'] for k in kayitlar)
    insan = Counter(k['insan_dogrulama']['son_durum'] for k in kayitlar)
    return {'kayit': len(kayitlar), 'kume': dict(kume), 'kategori': kat,
            'oncelik': {o: onc.get(o, 0) for o in ONCELIKLER},
            'oncelik_kumeye_gore': {kume_ad: {o: sum(1 for k in kayitlar if k['kume'] == kume_ad
                                                     and k['oncelik']['duzey'] == o) for o in ONCELIKLER}
                                    for kume_ad in sorted(kume)},
            'insan_durumu': dict(insan),
            'yollamasiz_tarama': sum(1 for k in kayitlar if k['proje_karari'] == 'gercek_yollamasiz')}


def commit_karmasi(root):
    try:
        return subprocess.run(['git', '-C', root, 'rev-parse', 'HEAD'], capture_output=True, text=True,
                              timeout=10).stdout.strip() or None
    except (OSError, subprocess.SubprocessError):
        return None


def denetle(root=ROOT, kulliyat=None, inceleme_yolu=None):
    kayitlar = kayitlari_topla(root)
    k = kulliyat or Kulliyat(os.path.join(root, 'corpus'))
    rp = os.path.join(root, 'results')

    def opsiyonel(ad):
        p = os.path.join(rp, ad)
        return json.load(open(p, encoding='utf-8')) if os.path.exists(p) else None

    mulga_liste, adlar, yururlukte = [], {}, set()
    for ad in ('_kanunlar.json', '_mulga.json'):
        p = os.path.join(k.kok, ad) if k.metinler is None else None
        if p and os.path.exists(p):
            liste = json.load(open(p, encoding='utf-8'))
            if ad == '_mulga.json':
                mulga_liste = liste
            else:
                yururlukte = {str(x['no']) for x in liste}
            for x in liste:
                adlar.setdefault(str(x['no']), MULGA_HUKUMLER_EKI.sub('', x['ad']).strip())
    ins = son_durumlar(inceleme_kayitlari(inceleme_yolu or os.path.join(root, 'inceleme', 'kayitlar.jsonl')))
    b = Baglam(kayitlar, k, aym_denetim=opsiyonel('aym_iptal_denetimi.json'),
               aym_okuma=opsiyonel('aym_iptal_okuma.json'), zaman=opsiyonel('zaman.json'),
               mulga_liste=mulga_liste, kanun_adlari=adlar, insan=ins, yururlukteki_nolar=yururlukte)
    sonuc = [kaydi_denetle(r, b) for r in kayitlar]
    girdiler = ['results/dogrulanan.json', 'results/bulgular.json', 'results/yollama_taramasi.json',
                'results/yollama_notlari.json', 'results/aym_iptal_denetimi.json', 'results/aym_iptal_okuma.json',
                'results/zaman.json', 'results/adaylar_tum.json', 'results/adaylar_v2.json', 'results/adaylar_v3.json']
    return {
        'aciklama': ('Bulgu denetimi: her kayıt için 17 kategori, 8 soru ve gerekçeli inceleme önceliği. Kategoriler '
                     'kural tabanlıdır; "aday" sonuçlar insan doğrulaması gerektirir. Öncelik hukuki kesinlik değildir. '
                     'Dil modeli okuması insan doğrulaması sayılmaz; insan doğrulama durumu inceleme/kayitlar.jsonl '
                     'dosyasından gelir. Yöntem: METHODOLOGY.md; sınırlılıklar: LIMITATIONS.md.'),
        'uretim': {'betik': 'scripts/denetim_motoru.py', 'commit': commit_karmasi(root),
                   'kulliyat_var': k.var,
                   'girdi_sha256': {g: sha256(os.path.join(root, g)) for g in girdiler
                                    if os.path.exists(os.path.join(root, g))}},
        'durum_sozlugu': {
            'var': 'proje verisinden (kodla doğrulanmış alan) doğrudan çıkıyor',
            'aday': 'kural ya da dil modeli okumasıyla işaret var; insan doğrulaması gerekir',
            'yok': 'yöntem uygulanabildi ve kayıt kategori dışında',
            'isaret_bulunmadi': 'yöntem uygulandı, işaret çıkmadı; yokluk kanıtlanmadı',
            'tespit_edilemedi': 'veri yetersiz; yöntem uygulanamadı'},
        'kesinlik_sozlugu': {'veriden': 'projenin kodla doğruladığı alan ya da elle yazılmış, kaynaklı tablo',
                             'kural': 'bu betikteki kural tabanlı çıkarım',
                             'model_okumasi': 'dil modeli okuması (ajan kararı ya da gerekçesi)',
                             'insan_incelemesi': 'hukukçu incelemesi (inceleme/kayitlar.jsonl, rol=insan)',
                             'bilinmiyor': 'veri yok'},
        'kategori_tanimlari': {kod: {'ad': ad, 'yontem': YONTEMLER[kod]} for kod, ad in KATEGORILER},
        'sorular': dict(SORULAR),
        'oncelik_kurallari': [{'kod': k_, 'duzey': d, 'kosul': c} for k_, d, c in ONCELIK_KURALLARI],
        'kurum_listesi': {'kullanilan': [g['ad'] for g in b.kurumlar], 'dogrulanamayan': b.kurum_dogrulanamayan},
        'ozet': ozet_say(sonuc),
        'kayitlar': sonuc,
    }


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--cikti', default=VARSAYILAN_CIKTI)
    a = ap.parse_args(argv)
    out = denetle()
    os.makedirs(os.path.dirname(os.path.abspath(a.cikti)), exist_ok=True)
    with open(a.cikti, 'w', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
        f.write('\n')
    oz = out['ozet']
    print('kayıt', oz['kayit'], oz['kume'])
    print(f"{'kategori':28} {'var':>4} {'aday':>4} {'yok':>4} {'işaret_yok':>10} {'tespit_edilemedi':>16}")
    for kod, s in oz['kategori'].items():
        print(f"{kod:28} {s['var']:>4} {s['aday']:>4} {s['yok']:>4} {s['isaret_bulunmadi']:>10} "
              f"{s['tespit_edilemedi']:>16}")
    print('öncelik', oz['oncelik'])
    print('insan durumu', oz['insan_durumu'])
    print('kurum listesi', out['kurum_listesi'])
    print('yazıldı', os.path.relpath(a.cikti, ROOT))


if __name__ == '__main__':
    main()
