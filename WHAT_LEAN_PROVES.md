# Lean neyi kanıtlıyor, neyi kanıtlamıyor

Bu belge `MevzuatLean.Hukuk` (genişletilmiş model) ve onun ürettiği bulgu teoremleri içindir. Sayılar ilk kez 12 Aralık 2026'da, `platform/genisletme` dalının commit edilmemiş çalışma ağacında (taban commit `70d29cf`) aşağıdaki komutlarla alındı; 13 Aralık 2026'da aynı komutlarla yeniden alındı (bulgu kümesi 259'dan 277'ye çıktıktan sonra). Bölüm 4'teki rastgele 10 teoremin elle karşılaştırması ilk tarihtedir. Hiçbir sayı elle yazılmadı; her birinin komutu yanında verilir.

Kısa cevap: Lean, **Python'un külliyattan çıkarıp Lean'e veri olarak yazdığı kayıtlar üzerinde**, modelin tanımladığı hesabın belirli bir sonuç verdiğini kanıtlar. Verinin metne uygunluğunu, atfın gerçekten o hükmü kastettiğini, yollamanın hukuki etkisini ve bulgunun hukuki önemini kanıtlamaz. 327 kaydın yalnız 31'i tek bir hukukçu tarafından incelendi ([LIMITATIONS.md](LIMITATIONS.md), bölüm 1); dil modeli (ajan) okumaları insan doğrulaması değildir.

## 1. Dört katman

### 1.1 Kaynak metinden çıkarılan veri (Python, kanıt dışı)

`scripts/gen_hukuk.py` ağ kullanmadan `corpus/*.txt` (mevzuat.gov.tr güncel metinleri, 10-11 Aralık 2026), `results/dogrulanan.json` ve `results/bulgular.json` dosyalarını okur ve şunları üretir:

| Veri | Nereden | Lean'deki karşılığı |
|---|---|---|
| Kaynak hükmün atıf listesi | Kaynak madde gövdesinden düzenli ifadelerle (`atiflari_cikar`; `scan.py` kuralının ek/geçici/mükerrer önekini ve norm türünü koruyan biçimi) | `KaynakHukum` (228 kaynak hüküm) |
| Madde durumu (yürürlükte / mülga / iptal) | Güncel metindeki nottan (`scan.isrep`, yalnız nottan oluşan gövde, aralık başlıkları "Madde 1 ilâ 96 – (Mülga: …)") | `MaddeKaydi.olaylar` (`yrr`, `mlg`, `ipt`) |
| Bütünüyle mülga norm | Ajan kaydındaki kaldıran hüküm alıntısı (kodla külliyatta aranmış) ya da hat öncesi için elle okunmuş tablo (`HAT_MULGA`) | `NormVerisi.olaylar = [giriş, ilga]` |
| Madde dizini tamlığı | `parse.py` başlık ayrıştırması; yalnız 1 normda (5237) tam dizin verildi | `NormVerisi.tamListe` |
| Yollama kaydı | Ajan kaydı (`yollama.hukum`) ya da hat öncesi bulgu metninden elle (`HAT_YOLLAMA`) | `Veritabani.yollamalar` (79 kayıt) |
| Hat öncesi kaynak-hedef çiftleri | `results/bulgular.json` serbest metninden elle yazılmış tablo (`HAT_ONCESI`) | `_ciftler` |

Bu katmandaki her hata (yanlış ayrıştırma, kaçırılan başlık, yanlış okunan yollama) teoreme aynen geçer; Lean onu yakalamaz.

### 1.2 Lean içinde kanıtlanan önermeler

**(a) Bulgu teoremleri** (`MevzuatLean/Gen/HukukTeoremleri.lean`, `Mevzuat.Hukuk.Teorem.ml_a*`, `ml_h*`). Her teorem bir bulgunun her (kaynak, hedef) çifti için en çok beş parçalı bir birleşimdir:

1. `kh_….atifVar hedef = true`: kaynak hükmün **çıkarılmış** atıf listesinde hedef var.
2. `kaynakDurumu db kh_….yer veriGunu = .yururlukte`: kaynak hüküm, veri gününde, güncel metne göre yürürlükte.
3. `hedefTespiti db hedef veriGunu = (durum, normDuzeyinde)`: hedefin durumu (`mulga`, `iptal`, `yok`) ve bunun norm düzeyinde mi belirlendiği.
4. `yollamaCozumu db hedef veriGunu = …`: kayıtlı bir yollamayla çözülüyorsa `.cozuldu "<dayanak>" none`, yoksa `.kayitYok`.
5. `atifSonucu db ⟨yer, hedef, veriGunu⟩ = …`: `.yollamaylaCozuldu …` ya da `.kopuk durum normDuzeyinde false`.

Kanıt yöntemi her teoremde `decide +kernel`'dir: Lean çekirdeği, veriden bu değerleri yeniden hesaplar.

**(b) Genel teoremler** (`MevzuatLean/Hukuk/*.lean`, 33 adet). Her veri için geçerlidir; örnekler:

- `Agac.bul_tam`, `Agac.bul_none`: sıralı arama ağacında arama doğru ve tamdır; arama `none` dönerse anahtar ağaçta yoktur.
- `MaddeNo.kod_birebir`: madde anahtarı (tür, numara, Türk alfabesindeki harf sırası) sınırlar içinde birebirdir; `harfSira_turkce`: `C < Ç < D`, `I < İ < J`, `S < Ş < T`.
- `aralik_ile_uyumlu`: tarihli giriş ve ilgada hüküm tam olarak `[giriş, ilga)` aralığında yürürlüktedir. `ilgadan_once_yururlukte`, `ilgadan_sonra_mulga`, `ertelenmis_iptal_oncesi/sonrasi`, `kaldirmanin_iptali_sonrasi`, `degisiklik_durumu_korur`.
- `tarihsiz_ilga_gecmiste_bilinmiyor`: günü bilinmeyen bir mülga notundan veri gününden önceki bir gün için sonuç çıkmaz (`bilinmiyor`). `tarihli_olaylar_belirli`: bütün olaylar tarihliyse durum hiçbir günde `bilinmiyor` olmaz.
- `eksik_norm_bilinmiyor`, `eksik_norm_kopuk_degil`, `eksik_listede_bulunamayan_madde_bilinmiyor`: eksik veri hiçbir zaman `kopuk` sonucu vermez.
- `yokluk_yalniz_tam_listede`: "yok" durumu yalnız tam norm listesinden, tam madde dizininden ya da tam fıkra/bent listesinden doğar.
- `kopuk_ise_yollama_kaydi_yok`, `yollamayla_cozulen_kopuk_degil`, `gecis_hukmu_varsa_kopuk_degil`.
- `eksik_yollama_listesi_kopukluk_kanitlamaz`: yollama listesi tam değilse `etkinKopukluk` hiçbir zaman `evet` olmaz. Bu, "yollama tespit edilemedi" ile "yollama yok kanıtlandı" ayrımının biçimsel karşılığıdır: üretilmiş verideki `yollamaListesiTam = false` olduğundan **hiçbir bulgu teoremi yollama yokluğunu kanıtlamaz**; `.kayitYok` yalnız "kayıtlı yollama bulunamadı" demektir.

**(c) Veri bütünlüğü teoremi** (1 adet, `n_kanun_5237_dizin`): tam dizinli tek normun (5237) madde ağacı sıralıdır ve her anahtar kaydın madde numarasının kodudur.

**(d) Çelişki teoremi** (1 adet, `celiski_ml_a1090`): bulgunun hedefi güncel metinde yürürlükte görünüyor. Bu bir bulgu teoremi değildir; bulgunun güncel metinle desteklenmediğini gösterir ve insan incelemesi ister (ayrıntı: bölüm 6).

### 1.3 Modelin varsayımları

- Bütün olaylar tarihsizdir (`none`) ve veri gününden (`veriGunu = 20261211`) önce gerçekleşmiş sayılır. Bulgu teoremleri yalnız veri günü içindir; geçmiş bir gün için model `bilinmiyor` verir (negatif kontrol `tarih_kaydir`: 291 bulgu teoreminin 291'i bir gün öncesi için reddedilir).
- Olay listesi kronolojik sıradadır; Lean bu sırayı denetlemez.
- `kaldirmaninIptali` olayı, kaldırılan hükmü yeniden yürürlüğe sokar. Bu hukuken tartışmalı bir sonuçtur; model yalnız bu varsayım altında hesap yapar. Üretilmiş veride bu olay hiç kullanılmadı (hat öncesi bulgu 28 bu yüzden teoremsizdir).
- Norm listesi ve yollama listesi tam değildir (`normListesiTam = false`, `yollamaListesiTam = false`). Madde dizini yalnız 5237'de tamdır; öteki 189 normda yalnız gereken maddeler veridedir ve bulunamayan madde `bilinmiyor` sayılır.
- Norm kimliği tür + numaradır; tertip verilmedi (`none`, her tertiple eşleşir).
- Fıkra ve bent modelde ifade edilebilir (`HukumYolu.fikra`, `bent`), ama üretilmiş veride hiç kullanılmadı: bütün atıflar madde ya da norm düzeyindedir.
- Yollamanın `yeni` karşılığı her kayıtta `none`dır (metinden çıkarılmadı). Yollama türü (`genel`/`belirtilmedi`) alıntıdaki "yapılmış sayılır" kalıbına göre seçilir.
- Geçiş hükmü modelde vardır, ama üretilmiş veride hiç geçiş hükmü kaydı yoktur.

### 1.4 Kanıt dışında kalan hukuki değerlendirmeler

- Atıf cümlesinin gerçekten bu hedefi kastettiği (numara çakışması, ad ile atıf, anlam kayması). Ör. hat öncesi bulgu 5'te "Bankalar Kanunu" adının 4389'a çözülmesi bir okumadır; ad bugün 5411 sayılı Kanunu da gösterebilir.
- Yollamanın bu atfı kapsadığı ve yeni karşılığın hangi hüküm olduğu. Kayıtlı yollamalar dil modeli okumasıdır ya da bulgu metninden elle alınmıştır; Lean yalnız kaydı çözümler. Ör. `5252 m. 3/1` (765 sayılı TCK'ya yapılan atıflar) 5237 hedefli kayıtlarda da kullanılmıştır; bu uygulama bir yorumdur.
- Kayıtlı yollama yoksa yollama bulunmadığı (kanıtlanmış değil, bkz. 1.2-b).
- Anayasa Mahkemesi iptallerinin ve kaldırmanın iptalinin hukuki etkisi; yürürlük ve kabul tarihleri.
- Bulgunun hukuki önemi, düzeltme gereği ve öncelik.
- `results/lean_teoremleri.json` içinde her kayıtta `insan_dogrulamasi = "incelenmedi"` yazar; bu alan inceleme kayıtlarından okunmaz. İnsan incelemeleri `inceleme/kayitlar.jsonl` dosyasındadır (28 Aralık 2026 itibarıyla 31 kayıt) ve teoremlerin kapsamını değiştirmez.

## 2. Sayılar (ayrı ayrı, komut çıktısından)

Komut 1: `python3 scripts/gen_hukuk.py` (çıktının ilk satırı, `results/lean_teoremleri.json` → `sayilar`):

```
{"bulgu_teoremi": 291, "celiski_teoremi": 1, "veri_butunlugu_teoremi": 1, "genel_teorem": 33, "benzersiz_onerme": 275, "benzersiz_atif": 311, "benzersiz_hedef": 252, "teoremi_olan_bulgu": 291, "teoremi_olan_ML_A": 266, "teoremi_olan_ML_H": 25, "teoremsiz_bulgu": 14, "atif_listesinde_bulunamayan_cift": 11, "eski_modelle_farkli_hedef_durumu": 0, "eski_modelde_teoremi_olmayan": 6, "tam_dizinli_norm": 1, "norm": 190, "kaynak_hukum": 228, "yollama_kaydi": 79}
```

Komut 2: `export PATH=$HOME/.elan/bin:$PATH; lake env lean scripts/AksiyomDenetimi.lean` (özet satırları):

```
TEOREM 822 AKSIYONA_DAYANAN 7
HUKUK_TEOREM 940 STANDART_AKSIYOMLU 681 AKSIYOMSUZ 259 YASAK 0
HUKUK_ANA_TEOREM 326
```

Komut 3: teorem dosyasından bağımsız yeniden sayım (Python, `MevzuatLean/Gen/HukukTeoremleri.lean` üzerinde `^theorem (\S+) :` … `:= by decide +kernel` blokları; önerme gövdesi boşlukları birleştirilerek karşılaştırıldı; `atifSonucu db ⟨yer, hedef, veriGunu⟩` parçaları ayrıştırıldı). Sonuç komut 1 ile aynıdır: 292 teorem (291 bulgu + 1 çelişki), 275 benzersiz önerme, 311 benzersiz (kaynak yeri, hedef) çifti, 252 benzersiz hedef, 291 teoremli bulgu kimliği. `tests/test_lean.py::test_benzersiz_onerme_sayisi_dosyadan` ve `test_aksiyom_denetimi` bu eşitlikleri her çalıştırmada denetler.

| Sayı | Değer | Tanım |
|---|---|---|
| Toplam teorem (kaynakta `theorem` ile yazılmış) | **326** | `HUKUK_ANA_TEOREM`: 291 bulgu + 1 çelişki + 1 veri bütünlüğü + 33 genel. `HUKUK_TEOREM 940` ise Lean'in ürettiği yardımcıları (`_proof_1_1`, `injEq`, `_simp_*`, denklem lemmaları) da sayar; teorem sayısı olarak kullanılmamalıdır. |
| Bulgu teoremi | **291** | `ml_a*` (266) + `ml_h*` (25); bulgu başına en çok bir teorem. |
| Benzersiz önerme | **275** | Ad dışında aynı olan bulgu teoremleri bir sayılır (bölüm 3). |
| Benzersiz atıf | **311** | (kaynak hüküm yeri, hedef) çiftleri; kaynak madde düzeyindedir. Kaynağı külliyatta olmayan tek çift (hat öncesi bulgu 16, yönetmelik) bir sayılır. |
| Benzersiz hedef | **252** | (norm kimliği, madde yolu ya da normun bütünü). |
| Teoremli bulgu | **291** | 306 kayıttan (277 ML-A + 29 ML-H); 14'ü teoremsiz, 1'i yalnız çelişki teoremi aldı. |
| Atıf sonucu parçası | 336 | 204 `yollamaylaCozuldu`, 132 `kopuk` (hepsi `yollamaYokluguKanitli = false`). `tamam` ve `bilinmiyor` hiçbir bulgu teoreminde yok. |
| Atıf ilişkisi parçası (`atifVar`) | 324 | 336 çiftin 11'inde hedef, kaynak hükmün çıkarılmış atıf listesinde bulunamadı; 1 çiftin kaynağı külliyatta yok. Bu 12 çiftte teorem atıf ilişkisini **içermez** (bölüm 6). |

Teoremsiz 14 kayıt (`teorem_yok_nedeni` alanı): 9 ML-A "aday hedefi yanlış çözülmüş veya numara çakışması"; ML-A1195 "atıf alıntısı hedef madde numarasını göstermiyor"; ML-H1-3 "anlam kayması: hedef (CMK m. 250) yürürlükte"; ML-H28 "bulgu belirsiz".

### Aksiyomlar

- `git grep -nwE "sorry|admit|native_decide|axiom" -- "*.lean"` boş döner. `git grep` yalnız git'e eklenmiş dosyaları tarar; `tests/test_lean.py::test_yasak_sozcuk_yok` dosya sisteminden tarar.
- `YASAK 0`: hiçbir `Mevzuat.Hukuk` sabiti `sorryAx`, `Lean.ofReduceBool` (native_decide), `Lean.trustCompiler` ya da projeye özgü bir aksiyoma dayanmaz.
- Kaynakta yazılmış 326 teoremin aksiyom dağılımı (ayrı bir `collectAxioms` betiğiyle sayıldı): 292 üretilmiş teorem `[propext]`; genel teoremlerden 24'ü `[propext]`, 8'i `[propext, Quot.sound]`, 1'i aksiyomsuz; veri teoremi aksiyomsuz. Bunlar Lean'in standart aksiyomlarıdır. **Eski modelden farkı:** eski modelin 392 proje teoremi hiçbir aksiyoma dayanmaz; yeni model `propext` kullanır (`decide` için gereken `Decidable` örnekleri ve `simp` üzerinden).
- `scripts/tutarlilik.py` eski modelin `TEOREM …` satırını ve genişletilmiş model, CBK ve yönetmelik kitaplıklarının `*_TEOREM … YASAK` satırlarını okur (13 Aralık 2026'dan beri); CI'daki "Aksiyom denetimi" adımı ve `tests/test_lean.py::test_aksiyom_denetimi` aynı denetimi yapar.

## 3. Teorem sayısı şişirilmiş mi?

291 bulgu teoremi 275 benzersiz önermeye karşılık gelir. 16 fazla teorem 15 kopya grubundandır (13 Aralık 2026'da eklenen 17 teoremin hiçbiri kopya değildir):

- 11 grup, aynı atfın hem hat öncesi bulgusu (ML-H) hem tarama bulgusu (ML-A) olarak kayıtlı olmasından: ML-A522/ML-H26, ML-A544/ML-H22, ML-A580/ML-H13, ML-A586/ML-H20, ML-A587/ML-H21, ML-A608/ML-H23, ML-A609/ML-H24, ML-A1076/ML-H18, ML-A226/ML-H17, ML-A336/ML-H29, ML-A343/ML-H14.
- 4 grup, aynı kaynak maddesinin farklı cümlelerinden (ya da aynı alıntıdan) gelen ayrı ML-A kayıtlarından: ML-A456/457, ML-A642/643/644, ML-A793/794, ML-A1074/1075. Model kaynağı madde düzeyinde tuttuğu (fıkra yok) için bu kayıtların önermeleri aynıdır.

Bu sayılar bilinçli olarak ayrı verildi: "teorem sayısı" bulgu kaydı sayısını, "benzersiz önerme" ise gerçekten farklı iddia sayısını gösterir. Bunun dışında yapay çoğaltma görülmedi; her teorem tek bir bulgu kimliğine bağlıdır (`results/lean_teoremleri.json`, `kimlik` → `teorem`, `dosya`, `satir`).

## 4. Çürütme denemesi (12 Aralık 2026; negatif kontroller 13 Aralık 2026'da yeniden çalıştırıldı)

Tablodaki sonuçlar o tarihlerin kaydıdır; iş ve test sayıları depo büyüdükçe değişir. Güncel sonucu komut verir. `corpus/` olmadan negatif kontrol betiği veri bozma adımlarını atlar ve 3 kontrol çalıştırır.

| Denetim | Komut | Sonuç |
|---|---|---|
| Derleme | `lake build` | `Build completed successfully (42 jobs).` Hukuk dosyaları `lake env lean` ile tek tek derlenince uyarı ya da hata yok. |
| Yasak sözcük | `git grep -nwE "sorry\|admit\|native_decide\|axiom" -- "*.lean"` ve izlenmeyen dosyalar için `grep -rnwE` | Boş. |
| Aksiyom | `lake env lean scripts/AksiyomDenetimi.lean` | `YASAK 0` (bölüm 2). |
| Negatif kontroller | `python3 scripts/lean_negatif_kontrol.py` | `11/11 negatif kontrol geçti`. |
| Tutarlılık | `uv run --offline --no-project --with openpyxl python scripts/tutarlilik.py` | `26 geçti, 0 başarısız, 0 atlandı`. |
| Python testleri | `uv run --offline --no-project --with pytest --with openpyxl python -m pytest tests -q -p no:cacheprovider` | `153 passed, 1 xfailed` (xfail: `test_kaynak_butunlugu.py`, kaynak_indir.py 404 sorunu, Lean dışı). |
| Eski dosyalar | `git status --short MevzuatLean` ve `git diff --stat` | Eski `Model.lean`, `Zaman.lean`, `Metin.lean`, `Bulgular.lean`, `Gen/Hedefler`, `Gen/Teoremler`, `Gen/ZamanTeoremleri`, `Gen/TaramaHedefler`, `Gen/TaramaTeoremler` değişmedi. Değişen izlenen dosyalar: `lakefile.toml` (yeni kitaplık), `scripts/AksiyomDenetimi.lean` (yeni bölüm; eski `TEOREM` satırının kapsamı `Mevzuat.Hukuk` dışında kalacak biçimde daraltıldı, değeri 790 olarak aynı), `.github/workflows/lean.yml`, `.gitignore`. |

Negatif kontrollerin her biri, bozulmuş veriyle yeniden üretilen `HukukVeri` ile değiştirilmemiş teorem dosyasını birlikte derler ve hedeflenen teoremin reddedildiğini denetler. Hata iletilerinin `decide` ret iletisi olduğu (sözdizimi hatası olmadığı) ayrıca elle bakılarak doğrulandı (`mulga_bayragi_cevir`, `kaynak_atif_sil`, `yollama_ekle`):

- değiştirilmemiş kontrol derlenir;
- hedef madde mülga → yürürlükte; hedef madde silindi (→ bilinmiyor); tam dizine olmayan madde eklendi; tam dizin bayrağı kaldırıldı; norm bütünüyle mülga sayılmadı; sahte genel yollama eklendi; bütün yollamalar silindi (28 Aralık 2026'daki çalıştırmada 166 teorem reddedildi); kaynak atıf listesinden hedef silindi: hepsinde hedef teorem reddedildi;
- değerlendirme günü bir gün geri alındı: 291 bulgu teoreminin 291'i reddedildi;
- elle yazılmış 5 yanlış iddia (tam dizinde olmayan madde yürürlükte; veride olmayan norm kopuk; tam olmayan listede "yollama yok"; geçmiş günde tarihsiz veriden "yok"; etkin kopukluk "evet") reddedildi, doğru karşılıkları derlendi.

**Rastgele 10 teoremin elle karşılaştırması** (tohum 20261212; ML-A90, ML-A1076, ML-A1019, ML-A587, ML-A650, ML-H4, ML-A26, ML-A576, ML-A629, ML-A114). Her biri için önerme, `results/dogrulanan.json` kaydı (kaynak, hedef, tür, karar, yollama) ve `corpus/` metni karşılaştırıldı. ML-A kayıtlarının hepsinde atıf alıntısı kaynak kanun metninde birebir bulundu, kaynak-hedef çifti ve yollama dayanağı kayıtla aynıydı. Görülen farklar:

- ML-A1019 (506 m. 140): karşılaştırma sırasında kayıt `maddeYok`, yeni model `mülga` diyordu. Metinde madde "Madde 98 ilâ 140 - (Mülga: 31/5/2006-5510/106 md.)" aralık başlığıyla mülgadır. Fark sistematikti ve 13 Aralık 2026'da eski modelde düzeltildi (bölüm 5); kayıt artık `maddeMulga`dır.
- ML-A576 (5651 m. 9): kayıt `maddeMulga`, yeni model `iptal` der; metindeki not "(İptal: Anayasa Mahkemesinin 11/10/2023 tarihli … Kararı ile)"dir. İnceltmedir, çelişki değildir.
- ML-A1076: 5237 m. 565 hedefine `5252 m. 3/1` yollaması uygulanır; 5252 m. 3 765 sayılı Kanuna yapılan atıfları düzenler. Lean bunu kayıttan alır; uygulanabilirliği kanıt dışıdır (1.4).
- ML-H4: bulgu metni "5320 m. 3 yalnızca 1412 sayılı CMUK'a yollamaları karşılıyor; 3005 için yollama hükmü bulunamadı" der; teorem `.kayitYok` verir, yani yollama yokluğunu kanıtlamaz. Doğru davranıştır.

## 5. Eski ve yeni modelin ilişkisi

- **Eski model** (`Mevzuat`, `Mevzuat.Zaman`, `Mevzuat.Tarama`; `Model.lean`, `Zaman.lean`, `Gen/*`): madde numarası düz bir sayıdır; ek, geçici ve mükerrer madde ile harfli ek ifade edilemez. Kanun "bütünüyle mülga" bayrağı ve madde ağacından `kanunMulga | maddeMulga | maddeYok | tamam` sonucu üretir. Atıf ilişkisi (kaynak metinde atfın bulunduğu) teoremde yer almaz; yollama modelde yoktur. 392 proje teoremi (260 tarama + 29 hat öncesi + 103 zaman), hepsi aksiyomsuz. Değiştirilmedi ve derlenmeye devam eder; `scripts/tutarlilik.py` onu denetler.
- **Yeni model** (`Mevzuat.Hukuk`): ayrı ad alanı ve ayrı kitaplık (`MevzuatLeanHukuk`). Eski modelin hiçbir tanımını içe aktarmaz ve hiçbir teoremini kullanmaz; iki model arasında Lean düzeyinde bir bağ (eşdeğerlik teoremi) **yoktur**. Bağ yalnız veri düzeyindedir: ikisi aynı `dogrulanan.json` ve `bulgular.json` kayıtlarından beslenir.
- Yeni modelin ekledikleri: norm türü (kanun, KHK, CBK, Anayasa …), madde türü ve Türkçe harf sırası, fıkra/bent yolu, yürürlük olayları (giriş, değişiklik, ilga, iptal, ertelenmiş iptal, kaldırmanın iptali), yarı açık yürürlük aralığı, yollama ve geçiş hükmü kayıtları, tamlık bayrakları ve üç değerli sonuç (`bilinmiyor`), kaynak hükmün atıf listesi.
- Karşılaştırma (`results/lean_teoremleri.json`, `eski_model_farki` alanı): ilk karşılaştırmada ML-A bulgu teoremlerinin 31'inde hedef durumu eski sonuçla uyuşmuyordu; hepsi eski `maddeYok`, yeni `mülga`ydı ve mülgalık bir aralık başlığından (506, 5434, 406, 1475, 1479 sayılı Kanunlar) okunmuştu. 13 Aralık 2026'da eski modelin ağaç üreticisi (`dogrulanan_uret.py`) aralık-mülga başlıklarını okuyacak biçimde düzeltildi; fark 0'dır. 6 ML-A bulgusu (ek/geçici madde hedefli ya da "ek 24 üncü madde" önekiyle yeniden çözülen) eski modelde teoremsizdi, yeni modelde teorem aldı. 11 `maddeMulga` kaydı yeni modelde `iptal` olarak inceltildi.

## 6. Bilinen zayıflıklar

- **Teoremler veriye göre totolojiktir.** Beklenen değer ve veri aynı Python çıkarımından gelir; teorem yalnız "bu veri üzerinde model bu sonucu verir" der. Negatif kontroller teoremlerin veriye duyarlı olduğunu gösterir, verinin doğru olduğunu göstermez.
- **12 çiftte atıf ilişkisi teoreme girmedi:** 11 çiftte (ML-H5: 5271 m. 128, 133, 135, 248 → 4389; ML-H6: aynı maddeler → 4926; ML-H10: 2559 m. 14 → 765; ML-H15: 5846 m. 36, 83 → 5680) kaynak metin hedefe numarayla değil adla ("Bankalar Kanunu", "Kaçakçılıkla Mücadele Kanunu", "Ceza Kanunu", "Basın Kanunu") atıf yapar ve çıkarıcının ad sözlüğünde bu adlar yoktur. ML-H16'nın kaynağı yönetmeliktir ve külliyatta yoktur. Bu teoremler yalnız hedefin durumunu ve yollama kaydını kanıtlar.
- **Çelişki:** ML-A1090'da (4046 m. 22 → 5434 ek m. 73) ajan hedefin 5510 m. 106 listesiyle mülga olduğunu kaydetmiş, ama güncel metinde ek m. 73'te mülga notu yoktur. Model bunu bulgu teoremi saymaz; `celiski_ml_a1090` hedefin güncel metinde yürürlükte göründüğünü kanıtlar. İnsan incelemesinde (28 Aralık 2026) kayıt "Doğrulandı": 5510 m. 106/8 5434'ün ek 72 ilâ ek 76 ncı maddelerini yürürlükten kaldırmıştır; eksik olan, güncel metindeki mülga notudur. Teorem değişmedi, çünkü model güncel metni okur.
- Tam madde dizini yalnız 5237'de verildi; öteki normlarda "madde yok" iddiası yapılmaz. Bir dizin ancak düz madde numaraları 1'den en büyüğe kadar boşluksuzsa tam sayılır (`gen_hukuk.dizin_kesintisiz`).
- Üretilmiş veride tarih yoktur; zamana bağlı sonuçlar (ör. ertelenmiş iptal) yalnız genel teoremlerde ve oyuncak örneklerde (`Ornekler.lean`, `tests/lean/altin_model.json`) sınanır.
- Başka bir projenin verisi bu modelde kullanılmadı; yeni model bağımsız bir doğrulama kaynağı değildir, aynı külliyat ve aynı ajan kayıtları üzerinde ikinci bir hesaptır.

## 7. Üç örnek teorem

Kayıtlı yollamayla çözülen atıf (ML-A1):

```lean
/-- ML-A1: 5774 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 1005 sayılı Kanun m. 2 var ∧ 5774 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 1005 sayılı Kanun m. 2 veri gününde mülga ∧ kayıtlı yollama (6495 m. 102/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1 :
    kh_kanun_5774_m8.atifVar ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5774_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6495 m. 102/2" none ∧
    atifSonucu db ⟨kh_kanun_5774_m8.yer, ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6495 m. 102/2" none := by decide +kernel
```

Kayıtlı yollaması olmayan, bütünüyle mülga kanuna atıf (ML-H4). `kopuk .mulga true false`: durum mülga, norm düzeyinde, yollama yokluğu **kanıtlı değil**:

```lean
/-- ML-H4: 5271 sayılı Kanun m. 331 metninden çıkarılan atıf listesinde 3005 sayılı Kanun var ∧ 5271 sayılı Kanun m. 331 veri gününde yürürlükte ∧ 3005 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h4 :
    kh_kanun_5271_m331.atifVar ⟨⟨.kanun, 3005, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5271_m331.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3005, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3005, none⟩, none⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5271_m331.yer, ⟨⟨.kanun, 3005, none⟩, none⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel
```

Ek madde kaynaklı, tam madde dizininde olmayan hedef (ML-A1074; eski modelde kaynak ek madde olduğu için ifade edilemezdi):

```lean
/-- ML-A1074: 1117 sayılı Kanun ek m. 2 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 426 var ∧ 1117 sayılı Kanun ek m. 2 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 426 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1074 :
    kh_kanun_1117_ek2.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_ek2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1117_ek2.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel
```

## 8. Yeniden üretme

```sh
export PATH=$HOME/.elan/bin:$PATH
python3 scripts/gen_hukuk.py               # corpus/ gerekir; ağ kullanmaz
lake build
lake env lean scripts/AksiyomDenetimi.lean
python3 scripts/lean_negatif_kontrol.py    # geçici dosyalar sistemin geçici klasöründe
uv run --offline --no-project --with pytest --with openpyxl python -m pytest tests -q -p no:cacheprovider
```
