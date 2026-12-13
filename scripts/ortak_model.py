"""Ortak veri modeli ve normalleştirme.

Bu modül veri okumaz ya da yazmaz; yalnız kimlik ayrıştırma ve eşleştirme anahtarları üretir. Birleşik veri ve yönetmelik
atıf betikleri (`birlesik_veri.py`, `yonetmelik_atif.py`) aynı kuralları buradan alır.

Mevzuat kimliği: (tür, numara, tertip)
  * tür: anayasa | kanun | khk | cbk | tuzuk | yonetmelik | diger
  * 2709 sayılı metin her zaman `anayasa` türüdür (`K-2709-5` gibi gösterimler de kanun sayılmaz).
  * KHK ayrı türdür: 644 sayılı Kanun ile 644 sayılı KHK farklı kimliktir.
  * Aynı numaralı farklı kanunlar tertiple ayrılır (657 tertip 3 Harita Kanunu, 657 tertip 5 DMK).

Hüküm yolu: (madde türü, numara, harf eki, fıkra, bent)
  * madde türü: madde | ek | gecici | ek_gecici | mukerrer
  * harf eki Türkçe büyük harfle yazılır (Ç, Ğ, İ, Ö, Ş, Ü dâhil): "41/İ", "4/Ç".
  * Python'un 'Geçici'.upper() = 'GEÇICI' (noktasız I) hatası tanınır.

Eşleştirme anahtarları:
  * kanun düzeyi : (kaynak kimlik, hedef kimlik)
  * madde düzeyi : (kaynak kimlik, kaynak madde türü+numara+harf, hedef kimlik, hedef madde türü+numara+harf)
  * fıkra düzeyi : madde düzeyi + kaynak fıkra + hedef fıkra (bilinmeyen fıkra '?' olur; '?' içeren anahtar
                   başka bir anahtarla eşleşmiş sayılmaz)
  * tertipli / tertipsiz: tertipli anahtarda kimliğe tertip eklenir (bilinmiyorsa 't?').
"""
from __future__ import annotations

import os
import re
from dataclasses import asdict, dataclass, field

TURLER = ('anayasa', 'kanun', 'khk', 'cbk', 'tuzuk', 'yonetmelik', 'diger')
MADDE_TURLERI = ('madde', 'ek', 'gecici', 'ek_gecici', 'mukerrer')
ANAYASA_NO = '2709'

# Dış projelerin tür kodları -> ortak tür
TUR_KODU = {
    'k': 'kanun', 'kanun': 'kanun', 'mk': 'kanun',
    'khk': 'khk', 'cbk': 'cbk',
    't': 'tuzuk', 'tuzuk': 'tuzuk', 'tüzük': 'tuzuk',
    'cby': 'yonetmelik', 'ky': 'yonetmelik', 'yonetmelik': 'yonetmelik', 'yönetmelik': 'yonetmelik',
    'anayasa': 'anayasa', 'diger': 'diger', 'teblig': 'diger',
}


# --------------------------------------------------------------------------------------------------- Türkçe harf
def tr_buyuk(s: str) -> str:
    """Türkçe büyük harf: i -> İ, ı -> I (Python upper() i'yi I yapar)."""
    return s.replace('i', 'İ').replace('ı', 'I').upper()


_KATLA = str.maketrans({'Ç': 'C', 'Ğ': 'G', 'İ': 'I', 'Ö': 'O', 'Ş': 'S', 'Ü': 'U', 'Â': 'A', 'Î': 'I', 'Û': 'U'})


def katla(s: str) -> str:
    """Anahtar sözcük tanıma için aksansız ASCII büyük harf ('Geçici', 'GEÇICI', 'GEÇİCİ' -> 'GECICI')."""
    return tr_buyuk(s).translate(_KATLA)


# --------------------------------------------------------------------------------------------------- kimlik
@dataclass(frozen=True)
class MevzuatKimligi:
    tur: str
    no: str | None
    tertip: str | None = None

    def anahtar(self, tertipli: bool = False) -> str:
        a = f'{self.tur}:{self.no}'
        if tertipli:
            a += f':t{self.tertip or "?"}'
        return a

    def sozluk(self) -> dict:
        return asdict(self)


def kimlik(tur: str | None, no, tertip=None) -> MevzuatKimligi:
    """Ham tür/numara/tertipten ortak kimlik. '3201t3' numarası tertip 3 olarak çözülür; 2709 anayasadır."""
    t = TUR_KODU.get((tur or 'diger').strip().lower(), 'diger')
    n = None if no in (None, '') else str(no).strip()
    ter = None if tertip in (None, '', 'None') else str(tertip).strip()
    if n:
        m = re.fullmatch(r'(\d+)t(\d)', n)
        if m:
            n, ter = m.group(1), ter or m.group(2)
    if n == ANAYASA_NO and t in ('kanun', 'anayasa'):
        t, ter = 'anayasa', ter or '5'
    return MevzuatKimligi(t, n, ter)


def kimlik_ayristir(ham: str | None) -> MevzuatKimligi | None:
    """Desteklenen kimlik dizgeleri:
    'K-5237-5', 'K 3056' (tertipsiz), 't5-657' / 'khk-190' / 'cbk-1' / '2709'."""
    if not ham:
        return None
    s = str(ham).strip()
    m = re.fullmatch(r'([A-Za-z]+)-(\d+)-(\d+)', s)
    if m:
        return kimlik(m.group(1), m.group(2), m.group(3))
    m = re.fullmatch(r'([A-Za-z]+) (\d+)', s)
    if m:
        return kimlik(m.group(1), m.group(2))
    m = re.fullmatch(r't(\d)-(\d+)', s)
    if m:
        return kimlik('kanun', m.group(2), m.group(1))
    m = re.fullmatch(r'(khk|cbk)-(\d+)', s, re.I)
    if m:
        return kimlik(m.group(1), m.group(2))
    m = re.fullmatch(r'(\d+)(t\d)?', s)
    if m:
        return kimlik('kanun', s)
    return MevzuatKimligi('diger', s, None)


# --------------------------------------------------------------------------------------------------- hüküm yolu
@dataclass(frozen=True)
class HukumYolu:
    madde_tur: str | None
    numara: str | None
    harf: str | None = None
    fikra: str | None = None
    bent: str | None = None
    numarasiz: bool = False
    ham: str | None = field(default=None, compare=False)
    not_: str | None = field(default=None, compare=False)

    def gosterim(self) -> str | None:
        if self.numara is None:
            return self.ham
        n = self.numara + (f'/{self.harf}' if self.harf else '')
        return {'madde': n, 'ek': f'Ek {n}', 'gecici': f'Geçici {n}', 'ek_gecici': f'Ek Geçici {n}',
                'mukerrer': f'Mükerrer {n}'}.get(self.madde_tur or '', n)

    def madde_anahtari(self) -> str:
        if self.numara is None:
            return f'?:{self.ham}'
        return (f'{self.madde_tur or "?"}:{self.numara}' + (f'/{self.harf}' if self.harf else '')
                + ('#numarasiz' if self.numarasiz else ''))

    def sozluk(self) -> dict:
        d = asdict(self)
        d['gosterim'] = self.gosterim()
        return d


_ONEK = [  # (katlanmış önek düzenli ifadesi, madde türü); sıra önemli: 'ek geçici' 'ek'ten önce
    (r'EK\s*GECICI', 'ek_gecici'),
    (r'GECICI', 'gecici'),
    (r'MUKERRER', 'mukerrer'),
    (r'EK', 'ek'),
]
_SIRA_SOZ = r'(?:\s*(?:INCI|NCI|UNCU|NCU|\'?\.)?)?'


def harf_normallestir(h: str | None) -> str | None:
    if h is None or h == '':
        return None
    return tr_buyuk(h.strip())


def madde_ayristir(ham, fikra=None, bent=None) -> HukumYolu:
    """Madde gösterimini ayrıştırır. Tanınan biçimler (büyük/küçük harf ve noktasız I farkı önemsiz):
    '14', '14/A', '41/İ', 'madde 6/A', 'Ek 5', 'EK 5', 'ek madde 31', 'Geçici 3', 'GEÇICI 3', 'GEÇİCİ 3',
    'geçici madde 3', 'Ek Geçici 7', 'ek geçici madde 2', 'Mükerrer 298', 'mükerrer madde 5', 'Geçici 1 (numarasız)',
    'geçici madde 10/1/a' (fıkra 1, bent a). Tanınmayan dizge (ör. 'Dayanak') numarasız döner, ham değer korunur."""
    if ham is None or (isinstance(ham, str) and ham.strip() == ''):
        return HukumYolu(None, None, None, _s(fikra), _s(bent), ham=None)
    s = str(ham).strip()
    notu = None
    if re.search(r'\(numarasız\)', s, re.I):
        notu = 'numarasız madde (projenin verdiği sıra numarası)'
        s = re.sub(r'\s*\(numarasız\)', '', s, flags=re.I)
    k = katla(s)
    tur = 'madde'
    govde_bas = 0
    for desen, t in _ONEK:
        m = re.match(rf'\s*{desen}\b\s*(?:MADDE(?:SI|LER\w*)?\b)?\s*', k)
        if m:
            tur, govde_bas = t, m.end()
            break
    else:
        m = re.match(r'\s*MADDE(?:SI)?\b\s*', k)
        if m:
            govde_bas = m.end()
    govde = s[govde_bas:].strip()  # katla uzunluğu korur (tek harf -> tek harf)
    m = re.fullmatch(r'(\d+)\s*(?:/\s*([^\s/]+))?((?:\s*/\s*[^\s/]+)*)\s*', govde)
    if not m:
        return HukumYolu(None, None, None, _s(fikra), _s(bent), ham=str(ham), not_='ayrıştırılamadı')
    numara, ek, kuyruk = m.group(1), m.group(2), m.group(3)
    harf = None
    parcalar = [p.strip() for p in kuyruk.split('/') if p.strip()]
    if ek is not None:
        if re.fullmatch(r'\d+', ek):  # '10/1/a': ek bir fıkra numarasıdır
            parcalar.insert(0, ek)
        elif len(ek) == 1:
            harf = harf_normallestir(ek)
        else:  # 'k6b12' gibi bilinmeyen kodlama: ham bırakılır
            harf = ek
            notu = (notu + '; ' if notu else '') + f'harf eki bilinmeyen kodlama ({ek})'
    fk, bn = _s(fikra), _s(bent)
    for p in parcalar:
        if fk is None and re.fullmatch(r'\d+', p):
            fk = p
        elif bn is None:
            bn = p
    return HukumYolu(tur, str(int(numara)), harf, fk, bn, numarasiz=bool(notu and 'numarasız' in notu),
                     ham=str(ham), not_=notu)


def _s(v):
    return None if v in (None, '', 'None') else str(v)


# --------------------------------------------------------------------------------------------------- anahtarlar
DUZEYLER = ('kanun', 'madde', 'fikra')


def atif_anahtari(kk: MevzuatKimligi, km: HukumYolu | None, hk: MevzuatKimligi, hm: HukumYolu | None,
                  duzey: str = 'madde', tertipli: bool = False) -> tuple:
    """Eşleştirme anahtarı. duzey: 'kanun' | 'madde' | 'fikra'."""
    if duzey not in DUZEYLER:
        raise ValueError(duzey)
    a = (kk.anahtar(tertipli), hk.anahtar(tertipli))
    if duzey == 'kanun':
        return a
    kma = km.madde_anahtari() if km else '?:None'
    hma = hm.madde_anahtari() if hm else '?:None'
    if duzey == 'madde':
        return (a[0], kma, a[1], hma)
    return (a[0], kma, (km.fikra if km and km.fikra else '?'), a[1], hma, (hm.fikra if hm and hm.fikra else '?'))


def anahtar_tam_mi(anahtar: tuple) -> bool:
    """Anahtarda bilinmeyen öğe ('?', 't?') var mı? Eksik anahtar eşleşme sayılmaz."""
    return not any(p == '?' or str(p).endswith(':t?') or str(p).startswith('?:') for p in anahtar)


def anahtar_metni(anahtar: tuple) -> str:
    return ' | '.join(str(p) for p in anahtar)


# --------------------------------------------------------------------------------------------------- kenar
KENAR_ALANLARI = ['kimlik', 'proje', 'proje_commit', 'kaynak_dosya', 'kaynak_anahtar', 'kaynak_tur', 'kaynak_no',
                  'kaynak_tertip', 'kaynak_ad', 'kaynak_madde', 'kaynak_madde_tur', 'kaynak_fikra', 'kaynak_bent',
                  'hedef_tur', 'hedef_no', 'hedef_tertip', 'hedef_ad', 'hedef_madde', 'hedef_madde_tur', 'hedef_fikra',
                  'hedef_bent', 'atif_metni', 'hedef_durum_proje', 'kategori_proje', 'kaldiran', 'aym',
                  'veri_kaynagi_projesi']


def bos_kenar(**k) -> dict:
    d = {a: None for a in KENAR_ALANLARI}
    for a, v in k.items():
        if a not in d:
            raise KeyError(a)
        d[a] = v
    return d


def kenar_coz(e: dict) -> tuple[MevzuatKimligi, HukumYolu, MevzuatKimligi, HukumYolu]:
    """Ortak kenar kaydından (kaynak kimlik, kaynak hüküm, hedef kimlik, hedef hüküm)."""
    kk = kimlik(e.get('kaynak_tur'), e.get('kaynak_no'), e.get('kaynak_tertip'))
    hk = kimlik(e.get('hedef_tur'), e.get('hedef_no'), e.get('hedef_tertip'))
    km = madde_ayristir(e.get('kaynak_madde'), e.get('kaynak_fikra'), e.get('kaynak_bent'))
    hm = madde_ayristir(e.get('hedef_madde'), e.get('hedef_fikra'), e.get('hedef_bent'))
    return kk, km, hk, hm


# --------------------------------------------------------------------------------------------------- git
def git_commit(depo: str) -> str | None:
    """Bir deponun HEAD commit'i, git çalıştırmadan (.git/HEAD, refs, packed-refs okunur). Güvenilmeyen dış depoda
    araç çalıştırmamak için kullanılır."""
    g = os.path.join(depo, '.git')
    try:
        if os.path.isfile(g):  # worktree: 'gitdir: ...'
            g = open(g, encoding='utf-8').read().split(':', 1)[1].strip()
        head = open(os.path.join(g, 'HEAD'), encoding='utf-8').read().strip()
        if not head.startswith('ref:'):
            return head
        ref = head.split(' ', 1)[1].strip()
        for kok in (g, _ortak_git(g)):
            p = os.path.join(kok, ref)
            if os.path.exists(p):
                return open(p, encoding='utf-8').read().strip()
            pr = os.path.join(kok, 'packed-refs')
            if os.path.exists(pr):
                for satir in open(pr, encoding='utf-8'):
                    if satir.strip().endswith(' ' + ref):
                        return satir.split()[0]
    except OSError:
        return None
    return None


def _ortak_git(g):
    p = os.path.join(g, 'commondir')
    if os.path.exists(p):
        return os.path.normpath(os.path.join(g, open(p, encoding='utf-8').read().strip()))
    return g


# --------------------------------------------------------------------------------------------------- bağlantı
MEVZUAT_TUR_KODU = {'kanun': 1, 'anayasa': 1, 'khk': 4, 'cbk': 19, 'tuzuk': 2}


def resmi_baglanti(k: MevzuatKimligi, mulga_kanun: bool = False) -> str | None:
    """mevzuat.gov.tr MevzuatFihristDetayIframe adresi. Tertip bilinmiyorsa None (tahmin edilmez).
    Mülga kanunlar sitede ayrı türdedir (MevzuatTur=5)."""
    if not k or not k.no or not k.tertip:
        return None
    tur = 5 if (mulga_kanun and k.tur == 'kanun') else MEVZUAT_TUR_KODU.get(k.tur)
    if tur is None:
        return None
    return (f'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur={tur}'
            f'&MevzuatNo={k.no}&MevzuatTertip={k.tertip}')
