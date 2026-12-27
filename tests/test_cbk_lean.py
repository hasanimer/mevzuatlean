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
        kaynak = [t for t in kayitlar if t['cbk'] == no]
        metin = {m['m']: ' '.join(json.dumps(m, ensure_ascii=False).split()) for m in belge['maddeler']}
        # Web verisi kayda `url` (Lean bağlantısı) ekler; `madde` yalnız alıntı kaynaktaki maddede
        # bulunmayıp yeni maddede bulunuyorsa değişebilir. Geri kalanı kaynakla aynıdır.
        ayikla = [{k: v for k, v in t.items() if k not in ('url', 'madde')} for t in belge['teoremler']]
        assert ayikla == [{k: v for k, v in t.items() if k != 'madde'} for t in kaynak]
        for t, k in zip(belge['teoremler'], kaynak):
            alinti = ' '.join(t['alinti'].split())
            assert alinti in metin[t['madde']], t['teorem']
            assert t['madde'] == k['madde'] or alinti not in metin.get(k['madde'], ''), t['teorem']
        for t in belge['teoremler']:
            assert t['madde'] in {m['m'] for m in belge['maddeler']}
            assert satirlar[t['satir'] - 1] == "theorem " + t['teorem'].split('.')[-1] + " :"
            if t.get('url') is not None:
                assert t['url'].endswith(f"/MevzuatLean/Gen/CbkTeoremleri.lean#L{t['satir']}")
