#!/usr/bin/env python3
"""AYM iptali denetimi: "(Mülga: ...)" notlu hedef maddelerin kaldırılmasının Anayasa Mahkemesince iptal edilip edilmediğini arar.

Neden: külliyatta bir madde "(Mülga: ...)" notuyla durur; ama kaldıran hüküm AYM tarafından iptal edilmişse bu
yalnız dipnotta görünür ("... yürürlükten kaldırılması iptal edilmiştir"). Tarama dipnotu okumaz. Bu betik, kabul
edilmiş bulguları (results/dogrulanan.json `kabul`) ve hat öncesi 29 bulguyu (results/bulgular.json) bu dipnotlara
karşı sınar. Karar vermez; kanıt toplar ve işaretler.

Sinyaller (kayıt başına):
  A : hedef dosyada "kaldırılması(nın) iptal" dipnotu var (cümle ve AYM künyesi çıkarılır)
  B : hedef dosyada, "iptal edilm" ifadesinin 300 karakter çevresinde kaldıran kanun/KHK numarası geçiyor
  C : kaldıran metinde "iptal edilm" ifadesinin 300 karakter çevresinde hedef kanun numarası geçiyor
  A_madde: A dipnotları hedef maddeyi açıkça anıyor ('acik'), yalnız "bu madde/bent/fıkra" diyor ('genel') ya da
           hiçbiri ('yok'; A yoksa da 'yok').
Dipnotlar listesi her kanıt için {sinyal, dosya, kunye, metin} verir: A için dipnot cümlesi, B/C için eşleşen 300
karakterlik pencere.

Regresyon: reddedilen 116, 247, 262 ve 581 numaralı kayıtların hedefleri aday listelerinden alınıp aynı sınamadan
geçirilir (581 işaretlenmelidir).

Çalıştırma: python3 scripts/aym_iptal_denetimi.py   (ağ yok, külliyata yazmaz, belirlenimci)
Çıktı: results/aym_iptal_denetimi.json
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
R = os.path.join(ROOT, 'results')
CORPUS = os.path.join(ROOT, 'corpus')
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
from yollama_tarama import kaldiran_numaralari  # noqa: E402

REGRESYON = (116, 247, 262, 581)
ADAY_DOSYALARI = ('adaylar_tum', 'adaylar_v2', 'adaylar_v3')
PENCERE = 300
IPTAL = re.compile(r'kaldırılması(?:nın)?\s+iptal')
KUNYE = re.compile(r'\bE\s*\.?\s*:?\s*(\d{4}/\d+)\s*[,;]?\s*K\s*\.?\s*:?\s*(\d{4}/\d+)')
GENEL = re.compile(r'\bbu\s+(?:madde|bent|fıkra|cümle|ibare|söz|kısım|hüküm)\w*', re.I)
_metin = {}


def boslukla(s):
    return re.sub(r'\s+', ' ', s or '').strip()


def oku(yol):
    """Dosyayı boşlukları tek boşluğa indirerek okur; yoksa None."""
    if yol not in _metin:
        try:
            with open(yol, encoding='utf-8', errors='ignore') as f:
                _metin[yol] = boslukla(f.read())
        except OSError:
            _metin[yol] = None
    return _metin[yol]


def hedef_yolu(no, tur=None):
    if tur == 'khk':
        return os.path.join(CORPUS, 'khk', f'{no}.txt')
    y = os.path.join(CORPUS, f'{no}.txt')
    if os.path.exists(y):
        return y
    return os.path.join(CORPUS, 'mulga', f'{no}.txt')


def goreli(yol):
    return os.path.relpath(yol, ROOT)


def dipnotlar(t, dosya):
    """Metindeki 'kaldırılması iptal' dipnotları: [{dosya, kunye, metin}]; aynı metin bir kez."""
    out, gorulen = [], set()
    for m in IPTAL.finditer(t):
        bas = max(t.rfind('. ', 0, m.start()) + 2, m.start() - 700, 0)
        isaretler = list(re.finditer(r'\[\d+\]', t[bas:m.start()]))
        if isaretler:
            bas += isaretler[-1].end()
        son = t.find('.', m.end())
        son = len(t) if son < 0 else son + 1
        cumle = t[bas:son].strip()
        k = KUNYE.search(cumle)
        if not k:  # künye cümlenin dışında kalmışsa 300 karakter öncesine bak
            onceki = list(KUNYE.finditer(t[max(0, bas - 300):bas]))
            k = onceki[-1] if onceki else None
        kunye = f'E.{k.group(1)}, K.{k.group(2)}' if k else ''
        if (cumle, kunye) in gorulen:
            continue
        gorulen.add((cumle, kunye))
        out.append({'sinyal': 'A', 'dosya': dosya, 'kunye': kunye, 'metin': cumle})
    return out


def madde_aniliyor(cumle, madde):
    n = re.escape(str(madde))
    return bool(re.search(r'(?<![\d/])' + n + r'(?![\d])(?:\s*(?:\.|\'?(?:inci|ıncı|nci|ncı|uncu|üncü|ncu|ncü)))?\s*madde', cumle, re.I)
                or re.search(r'\bmadde\s+' + n + r'(?![\d])', cumle, re.I)
                or re.search(r'\bm\.\s*' + n + r'(?![\d])', cumle, re.I))


def tam_sozcuk(t, no):
    return re.search(r'(?<![\d/])' + re.escape(str(no)) + r'(?![\d])', t) is not None


def iptal_pencereleri(t, no):
    """'iptal edilm' çevresinde (300 karakter) no'nun tam sözcük olarak geçtiği pencereler (üst üste binenler atlanır)."""
    out, son = [], -1
    for m in re.finditer(r'iptal edilm', t):
        if m.start() < son:
            continue
        b, e = max(0, m.start() - PENCERE), m.end() + PENCERE
        if tam_sozcuk(t[b:e], no):
            out.append(t[b:e])
            son = e
    return out


def kaldiran_yollari(no):
    return [os.path.join(CORPUS, f'{no}.txt'), os.path.join(CORPUS, 'khk', f'{no}.txt'),
            os.path.join(CORPUS, 'kaldiran', f'{no}.txt')]


def sinirla(r):
    """r: kume, id, kaynak_*, hedef_kanun, hedef_madde, mulga_eden, hedef_tur -> sinyalli kayıt (sinyalsizse de döner)."""
    sinyaller, notlar, a_madde = [], [], 'yok'
    t = oku(hedef_yolu(r['hedef_kanun'], r.get('hedef_tur')))
    yol = hedef_yolu(r['hedef_kanun'], r.get('hedef_tur'))
    if t:
        notlar = dipnotlar(t, goreli(yol))
        if notlar:
            sinyaller.append('A')
            maddeler = r['hedef_madde'] if isinstance(r['hedef_madde'], list) else [r['hedef_madde']]
            maddeler = [m for m in maddeler if m not in ('', None)]
            if any(madde_aniliyor(n['metin'], m) for n in notlar for m in maddeler):
                a_madde = 'acik'
            elif any(GENEL.search(n['metin']) for n in notlar):
                a_madde = 'genel'
            else:
                a_madde = 'yok'
    numaralar = [n for _, n in kaldiran_numaralari(r['mulga_eden'])]
    kanit_b, kanit_c, gorulen = [], [], set()
    if t:
        for n in numaralar:
            for w in iptal_pencereleri(t, n):
                if w not in gorulen:
                    gorulen.add(w)
                    kanit_b.append({'sinyal': 'B', 'dosya': goreli(yol), 'kunye': '', 'metin': w})
    for n in numaralar:
        for y in kaldiran_yollari(n):
            x = oku(y)
            for w in (iptal_pencereleri(x, r['hedef_kanun']) if x else []):
                if w not in gorulen:
                    gorulen.add(w)
                    kanit_c.append({'sinyal': 'C', 'dosya': goreli(y), 'kunye': '', 'metin': w})
    if kanit_b:
        sinyaller.append('B')
    if kanit_c:
        sinyaller.append('C')
    notlar = notlar + kanit_b + kanit_c
    return {'kume': r['kume'], 'id': r['id'], 'kaynak_kanun': r['kaynak_kanun'], 'kaynak_madde': r['kaynak_madde'],
            'hedef_kanun': r['hedef_kanun'], 'hedef_madde': r['hedef_madde'], 'mulga_eden': r['mulga_eden'],
            'sinyaller': sinyaller, 'A_madde': a_madde, 'dipnotlar': notlar}


def ilk_sayi(s):
    m = re.search(r'\d+', s or '')
    return m.group(0) if m else ''


def hat_oncesi_kayit(b):
    """results/bulgular.json kaydı -> sınama girdisi (hedef: atif_yapilan; kaldıran: tespit)."""
    yapan, yapilan = b.get('atif_yapan', ''), b.get('atif_yapilan', '')
    mm = re.search(r'\bm\.\s*(\d+(?:/[A-Z])?)', yapilan)
    my = re.search(r'\bm\.\s*(\d+(?:/[A-Z])?)', yapan)
    kald = '; '.join(f'{"KHK " if t == "khk" else ""}{n}' + '/1' for t, n in kaldiran_numaralari(b.get('tespit', '')))
    return {'kume': 'hat_oncesi', 'id': b['no'], 'kaynak_kanun': ilk_sayi(yapan), 'kaynak_madde': my.group(1) if my else '',
            'hedef_kanun': ilk_sayi(yapilan), 'hedef_madde': mm.group(1) if mm else '', 'mulga_eden': kald}


def cikti_mulga_eden(kimlik):
    """results/dogrulama/cikti_*.json içindeki aynı id'li kaydın mulga_eden alanı (yoksa '')."""
    for yol in sorted(glob.glob(os.path.join(R, 'dogrulama', 'cikti_*.json'))):
        with open(yol, encoding='utf-8') as f:
            for k in json.load(f):
                if isinstance(k, dict) and k.get('id') == kimlik and k.get('mulga_eden'):
                    return k['mulga_eden']
    return ''


def hat_cozulemedi(b):
    """Hedef kanun 'NNN sayılı' ile ya da sayıyla çözülemiyorsa (örn. 'CMK m. 250') True."""
    y = b.get('atif_yapilan', '')
    m = re.search(r'\d+', y)
    return m is None or y[:m.start()].rstrip().endswith('m.') or not os.path.exists(hedef_yolu(m.group(0)))


def aday_bul(kimlik):
    for ad in ADAY_DOSYALARI:
        with open(os.path.join(R, ad + '.json'), encoding='utf-8') as f:
            for a in json.load(f)['aday']:
                if a.get('id') == kimlik:
                    return a
    return None


def main():
    with open(os.path.join(R, 'dogrulanan.json'), encoding='utf-8') as f:
        d = json.load(f)
    with open(os.path.join(R, 'bulgular.json'), encoding='utf-8') as f:
        hat = json.load(f)
    girdiler = [{'kume': 'tarama', 'id': k['id'], 'kaynak_kanun': k['kaynak_kanun'], 'kaynak_madde': k['kaynak_madde'],
                 'hedef_kanun': k['hedef_kanun'], 'hedef_madde': k['hedef_madde'], 'mulga_eden': k.get('mulga_eden') or '',
                 'hedef_tur': 'khk' if k.get('tur') == 'khk' else None} for k in d['kabul']]
    kabul_sonuc = [sinirla(g) for g in girdiler]
    cozulemeyen = [{'no': b['no'], 'atif_yapilan': b.get('atif_yapilan', '')} for b in hat if hat_cozulemedi(b)]
    hat_sonuc = [sinirla(hat_oncesi_kayit(b)) for b in hat if not hat_cozulemedi(b)]

    reg = []
    for kimlik in REGRESYON:
        a = aday_bul(kimlik)
        if a is None:
            raise SystemExit(f'regresyon kimliği {kimlik} aday listelerinde yok')
        s = sinirla({'kume': 'regresyon', 'id': kimlik, 'kaynak_kanun': a['kaynak_kanun'], 'kaynak_madde': a['kaynak_madde'],
                     'hedef_kanun': a['hedef_kanun'], 'hedef_madde': a['hedef_madde'],
                     'mulga_eden': cikti_mulga_eden(kimlik)})
        reg.append({'id': kimlik, 'karar': 'belirsiz', 'isaretli': bool(s['sinyaller']), 'sinyaller': s['sinyaller']})

    kayitlar = sorted((s for s in kabul_sonuc + hat_sonuc if s['sinyaller']), key=lambda s: (s['kume'], s['id']))
    isaretli = [s for s in kabul_sonuc if s['sinyaller']]

    dosyalar = []
    for yol in sorted(glob.glob(os.path.join(CORPUS, '*.txt')) + glob.glob(os.path.join(CORPUS, 'mulga', '*.txt'))
                      + glob.glob(os.path.join(CORPUS, 'khk', '*.txt'))):
        t = oku(yol)
        dn = dipnotlar(t, goreli(yol)) if t else []
        if dn:
            dosyalar.append({'dosya': goreli(yol), 'adet': len(dn), 'kunyeler': sorted({n['kunye'] for n in dn if n['kunye']})})
        _metin.pop(yol, None)

    cikti = {
        'aciklama': 'Hedef maddesi (Mülga: ...) notlu kabul edilmiş bulguların ve hat öncesi bulguların, kaldırılmanın '
                    'AYM iptali dipnotuyla çelişip çelişmediği taraması. Sinyaller A (dipnot), B (hedefte iptal+kaldıran '
                    'numarası), C (kaldıran metinde iptal+hedef numarası). Karar vermez; işaretli kayıtlar elle okunur.',
        'ozet': {'kabul': len(kabul_sonuc), 'isaretli': len(isaretli),
                 'sinyal': {x: sum(1 for s in kabul_sonuc if x in s['sinyaller']) for x in 'ABC'},
                 'hat_oncesi': len(hat), 'hat_oncesi_isaretli': sum(1 for s in hat_sonuc if s['sinyaller']),
                 'dipnotlu_dosya': len(dosyalar),
                 'kararlar': sorted({k for x in dosyalar for k in x['kunyeler']})},
        'kayitlar': kayitlar,
        'regresyon': reg,
        'hat_oncesi_cozulemeyen': cozulemeyen,
        'dipnotlu_dosyalar': dosyalar,
    }
    with open(os.path.join(R, 'aym_iptal_denetimi.json'), 'w', encoding='utf-8') as f:
        json.dump(cikti, f, ensure_ascii=False, indent=1)
        f.write('\n')
    o = cikti['ozet']
    print(f"kabul {o['kabul']}, işaretli {o['isaretli']} (A {o['sinyal']['A']}, B {o['sinyal']['B']}, C {o['sinyal']['C']}), "
          f"hat öncesi işaretli {o['hat_oncesi_isaretli']}/{o['hat_oncesi']}, dipnotlu dosya {o['dipnotlu_dosya']}, "
          f"regresyon işaretli {[r['id'] for r in reg if r['isaretli']]}")


if __name__ == '__main__':
    main()
