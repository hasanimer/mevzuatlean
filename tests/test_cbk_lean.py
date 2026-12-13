import gzip
import json
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]


def test_cbk_teorem_baglantilari():
    satirlar = (KOK / 'MevzuatLean/Gen/CbkTeoremleri.lean').read_text().splitlines()
    kayitlar = json.loads((KOK / 'results/cbk/lean_teoremleri.json').read_text())['teoremler']
    assert len({t['teorem'] for t in kayitlar}) == len(kayitlar) > 0
    for no in {t['cbk'] for t in kayitlar}:
        with gzip.open(KOK / f'web/public/veri/cbk/{no}.json.gz') as f:
            belge = json.load(f)
        # Web verisi kayda yalnız `url` (Lean bağlantısı) alanını ekler; geri kalanı kaynakla aynıdır.
        assert [{k: v for k, v in t.items() if k != 'url'} for t in belge['teoremler']] == \
            [t for t in kayitlar if t['cbk'] == no]
        for t in belge['teoremler']:
            assert t['madde'] in {m['m'] for m in belge['maddeler']}
            assert satirlar[t['satir'] - 1] == "theorem " + t['teorem'].split('.')[-1] + " :"
            if t.get('url') is not None:
                assert t['url'].endswith(f"/MevzuatLean/Gen/CbkTeoremleri.lean#L{t['satir']}")
