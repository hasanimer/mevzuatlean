# Yeniden üretim

Bu belge, sonuçların hangi komutlarla ve hangi koşullarda yeniden üretileceğini anlatır. Komutların hepsi depo kökünden çalıştırılır.

## Gereksinimler

- Python 3.11 ya da üstü (standart kitaplık). Excel çıktıları için `openpyxl` gerekir; kalıcı kurulum gerekmez: `uv run --no-project --with openpyxl python …`.
- Lean 4 araç zinciri `elan` ile kurulur; sürüm `lean-toolchain` dosyasındadır (`leanprover/lean4:v4.36.0`). Dış Lean paketi yoktur.
- Web için Node.js 22 ve pnpm.
- Ağ bağlantısı yalnız indirme adımlarında gerekir. Diğer bütün adımlar ağsız çalışır.

## 1. Ağsız denetim (klonlanmış depo yeter)

```bash
lake build
```

```bash
lake env lean scripts/AksiyomDenetimi.lean
```

```bash
python3 scripts/lean_negatif_kontrol.py
```

```bash
uv run --no-project --with pytest --with openpyxl python -m pytest tests -q
```

```bash
cd web && pnpm install --frozen-lockfile && pnpm test && pnpm build
```

Külliyat depoda olmadığından ona dayanan testler bu adımda atlanır; pytest atlanan testleri listeler.

## 2. Külliyatı edinmek

Kanun metinleri depoya konmaz (5846 sayılı Kanunun 31 inci maddesine göre serbesttirler, ama boyutları büyüktür). Bunun yerine her dosyanın sha256 değeri `results/korpus_manifest.json` içinde sabitlenmiştir. Bu proje 10-11 Aralık 2026 anlık görüntüsünü kullanır (özet `7c315486…`).

```bash
python3 scripts/tarama_tum.py liste
```

```bash
python3 scripts/tarama_tum.py indir
```

```bash
python3 scripts/t3_cakisma.py
```

```bash
python3 scripts/korpus_manifest.py --dogrula
```

**Uyarı:** `tarama_tum.py`'yi argümansız çalıştırmayın. Argümansız çağrı donmuş v1 aday listesini (`results/adaylar_tum.json`) yeniden yazar.

TBMM PDF'lerinden metin katmanı olmayan (7397 sayılı Kanun) OCR ile okunur. OCR çıktısı motora ve sürümüne göre değişir (macOS Vision'da işletim sistemi sürümüne göre); bu yüzden `tbmm/7397.txt` başka bir bilgisayarda manifestle uyuşmayabilir. Kullanılan motor ve sürüm `results/tbmm_kanunlar.json` içindedir.

mevzuat.gov.tr metinleri güncellendikçe yeni indirme manifestle uyuşmayabilir. Uyuşmazlık `--dogrula` çıktısında dosya dosya görünür. Bire bir aynı külliyat ancak arşivlenmiş bir kopyadan elde edilebilir. Arşivleme (DOI) henüz yapılmadı; bkz. [ROADMAP.md](ROADMAP.md).

Kanun dışı norm türleri ayrı bir klasöre (`kulliyat_genis/`, git dışı) indirilir. Kaydı `results/kaynak_kaydi/` altında tutulur.

```bash
python3 scripts/kaynak_indir.py indir KHK CB_KARARNAME CB_YONETMELIK YONETMELIK TUZUK KKY --bekle 1.0
```

İstekler arasında en az 1 saniye beklenir. mevzuat.gov.tr bir belge için 404 sayfası döndürürse metin Bedesten içerik ucundan alınır ve bu kayda yazılır.

## 3. Hattı yeniden çalıştırmak (külliyat yerelde varken)

| Adım | Komut | Çıktı |
|---|---|---|
| Aday üretimi | `python3 scripts/tarama_v2.py` | `results/adaylar_ham.json` (git dışı) ve yeni kimlikler |
| Okuma | Dil modeli ajanları, `results/dogrulama/TALIMAT.md` | `results/dogrulama/cikti_*.json` |
| Kabul ve Lean üretimi | `python3 scripts/dogrulanan_uret.py` | `results/dogrulanan.json`, `MevzuatLean/Gen/Tarama*.lean` |
| Genişletilmiş Lean | `python3 scripts/gen_hukuk.py` | `MevzuatLean/Gen/Hukuk*.lean`, `results/lean_teoremleri.json` |
| Birleşik model | `python3 scripts/birlesik_veri.py` | `results/birlesik/kayitlar.json` |
| Denetim motoru | `python3 scripts/denetim_motoru.py` | `results/denetim/bulgu_denetimi.json` |
| Geniş tarama | `python3 scripts/genis_tarama.py` | `results/genis/` |
| Ek okuma | `python3 scripts/ek_okuma.py hazirla`, okuma, sonra `python3 scripts/ek_okuma.py kabul` | `results/ek_okuma/` |
| İnceleme kuyruğu | `python3 scripts/inceleme.py kuyruk --yaz`, `python3 scripts/inceleme.py form` | `inceleme/` |
| Excel, grafikler, README | `python3 scripts/xlsx_uret.py`, `python3 scripts/grafik_uret.py` | `outputs/`, `docs/img/`, `README.md` |
| Web verisi | `python3 scripts/web_veri_uret.py` | `web/public/veri/` |
| Tam denetim | `uv run --no-project --with openpyxl python scripts/tutarlilik.py` | Ekrana |


## 4. Yeniden üretilemeyen adımlar

- **Dil modeli okumaları** (`results/dogrulama/cikti_*.json`, `results/ek_okuma/cikti_*.json`) deterministik değildir. Aynı talimatla yeniden okutmak farklı kararlar verebilir. Bu kararlar donmuş veri olarak tutulur. Kabulü kod yaptığı için kanıtsız bir karar hiçbir zaman bulguya dönüşmez. Karar değişiklikleri `results/dogrulama/karar_degisiklikleri.json` dosyasına kaydedilir.
- **Hat öncesi bulgular** (`results/bulgular.json`) elle derlenmiş bir listedir.
- **`gen_lean.py` ve `gen_zaman.py`** içindeki iddia ve tarih tabloları elle yazılmıştır. Her biri külliyatta bir dizgeyle sınanır.

## 5. Haftalık kontrol

`.github/workflows/haftalik.yml` dosyası iki iş yapar:

1. Bedesten'deki kanun listesini depodaki son listeyle karşılaştırır.
2. Yollamasız bulgulara dokunan kanunların güncel metnini manifestle karşılaştırır.

Sonuç `scripts/surum_karsilastir.py` ile özetlenir. Yerelde aynı işi şu komut yapar:

```bash
python3 scripts/degisiklik_kontrol.py --metin --kanun 657 5434
```
