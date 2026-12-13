"""Bir doğrulama çıktısındaki alıntıları külliyatta arar; bulunamayanları listeler.

Kullanım: python3 scripts/kanit_kontrol.py results/dogrulama/cikti_K.json
Ajanlar dosyayı bitirmeden önce çalıştırır; hata veren alıntıyı külliyat metninden birebir kopyalayarak düzeltir.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dogrulanan_uret as D  # noqa: E402


def main():
    kayit = json.load(open(sys.argv[1]))
    adaylar = {}
    for dosya in ('adaylar_tum.json', 'adaylar_v2.json', 'adaylar_v3.json'):
        p = os.path.join(D.ROOT, 'results', dosya)
        if os.path.exists(p):
            adaylar.update({x['id']: x for x in json.load(open(p))['aday']})
    sorun = 0
    sayac = {}
    for r in kayit:
        sayac[r.get('karar')] = sayac.get(r.get('karar'), 0) + 1
        a = adaylar.get(r.get('id'))
        if a is None:
            print('BİLİNMEYEN id', r.get('id'))
            sorun += 1
            continue
        if r.get('karar') not in D.KARARLAR:
            continue
        hata = []
        qa = D.norm(r.get('alinti_atif'))
        if len(qa) < 25 or qa not in D.metin(a['kaynak_kanun']):
            hata.append(f'alinti_atif kaynak kanun ({a["kaynak_kanun"]}) metninde yok')
        qm = D.norm(r.get('alinti_mulga'))
        if len(qm) < 25:
            hata.append('alinti_mulga 25 karakterden kısa')
        elif D.hicbirinde_var(qm) is None:
            if not (a['tur'] == 'mülga kanuna atıf' and qm in D.mulga_metin(a['hedef_kanun'])):
                hata.append('alinti_mulga hiçbir kanun metninde yok')
        if len(qm) >= 25 and not D.mulga_ifadesi_var(qm):
            hata.append('alinti_mulga mülgalık/kaldırma ifadesi içermiyor')
        if r['karar'] == 'gercek_yollamali':
            y = r.get('yollama') or {}
            if D.hicbirinde_var(y.get('alinti')) is None:
                hata.append('yollama.alinti hiçbir kanun metninde yok')
        if hata:
            sorun += 1
            print('id', r['id'], '|', '; '.join(hata))
    print('karar dağılımı:', sayac, '| sorunlu kayıt:', sorun)
    return 1 if sorun else 0


if __name__ == '__main__':
    sys.exit(main())
