# Veri sözlüğü

Bu belge, projenin ürettiği başlıca veri dosyalarının alanlarını açıklar. Dosyalar UTF-8 kodludur; çoğu JSON, bir bölümü JSONL ya da CSV biçimindedir. Bilinmeyen değer `null` olarak yazılır; `null` "yok" anlamına gelmez.

## Kimlikler

| Önek | Anlamı | Kaynağı |
|---|---|---|
| `ML-A<n>` | Tam kanun taramasının adayı. `n`, aday kimliğidir (`results/adaylar_tum/v2/v3.json`, 0–1229). | `scripts/tarama_v2.py` |
| `ML-H<n>` | Hat öncesi bulgu (1–29). | `results/bulgular.json` |
| `ML-G<n>` | Kanun dışı norm türlerinden (KHK, CBK, yönetmelik, tüzük) çıkarılan aday. Doğrulanmamıştır. | `scripts/genis_tarama.py` |
| `G<n>` | Ek okuma turundaki adaylar; geniş taramadan gelir. | `scripts/ek_okuma.py` |

Kimlikler donmuştur: yeniden üretimde var olan kimlikler değişmez, yeni kayıtlar en büyük kimliğin ardından eklenir.

## Mevzuat kimliği ve hüküm yolu (`scripts/ortak_model.py`)

| Alan | Değerler | Not |
|---|---|---|
| `tur` | `anayasa`, `kanun`, `khk`, `cbk`, `cb_yonetmelik`, `yonetmelik`, `tuzuk`, `kky`, `diger` | Anayasa (2709) ayrı türdür. KHK hedefleri `khk` olarak işaretlenir. |
| `no` | dizge | Resmî numara. Yönetmelik ve tüzüklerde mevzuat.gov.tr'nin iç `MevzuatNo` değeridir, resmî numara değildir. |
| `tertip` | `"3"`, `"4"`, `"5"` ya da `null` | Aynı numaralı farklı kanunları ayırır (ör. 657 tertip 3 Harita Kanunu, 657 tertip 5 Devlet Memurları Kanunu). |
| `madde_tur` | `madde`, `ek`, `gecici`, `ek_gecici`, `mukerrer` | |
| `numara`, `harf` | `"14"`, `"A"`; Türkçe harfler (Ç, Ğ, İ, Ö, Ş, Ü) desteklenir | `m. 14/A` → numara 14, harf A |
| `fikra`, `bent` | dizge ya da `null` | Tarama kayıtlarında çoğunlukla `null`; proje fıkra/bent düzeyini ayrıştırmaz. |
| `madde_proje_degeri` | dizge | Kaynak projenin yazdığı değer, düzeltmeden önceki hâliyle. |

Eşleştirme anahtarları üç düzeydedir: `kanun`, `madde` ve `fikra`. Her biri tertipli ve tertipsiz olarak tutulur. Örnek: `kanun:6736:t5 | madde:4 | kanun:193:t4 | madde:64`.

## `results/birlesik/kayitlar.json`

Projenin bütün kayıtlarını (tarama 1.230 + hat öncesi 29 = 1.259) ortak modelde toplar. Üreten betik: `scripts/birlesik_veri.py`.

| Alan | Açıklama |
|---|---|
| `kimlik`, `kume` | `ML-A…`/`ML-H…`; `tarama` ya da `hat_oncesi` |
| `durum`, `karar` | `kabul`/`reddedilen`; `gercek_yollamasiz`, `gercek_yollamali`, `sahte`, `belirsiz` (dil modeli kararı) |
| `atiflar[]` | Kaynak ve hedef hüküm yolu, resmî bağlantı (`resmi_baglanti`) ve hedef madde metni (`hedef.metin`, külliyattan). Liste hedeflerde her numara ayrı bir atıftır. |
| `hedef_khk` | Hedef bir KHK ise `true` |
| `alinti_atif` | Atıf cümlesi. Kaynak metinde birebir bulunduğu kodla denetlenir. |
| `alinti_mulga` | Mülgalığı ya da yokluğu gösteren metin |
| `atif_olusturma_tarihi` | Şu an hep `null`: atfı yapan hükmün yürürlüğe giriş tarihi çıkarılmadı. |
| `kaldirma` | Kaldıran düzenleme, türü (`mulga`/`iptal`) ve tarihi. Tarih şerhteki tarihtir (kanunda kabul tarihi), yürürlük tarihi değildir. |
| `yollama`, `yollama_taramasi` | Dil modelinin bulduğu yollama hükmü ve alıntısı; kaldıran metnin otomatik taranma durumu. `okundu_atif_yok`, kaldıran metin okundu ve genel atıf cümlesi bulunmadı demektir; yollamanın yokluğunun kanıtı değildir. |
| `yeni_karsilik_hukum` | Yalnız kaynakta açıkça anılıyorsa dolar. Şu an 0 kayıtta dolu. |
| `aym` | AYM iptal denetiminin sonucu |
| `lean` | Teorem adı, sonuç (`kanunMulga`/`maddeMulga`/`maddeYok`) ya da `teorem_yok_nedeni` |
| `dil_modeli_okumasi` | Karar ve gerekçe. İnsan doğrulaması değildir. |
| `insan_dogrulama.durum` | Birleşik kayıtlarda her zaman `incelenmedi` yazar; inceleme sonuçları buraya aktarılmaz. Gerçek inceleme kayıtları `inceleme/kayitlar.jsonl` dosyasındadır (31 insan, 148 yapay zekâ incelemesi). |
| `duzeltmeler[]` | Dönüşümde proje değerine yapılan düzeltmeler ve gerekçeleri |
| `veri_surumu` | Git commit, külliyat manifest özeti, veri tarihi |

## `results/denetim/bulgu_denetimi.json`

327 kayıt için (tarama kabul 277 + belirsiz 21 + hat öncesi 29) sorun türü tespiti, sekiz soru ve öncelik. Üreten betik: `scripts/denetim_motoru.py`.

| Alan | Açıklama |
|---|---|
| `kategoriler` | 17 sorun türünün her biri için bir durum değeri: `var`, `aday`, `yok`, `isaret_bulunmadi` ya da `tespit_edilemedi`. `isaret_bulunmadi`, yokluğun kanıtı değildir. |
| `sorular.s1…s8` | Her soru için `cevap`, `dayanak` ve `kesinlik` (`veriden`, `kural`, `model_okumasi`, `insan_incelemesi`, `bilinmiyor`). |
| `oncelik` | Düzey (Kritik, Yüksek, Orta, Düşük, Tarihsel/geçiş hükmü, Belirsiz, Yanlış pozitif), uygulanan kural ve gerekçe. Bu bir inceleme önceliğidir, hukuki hüküm değildir. |

Kategori tanımları ve öncelik kuralları dosyanın içinde `kategori_tanimlari` ve `oncelik_kurallari` alanlarında durur.

## `results/ek_okuma/`

| Dosya | Açıklama |
|---|---|
| `adaylar.json` | 256 aday: `G…` (geniş tarama, eleme politikasından geçenler) |
| `girdi_<k>.json`, `cikti_<k>.json` | Okuma partileri ve dil modeli kararları. Biçim `results/dogrulama/` ile aynıdır. |
| `kabul.json`, `ozet.json` | Kodla denetlenmiş kabul, ret ve kanıtı tutmayan kayıtlar (`scripts/ek_okuma.py kabul`) |

Bu katman ana bulgu sayısına (277) eklenmez.

## `results/genis/`, `results/kaynak_kaydi/`, `results/degisiklik/`

- **`kaynak_kaydi/<TUR>.json`**: indirilen her belge için tür, numara, tertip, ad, Bedesten kimliği, RG tarih/sayı, adres, erişim zamanı (UTC), durum (`tamam`, `bos`, `sayfa_yok`, `hata`), HTML ve metin sha256 değerleri. Ayrıca kaynak (`mevzuat.gov.tr` ya da 404 durumunda `bedesten`) ve Bedesten sürümü.
- **`kaynak_kaydi/eksikler.json`**: indirilemeyen ya da boş gelen belgeler. Bunlar hiçbir denetimde mülga ya da yok sayılmaz.
- **`genis/adaylar.json`**: doğrulanmamış adaylar. Ayrıca `ozet.json` (tür başına kapsam), `hedef_bilinmiyor.json` (hedefi çözülemeyen atıflar; mülga sayılmaz) ve `ayristirilamayan.json`.
- **`degisiklik/<tarih>.json`, `degisiklik/son.json`**: Bedesten kanun listesinin `corpus/_kanunlar.json` ile karşılaştırılması.

## `results/lean_teoremleri.json`

Kimlik → teorem adı, dosya, satır, önerme (Türkçe), kaynaktan çıkarılan veri, modelin varsayımları ve kanıt dışında kalanlar. Ayrıca toplam teorem, benzersiz önerme, benzersiz atıf, benzersiz hedef ve teoremli bulgu sayıları. Ayrıntı için [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md).

## Ortak biçim: `formalisation.json`, `results/faults.*`, `results/summary.json`

Ana kanun taramasının bulgularını, başka ülkelerin projeleriyle karşılaştırılabilsin diye [awesome-formal-law ortak biçiminde](https://github.com/lexifina/awesome-formal-law/blob/main/STANDARDS.md) (taslak 0.1) sunar. Üreten betik: `scripts/ortak_bicim.py`.

| Dosya | Açıklama |
|---|---|
| `formalisation.json` | Projenin künyesi: ülke, kapsam, veri tarihi, kaynak, Lean sürümü, lisans. |
| `results/faults.csv`, `results/faults.jsonl` | Yollaması bulunamayan ve ikinci incelemede doğrulanan bulgular. |
| `results/faults_excluded.csv` | Kabul edilen öbür bulgular. `exclusion_reason`: `redirect_clause` (yollama var), `false_positive`, `redirect_found`. |
| `results/summary.json` | Sayımlar ve uyarılar. |

`basis` bütün bulgularda `reading` değerini alır, çünkü yollama bulunmadığı yargısı okumaya dayanır. Lean'in kanıtladığı kısım `target_status_basis` ve `lean_decl` alanlarındadır. `review_by` değeri `ai` ise kayıt insan incelemesinden geçmemiştir.

## `inceleme/`

- **`kayitlar.jsonl`** (yalnız ekleme yapılır): her satır bir inceleme kararıdır. Alanlar: `kimlik`, `inceleyen` (takma ad, kişisel veri yok), `tarih`, `durum`, `gerekce`, `kaynak`, `rol`. `durum` şunlardan biridir: İncelenmedi, Doğrulandı, Yanlış pozitif, Yollama bulundu, Ek araştırma gerekli, Görüş ayrılığı var. `rol` `insan` ya da `yz` olur; yz kararı insan incelemesi sayılmaz.
- Diğer dosyalar: `kuyruk.json`, `inceleme_formu.csv`, `orneklemler/`.

## Eski dosyalar

`results/dogrulanan.json`, `adaylar_*.json`, `dogrulama/*`, `bulgular.json`, `teoremler.json`, `zaman.json`, `yollama_taramasi.json` ve `aym_iptal_*.json` dosyalarının yapısı değişmedi. Alan listeleri [AUDIT.md](AUDIT.md) ve [docs/YONTEM.md](docs/YONTEM.md) içindedir.
