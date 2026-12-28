# Yöntem ve şeffaflık

Bu belge, MevzuatLean'in sonuçlarını bir akademik çalışmada kullanmak isteyenler içindir. Hangi adımı kimin (kod, dil modeli, insan) yaptığını, neyin doğrulanıp neyin doğrulanmadığını, bilinen hataları ve sonuçların ne ölçüde yeniden üretilebildiğini yazar. Sayılar [README](../README.md) ile aynı kaynaktan üretilir.

## 1. Kim ne yaptı

| Adım | Yapan | Kayıt |
|---|---|---|
| Kanun metinlerinin indirilmesi ve ayrıştırılması | Python betikleri | [scripts/](../scripts/README.md), [results/korpus_manifest.json](../results/korpus_manifest.json) |
| Atıfların çıkarılması, aday listesi ({{atif}} atıf, {{ham}} ham aday) | Python betikleri (düzenli ifadeler) | [results/tarama_ozeti.json](../results/tarama_ozeti.json), `results/adaylar_*.json` |
| Adayların elenmesi (etiket politikası) | Python betiği. Elenen etiketler, hat öncesi bulguların hiçbirini elemeyecek biçimde seçildi; ilk 247 aday önceki süzgeçten gelir ([`tarama_tum.py`](../scripts/tarama_tum.py)) | [`scripts/tarama_v2.py`](../scripts/tarama_v2.py) (`ELE`, `politika`) |
| {{okunan}} adayın okunup sınıflandırılması | **Dil modeli** (`{{ak_ajan_model}}`; {{ak_arac}} alt ajanları) | [results/dogrulama/](../results/dogrulama) (`cikti_*.json`: karar ve gerekçe), [talimat](../results/dogrulama/TALIMAT.md), [ajan kayıtları](../results/dogrulama/ajan_kayitlari.json) |
| Kararın kabulü: alıntıların metinde aranması (boşluk ve dipnot imi farkı dışında birebir) | Python betiği | [`scripts/dogrulanan_uret.py`](../scripts/dogrulanan_uret.py), [results/dogrulanan.json](../results/dogrulanan.json) |
| Teoremlerin üretilmesi ve kanıtı | Python betiği üretir, Lean çekirdeği denetler | [MevzuatLean/Gen/](../MevzuatLean/Gen) |
| İlk {{katman1_kayit}} bulgunun (hat öncesi) bulunması ve doğrulanması | **Dil modeli**, aynı yöntemle; adayları betik çıkardı ([`scan.py`](../scripts/scan.py)). Yazar sistematik okumadı | [results/bulgular.csv](../results/bulgular.csv), [results/hat_oncesi_kapsam.json](../results/hat_oncesi_kapsam.json) |

## 2. Yapay zekâ kullanımı

- **Sınıflandırma.** {{okunan}} adayı Claude (Anthropic) okudu. Ana oturum {{ak_arac}} içinde `{{ak_model}}` modeliyle yürüdü; ilk 24 parça (`girdi_1..24.json`) {{ak_ajan}} alt ajana verildi (model `{{ak_ajan_model}}`, akıl yürütme düzeyi "{{ak_duzey}}"). Son {{son_tur_aday}} adayı (`cikti_25..29.json`, kimlik 1141-1193) alt ajan değil ana oturum okudu; kaydı `ajan_kayitlari.json` içindeki `ana_oturum_okumalari` bölümündedir (hangi mesajda yazıldı, hangi commit'te girdi). 13 Aralık 2026'da ayrıştırıcıdaki bir hata (gövdesi `\xa0` ile başlayan maddeler) düzeltilince taramanın bulduğu {{yeni_tur_aday}} yeni aday (`girdi_30..31.json`, kimlik 1194-1229) aynı talimatla iki Claude Code alt ajanına (model `claude-opus-5-5`) okutuldu; kaydı [okuma_2026-12-13.json](../results/dogrulama/okuma_2026-12-13.json) dosyasındadır. Talimat, her ajanın kaynak ve hedef kanun metnini külliyattan (bütünüyle mülga kanunlar için gerekirse mevzuat.gov.tr'den indirerek) okumasını, dört sınıftan birini seçmesini (`gercek_yollamasiz`, `gercek_yollamali`, `sahte`, `belirsiz`) ve gerekçesini yazmasını ister. Her aday bir kez okundu; ikinci okuma ve ajanlar arası uyum ölçümü yapılmadı.
- **Kayıtlı olanlar.** [results/dogrulama/ajan_kayitlari.json](../results/dogrulama/ajan_kayitlari.json): her alt ajana verilen görev ve bağlam metni, modeli, akıl yürütme düzeyi, başlama ve bitiş zamanı, çağrı sayısı. Ayrıca ajan talimatı, girdi parçaları (`girdi_1..24.json` ve `girdi_30..31.json`; son {{son_tur_aday}} adayın girdisi [results/adaylar_v3.json](../results/adaylar_v3.json) dosyasıdır) ve her adayın kararı ile gerekçesi.
- **Kaydedilmeyenler.** Tam oturum dökümleri depoda değildir (yazarın makinesindedir); ajanın hangi metni gerçekten okuduğu ayrıca kaydedilmedi. Talimat ajanlara depo dışındaki `~/Developer/AGENTS.md` dosyasını da okutur; o dosya depoda yoktur.
- **Kararlar sonradan düzenlendi.** `cikti_*.json` dosyaları saf ajan çıktısı değildir. Karar alanı {{kd_kayit}} kayıtta (kimlik 581, 782, 790, 792, 1077, 1078) git geçmişindeki ilk kayıttan sonra toplam {{kd_degisiklik}} kez değişmiştir. Her değişiklik; eski ve yeni karar, commit, değiştiren, zaman, kanıt ve gerekçeyle [results/dogrulama/karar_degisiklikleri.json](../results/dogrulama/karar_degisiklikleri.json) dosyasındadır. Özet: 782, 792, 1077 ve 1078'in git'teki ilk kaydı (`3345f08`) ajanlar çalışırken alınmış ara kopyadır; son kararı ajanın kendisi verdi (ajan dökümlerinde görünür). 790'ı (`91bd7c3`, gerekçede "Ana oturum düzeltmesi" notu var) ve 581'i (`09a4e8a`) ana oturum değiştirdi. 581 yazarın seçimiyledir; 790 için yazar onayı kayıtlı değildir. Gerekçe ya da alıntı metni de {{kd_metin}} kayıtta düzeltildi; bunlardan yalnız {{kd_metin_ana}} tanesinin ana oturumdan geldiği ayrılabildi, kalanında ajan ara kopyası ile ana oturum yamaları ayrılamıyor (kayıtlı değil).
- **Talimatın sürümü.** Depoda talimatın tek sürümü vardır (commit `83ab738`). İlk okuma turundan sonra yazılmıştır (içindeki "ilk turdan" notları bunu gösterir) ve sonraki turlar için güncellenmemiştir. İlk turda ve sonraki küçük turlarda ajanlara ayrıca yönerge verildiyse bunlar kayıtlı değildir.
- **Geri çekilen sayı.** README bir dönem, sahte sayılan kayıtlardan "yaklaşık 90-100" tanesinin sınırda olduğunu söylüyordu. Bu sayının ajan raporlarında ya da oturum kaydında dayanağı bulunamadı; ana oturumun yazdığı metinde ortaya çıkmıştı. Sayı kaldırıldı: sınırda kayıtların sayısı bilinmiyor.
- **Kod ve belgeler.** Python betikleri, Lean modeli, README ve bu belge yazarın yönlendirmesiyle dil modeli tarafından yazıldı: betikler, Lean modeli ve README'nin ilk hâli {{ak_arac}} ana oturumunda; bu belge, README'nin 11 Aralık 2026 tarihli düzeltmeleri ve CI düzeltmesi Claude Code ile.
- **İlk {{katman1_kayit}} bulgu.** Hat öncesi küme de aynı yöntemle, dil modeli okumasıyla bulundu ve doğrulandı; yazar bunları da kanun metninden sistematik olarak okumadı. Bu taramada {{ho_kanun}} kanun metni indirildi ({{ho_dolu}} tanesi dolu, {{ho_bos}} tanesinin sayfası boş geldi) ve {{ho_yonetmelik}} yönetmelik okundu ([liste](../results/hat_oncesi_kapsam.json)). Bunlardan {{katman1_belirsiz}} tanesi (bulgu 28) Anayasa Mahkemesi iptali denetiminden sonra belirsiz sayıldı; {{katman1_bulgu}} bulgu kalıyor.
- **Anayasa Mahkemesi iptali denetimi.** İşaretlenen {{aym_okunan}} kaydı iki alt ajan (Claude Haiku 5.5, Claude Code) hedef metinden okudu; {{aym_ikinci}} kaydı, ilk sonucu görmeyen üçüncü bir alt ajan (Claude Sonnet 5.5) yeniden okudu. Denetim betiğini bir alt ajan (Claude Sonnet 5.5) yazdı. Okumalar ve görev metinleri [results/aym_iptal_okuma.json](../results/aym_iptal_okuma.json) dosyasındadır.

Dil modeli kararı tek başına bulgu saymaz: kabulü kod yapar (bölüm 3). Ama kodun denetlediği şey alıntının metinde bulunmasıdır, okumanın doğruluğu değil. Son durumda kod hiçbir "gerçek" kararını reddetmemiştir ({{bulgu}}/{{bulgu}}): ajanlar aynı kontrolü işi bitirmeden kendileri koşturur ([`kanit_kontrol.py`](../scripts/kanit_kontrol.py)).

## 3. Ne doğrulandı, ne doğrulanmadı

| İddia | Nasıl denetlendi | Denetlenmeyen |
|---|---|---|
| Atıf cümlesi kaynak kanunda geçiyor | Kod: alıntı külliyatta birebir aranır | Cümlenin gerçekten o hedefe atıf yaptığı (ajan okuması) |
| Hedef madde ya da kanun mülga | Kod: mülgalık notu külliyatta birebir aranır; madde sonucu ayrıştırmadan yeniden türetilir | Notun güncelliği; kaldırmanın sonradan iptal edilip edilmediği (bölüm 5) |
| Hedef madde hiç yok | Kod: ayrıştırılan madde listesinde yok | Ayrıştırıcının maddeyi kaçırmış olması |
| Yollama hükmü var | Kod: yollama alıntısı külliyatta birebir aranır | Yollamanın bu atfı gerçekten karşıladığı (ajan okuması) |
| Yollama hükmü yok | Kaldıran metin okundu ({{yol_okunan}} kayıt), "atıf" cümlesi arandı; {{yol_aym}} kayıt Anayasa Mahkemesi iptalidir | Başka kanunlardaki dağınık yollamalar; bu bir yokluk iddiasıdır |
| Teorem doğru | Lean çekirdeği (`decide +kernel`); `sorry`, `native_decide` ve proje aksiyomu yok | Teoremin dayandığı verinin kanun metnine uygunluğu |
| Sayılar birbiriyle tutarlı | [`scripts/tutarlilik.py`](../scripts/tutarlilik.py) | Sayıların hukuken doğru olduğu |

"Birebir" arama boşlukları tek boşluğa indirir, satır sonu tiresini ve `[12]` gibi dipnot imlerini siler. Atıf alıntısı yalnız kaynak kanunda aranır; mülgalık ve yollama alıntısı ise külliyattaki herhangi bir metinde bulunabilir (ör. hedefi kaldıran kanunda).

**Bağımsız insan denetimi yoktur.** Ne taramadan gelen {{bulgu}} bulgu ne de hat öncesi {{katman1_bulgu}} bulgu yazar tarafından kanun metninden sistematik olarak okunmuştur. 13 ve 28 Aralık 2026'da 31 tarama bulgusu (19 yollamasız, 12 yollamalı) yazar tarafından incelendi: Claude her kayıt için kanun metinlerinden ve gerektiğinde Resmî Gazete, TBMM ve Anayasa Mahkemesi kaynaklarından kanıt ve öneri hazırladı; yazar 16 kaydı kanıtı okuyarak, 15 kaydı Claude'un önerisini onaylayarak karara bağladı (`inceleme/kayitlar.jsonl`, `rol: insan`). Sonuç 25 Doğrulandı, 4 Yanlış pozitif ve 2 Yollama bulundu'dur; yanlış pozitif kayıtlar {{bulgu}} sayısından düşülmemiştir. Ayrıca yollamasız 112 bulgunun 96'sı ve 52 yollamalı bulgu Claude alt ajanlarınca incelendi (`rol: yz`; altısında yazarın kararı da vardır); bunlar insan incelemesi sayılmaz ve bulgu sınıflandırmasını değiştirmez. Bu, bağımsız bir ikinci inceleme değildir. Bütün bulgular dil modeli okumasına ve yukarıdaki kod denetimlerine dayanır. Bu 31 kayıt dışında insan eliyle doğrulanmış bir küme yoktur.

**Teorem neyi kanıtlamaz.** Teorem "külliyattan ayrıştırılan veride bu hedef mülga ya da yok" önermesini kanıtlar. Beklenen sonuç ile madde ağacı aynı ayrıştırmadan üretilir; bu yüzden teorem ayrıştırma hatasını yakalamaz, yalnız veri ile iddianın birbirini tuttuğunu çekirdeğe denetletir. {{teorem}} teoremin {{sonuc_kanun}} tanesi "kanun bütünüyle mülga" türündedir; bunlarda madde ağacı yoktur, hedef "mülga" sabitiyle tanımlanır ve teorem yalnız bu sabiti doğrular. Kanunun mülga olduğu bilgisi alıntıya dayanır.

## 4. Ölçülen ve ölçülmeyen hata

- **Duyarlılık (ölçüldü).** Hat öncesi bulunmuş {{cift}} atıf çiftinden {{cift_aday}} tanesi ({{yuzde_aday}}) aday listesine girdi, {{cift_dogrulanan}} tanesi ({{yuzde_dogrulanan}}) bulguya ulaştı. Ölçüm kümesi küçüktür ve hat öncesi taramada okunan {{ho_dolu}} kanundan gelir; külliyatın tamamını temsil ettiği gösterilmemiştir. Altın standart da değildir: bu küme de dil modeli okumasıdır, insan eliyle doğrulanmamıştır. Bağımsız bir sınama kümesi de değildir: atıf çıkarıcı ve süzgeç bu bulgular üzerinde geliştirilmiş, eleme etiketleri bu kümeden hiçbir bulguyu elemeyecek biçimde seçilmiştir. Bağımsız bir kümede duyarlılık daha düşük çıkabilir. Liste bu yüzden bir **alt sınırdır**.
- **Sayım geçmişi.** Kod yorumlarında bir dönem "bilinen 31 bulgu" yazıyordu. Bu, ana oturumun 11 Aralık 2026'da ilk kontrol için elle yazdığı 31 satırlık (kaynak kanun, hedef kanun, madde) listeydi; bulgu sayısı değildi. Ölçüm sonra {{cift}} atıf çiftine ({{cift_bulgu}} bulgu) oturtuldu ve yorumlar güncellendi. {{katman1_bulgu}} bulgu ile {{cift_bulgu}} bulgu arasındaki fark yönetmelik katmanındaki bulgudur; yönetmelik metni külliyatta yoktur, ölçüme girmez.
- **Kesinlik (ölçülmedi).** {{bulgu}} bulgunun kaçının gerçekten kopuk atıf olduğu insan eliyle okunan bir örneklemle ölçülmemiştir. Bilinen işaretler: bir bulgu sonradan geri alındı (5977 m. 9), bir kaydın yollama sınıfı düzeltildi (2918 m. 125), 765 sayılı Kanuna ilişkin kaldırma ve yollama hükümleri düzeltildi, hat öncesi kümeden bir bulgu Anayasa Mahkemesi iptali nedeniyle belirsize alındı (bulgu 28), yazarın incelediği 31 bulgunun 4'ü yanlış pozitif çıktı. Bu 31 bulgu rastgele seçilmediği için bu orandan kesinlik hesaplanamaz.
- **Ret kararları (sistematik sınanmadı).** {{sahte}} "sahte" ve {{belirsiz}} "belirsiz" kararın doğruluğu sınanmamıştır; yanlış reddedilmiş bulgu olabilir. Tek veri: aday listesine giren {{cift_aday}} hat öncesi çiftten {{cift_dogrulanan}} tanesi bulguya ulaştı, kalanı "belirsiz" kararıyla dışarıda kaldı.
- **Elenen adaylar (okunmadı).** Etiket politikasıyla elenen adaylar okunmadı; yalnız değiştiren kanun süzgeci kalksa {{dk_sirf}} aday okumaya girerdi.
- **Sayım birimi.** {{bulgu}} bulgu aday kaydıdır; benzersiz kaynak madde-hedef çifti {{bulgu_cift}} tanedir. {{teorem}} teoremin ayrı önermesi {{teorem_onerme}} tanedir.

## 5. Bilinen sorunlar

1. **Anayasa Mahkemesi iptalleri yalnız dipnottan denetlendi.** Kaldırma hükmü iptal edilmiş bir hedef külliyatta hâlâ "mülga" görünür. [`scripts/aym_iptal_denetimi.py`](../scripts/aym_iptal_denetimi.py) iptal dipnotlarına bakarak {{aym_isaretli}} bulguyu ve {{aym_hat}} hat öncesi kaydı işaretledi; {{aym_okunan}} kayıt okundu, {{aym_kapsam_disi}} tanesinde iptal başka bir hükme aitti. Denetim iptal kararlarını okumaz ve hedefi külliyatta olmayan kayıtları göremez (bilinen örnek: aday 116).
2. **Bulgu 28 belirsiz sayıldı.** 1136 m. 121/11 → m. 31 atfında hedef maddeyi kaldıran 5558/1, AYM E.2007/16, K.2009/147 ile iptal edilmiştir; iptalin etkisi metinden anlaşılmıyor. Taramadaki aynı atıf (aday 247) da belirsizdir; iki küme artık çelişmiyor. İki okuyucudan biri "belirsiz", biri "iptal kapsamında" dedi; yazar belirsiz saymayı seçti.
3. **Yinelenen kayıtlar.** {{bulgu}} kaydın {{bulgu_yinelenen}} tanesi başka bir kaydın yinelemesidir (aynı kaynak madde-hedef çifti); benzersiz çift {{bulgu_cift}} tanedir.
4. **Teoremsiz bulgular.** {{teoremsiz}} bulgunun teoremi yoktur (ek, geçici ya da mükerrer madde; aynı numaralı farklı kanun).
5. **Madde düzeyi.** Fıkra ve bent düzeyindeki kaldırmalar görülmez.

Tam liste: [README, Sınırlar](../README.md#sınırlar).

## 6. Düzeltme kaydı

Bulguları, kararları, yayımlanan sayıları ya da dayanak metinleri değiştiren düzeltmeler (11-28 Aralık 2026; `git show <karma>` ayrıntıyı verir):

| Commit | Düzeltme |
|---|---|
| `9cdf0c1` | Tarama süzgeci düzeltildi. |
| `399fcef` | 765 sayılı Kanunu kaldıran hüküm ve yollama maddeleri düzeltildi (5252 m. 12/b, m. 3). |
| `3345f08` | Üç yeni aday (1141-1143) sahte olarak kaydedildi; mevcut kararlar değişmedi. |
| `cb4f7b3` | Tam külliyat sonuçlarıyla birlikte beş kararın son hâli kaydedildi (kimlik 782, 790, 792, 1077, 1078); ajan ara kopyasından farkı [karar_degisiklikleri.json](../results/dogrulama/karar_degisiklikleri.json) dosyasındadır. |
| `91bd7c3` | 2918 m. 125 kaydı yollamasızdan yollamalıya alındı. |
| `5d19663` | "Anayasa" kısa adının çözümü düzeltildi (3713 m. 4 kaydı); Anayasa taramaya katıldı. |
| `f204b76` | Süzgeç, KHK'yi kabul eden kanunları yanlışlıkla eliyordu; düzeltildi, 4539 m. 3 bulgusu eklendi. |
| `09a4e8a` | 5977 m. 9 bulgusu Anayasa Mahkemesi iptali nedeniyle geri alındı, belirsiz sayıldı. |
| AYM iptali denetimi | Hat öncesi bulgu 28 (1136 m. 31) belirsiz sayıldı; teoremi kaldırıldı ve duyarlılık ölçümünden çıkarıldı. Taramadan gelen bulguların hiçbiri değişmedi. |
| PR #9 (13 Aralık) | Aralık başlığıyla mülga 31 kayıt `maddeYok` yerine `maddeMulga` sonucunu aldı; ek okumada kaldırma ifadesi içermeyen 17 kayıt kabulden düştü; bulgu sayısı değişmedi. |
| 36 yeni aday (13 Aralık) | Ayrıştırma düzeltmesinin bulduğu 36 aday okundu; 18'i kodla kabul edildi ve ana kümeye eklendi (259 → 277). |
| 7397 metni (28 Aralık) | TBMM'deki PDF'i baştan sona görüntü olan 7397 sayılı Kanun, Türkçe verisi olmayan OCR ile okunmuştu; 'atıf' sözcüğü o metinde aranamıyordu. Metin Türkçe OCR ile yenilendi, ikinci bir OCR motoruyla karşılaştırıldı, kaldırma ve geçiş hükümleri sayfa görüntüsünden Claude tarafından okundu: yollama yine bulunmadı, ML-A219 ve bulgu sayısı değişmedi. Külliyat özeti yenilendi; manifestte eksik kalan 6455 sayılı Kanun metni de eklendi. |

Sayılar commit'ten commit'e değişir. Bir yazıda kullanılan her sayı, alındığı commit'in karmasıyla birlikte verilmelidir.

## 7. Yeniden üretilebilirlik

| Düzey | Ne yeniden üretilir | Ne gerekir |
|---|---|---|
| A. Depodan | Bütün teoremlerin derlenmesi ve aksiyom denetimi; sayıların dosyalar arası tutarlılığı; grafikler, README ve bu belge | Depo, elan, Python (Excel denetimi için `openpyxl`) |
| B. Külliyatla | Aday listesi, kabul adımı, alıntı denetimleri, madde sonuçları | A + külliyat anlık görüntüsü (depoda yok) |
| C. Yeniden üretilemez | Ajan kararları (dil modeli belirlenimci değildir; kararlar dosyada dondurulmuştur) ve mevzuat.gov.tr'nin 10-11 Aralık 2026'daki hâli | — |

- **Külliyat depoda değildir.** Kamuya açık resmî metinlerden oluşur ({{korpus_dosya}} dosya); depoda yalnız sha256 manifesti vardır (özet `{{korpus_ozeti}}`). Anlık görüntü henüz kalıcı bir arşive konmamıştır. Metinler yeniden indirilirse mevzuat değiştiği için aynı sayılar çıkmaz; `python3 scripts/korpus_manifest.py --dogrula` farkı gösterir.
- **Ajan adımı yinelenirse** kararlar değişebilir. Yinelemek isteyen için talimat ve aday listeleri depodadır; ajanın okuduğu kanun metinleri ise külliyattadır, yani yineleme külliyat anlık görüntüsünü de gerektirir. Sonuçların bu depodakilerle karşılaştırılması bir uyum ölçümü verir. Böyle bir ölçüm yapılmamıştır.
- **Sürüm.** Henüz sürüm etiketi ve kalıcı tanımlayıcı (DOI) yoktur.

## 8. Akademik kullanım için öneriler

- Sayıları "en az" diye sunun; liste alt sınırdır.
- {{bulgu}} bulguyu "dil modeliyle sınıflandırılmış, alıntıları kodla doğrulanmış" diye niteleyin; "insan eliyle doğrulanmış" demeyin. Bu nitelik hat öncesi {{katman1_bulgu}} bulgu için de geçerli değildir.
- Tek bir bulguya dayanacaksanız atıf cümlesini, mülgalık notunu ve varsa iptal dipnotunu Resmî Gazete ya da mevzuat.gov.tr'den kendiniz okuyun.
- "Lean ile kanıtlandı" ifadesini bölüm 3'teki sınırla birlikte kullanın.
- Commit karmasını ve külliyat özetini (`{{korpus_ozeti}}`) yazın.

Bu çalışma bir deneydir, hukuki görüş değildir.

## 9. Finansman ve çıkar beyanı

- **Finansman.** Dış finansman alınmadı. Maliyet yazarın kendi Anthropic API kredisi ve aboneliklerinden karşılandı.
- **Çıkar beyanı.** Yazar, Legaluga adlı hukuki araştırma ürününün kurucusudur. Çalışmada Legaluga MCP sunucusu {{lg_cagri}} kez çağrıldı (mevzuat ve Anayasa Mahkemesi kararı araması; kayıt: [ajan_kayitlari.json](../results/dogrulama/ajan_kayitlari.json), `legaluga_cagrilari`). Bulguların ana veri kaynağı mevzuat.gov.tr sitesidir.
- **Etik.** Çalışma insan katılımcı ve kişisel veri içermez; yalnız kamuya açık resmî mevzuat metinleri işlenmiştir.

## 10. Lisans

Kod MIT, veri ve belgeler CC BY 4.0 lisanslıdır: [LICENSE](../LICENSE), [LICENSE-DATA.md](../LICENSE-DATA.md).
