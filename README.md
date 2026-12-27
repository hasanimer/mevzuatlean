<!-- Bu dosya docs/README.sablon.md dosyasından scripts/grafik_uret.py ile üretilir; elle düzenlemeyin. -->
<div align="center">

# [![MevzuatLean — Türk mevzuatında atıf ve yürürlük denetimi](docs/img/mevzuatlean-kapak.svg)](https://mevzuat.hasanimer.com/)

**[Platformu aç ↗](https://mevzuat.hasanimer.com/)**　·　[Mevzuat haritası](https://mevzuat.hasanimer.com/#/harita)　·　[Veri indir](https://mevzuat.hasanimer.com/#/indir)　·　[Çalıştırma](#çalıştırma)　·　[English ↗](README.en.md)

</div>

## Bir madde yürürlükten kalkınca ona yapılan atıflar ne olur?

MevzuatLean, kanun metinlerindeki atıfları izler. Hedef hüküm mülga görünüyorsa veya metinde bulunamıyorsa ilgili kaydı incelemeye alır. Lean 4, bu tespitin modellenen veriden çıkıp çıkmadığını denetler.

| Okunan kanun | Madde atfı | Kabul edilen bulgu | Tarama teoremi |
| ---: | ---: | ---: | ---: |
| **887** | **15.618** | **277** | **260** |

Ana tarama · 10–11 Aralık 2026 · Son inceleme 13 Aralık 2026 · [Bulgular](#ne-bulundu) · [Kanıtın kapsamı](#kanıt-nasıl-işliyor) · [Güvenilirlik](#ne-kadar-güvenilir) · [Sınırlar](#sınırlar)

13 Aralık’ta [yeniden taramada bulunan 36 aday](results/dogrulama/okuma_2026-12-13.json) incelendi. Kabul edilen 18 bulgu yukarıdaki toplama dâhil. Bunların 17’si için teorem üretildi. ML-A1195’in alıntısında hedef numarası görünmediği için bu kayda teorem bağlanmadı.

### Bir atfı izleyin

| Adım | İncelenecek metin | Sorulacak soru |
| :--- | :--- | :--- |
| **01　Kaynak** | [298 sayılı Kanun, m. 109](https://mevzuat.hasanimer.com/#/kanun/298/m/109) | Atıf hangi maddeye gidiyor? |
| **02　Hedef** | [Aynı kanun, m. 84](https://mevzuat.hasanimer.com/#/kanun/298/m/84) | Hedef metinde nasıl işaretlenmiş? |
| **03　Denetim** | [Lean modeli](MevzuatLean/Model.lean) | Kodlanan bilgi hangi sonucu veriyor? |

> [!IMPORTANT]
> **Kanıtın sınırı** · Lean, kodlanan veriyi denetler. Metnin doğru okunduğunu veya somut olayda hangi hükmün uygulanacağını garanti etmez. Bulgular araştırma amaçlıdır. Alıntı yapmadan önce [Resmî Gazete](https://www.resmigazete.gov.tr/) ve [Mevzuat Bilgi Sistemi](https://www.mevzuat.gov.tr/) üzerinden kontrol edin.

## Araştırma alanları

| Koleksiyon | İçerik |
| :--- | :--- |
| [Kanunlar](https://mevzuat.hasanimer.com/#/kanun) | Kanun ve madde araması, atıf ağı, bulgu kayıtları. Örnek arama için `657 m. 210` veya `TBK 344` yazın. |
| [Yönetmelikler](https://mevzuat.hasanimer.com/#/yonetmelik) | Dayanak hükümleri, ilişkili kanunlar ve [yönetmelik envanteri](results/yonetmelik/). |
| [Cumhurbaşkanlığı kararnameleri](https://mevzuat.hasanimer.com/#/cbk) | Madde metinleri ve [Lean ile denetlenen atıflar](MevzuatLean/Gen/CbkTeoremleri.lean). [1 sayılı CBK, m. 10](https://mevzuat.hasanimer.com/#/cbk/1/m/10) üzerinden inceleyin. |

<details>
<summary><strong>12 Aralık 2026 · Ek taramalar, yöntem ve inceleme araçları</strong></summary>

Bu katmanların sonuçları ana taramanın sayılarına eklenmez.

- **Web arayüzü** ([`web/`](web)): kanun ve madde düzeyinde arama (`657 m. 210`, `TBK 344`), bulgu başına kalıcı sayfa, mevzuat haritası, veri indirme (Excel, CSV, JSON, SQLite). Ekran görüntüleri: [`docs/ekran/`](docs/ekran).
- **Yönetmelikler** ([veri](results/yonetmelik/), [web arayüzü](web/README.md)). 12 Aralık 2026 envanterindeki 4.406 kaydın 4.401 metnine erişildi. 4.278 metin ayrıştırıldı. 1.925 aday ve 55 dil modeli bulgusu ayrı gösterilir. İki okumada görüş ayrılığı bulunan iki kayıt için teorem üretilmedi. 53 teorem yalnızca modellenen ilişkileri doğrular.
- **Ek okuma turu**: KHK, Cumhurbaşkanlığı kararnamesi, yönetmelik ve tüzüklerden çıkan 256 aday okundu; kodla kanıt denetiminden geçen ve iki okuyucunun gerçek dediği 81 kayıt `results/ek_okuma/` altındadır, ana sayılara eklenmez.
- **Genişletilmiş Lean modeli** ([WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md)): ek, geçici ve mükerrer madde, Türkçe harfli ekler, fıkra/bent yolu, yürürlük aralığı, ilga, iptal, yollama ve geçiş hükmü; bulgu başına kaynak atıf ilişkisini de içeren teoremler; negatif kontroller ve aksiyom denetimi.
- **Denetim motoru ve insan inceleme altyapısı** ([METHODOLOGY.md](METHODOLOGY.md), [`inceleme/`](inceleme)): 17 sorun türü, 8 soru, gerekçeli öncelik. 13 ve 28 Aralık 2026'da 31 tarama bulgusu (19 yollamasız, 12 yollamalı) tek bir hukukçu tarafından incelendi (25 Doğrulandı, 4 Yanlış pozitif, 2 Yollama bulundu; kanıtı ve öneriyi Claude hazırladı, 15'inde karar Claude'un önerisinin onayıdır). "Yanlış pozitif" kararı verilen 4 kayıt (ML-A173, ML-A174, ML-A183, ML-A1219) yukarıdaki 277 sayısının içindedir, düşülmedi: bu sayı taramanın çıktısını gösterir. 148 tarama bulgusunda (96 yollamasız, 52 yollamalı) yapay zekâ incelemesi vardır (`rol: yz`); bu, insan incelemesi sayılmaz. Altı kayıtta iki inceleme de vardır; diğer kayıtlar incelenmedi.
</details>

<a id="hat"></a>

## Metinden kanıta

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/hat-dark.svg">
  <img alt="Hat: kanun metninden Lean teoremine, her adımın sayısı" src="docs/img/hat-light.svg">
</picture>

911 kanun metni mevzuat.gov.tr'den indirildi (903 kanun numarası ve numarası çakışan 8 eski kanun; Anayasa bunların içindedir); 887 tanesi okunabildi (24 kanunun sayfası siteden boş geldi, [liste](results/okunamayan_kanunlar.json); bunların 22 tanesinin özgün metni TBMM'den alındı, [results/tbmm_kanunlar.json](results/tbmm_kanunlar.json)). Python 15.618 madde atfını çıkarır, hedefi mülga ya da var olmayan olanları aday yapar. Bir dil modeli her adayı kaynak ve hedef metnini okuyarak sınıflandırır. **Kabulü kod yapar:** atıf cümlesi, mülgalık kaydı ve varsa yollama metni kanun metninde birebir bulunmalıdır. Modelin ifade edebildiği bulgular için birer Lean teoremi üretilir: 277 bulgunun 260 tanesi. Kalan 17 bulgu teoremsiz listelenir.

## Ne bulundu

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/karar-dark.svg">
  <img alt="Karar dağılımı ve bulgu türleri" src="docs/img/karar-light.svg">
</picture>

277 bulgu, 134 kaynak kanunda ve 100 farklı hedef kanunda toplanıyor. Bulgu, aday kaydıdır: aynı kaynak madde aynı hedefi birden çok kez anarsa her anma ayrı sayılır; benzersiz kaynak madde-hedef çifti 272 tanedir (5 kayıt başka bir kaydın yinelemesidir). Her bulgunun önceliği yollama hükmüne göre belirlenir:

- **Yüksek, yollama bulunamadı (112 bulgu).** Atıf yapılan hüküm mülga ve atfı yeni hükme yönlendiren bir yollama yok.
- **Orta/Düşük, yollama var (165 bulgu).** Metin güncellenmemiş ama kaldıran kanundaki genel bir yollama hükmü (ör. 6100 m. 447/2, 5252 m. 3, 5320 m. 3, 5510 m. 104/1) uygulamada karşılıyor.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/ornek-dark.svg">
  <img alt="Örnek bulgu: 298 sayılı Kanun m. 109 mülga m. 84'e atıf yapıyor" src="docs/img/ornek-light.svg">
</picture>

### Hangi kanunlar öne çıkıyor

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/hedefler-dark.svg">
  <img alt="En çok kopuk atıf alan kanunlar" src="docs/img/hedefler-light.svg">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/kaldiran-dark.svg">
  <img alt="Kopukluğu en çok doğuran kanunlar" src="docs/img/kaldiran-light.svg">
</picture>

Kopukluk büyük kodlaşma dalgalarından sonra birikiyor: 2005 ceza reformu (5252, 5320), 2008 sosyal güvenlik reformu (5510; hedefler 506, 5434), 2011-2012 usul, ticaret ve sermaye piyasası kanunları (6100, 6102, 6362) ve 2018'deki KHK 703. Excel dosyasında her bulgunun atıf cümlesi, mülgalık kaydı, yollama metni ve Lean teoremi yan yana durur: [outputs/mevzuat-atif-denetimi.xlsx](outputs/mevzuat-atif-denetimi.xlsx).

### Anayasa

Anayasa (2709) hem atıf yapan hem atıf yapılan olarak taranır. İlk sürümde "Anayasa" kısa adı bir yer tutucuya bağlıydı ve Anayasaya yapılan atıflar çözülmüyordu; bu yüzden "Anayasanın 120 nci maddesi" ifadesindeki "120", cümlede önce geçen kanuna (4926) madde numarası olarak yapışabiliyordu (3713 m. 4: 4926'nın 120. maddesi yoktur; kayıt düzeltildi, kanun düzeyindeki bulgu geçerli). Düzeltilen ad çözümüyle Anayasaya 55 atıf çıkarılır (18 kaynak kanun); bu atıflar 61 madde numarası verir ve bunların 9 tanesi mülga bir Anayasa maddesine gider.

**Ayrıştırma bağımsız bir kaynakla sınandı.** Anayasa metninde 177 madde, 21 geçici madde ve 25 mülga madde var. Mülga maddelerden 21 tanesi "6771/16" notu taşır ve 6771 sayılı Anayasa değişikliği kanununun m. 16/E fıkrasındaki "yürürlükten kaldırılmıştır" listesiyle ([Resmî Gazete, 11/2/2017](https://www.resmigazete.gov.tr/eskiler/2017/02/20170211-1.htm), [`scripts/resmi_kaynak.py`](scripts/resmi_kaynak.py)) madde madde aynıdır. Kalan 4 mülga madde (52, 143, Geçici 4, Geçici 15) başka değişiklik kanunlarının notunu taşır. Tarayıcı da bağımsız iki gevşek düzenli ifadeyle sınandı: "Anayasa" sözcüğüyle birlikte mülga bir maddeye numarayla atıf yapan 5 ifadeden 5 tanesi tarayıcının adayları arasındaydı (kaçan yok; Anayasa dosyasındaki değişiklik kanunu dipnotu, Anayasa içi atıflar ve geçici maddeler bu sınamanın dışındadır). [`results/anayasa_kapsam.json`](results/anayasa_kapsam.json) bu sınamaları yeniden üretir.

**Bulgular.** Anayasayla ilgili 11 aday okundu: 4 bulgu, 2 belirsiz, 5 sahte. Dört bulgu da 6771 m. 16/E ile kaldırılmış, Cumhurbaşkanının göreve başladığı tarihte (9/7/2018, 6771 m. 18/a) yürürlüğe girmiş maddelere gidiyor; atıfta bulunan kanun hükümleri ise yürürlükte ve güncellenmemiş:

| Atıf yapan | Atıf yapılan (mülga) | Aynı konuyu bugün düzenleyen madde (okuma, yollama değil) |
|---|---|---|
| 2935 m. 4 | Anayasa m. 91 (kanun hükmünde kararname) | m. 119 (olağanüstü hâlde Cumhurbaşkanlığı kararnamesi) |
| 2935 m. 11/(p) | m. 121 | m. 119 (olağanüstü hâl) |
| 3346 m. 2 | m. 162 (bütçe) | m. 161 (bütçe) |
| 3713 m. 4/(d) | m. 120 | m. 119 (olağanüstü hâl ilanı) |

6771'de atıfları yeni hükme yönlendiren bir yollama yoktur; bu yüzden dördü de yollamasız bulgudur. Bulgu sayılmayan iki kayıt ayrıca not edilmiştir: Anayasa m. 174, mülga 743 sayılı Medeni Kanunun m. 110'una atıf yapar, ama "Anayasanın halkoyu ile kabul edildiği tarihte yürürlükte bulunan hükümlerini" korur (sabitlenmiş atıf) ve 743 m. 110'un karşılığı 4721 m. 143'te sürer; 7075 m. 1 ise 2016'da m. 120'ye göre ilan edilmiş belirli bir olağanüstü hâle (tarihsel olguya) atıf yapar. İkisi belirsiz sayıldı ([Belirsiz sayfası](outputs/mevzuat-atif-denetimi.xlsx)).


## Kanıt nasıl işliyor

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/lean-dark.svg">
  <img alt="Kanun verisi, sonuc fonksiyonu ve decide +kernel ile teorem; yanlış iddia derlenmez" src="docs/img/lean-light.svg">
</picture>

Her kanun bir değerdir ([MevzuatLean/Model.lean](MevzuatLean/Model.lean)); kural bir fonksiyondur:

```lean
def sonuc (k : Kanun) (a : Atif) : Sonuc :=
  if k.mulga then .kanunMulga else
  if a.madde == 0 then .tamam else
  if !k.okunabilir then .dogrulanamaz else
  match k.maddeler.bul a.madde with
  | none => .maddeYok
  | some m => if m.mulga then .maddeMulga else .tamam
```

**Teorem neyi kanıtlar.** Teorem, kanun metninden ayrıştırılmış veri üzerinde `sonuc` fonksiyonunun verdiği değeri Lean çekirdeğine hesaplatır. Verinin kanun metnine uygunluğu Lean'in dışındadır: Python ayrıştırmasına ve alıntıları kodla doğrulanan okumaya dayanır; beklenen sonuç ile madde ağacı aynı ayrıştırmadan üretilir.

Madde numarası `numara * 100 + ek harf sırası` olarak kodlanır (`m. 428` → `42800`, `m. 14/A` → `1401`). Teoremler [MevzuatLean/Gen/TaramaTeoremler.lean](MevzuatLean/Gen/TaramaTeoremler.lean) dosyasındadır: 115 mülga kanun, 131 mülga madde, 14 var olmayan madde. Teorem bulgu başınadır, önerme başına değil: 115 mülga kanun teoremi 37 ayrı hedef kanuna gider ve 260 teoremin ayrı (hedef, madde, sonuç) üçlüsü 149 tanedir. 17 bulgu teoremsizdir; hedef yanlış çözülmüş (aynı numaralı farklı kanun) ya da atıf ek/geçici maddeye gittiği için modelde ifade edilemez. Her push'ta GitHub Actions `lake build` çalıştırır ve `sorry`, `admit`, `native_decide` bulunmadığını denetler.

## Ne kadar güvenilir

### Ne kadarını yakalıyor

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/duyarlilik-dark.svg">
  <img alt="Hat öncesi bulunmuş atıf çiftlerinin hangi aşamada kaybolduğu" src="docs/img/duyarlilik-light.svg">
</picture>

Hat öncesi bulunmuş 38 atıf çiftinden (27 bulgu) 22 tanesi (%58) aday listesine girdi, 21 tanesi (%55) doğrulanan bulguya ulaştı; bulgu düzeyinde 19/27. Kaçan çiftlerin kaynak maddeleri okunarak üç neden bulundu: numarası yeni içerikle yeniden kullanılan madde (CMK m. 250), kanun numarası olup madde numarası olmayan atıf ("4926 sayılı Kanunda tanımlanan suçlar") ve kanunun yalnızca adıyla anıldığı atıf ("Bankalar Kanununun 22 nci maddesi"). **Bu yüzden bulgu listesi bir alt sınırdır, tam liste değildir.** Ölçüm: [`scripts/duyarlilik.py`](scripts/duyarlilik.py).

### "Yollama yok" ne kadar sağlam

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/yollama-dark.svg">
  <img alt="Yollamasız bulguların kaldıran metinle sınanması" src="docs/img/yollama-light.svg">
</picture>

Yollamasız 112 bulgunun 96 tanesinde kaldıran kanun ya da KHK metni okundu ve kaldırılan hükme ya da hedef kanuna değinen bir "atıf" cümlesi arandı; 12 tanesi Anayasa Mahkemesi iptalidir (metin yok, yollama beklenmez); 4 tanesinde kaldıran metin hiçbir kaynaktan alınamadı (4551 sayılı Kanun ve 7118 sayılı Kanun); orada arama kaynak kanunla sınırlıdır. Kaldıran metinler dört kaynaktan geldi:

- **mevzuat.gov.tr.** Kanun sayfası, Word ve PDF dökümleri; KHK'ler için de aynı site.
- **Resmî Gazete.** KHK 696, 6771 sayılı Anayasa değişikliği kanunu ve 2595 sayılı Kanun. 2595 için 15/2/1982 tarihli 17606 sayılı sayının taranmış arşiv PDF'i okundu: Resmî Gazetenin kendi metin katmanı ve OCR ile; belirleyici ifadeler sayfa görüntüsünden elle doğrulandı, iki OCR'da da yollama kalıbı çıkmadı ([`scripts/resmi_kaynak.py`](scripts/resmi_kaynak.py)).
- **T.C. Sağlık Bakanlığı sitesi.** KHK 560 (mevzuat.gov.tr'de yok). Sayfa Resmî Gazetenin kendisi olmadığı için metin külliyattaki 4250 sayılı Kanun notlarıyla ve TBMM'nin yayımladığı taranmış nüshanın m. 21 satırıyla çapraz sınandı; üçü de aynı çıktı ([`scripts/tbmm_khk.py`](scripts/tbmm_khk.py)).
- **TBMM.** mevzuat.gov.tr'de metni alınamayan 24 kanun için özgün metin.

TBMM metni kabul edildiği hâlidir; kanunun sonradan değişikliğiyle eklenen bir yollama (nadirdir) görünmez. Excel'deki "Yollama taraması" sütunu her kayıt için durumu ve okunan kaynağı gösterir ([`scripts/yollama_tarama.py`](scripts/yollama_tarama.py), [results/yollama_taramasi.json](results/yollama_taramasi.json)).

### Kapsam kararı

Kaldıran kanunun kendi geçici maddeleri, belirli bir tarihe bağlı süreli hükümler ve "yürürlükte iken" gibi bilinçli tarihî atıflar **sahte** sayıldı. Bu kararlar gerekçeleriyle [`results/dogrulama/cikti_*.json`](results/dogrulama) içinde durur. Kural dar okunursa bunların bir kısmı bulgu olabilir; bu "sınırda" kayıtların kaç tane olduğu sayılmadı.

## Hat öncesi bulgular

Hattan önce, 77 kanunda (ceza kanunları, TTK, İİK, SPK, Bankacılık, Orman, Devlet Memurları, İş, Avukatlık, Siyasi Partiler ve benzerleri; 91 metin indirildi, 14 tanesi boş geldi) ve 3 yönetmelikte 29 bulgu bulundu; bunlardan 1 tanesi sonradan belirsiz sayıldı, 28 bulgu kalıyor ([results/bulgular.csv](results/bulgular.csv), okunan metinlerin listesi: [results/hat_oncesi_kapsam.json](results/hat_oncesi_kapsam.json)). Bu küme de dil modeli okumasıdır: metinleri model okudu, yazar sistematik olarak okumadı. 25 bulgunun Lean teoremi var (29 teorem). Üç bulgu (CMK m. 250 anlam kayması: 3713 m. 20, CMK m. 85, 2803 Ek m. 5) Lean ile kanıtlanamaz, çünkü atıf yapılan madde yürürlüktedir, yalnızca içeriği değişmiştir (özel yetkili mahkemeler → seri muhakeme); bunun için bir kontrol teoremi vardır. Model "mülga mı, var mı" sorusunu yanıtlar, "aynı anlama mı geliyor" sorusunu yanıtlamaz.

**Belirsiz sayılan kayıt (bulgu 28).** 1136 m. 121/11 → m. 31 atfı önce bulgu sayılmıştı (m. 31, 5558/1 ile mülga). Kanunun dipnotlarına göre 5558/1, Anayasa Mahkemesinin 15/10/2009 tarihli E.2007/16, K.2009/147 sayılı kararıyla iptal edilmiştir; iptalin m. 31'i yeniden yürürlüğe sokup sokmadığı metinden anlaşılmıyor, mevzuat.gov.tr maddeyi hâlâ mülga gösteriyor. Kayıt belirsiz sayıldı ve teoremi kaldırıldı; taramadaki aynı atıf (aday 247) da belirsizdir. Duyarlılık ölçümünden de çıkarıldı.

**Zaman modeli.** [MevzuatLean/Zaman.lean](MevzuatLean/Zaman.lean) her mülga oluşa tarihini ekler (mülga tarihi, mülga edici hükmün **yürürlüğe girdiği** gündür, kabul tarihi değil). Böylece atıfın belirli bir günde geçerli olup olmadığı sorulur ve hangi günden beri kopuk olduğu hesaplanır. 23 bulgu için 103 teorem üretildi ([results/zaman.json](results/zaman.json)). Örnek: 5549 m. 19 ve 20 KHK 703 ile 9/7/2018'de mülga olmuştur (maddedeki not kabul tarihini, 2/7/2018'i gösterir).

## Dosyalar

| Amaç | Belgeler |
| --- | --- |
| Sonuçları incelemek | [Denetim](AUDIT.md) · [Sınırlar](LIMITATIONS.md) · [Veri sözlüğü](DATA_DICTIONARY.md) |
| Deneyi tekrarlamak | [Yeniden üretim](REPRODUCE.md) · [Mimari](ARCHITECTURE.md) · [Yol haritası](ROADMAP.md) |
| Kaynak göstermek | [Atıf bilgileri](CITATION.cff) · [Üçüncü taraf bildirimleri](THIRD_PARTY_NOTICES.md) |

<details>
<summary><strong>Tüm araştırma dosyalarını ve veri açıklamalarını göster</strong></summary>

| Dosya | İçerik |
|---|---|
| [docs/YONTEM.md](docs/YONTEM.md) | Yöntem ve şeffaflık: kim ne yaptı, yapay zekâ kullanımı, ne doğrulandı, bilinen sorunlar, düzeltme kaydı, yeniden üretilebilirlik |
| [LICENSE](LICENSE), [LICENSE-DATA.md](LICENSE-DATA.md) | Lisanslar: kod MIT, veri ve belgeler CC BY 4.0 |
| [results/aym_iptal_denetimi.json](results/aym_iptal_denetimi.json), [results/aym_iptal_okuma.json](results/aym_iptal_okuma.json) | Anayasa Mahkemesi iptali denetimi: işaretlenen kayıtlar ve kanıt pencereleri; her kaydın hedef metinden okunmuş kararı ve ikinci okuması |
| [results/dogrulama/ajan_kayitlari.json](results/dogrulama/ajan_kayitlari.json), [results/hat_oncesi_kapsam.json](results/hat_oncesi_kapsam.json) | Sınıflandırma ajanlarının kaydı (görev metni, model, süre) ve hat öncesi taramada okunan metinlerin listesi |
| [CITATION.cff](CITATION.cff) | Atıf bilgisi (yazar, sürüm, özet); GitHub'ın "Cite this repository" düğmesi bunu kullanır |
| [outputs/mevzuat-atif-denetimi.xlsx](outputs/mevzuat-atif-denetimi.xlsx) | Hukukçu için tek dosya: 277 bulgu, belirsiz kayıtlar, hat öncesi bulgular, okunamayan kanunlar, yöntem ve sınırlar |
| [results/dogrulanan.csv](results/dogrulanan.csv), [json](results/dogrulanan.json) | Bulgular: alıntılar, mülga eden, yollama, Lean teoremi; reddedilen kayıtlar nedenleriyle |
| [results/dogrulama/](results/dogrulama) | Her adayın kararı ve gerekçesi (`cikti_*.json`), girdi parçaları, ajan talimatı |
| `results/adaylar_tum.json`, `adaylar_v2.json`, `adaylar_v3.json` | **Doğrulanmamış** aday listeleri (kimlikler sürümler arasında sürekli) |
| [results/tarama_ozeti.json](results/tarama_ozeti.json), [results/yollama_taramasi.json](results/yollama_taramasi.json) | Tarama sayıları ve yollamasız bulguların kaldıran metin taraması |
| [results/numarasiz_atif_arama.json](results/numarasiz_atif_arama.json) | 3226 ve KHK 90 için madde numarasız atıf araması: her eşleşme ve kararı |
| [results/anayasa_kapsam.json](results/anayasa_kapsam.json), [results/resmi_kaynak.json](results/resmi_kaynak.json) | Anayasa kapsamı (ayrıştırma sınaması, atıf sayıları); Resmî Gazeteden alınan 6771, KHK 696 ve 2595 (taranmış PDF; OCR) ile Sağlık Bakanlığı sitesinden alınan KHK 560 metinlerinin adresi, indirme tarihi, bayt sayısı, sha256'sı ve metin özeti (KHK 560 sayfası her indirmede farklı bir `__VIEWSTATE` jetonu taşır, ham sayfanın sha256'sı yeniden üretilemez; kararlı özet metin özetidir) |
| [results/tbmm_khk.json](results/tbmm_khk.json) | KHK 560'ın TBMM kaydı (21. dönem: yeni döneme intikal; 22. dönem: 5179 sayılı Kanunla kanunlaştı) ve TBMM'ye sunulan taranmış nüshanın sınaması: m. 21'in 4250 satırı Sağlık Bakanlığı sayfası ve külliyatla aynı |
| [results/tbmm_kanunlar.json](results/tbmm_kanunlar.json), [results/cakisan_numaralar.json](results/cakisan_numaralar.json) | Boş gelen kanunların TBMM özgün metinleri ve numara çakışması kayıtları |
| [results/bulgular.csv](results/bulgular.csv), [results/zaman.json](results/zaman.json) | Hat öncesi bulgular (belirsiz sayılan kayıt dâhil, `durum` alanıyla) ve zaman modeli verisi |
| [docs/img/](docs/img) | Bu sayfadaki grafikler (açık ve koyu tema), `scripts/grafik_uret.py` üretir |

</details>

## Çalıştırma

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/rozetler-dark.svg">
  <img alt="Lean 4.36.0, 260 teorem, sorry yok, 277 bulgu, 887 kanun" src="docs/img/rozetler-light.svg">
</picture>


**Gereksinimler.** Lean için [elan](https://github.com/leanprover/elan) (sürüm `lean-toolchain` dosyasında; dış Lean paketi yok). Betikler için Python 3.11 ya da üstü; ek Python paketi yalnız Excel için gerekir (`openpyxl`). Ağ ve PDF adımları ayrıca `curl` ile poppler (`pdftotext`, `pdftoppm`) ister; OCR adımı macOS Vision ya da tesseract kullanır.

**Depoyu klonlayan herkes (külliyat gerekmez):**

```
lake build                                  # bütün teoremleri derler
lake env lean scripts/AksiyomDenetimi.lean  # bütün teoremlerin aksiyomları
python3 scripts/tutarlilik.py               # tutarlılık denetimi; külliyat ve openpyxl yoksa ilgili denetimleri atlar
uv run --with openpyxl python scripts/tutarlilik.py   # Excel denetimi dâhil
python3 scripts/grafik_uret.py              # grafikler, bu README ve docs/YONTEM.md
```

**Külliyatla (`corpus/`, git dışı; ağ gerektirenler işaretli):**

```
python3 scripts/tarama_tum.py liste         # kanun ve mülga kanun listeleri: corpus/_kanunlar.json, _mulga.json (ağ)
python3 scripts/tarama_tum.py indir         # kanun metinlerini mevzuat.gov.tr'den corpus/ altına indir (ağ)
python3 scripts/t3_cakisma.py               # numarası çakışan eski kanunların ikinci sürümü (ağ)
python3 scripts/tbmm.py                     # boş gelen kanunların özgün metni, TBMM'den (ağ)
python3 scripts/tarama_v2.py                # aday listesi
python3 scripts/dogrulanan_uret.py && lake build   # ajan kararlarını kabul et, teoremleri üret ve derle
python3 scripts/numarasiz_atif_arama.py     # 3226 ve KHK 90 için numarasız atıf araması
python3 scripts/resmi_kaynak.py             # 6771, KHK 696, 2595 (Resmî Gazete; 2595 taranmış PDF, OCR), KHK 560 (Sağlık Bakanlığı sitesi) (ağ)
python3 scripts/tbmm_khk.py                 # KHK 560'ın TBMM kaydı ve taranmış nüshasının sınaması (ağ)
python3 scripts/anayasa_kapsam.py           # Anayasa ayrıştırma sınaması ve Anayasaya atıf sayıları
python3 scripts/yollama_tarama.py           # yollamasız bulgular için kaldıran metin taraması (ağ)
python3 scripts/duyarlilik.py               # bilinen bulgularla ölçüm
python3 scripts/korpus_manifest.py          # külliyat sha256 manifesti (--dogrula: yerel külliyatı manifestle karşılaştır)
python3 scripts/xlsx_uret.py                # Excel (openpyxl gerekir)
```

`tarama_tum.py` komutunu `tara` kipiyle ya da argümansız çalıştırmayın: donmuş [results/adaylar_tum.json](results/adaylar_tum.json) dosyasını aday kimlikleri olmadan yeniden yazar ve ajan kararlarının bağlı olduğu kimlikler kaybolur. Mevzuat değiştiği için yeniden indirilen külliyat bu depodaki sayıları vermez (bkz. [Veri sürümü](#atıf-ve-yeniden-üretme)).

Maddeleri `scripts/parse.py` ayrıştırır, atıfları `scripts/scan.py` çıkarır; `scripts/fetch.py` hat öncesi taramadan kalan eski indirme betiğidir. Betiklerin tam dizini [scripts/README.md](scripts/README.md) dosyasındadır. Ajan adımı için talimat [results/dogrulama/TALIMAT.md](results/dogrulama/TALIMAT.md) dosyasındadır. Bu README üretilen bir dosyadır: metni [docs/README.sablon.md](docs/README.sablon.md) dosyasında düzeltin.

## Şeffaflık

Yalnızca kamuya açık mevzuat metinleri işlenir. Veri kümesi müvekkil verisi içermez.

Akademik kullanım için bilinmesi gerekenler; ayrıntısı [docs/YONTEM.md](docs/YONTEM.md) dosyasındadır.

- **Sınıflandırmayı bir dil modeli yaptı.** 1.230 adayı Claude okudu (`claude-sonnet-5-5`; Hermes Agent v1.0.0 (2026.9.24) ana oturumu ve 24 alt ajan). Her ajana verilen görev metni, model ve süre [results/dogrulama/ajan_kayitlari.json](results/dogrulama/ajan_kayitlari.json) dosyasındadır; tam oturum dökümleri depoda değildir. Betikler, Lean modeli ve belgeler de yazarın yönlendirmesiyle dil modeli tarafından yazıldı.
- **Bağımsız insan denetimi yoktur.** Ne taramadan gelen 277 bulgu ne de hat öncesi 28 bulgu yazar tarafından kanun metninden sistematik olarak okundu. Yalnız 31 tarama bulgusunu, Claude'un hazırladığı kanıt üzerinden, tek bir hukukçu inceledi; bağımsız ikinci inceleme yapılmadı.
- **Kod neyi denetler.** Alıntıların kanun metninde (boşluk ve dipnot imi farkı dışında) birebir bulunduğunu, madde sonuçlarının ayrıştırmayla tuttuğunu ve sayıların tutarlı olduğunu. Okumanın doğruluğunu denetlemez.
- **Duyarlılık ölçüldü, kesinlik ölçülmedi.** Bilinen 38 çiftin %55 kadarı bulguya ulaşıyor; 277 bulgunun kaçının doğru olduğu bağımsız bir örneklemle ölçülmedi. Duyarlılık ölçümü de bağımsız bir sınama kümesine dayanmaz: süzgeç aynı bulgularla ayarlandı ve o bulgular da dil modeli okumasıdır.
- **Ajan kararları yeniden üretilemez,** dosyada dondurulmuştur. Teoremler ve tutarlılık denetimi depodan, tarama ve kabul adımı külliyatla yeniden üretilir; külliyat depoda değildir.
- **Finansman ve çıkar.** Dış finansman alınmadı; yazar Legaluga adlı hukuki araştırma ürününün kurucusudur ([beyan](docs/YONTEM.md#9-finansman-ve-çıkar-beyanı)).
- **Düzeltmeler kayıtlıdır.** Geri alınan ve düzeltilen bulgular [düzeltme kaydında](docs/YONTEM.md#6-düzeltme-kaydı) durur.

## Sınırlar

En ağır üçü: liste bir alt sınırdır, yalnız madde düzeyi görülür ve Anayasa Mahkemesi iptalleri yalnız dipnottan denetlenmiştir.

- **Alt sınır, tam liste değil.** Numarası yeni içerikle yeniden kullanılan ya da karşılığı değişen ama mülga işareti taşımayan hükümler otomatik taramada görünmez.
- Yalnızca maddenin tamamı mülga olanlar yakalanır; bent ve fıkra düzeyi modellenmemiştir (DVNS Law fıkra düzeyini de modeller). Örnek: 4306 Geçici m. 1 (A) fıkrasının bazı bentleri güncel metinde yok, ama madde düzeyinde sahte görünür.
- **Anayasa Mahkemesi iptalleri yalnız dipnottan denetlendi.** Bir kaldırma hükmü sonradan iptal edilmişse hedef madde külliyatta hâlâ "mülga" notuyla durur; iptal yalnız dipnotta görünür ("yürürlükten kaldırılması iptal edilmiştir"). Tarama bu dipnotu okumaz; bu yüzden ayrı bir denetim yapıldı ([`scripts/aym_iptal_denetimi.py`](scripts/aym_iptal_denetimi.py)). Betik, hedef kanunda iptal dipnotu bulunan ya da kaldıran kanunun numarası bir iptal cümlesinin yakınında geçen kayıtları işaretler: 277 bulgudan 42, hat öncesi kümeden 5 kayıt (37 külliyat dosyası iptal dipnotu taşıyor, 3 ayrı karar). İşaretlenen 47 kayıt hedef metinden okundu ([results/aym_iptal_okuma.json](results/aym_iptal_okuma.json)); 46 tanesinde iptal başka bir madde, bent ya da ibareye aittir. Kalan bir kayıt hat öncesi bulgu 28'dir ve belirsiz sayıldı. Önceden 5977 m. 9 atfı da aynı nedenle belirsize alınmıştı (AYM E.2021/125, K.2023/213; KHK 703 m. 206/a). Sınırlar: denetim dipnota bakar, iptal kararlarının kendisini okumaz; hedef kanunu külliyatta olmayan kayıtları göremez (bilinen örnek: aday 116, hedef 7163); okumalar dil modeli okumasıdır ve 20 kayıt ikinci kez okundu, 1 kayıtta iki okuma ayrıştı. İptal kararlarının yürürlük tarihleri doğrulanmadı.

### Kapsam dışında kalanlar

- **Numarasız atıflar ve KHK'ler.** Tarama yalnızca madde numarası verilen ve hedefi kanun olan atıfları aday yapar: "3226 sayılı Kanun kapsamında" gibi madde numarasız atıflar ve KHK'lere yapılan atıflar taranmadı (mevcut adaylarda boş madde listesi yok). Tek istisna 6361 m. 52 ile birlikte kaldırılan iki metindir: 3226 sayılı Finansal Kiralama Kanunu ve 90 sayılı KHK. Bunlar için külliyatta numara ve ad araması yapıldı ([scripts/numarasiz_atif_arama.py](scripts/numarasiz_atif_arama.py), [results/numarasiz_atif_arama.json](results/numarasiz_atif_arama.json)): 3226 10, KHK 90 12 yerde geçiyor. Kaldırma listesi notları, kaldıran kanunun kendi geçici maddeleri, yetki kanunu ve genel ifadeler elenince yürürlükteki 4 atıf kaldı (5520 m. 12 ve 6802 m. 28; her ikisi de iki metni birden anar). Bunlar bulgu listesine elle eklendi (aday kimliği 1151-1154; Excel'de "madde numarasız; hedefli arama" diye işaretli). Aynı boşluk başka mülga kanunlar ve KHK'ler için de vardır; onlar taranmadı.
- **Anayasa.** Yalnızca "Anayasanın N inci maddesi" biçimli atıflar yakalanır; maddesiz anmalar ("Anayasada belirtilen"), Anayasa Mahkemesi kararlarına ve Anayasa değişiklik kanunlarının geçici maddelerine atıflar taranmadı. Sabitlenmiş atıflar (m. 174) ve tarihsel olguya atıflar (7075 m. 1) belirsiz sayıldı; bu ayrım hukuki yorum gerektirir. Anayasa maddelerinin kaldırılma tarihi (9/7/2018) 6771 m. 18'e ve Anayasa metnindeki yürürlük tablosuna dayanır; Lean zaman modeli yalnızca hat öncesi 29 bulguyu kapsar, Anayasa bulguları için tarih teoremi üretilmedi.
- **Kanun hükmünde kararnameyi kabul eden kanunlar.** Tarama, başka kanunları değiştiren kanunların atıflarını eler (değiştirme komutu atıf değildir). İlk sürümde adında "kanun hükmünde kararname" geçen her kanun bu sınıfa giriyordu; oysa KHK'yi kabul eden kanunların metni KHK'nin özgün hükümleridir. Bu hata lean-turkish-law karşılaştırmasında 7075 m. 1 ile fark edildi. Süzgeç düzeltildi ([`degistiren_mi`](scripts/tarama_v2.py)) ve bu 28 kanunun adayları okundu: 25 adaydan 1'i bulgu (4539 m. 3 → 1086 m. 465 ve 468), 1'i belirsiz (7075 m. 1), 23'ü sahte (kaldırma listeleri, değiştirme komutları, 3201 numara çakışması, ek maddenin madde sanılması). Adında "değişiklik yapılmasına" gibi ifadeler geçen kanunların 897 ham adayı hâlâ elenir ve okunmadı (230 tanesinin tek etiketi budur; süzgeç kalksa okumaya girecek aday sayısı 279 tanedir, çünkü kalanlar başka bir kuralla da elenir). Bu eleme bilinen bulgulardan hiçbirini kaybettirmedi (duyarlılık ölçümü), ama elenenler arasında bulgu olmadığını kanıtlamaz: 4539 m. 3 gibi özgün hükümler değiştiren kanunlarda da bulunabilir.
- İlk inceleme üç yönetmeliği kapsıyordu. Sonraki yönetmelik taraması ayrı bir veri kümesidir. Beş metne erişilemedi. Dayanağın saptanamaması tek başına geçersizlik anlamına gelmez.
- "Yollama bulunamadı" bir yokluk iddiasıdır (bkz. yukarıdaki grafik); başka kanunlardaki dağınık yollamalar kaçmış olabilir.

### Modelin ifade edemedikleri

- Lean teoremi, külliyattaki mülgalık işaretini kanıtlar; atıf cümlesinin doğru okunduğunu ya da yollama hükmünün hedefi gerçekten karşıladığını kanıtlamaz. Bunlar ajan okumasıdır, alıntıları kodla doğrulanmıştır.
- Ana tarama modeli ek, geçici ve mükerrer maddeleri ifade edemez; bunlara giden atıflar kabul edilir ama bu modelde teoremsizdir. Genişletilmiş model bu maddeleri ifade eder ([WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md)).
- Aynı numaralı farklı kanunlar (3392: 1938 ve 1987, 4749: 1945 ve 2002, 6326: 1954 ve 2012) hedefi yanlış çözebilir; böyle kayıtlar teoremsiz bırakıldı.

### Veri kaynağı

- **Numara çakışması.** 14 numara iki ayrı kanuna aittir (1960'ta numaralama yeniden başladı; ör. 3201: hem Emniyet Teşkilat Kanunu hem yurt dışı sürelerin borçlandırılması kanunu). Külliyat numaraya göre tek dosya tuttuğundan eski sürümler taranmamıştı. 8 tanesi indirilip kaynak olarak taranmaya katıldı (`3201t3` gibi anahtarla), 6 tanesi siteden alınamadı ([results/cakisan_numaralar.json](results/cakisan_numaralar.json)). Taramadan 7 yeni aday çıktı, 7 tanesi sahte çıktı (ek madde atfının yanlış ayrıştırılması, atfın eski seriye gitmesine karşın yeni seriye çözülmesi, tarihçe notu). Sayıyla yapılan atıflar hâlâ yeni seriye çözülür; eski seriye giden atıflar yanlış hedefe bağlanabilir.
- Aralıklı mülga başlıklar ("Madde 53 – 55") ayrıştırıcıda tek tek madde sayılmaz; 213, 1593 ve 6495 için sonuçlar ayrıca okundu.
- Veri tarihi 10-11 Aralık 2026; mevzuat sonradan değişir.

## Atıf ve yeniden üretme

**Atıf.** Bu depoyu bir yazıda kullanırsanız [CITATION.cff](CITATION.cff) dosyasındaki bilgiyi kullanın (GitHub'ın "Cite this repository" düğmesi bu dosyadan üretilir). Henüz sürüm etiketi yoktur; sayıları aldığınız commit'in karmasını da yazın (`git rev-parse HEAD`). Örnek:

```bibtex
@software{akin_mevzuatlean,
  author = {Akın, Hasan İmer},
  title  = {MevzuatLean: Türk kanunlarında mülga hükümlere kalmış atıfların {Lean} 4 ile kanıtlı denetimi},
  year   = {2026},
  url    = {https://github.com/hasanimer/mevzuatlean},
  note   = {Veri tarihi: 10-11 Aralık 2026; külliyat özeti: 55f7adeb4dff2a5a; commit: <karma>}
}
```

**Sayılar nereden geliyor.**

| Sayı | Kaynak |
|---|---|
| 277 bulgu (112 yollamasız, 165 yollamalı) | [results/dogrulanan.json](results/dogrulanan.json) (`kabul`) |
| 260 Lean teoremi | [MevzuatLean/Gen/TaramaTeoremler.lean](MevzuatLean/Gen/TaramaTeoremler.lean) (`lake build`) |
| 15.618 atıf, 2.957 ham aday | [results/tarama_ozeti.json](results/tarama_ozeti.json) |
| 1.230 okunan aday ve kararları | [results/dogrulama/](results/dogrulama) (`cikti_*.json`) |
| Duyarlılık (%58 aday, %55 doğrulanan) | `python3 scripts/duyarlilik.py` |

**Veri sürümü.** Bütün sayılar tek bir külliyat anlık görüntüsüne dayanır: mevzuat.gov.tr (10-11 Aralık 2026) ile TBMM, Resmî Gazete ve T.C. Sağlık Bakanlığı sitesinden tamamlayıcı metinler. Külliyat depoda yoktur; [results/korpus_manifest.json](results/korpus_manifest.json) her dosyanın sha256 değerini ve tek bir özet değerini içerir (1.137 dosya, 100 MB, özet 55f7adeb4dff2a5a...). Mevzuat değiştiği için külliyatı yeniden indirmek aynı sayıları vermez; `python3 scripts/korpus_manifest.py --dogrula` yerel külliyatın bu anlık görüntüyle aynı olup olmadığını söyler.

**Tutarlılık denetimi.** `python3 scripts/tutarlilik.py` makaleye girecek sayıların dosyalarla uyumunu denetler (salt okunur, birkaç saniye): her adayın kararı var mı, bulgu ve teorem sayıları kayıtlarla, README'yle, rozetle ve Excel'le aynı mı, alıntılar külliyatta birebir var mı, her madde sonucu ayrıştırmadan yeniden türetilince aynı mı, Lean'deki madde ağaçları ayrıştırmayla aynı mı, külliyat manifestle aynı mı, kaldıran metin kaynaklarının kayıtları ([results/resmi_kaynak.json](results/resmi_kaynak.json), [results/tbmm_khk.json](results/tbmm_khk.json)) birbiriyle, yollama taramasıyla ve külliyat dosyalarıyla tutarlı mı. Aynı betik [scripts/AksiyomDenetimi.lean](scripts/AksiyomDenetimi.lean) ile depodaki bütün Lean teoremlerinin aksiyomlarını sınar: hiçbiri `sorryAx` ya da `Lean.ofReduceBool` (`native_decide`) kullanmaz; eski modelde yalnız Lean'in yapılar için kendiliğinden ürettiği `injEq` eşitlikleri `propext` kullanır. Genişletilmiş model, CBK ve yönetmelik teoremleri Lean'in standart aksiyomlarına (`propext`, `Quot.sound`, `Classical.choice`) dayanabilir; bunların dışında aksiyom kullanılmaz. Başarısız bir denetimde çıkış kodu 1'dir. Denetim bulguların iç tutarlılığını ve külliyata uygunluğunu sınar; kanun metninin doğru okunduğunu ya da yollama hükmünün hedefi gerçekten karşıladığını sınamaz (bkz. [Sınırlar](#sınırlar)).

## Lisans

Kod [MIT](LICENSE), veri ve belgeler (`results/`, `outputs/`, `docs/`, bu README) [CC BY 4.0](LICENSE-DATA.md) lisanslıdır. Sonuç dosyalarındaki kanun metni alıntıları resmî metindir; lisans onlar üzerinde hak iddiası taşımaz.

## İlgili çalışmalar

[DVNS Law](https://github.com/dg996/dvns-law) ve ona ilham veren [Lexifina](https://github.com/lexifina/lean-us-law), MevzuatLean’in tasarımına yön verdi. Projenin Türkiye’deki başlangıç noktası, ceza mevzuatındaki [ilk bulgulardı](#hat-öncesi-bulgular).


---

<div align="center">

**[MevzuatLean ↗](https://mevzuat.hasanimer.com/)**　·　[Başa dön](#bir-madde-yürürlükten-kalkınca-ona-yapılan-atıflar-ne-olur)　·　[Atıf ve yeniden üretme](#atıf-ve-yeniden-üretme)

</div>
