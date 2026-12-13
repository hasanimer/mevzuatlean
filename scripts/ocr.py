#!/usr/bin/env python3
"""Taranmış PDF sayfalarını okur (metin katmanı olmayan ya da güvenilmeyen belgeler için).

Motor sırası: macOS Vision (Türkçe; scripts/ocr_vision.swift) -> tesseract (Türkçe veri varsa 'tur', yoksa 'eng').
Vision rakamlarda ve kalın ya da aralıklı basılmış başlıklarda hata yapabilir; tesseract 'eng' Türkçe harfleri
(ı, ş, ğ, ü, ö, ç) düşürür. İkisi de yalnızca arama ve kanıt toplamak içindir: belirleyici bir ifade (madde numarası
gibi) sayfa görüntüsünden elle doğrulanmadıkça tek başına kanıt sayılmaz. Hangi motorun okuduğu çıktıyla birlikte döner.

Kullanım (başka betiklerden): from ocr import sayfalari_oku; sayfalar, bilgi = sayfalari_oku(pdf, 1, 10)
Komut satırı:                 python3 scripts/ocr.py <pdf> <ilk> <son>      sayfa metinlerini \\f ile ayırarak yazar
"""
import glob
import os
import platform
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SWIFT = os.path.join(ROOT, 'scripts', 'ocr_vision.swift')
XCODE = '/Applications/Xcode.app/Contents/Developer'


def _swift_ortami():
    env = dict(os.environ)
    if 'DEVELOPER_DIR' not in env and os.path.isdir(XCODE):  # Komut Satırı Araçları Vision SDK'sını içermeyebilir
        env['DEVELOPER_DIR'] = XCODE
    return env


def vision_uygun():
    return platform.system() == 'Darwin' and shutil.which('swift') is not None and os.path.exists(SWIFT)


def _vision(pngler):
    r = subprocess.run(['swift', SWIFT, *pngler], capture_output=True, text=True, env=_swift_ortami())
    if r.returncode != 0:
        raise RuntimeError('Vision çalışmadı: ' + r.stderr.strip()[:300])
    sayfalar = r.stdout.rstrip('\n').split('\f')
    if len(sayfalar) != len(pngler):
        raise RuntimeError(f'Vision {len(pngler)} sayfa yerine {len(sayfalar)} sayfa döndürdü')
    s = subprocess.run(['swift', SWIFT, '--surum'], capture_output=True, text=True, env=_swift_ortami())
    return sayfalar, dict(motor='Apple Vision (tr-TR)', surum=s.stdout.strip() or None)


def _tesseract(pngler):
    if shutil.which('tesseract') is None:
        raise RuntimeError('ne macOS Vision ne de tesseract bulundu')
    diller = subprocess.run(['tesseract', '--list-langs'], capture_output=True, text=True).stdout.split()
    dil = 'tur' if 'tur' in diller else 'eng'
    sayfalar = [subprocess.run(['tesseract', p, '-', '-l', dil, '--psm', '6'], capture_output=True, text=True).stdout
                for p in pngler]
    v = subprocess.run(['tesseract', '--version'], capture_output=True, text=True)
    surum = (v.stdout or v.stderr).split('\n')[0].strip()
    bilgi = dict(motor=f'tesseract (-l {dil})', surum=surum)
    if dil == 'eng':
        bilgi['uyari'] = 'Türkçe veri yok: ı, ş, ğ, ü, ö, ç harfleri düşer; yalnızca rakam ve anahtar sözcük için güvenilir'
    return sayfalar, bilgi


def sayfalari_oku(pdf, ilk, son, dpi=300, motor=None):
    """PDF'in ilk..son sayfalarını (1'den başlar, ikisi dahil) gri PNG'ye çevirip okur. Döner: (sayfa_metinleri, bilgi).
    motor: None (Vision varsa o, yoksa tesseract), 'vision' ya da 'tesseract'."""
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(['pdftoppm', '-r', str(dpi), '-gray', '-png', '-f', str(ilk), '-l', str(son), pdf,
                        os.path.join(d, 'p')], check=True)
        pngler = sorted(glob.glob(os.path.join(d, 'p-*.png')))
        if len(pngler) != son - ilk + 1:
            raise RuntimeError(f'{son - ilk + 1} sayfa beklenirken {len(pngler)} görüntü üretildi')
        if motor == 'vision' or (motor is None and vision_uygun()):
            try:
                sayfalar, bilgi = _vision(pngler)
            except RuntimeError:
                if motor == 'vision':
                    raise
                sayfalar, bilgi = _tesseract(pngler)
        else:
            sayfalar, bilgi = _tesseract(pngler)
    bilgi['dpi'] = dpi
    return sayfalar, bilgi


if __name__ == '__main__':
    if len(sys.argv) != 4:
        raise SystemExit(__doc__)
    sayfalar, bilgi = sayfalari_oku(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
    print('\f'.join(sayfalar))
    print(bilgi, file=sys.stderr)
