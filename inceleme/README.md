# İnsan incelemesi

Bu klasör bulguların insan eliyle denetlenmesi içindir. Yöntem: [METHODOLOGY.md](../METHODOLOGY.md) bölüm 7-8; sınırlılıklar: [LIMITATIONS.md](../LIMITATIONS.md).

| Dosya | İçerik |
|---|---|
| `kayitlar.jsonl` | İnceleme kararları. Yalnız sona satır eklenir; satır silinmez, değiştirilmez. 13 Aralık 2026 itibarıyla 172 satır: 24 insan (`rol: insan`) ve 148 yapay zekâ (`rol: yz`) incelemesi; yz satırları hiçbir sayımda insan sayılmaz. |
| `kuyruk.json` | İnceleme sırası (`scripts/inceleme.py kuyruk --yaz`). |
| `inceleme_formu.csv` | Hukukçunun doldurabileceği form (`scripts/inceleme.py form`). |
| `orneklemler/<ad>.json` | Sabit tohumlu örneklemler (`scripts/inceleme.py orneklem`). Oluşturulduktan sonra değiştirilmez. |

## Karar kaydetmek

```
python3 scripts/inceleme.py kaydet --kimlik ML-A1029 --inceleyen hukukcu1 --durum dogrulandi \
    --gerekce "Kaynak hüküm ve mülgalık notu okundu." --kaynak "RG 9/7/2008 sayı 26931; mevzuat.gov.tr"
```

Ya da `inceleme_formu.csv` dosyasında `karar`, `karar_gerekcesi`, `okunan_kaynak`, `inceleyen` sütunlarını doldurup:

```
python3 scripts/inceleme.py formdan --form inceleme/inceleme_formu.csv
```

Durumlar: `Doğrulandı` (dogrulandi), `Yanlış pozitif` (yanlis_pozitif), `Yollama bulundu` (yollama_bulundu), `Ek araştırma gerekli` (ek_arastirma), `Görüş ayrılığı var` (gorus_ayriligi).

- `inceleyen` bir takma addır; ad-soyad, e-posta ya da müvekkil bilgisi yazılmaz.
- Yapay zekâ (dil modeli) incelemesi `--rol yz` ile kaydedilir ve insan incelemesi sayılmaz.
- Fikir değişikliği yeni bir satırla kaydedilir; eski satır silinmez.

## Durum ve ölçüm

```
python3 scripts/inceleme.py durum
python3 scripts/inceleme.py olc --orneklem kesinlik_pilot_60
```

Yeterli insan kararı yoksa `olc` sayı üretmez (`yetersiz veri: n=<karar sayısı>`).
