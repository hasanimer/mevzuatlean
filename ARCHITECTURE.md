# Mimari

MevzuatLean dört katmandan oluşur:

1. veri edinimi;
2. tarama ve okuma;
3. biçimsel doğrulama (Lean 4);
4. sunum (statik web uygulaması ve indirilebilir dosyalar).

Her katman bir öncekinin dosya çıktısını okur. Ara sonuçların hepsi `results/` altında JSON olarak durur. Kanun metinleri depoya konmaz; yalnız sha256 manifesti konur.

```
                     ┌──────────────────────────────────────────────┐
 [ağ] Bedesten liste │ tarama_tum.py liste   kaynak_indir.py liste   │
 [ağ] mevzuat.gov.tr │ tarama_tum.py indir   kaynak_indir.py indir   │──> corpus/ (kanun, git dışı)
 [ağ] RG, TBMM       │ resmi_kaynak.py tbmm.py mevzuat_metin.py      │──> kulliyat_genis/ (KHK, CBK, yönetmelik, tüzük; git dışı)
                     └──────────────────────────────────────────────┘    results/korpus_manifest.json, results/kaynak_kaydi/
                                        │
                     ┌──────────────────▼───────────────────────────┐
                     │ parse.py, scan.py: madde ayrıştırma, atıf çıkarma
                     │ tarama_v2.py ──> aday + süzgeç etiketi        │──> results/adaylar_v2/v3.json
                     │ genis_tarama.py ──> kanun dışı adaylar        │──> results/genis/
                     └──────────────────┬───────────────────────────┘
                                        │ (dil modeli okuması: results/dogrulama/TALIMAT.md)
                     ┌──────────────────▼───────────────────────────┐
                     │ dogrulanan_uret.py, ek_okuma.py: KABULÜ KOD YAPAR
                     │ (alıntılar külliyatta birebir aranır)         │──> results/dogrulanan.json, results/ek_okuma/
                     │ yollama_tarama.py, aym_iptal_denetimi.py      │──> results/yollama_taramasi.json, aym_*
                     └──────────────────┬───────────────────────────┘
                 ┌──────────────────────┼─────────────────────────────────┐
     ┌───────────▼──────────┐ ┌─────────▼──────────────┐ ┌────────────────▼─────────────┐
     │ Lean 4               │ │ Birleşik model,        │ │ Denetim motoru, inceleme       │
     │ gen_lean, gen_zaman, │ │                        │ │ denetim_motoru.py              │
     │ dogrulanan_uret,     │ │ ortak_model.py         │ │ inceleme.py                    │
     │ gen_hukuk.py         │ │ birlesik_veri.py       │ │ ──> results/denetim/           │
     │ ──> MevzuatLean/Gen/ │ │                        │ │     inceleme/                  │
     │ lake build,          │ │ ──> results/birlesik/  │ └────────────────┬─────────────┘
     │ AksiyomDenetimi,     │ │                        │                  │
     │ lean_negatif_kontrol │ └─────────┬──────────────┘                  │
     └───────────┬──────────┘           │                                 │
                 └──────────────────────┼─────────────────────────────────┘
                              ┌─────────▼────────────────────────────────┐
                              │ web_veri_uret.py ──> web/public/veri/     │
                              │ web/ (Vite + React + TS + Tailwind +      │
                              │       Sigma.js): statik site              │
                              │ xlsx_uret.py, grafik_uret.py ──> outputs/, README.md, docs/ │
                              └──────────────────────────────────────────┘
                              tutarlilik.py + tests/ (pytest) + CI
```

## Tasarım ilkeleri

- **Kabulü kod yapar.** Dil modeli adayları okur ve karar verir. Kararın kanıtları (atıf cümlesi, mülgalık kaydı, yollama metni) kanun metninde birebir bulunmazsa karar reddedilir.
- **Okuma ile kanıt ayrıdır.** Lean, ayrıştırılmış veri üzerinde hesaplanan sonucu kanıtlar. Ayrıştırmanın metne uygunluğu, yollamanın etkisi ve hukuki yorum kanıtın dışındadır. Bkz. [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md).
- **Bilinmeyen, bilinmeyen olarak kalır.** İndirilemeyen bir metin, çözülemeyen bir hedef ya da okunmamış bir kaldıran kanun hiçbir zaman "mülga" ya da "yollama yok" sayılmaz. Bu durumlar ayrı durum değerleriyle taşınır.
- **Katmanlar karışmaz.** Ana bulgu kümesi yalnız ana tarama hattının (aday üretimi, okuma, kodla kabul) çıktısından oluşur ve kimlikleri donmuştur. 13 Aralık 2026'da bir ayrıştırma hatası düzeltilince ana taramanın bulduğu 36 yeni aday aynı talimatla okundu ve 18'i eklendi (259 → 277). Ek okuma, geniş tarama ve dış projelerin verisi ayrı dosyalarda ve ayrı kimlik önekleriyle durur.
- **İnsan incelemesi ayrı bir kayıttır** (`inceleme/kayitlar.jsonl`, yalnız ekleme yapılır). Dil modeli kararları hiçbir sayaçta insan incelemesi sayılmaz.
- **Kimlikler donmuştur.** Yeniden üretim var olan kimlikleri değiştirmez.

## Lean katmanı

| Kitaplık | Kökler | İçerik |
|---|---|---|
| `MevzuatLean` | `MevzuatLean.lean` | Model (`Model.lean`: madde ağacı, `sonuc`), zaman (`Zaman.lean`), metin denetimleri |
| `MevzuatLeanBulgular` | `MevzuatLean.Bulgular` | Hat öncesi bulgular, tarama teoremleri (260), zaman teoremleri |
| `MevzuatLeanHukuk` | `MevzuatLean.Hukuk`, `MevzuatLean.Gen.HukukTeoremleri` | Genişletilmiş model: norm türü, ek/geçici/mükerrer madde ve Türkçe harf, fıkra/bent yolu, yürürlük aralığı, ilga, iptal, yollama, geçiş hükmü, üç değerli sonuç, atıf ilişkisi; bulgu başına atıf ilişkisi teoremleri |

Eski kitaplıklar değiştirilmedi. Yeni model ayrı bir ad alanındadır (`Mevzuat.Hukuk`).

## Web katmanı

- **Durağan yapı.** Statik dosyalardan oluşur ve sunucu gerektirmez. Yönlendirme hash tabanlıdır (`#/bulgu/ML-A29`), bu yüzden GitHub Pages'te çalışır.
- **Veri.** Veri derleme anında üretilir (`scripts/web_veri_uret.py`). Kanun başına ve kayıt başına parçalı JSON'lar yalnız gerektiğinde yüklenir.
- **Sayfalar:**
  - ana sayfa;
  - mevzuat haritası (Sigma.js WebGL, önceden hesaplanmış yerleşim, tablo alternatifi);
  - kanun kontrolü ve kanun sayfası (madde düzeyinde arama: `657 m. 210`, `TBK 344`);
  - bulgu detay sayfası;
  - veri indirme;
  - yöntem.
- **Eklenenler:**
  - bulgu başına kalıcı sayfa;
  - kaynak ve hedef hükmün yan yana gösterimi;
  - Lean teoremi bağlantısı;
  - insan inceleme durumu;
  - CSV ve SQLite indirme;
  - veri sözlüğü.

## CI (`.github/workflows/`)

| İş akışı | Tetik | Ne yapar |
|---|---|---|
| `lean.yml` | push, PR | Yasak sözcük taraması, `lake build`, aksiyom denetimi |
| `python.yml` | push, PR | Ağsız pytest. Külliyat gerektiren testler CI'da atlanır. |
| `web.yml` | push, PR | Web testleri ve derleme |
| `haftalik.yml` | Haftalık zamanlayıcı, elle | Kanun listesindeki değişikliği kontrol eder (Bedesten); sonucu yapıt (artifact) olarak saklar, depoya yazmaz |
| `pages.yml` | Elle | Statik sitenin derlenmesi. Yayın adımı, depo sahibi Pages'i açana kadar çalışmaz. |

Külliyat depoda olmadığı için CI, külliyata dayanan denetimleri (alıntıların birebir aranması, manifest) çalıştıramaz. Bunlar yerelde `scripts/tutarlilik.py` ile denetlenir. Bkz. [REPRODUCE.md](REPRODUCE.md).
