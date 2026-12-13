"""Ortak test ayarı: scripts/ içindeki eski betikler (parse.py, scan.py) metin klasörünü içe aktarılırken
MEVZUAT_TXT ortam değişkeninden okur. Testler hangi sırayla yüklenirse yüklensin külliyatı göstersin."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault('MEVZUAT_TXT', os.path.join(ROOT, 'corpus'))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
