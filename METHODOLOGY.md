# Yöntem: bulgu denetimi ve insan incelemesi (TASLAK)

> Taslaktır. [docs/YONTEM.md](docs/YONTEM.md) bulguların nasıl üretildiğini anlatır; bu belge, üretilmiş bulguların nasıl **sınıflandırıldığını, önceliklendirildiğini ve insan eliyle denetleneceğini** anlatır. İkisi çeliştiğinde docs/YONTEM.md esastır ve bu taslak düzeltilir. Sayılar ilk kez 12 Aralık 2026'da, commit `70d29cf` üzerindeki çalışma ağacından üretilmiş, bulgu sayısı 277'ye çıkınca ve incelemeler kaydedilince güncellenmiştir; bir yazıda kullanılacaksa `results/denetim/bulgu_denetimi.json` içindeki `uretim.commit` ve `girdi_sha256` alanlarıyla birlikte verilmelidir.

## 1. Kapsam ve kimlikler

| Kimlik | Küme | Kaynak dosya | Kayıt |
|---|---|---|---|
| `ML-A<id>` | `tarama_kabul` | `results/dogrulanan.json` → `kabul` | 277 |
| `ML-A<id>` | `tarama_belirsiz` | `results/dogrulanan.json` → `reddedilen`, `karar = belirsiz` (alanlar aday listesi ve `cikti_*.json` dosyasından) | 21 |
| `ML-H<no>` | `hat_oncesi` | `results/bulgular.json` | 29 |

Toplam 327 kayıt. Hat öncesi 29 kaydın biri (bulgu 28) docs/YONTEM.md'ye göre belirsiz sayılmıştır; hat öncesi bulgu sayısı bu yüzden 28'dir, motor 29 kaydın hepsini denetler. "Sahte" sayılan 932 aday kapsam dışıdır. Ek okuma katmanı ve geniş tarama adayları da bu 327 kayda katılmaz (bölüm 10). Hat öncesi kayıtlar serbest metindir; kaynak ve hedef, `scripts/denetim_motoru.py` içindeki `HAT_ONCESI` tablosuyla yapılandırılır (ortak dönüştürücüdeki tabloyla aynıdır; betik `bulgular.json` ile birebir uyuşmazsa durur).

## 2. Üretim

```
python3 scripts/denetim_motoru.py          # results/denetim/bulgu_denetimi.json
python3 scripts/inceleme.py kuyruk --yaz   # inceleme/kuyruk.json
python3 scripts/inceleme.py form           # inceleme/inceleme_formu.csv
```

Motor ağa çıkmaz, külliyata ve proje sonuç dosyalarına yazmaz, belirlenimcidir. Girdi dosyalarının sha256 özetleri çıktıya yazılır. Külliyat (`corpus/`, git dışı) yoksa külliyat gerektiren kategoriler `tespit_edilemedi` olur; sonuç "yok" sayılmaz.

## 3. Sonuç durumları ve kesinlik düzeyleri

Her kategori sonucu beş durumdan biridir. `yok` ile `isaret_bulunmadi` ve `tespit_edilemedi` arasındaki ayrım bilinçlidir: yanlış negatif riski olan hiçbir sonuç `yok` yazılmaz.

| Durum | Anlamı |
|---|---|
| `var` | Projenin kodla doğruladığı alandan doğrudan çıkıyor (ör. Lean sonucu `kanunMulga`). |
| `aday` | Kural ya da dil modeli okumasıyla işaret var; insan doğrulaması gerekir. |
| `yok` | Yöntem bu kayıtta uygulanabildi ve kayıt kategori dışında kalıyor. |
| `isaret_bulunmadi` | Yöntem uygulandı, işaret çıkmadı; yokluk **kanıtlanmadı**. |
| `tespit_edilemedi` | Veri yetersiz; yöntem uygulanamadı. |

Her soru cevabının ve kategori sonucunun bir kesinlik düzeyi vardır: `veriden` (projenin kodla doğruladığı alan ya da elle yazılmış, kaynaklı tablo), `kural` (bu betikteki kural), `model_okumasi` (dil modelinin kararı ya da gerekçesi), `bilinmiyor`. Dil modeli okuması hiçbir yerde insan doğrulaması olarak sunulmaz.

## 4. Kategoriler ve tespit yöntemleri

Kategoriler birbirini dışlamaz; her kayıt 17 kategorinin her biri için ayrı sınanır. Kural tabanlı sonuçlar yalnız ADAY işaretler.

| Kod | Kategori | Yöntem |
|---|---|---|
| `mulga_madde` | Mülga maddeye atıf | Tarama türü `hedef mülga` ya da Lean sonucu `maddeMulga`. Tür `hedef madde yok` olsa da mülgalık alıntısı hedef kanunun kendi maddesiyle ilgiliyse (tarama ek ya da geçici maddeyi düz numara diye aramış) yine bu kategoridir. Kabulde `var`, belirsizde `aday`; hat öncesinde tür metni (model okuması). |
| `mulga_kanun` | Tamamen yürürlükten kaldırılmış kanuna atıf | Tarama türü `mülga kanuna atıf` ya da Lean sonucu `kanunMulga`. |
| `mulga_fikra` | Mülga fıkraya atıf (madde yürürlükte) | Atıf cümlesinden hedef maddeye bağlı fıkra numarası çıkarılır ("4 üncü maddesinin birinci fıkrası", "son fıkrası", "(3) numaralı fıkrası"). Hedef madde külliyatta yürürlükteyse numaralı fıkra "(Mülga" notuyla başlıyor mu bakılır. Madde ya da kanun bütünüyle mülga ise kategori dışıdır. Fıkraları numarasız (eski) metinlerde tespit edilemez; tek bir "(1)" işareti numaralı yapı sayılmaz. |
| `mulga_bent` | Mülga bende atıf | Aynı kural; bent harfi "(p) bendi" kalıbından çıkarılır, "p)" ile başlayan bent aranır. |
| `olmayan_madde` | Mevcut olmayan maddeye atıf | Tarama türü `hedef madde yok` ya da Lean sonucu `maddeYok`; mülga bulunan maddeler hariç. Hedef numara, külliyattaki düz madde numaralarında en az 3 numaralık bir boşluğun içindeyse `aday`a indirilir (kısmi metin işareti; bkz. LIMITATIONS.md). |
| `olmayan_fikra_bent` | Mevcut olmayan fıkra ya da bende atıf | Hedef madde yürürlükte ve fıkraları numaralıysa atıf yapılan numara en büyük numarayı aşıyor mu; bent harfi listede var mı. |
| `aym_iptal_hukum` | AYM tarafından iptal edilen hükme atıf | Hedefin kaldırılış notu "(İptal: Anayasa Mahkemesinin ...)", `mulga_eden` bir AYM kararı ya da yollama taramasında durum `aym_iptali`. |
| `kaldirma_sonradan_iptal` | Kaldırma işlemi sonradan iptal edilen hükme atıf | `results/aym_iptal_okuma.json` (dipnot sinyalli 47 kaydın dil modeli okuması) ve `aym_iptal_denetimi.json`. Okumalardan biri `iptal_kapsaminda` ya da `belirsiz` ise `aday`; ikisi de `kapsam_disi` ise `yok` (model okuması); sinyal yoksa `isaret_bulunmadi`. Belirsiz kayıtlar bu denetimde taranmadığı için `tespit_edilemedi` (regresyon dizisinde işaretlenenler hariç). |
| `eski_kanun_adi` | Eski kanun adıyla atıf | Aday kaydındaki atıf biçimi `ad` (numarasız, adla atıf) ve çözülen kanun bütünüyle mülga kümesinde. Adla atıf mülga kümesinde olmayan bir kanuna çözülmüşse `isaret_bulunmadi` (küme eksiktir). Numaralı atıflarda numara hedefi belirlediği için `yok`. |
| `degisen_kurum_adi` | Değişen kurum adına atıf | Atıf cümlesinde, adı değişen ya da kapatılan kurumlar listesinden bir ad geçiyor mu. Listenin her girdisi külliyatta bir aktarma cümlesine bağlıdır (ör. KHK 703: "Başbakanlığa yapılan atıflar Cumhurbaşkanlığına ..."); betik dayanak cümlesini çalışırken arar, bulamazsa girdiyi kullanmaz. Liste 7 girdiyle sınırlıdır. |
| `ad_numara_uyusmazligi` | Kanun adı-numara uyuşmazlığı | Atıftaki "N sayılı <ad> Kanun" adının sözcük köklerinin (ilk 5 harf, bağlaçlar hariç) %60'tan azı N numarasının `_kanunlar.json`/`_mulga.json` adında geçiyorsa `aday`. Kanun adı sonradan değişmişse de işaret verir. |
| `belirsiz_ayni_kanun` | Belirsiz "aynı Kanun" | Atıf cümlesinde "aynı Kanun" ifadesi. |
| `madde_numarasi_degismis` | Madde numarası değişmiş hüküm | Hedef madde gövdesinde "teselsül" notu; madde bulunamadıysa hedef kanunda, 300 karakter öncesinde aynı türden (düz/ek/geçici) bu numarayı anan bir teselsül notu. |
| `anlam_kaymasi` | Anlam kayması | Hedef madde yürürlükte ve "(Yeniden düzenleme" notlu; ya da model gerekçesi aynı numaranın yeniden düzenlendiğini söylüyor. |
| `gecis_hukmu` | Geçiş hükmü nedeniyle bilinçli korunmuş olabilecek atıf | Kaynak hüküm geçici madde; ya da model gerekçesinde geçiş/kalıntı/tarihe sabitlenme ifadesi. |
| `yollamali_eski_kanun` | Yollama hükmü bulunan eski kanun atfı | Karar `gercek_yollamali` (yollama alıntısı kodla doğrulandı, karşılama ajan okuması). Yollamasızlarda `yollama_taramasi.json`: `okundu_atif_yok` ve `okundu_atif_var` → `isaret_bulunmadi`; `aym_iptali` → `tespit_edilemedi`. |
| `yollama_zinciri` | Çok aşamalı yollama zinciri | Kaldıran kanun/KHK ya da yollama hükmünün kanunu da bütünüyle mülga kümesinde mi. Küme: `corpus/_mulga.json` (kanun ve KHK ayrı) ile kodla doğrulanmış `kanunMulga` hedefleri. `_mulga.json`'daki "... YÜRÜRLÜKTEN KALDIRILMIŞ HÜKÜMLERİ" girdileri (yürürlükteki bir kanunun mülga hükümlerini toplayan sayfalar, ör. 5237, 2709, 657) ve numarası yürürlükteki listede (`_kanunlar.json`) de geçen girdiler kümeye alınmaz. Mülgalığı bilinmeyen bir kanun mülga sayılmaz. |

## 5. Sekiz soru

Her kayıt için cevap, dayanak ve kesinlik düzeyi yazılır.

1. **Atıf yapıldığı tarihte hedef mevcut muydu?** Kaynak kanunun başlığındaki kabul tarihi ile hedefin kaldırılış tarihi karşılaştırılır; kaynak maddede kaldırmadan sonraki tarihli "(Ek:", "(Değişik:" notu varsa cevap "belirsiz" olur. Notlardaki tarihler kabul tarihidir, yürürlük tarihi değildir; atfın ilk yazıldığı metin okunmaz. Hedef madde külliyatta hiç yoksa "bilinmiyor".
2. **Hedef ne zaman, hangi işlemle kaldırıldı?** `mulga_eden` ayrıştırılır (kanun, KHK, AYM kararı); tarih mülgalık notundan, yoksa kaldıran metnin başlığındaki kabul tarihinden alınır. Kaldıran numara alıntıda geçmiyorsa kesinlik `model_okumasi`ya düşer. Hat öncesinde `results/zaman.json` (elle yazılmış, külliyatta dizgeyle sınanmış tablo).
3. **Kaldırma sonradan iptal edildi mi?** `kaldirma_sonradan_iptal` kategorisinden.
4. **İptal kararının yürürlük tarihi?** Yalnız iptal işareti olan kayıtlarda; mülgalık notunda ya da gerekçede tarihli bir "yürürlüğe gir..." ifadesi varsa model okuması olarak aktarılır, yoksa "bilinmiyor". Karar metinleri okunmadı.
5. **Yollama var mı?** "Yollama hükmü tespit edilemedi" ile "yollama hükmünün bulunmadığı kanıtlandı" ayrıdır. Bu çalışmada ikincisi hiçbir kayıt için söylenmez: `okundu_atif_yok`, kaldıran metnin okunduğu ve okunan metinde atıf cümlesi bulunmadığı anlamına gelir; başka kanunlardaki dağınık yollamalar aranmamıştır.
6. **Yeni karşılık hüküm belirlenebiliyor mu?** Veride karşılık hüküm alanı yoktur; model gerekçesi "karşılık ... tespit edilemedi" diyorsa "hayır", bir madde anıyorsa "olası", ikisi de yoksa "bilinmiyor".
7. **Tarihsel/geçiş hükmü niteliğinde mi?** `gecis_hukmu` kategorisinden.
8. **Güncel uygulamada belirsizlik ihtimali.** Öncelik düzeyinden türetilir (Kritik/Yüksek → yüksek, Orta → orta, Düşük → düşük, Belirsiz → bilinmiyor).

## 6. İnceleme önceliği

Öncelik, insan incelemesinin sırasını belirlemek içindir; **hukuki kesinlik değildir**. Kurallar yukarıdan aşağı uygulanır, ilk tutan kural düzeyi belirler. Her kayıtta kural kodu, gerekçe ve sınırlılık metni yazılır.

| Kod | Düzey | Koşul |
|---|---|---|
| O0 | Yanlış pozitif | İnsan incelemesinin son durumu "Yanlış pozitif" ve görüş ayrılığı yok. Yapay zekâ incelemesi bu düzeyi veremez. |
| O1 | Belirsiz | Projenin kararı belirsiz ya da `kaldirma_sonradan_iptal` aday. |
| O2 | Tarihsel/geçiş hükmü | `gecis_hukmu` aday. |
| O7 | Düşük | Yollama taramada tespit edilemedi; ama insan incelemesinin son durumu "Yollama bulundu" ve görüş ayrılığı yok. O3 ve O4'ten önce uygulanır; yapay zekâ incelemesi sayılmaz. Tarama sonucu ve tarama sayıları değişmez. |
| O3 | Kritik | Yollama tespit edilemedi; atıf cümlesi kodla doğrulandı; atıf cümlesinde, "N sayılı <ad> Kanun" kalıpları, ceza kanunlarının adları (Meşhut Suçların Muhakeme Usulü Kanunu dâhil) ve "Ceza İnfaz Kurumu", "Ceza ve Tevkifevi" gibi kurum adları çıkarıldıktan sonra suç/ceza (bütün çekim ekleriyle; "cezaevi" hariç)/hapis/kovuşturma/müsadere/güvenlik tedbiri/idari ya da adli para cezası sözcüğü geçiyor, ya da hedef bir ceza hukuku çekirdek kanunu (765, 5237, 1412, 5271, 647, 5275, 3005). Gerekçe: suç ve cezada kanunilik ilkesi bakımından kopuk atıf belirsizliği ağırlaşabilir. Hat öncesi kayıtlar özgün atıf cümlesi tutulmadığı için Kritik olamaz. |
| O4 | Yüksek | Yollama tespit edilemedi (O3 dışında). |
| O5 | Orta | Yollama var; ama model gerekçesine göre karşılık hüküm belirlenemedi ya da `yollama_zinciri` aday. |
| O6 | Düşük | Yollama var ve O5 koşulları yok. |

Dağılım (327 kayıt): Kritik 26, Yüksek 93, Orta 14, Düşük 159, Tarihsel/geçiş hükmü 9, Belirsiz 22, Yanlış pozitif 4. Yollamasız 112 tarama bulgusunun 26'sı Kritik, 78'i Yüksek, 1'i Düşük (ML-A1208, O7), 5'i Tarihsel/geçiş hükmü, 2'si Yanlış pozitiftir.

Kritik kayıtların gerekçesi sözcük eşleşmesidir; hepsi aynı ağırlıkta değildir. 26 kaydın çoğunda atfı yapan hüküm bir suç ya da idari para cezası tanımlar ya da bir ceza hükmüne gönderme yapar (ör. ML-A608, ML-A868, ML-A253-257). Bazılarında yaptırım disiplin cezasıdır (ML-A588, ML-A583: Yüksek Haysiyet Divanına seçilme koşulu) ya da vergi cezalarının uzlaşmaya konu olmasıdır (ML-A736); bunlarda "suç ve cezada kanunilik" gerekçesi zayıftır. ML-A740'ta Kritik düzeyi hedefin ceza muhakemesi kanunu (3005) olmasından gelir. 13 Aralık 2026'da eklenen altı Kritik kayıttan dördü Askerî Ceza Kanununun mülga maddelerine (ML-A1202-1205), ikisi mülga 3005 sayılı Kanuna (ML-A1224, ML-A1225) gider.

## 7. İnsan denetimi

- **Veri:** `inceleme/kayitlar.jsonl`, yalnız sona ekleme yapılır; satır silinmez, değiştirilmez. Fikir değişikliği yeni bir satırla kaydedilir. Her satır: `kimlik`, `inceleyen` (takma ad; ad-soyad, e-posta gibi kişisel veri yazılmaz), `tarih`, `durum`, `gerekce`, `kaynak` (okunan resmî kaynak: Resmî Gazete künyesi, mevzuat.gov.tr bağlantısı), `rol`.
- **Rol:** `insan` ya da `yz`. Yapay zekâ incelemesi `yz` ile işaretlenir; son durumda, kuyrukta, örneklem ölçümünde ve öncelikte insan sayılmaz, yalnız ayrı bir alanda raporlanır.
- **Durumlar:** İncelenmedi, Doğrulandı, Yanlış pozitif, Yollama bulundu, Ek araştırma gerekli, Görüş ayrılığı var. Her kayıt "İncelenmedi" olarak başlar. 28 Aralık 2026 itibarıyla 31 insan incelemesi (tek inceleyici; 19 yollamasız, 12 yollamalı tarama bulgusu) ve 148 yapay zekâ incelemesi (`rol: yz`; 96 yollamasız, 52 yollamalı) vardır; yollamasız 112 bulgunun hepsi en az bir kez incelenmiştir; ayrıntı LIMITATIONS.md'dedir.
- **Son durum ve görüş ayrılığı:** Her insan inceleyenin son kaydı alınır. İki ya da daha çok insanın son kararı (Doğrulandı, Yanlış pozitif, Yollama bulundu) birbirinden farklıysa son durum "Görüş ayrılığı var" olur. Aksi hâlde en son insan kaydı geçerlidir.
- **Kuyruk:** İnsanca çözülmemiş (Doğrulandı, Yanlış pozitif ya da Yollama bulundu dışındaki) kayıtlar; sıra: önce yollamasız tarama bulguları (112), sonra öncelik düzeyi (Kritik, Yüksek, Belirsiz, Orta, Tarihsel/geçiş, Düşük), sonra küme ve numara. Şu an kuyruk uzunluğu 296'dır.
- **Form:** `inceleme/inceleme_formu.csv` (UTF-8, Excel uyumlu BOM): kuyruk sırasıyla kaynak, hedef, atıf cümlesi, mülgalık notu, kaldıran işlem, yollama durumu, dil modeli gerekçesi (açıkça "yz" etiketli) ve boş karar sütunları. Doldurulan form `python3 scripts/inceleme.py formdan` ile kayıtlara eklenir; bir satır hatalıysa hiçbir satır eklenmez.
- **Karar için asgari koşul:** Doğrulandı, Yanlış pozitif ve Yollama bulundu kararlarında okunan kaynak yazılmalıdır.

## 8. Örneklem ve ölçüm

- **Örneklem** (`inceleme.py orneklem`): basit ya da tabakalı rastgele örneklem; tabaka `karar`, `tur` ya da `oncelik`. Tohum sabittir (varsayılan 20261212); aynı `bulgu_denetimi.json` ve tohum aynı örneklemi verir. Paylaştırma orantılıdır (en büyük kalan yöntemi; örneklem tabaka sayısından büyükse her tabakaya en az 1). Örneklem dosyası değiştirilmez; dosyada tohum, tabakalar, N_h, n_h ve `bulgu_denetimi.json` özeti durur. Hazır örneklem: `inceleme/orneklemler/kesinlik_pilot_60.json` (kabul kümesi, karar tabakalı, n = 60: yollamalı 37, yollamasız 23). Dosyadaki `denetim_sha256`, öncelik kuralları düzeltilmeden önceki `bulgu_denetimi.json`'a aittir; `olc` bu yüzden uyarı verir. Tabaka (proje kararı) öncelikten bağımsız olduğundan aynı tohumla yeniden çekilen örneklem aynı kimlikleri verir (12 Aralık 2026'da sınandı); dosya değiştirilmedi.
- **Kesinlik (precision):** p̂ = Doğrulandı / (Doğrulandı + Yanlış pozitif), yalnız örneklemdeki insan kararlarıyla. "Yollama bulundu", "Ek araştırma gerekli" ve "Görüş ayrılığı var" paydaya girmez, ayrıca sayılır. Karar sayısı `--en-az` (varsayılan 10) altındaysa sayı üretilmez: `yetersiz veri: n=<n>`.
- **Güven aralıkları:** Wilson skor aralığı ve Clopper-Pearson (kesin, binom kuyruklarının ikiye bölme ile çözümü). Testlerde bilinen değerlerle sınanır (ör. 8/10 için Wilson 0,490-0,943; Clopper-Pearson 0,444-0,975).
- **Tabakalı tahmin:** p̂ = Σ W_h p̂_h, W_h = N_h / N; varyans Σ W_h² (1 − n_h/N_h) p̂_h(1 − p̂_h)/(n_h − 1) (Cochran, *Sampling Techniques*, 3. bs., 1977, 5.6); normal yaklaşımlı aralık. n_h, tabakada karar verilmiş (Doğrulandı ya da Yanlış pozitif) kayıt sayısıdır. Kararı olmayan ya da tek kararı olan bir tabaka varsa tahmin üretilmez.
- **Duyarlılık (recall):** Bu projeden bağımsız oluşturulmuş, insan eliyle doğrulanmış bir bilinen-pozitif listesi (`--bilinen-pozitif`) olmadan **ölçülemez**. docs/YONTEM.md'deki duyarlılık ölçümü (38 çift) bu tanımı karşılamaz: o küme dil modeli okumasıdır ve süzgeç bu küme üzerinde ayarlanmıştır.

## 9. docs/YONTEM.md ile ilişki

Bu belge docs/YONTEM.md'deki şu tespitleri değiştirmez: bağımsız insan denetimi yoktur; kesinlik ölçülmemiştir; duyarlılık ölçümü bir alt sınırdır ve bağımsız değildir; teorem ayrıştırma hatasını yakalamaz; fıkra ve bent düzeyindeki kaldırmalar taramada görülmez. Buradaki fıkra/bent kategorileri taramayı genişletmez, yalnız mevcut kayıtların atıf cümlelerini kuralla sınar.

docs/YONTEM.md bölüm 3'teki "Yollama hükmü yok" satırı bir yokluk iddiasını ve onun sınırını anlatır (96 kayıtta kaldıran metin okundu, 12 kayıt AYM iptali, 4 kayıtta kaldıran metin okunamadı). Bu belgede aynı 112 kayıt "yollama hükmü tespit edilemedi" diye yazılır; ikisi aynı veriyi anlatır, "yollama hükmünün bulunmadığı kanıtlandı" hiçbir kayıt için söylenmez.

## 10. Ana 327 kayda katılmayan katmanlar

**Ek okuma** (`scripts/ek_okuma.py`, `results/ek_okuma/`). Ana taramanın dışında kalan 256 aday (`G<n>`) aynı yöntemle okunur. Bunlar geniş taramadan gelen, eleme politikasından geçmiş adaylardır (liste hazırlandığı anda dondurulmuştur; geniş tarama sonradan büyüdüğü için `results/genis/ozet.json`'daki politika sonrası sayı farklıdır). Okumayı dil modeli ajanları yapar (`results/dogrulama/TALIMAT.md` ve `results/ek_okuma/TALIMAT_EK.md`). Kabulü kod yapar: atıf alıntısı kaynak metinde, mülgalık ve yollama alıntısı herhangi bir metinde birebir bulunmalıdır; bulunmayan "gerçek" kararı reddedilir. İlk okumada gerçek denen bütün kayıtları ve her partiden rastgele 4 sahte kaydı ikinci bir okuyucu da okudu; o da dil modelidir, insan değildir. 256 adayın 91'i kabul edildi; bunların 81'inde iki okuma uyuştu, 10'unda ayrıştı (`results/ek_okuma/ozet.json`). Ek okuma sonuçları `results/dogrulanan.json`'a ve ana bulgu sayısına (277) eklenmez, bu belgedeki denetim motorunun kapsamına girmez; her kaydı `yz_okumasi: true`, `insan_dogrulama: incelenmedi` taşır.

**Geniş tarama** (`scripts/genis_tarama.py`, `results/genis/`). Aynı atıf çıkarıcı kanun dışı norm türlerine (KHK, Cumhurbaşkanlığı kararnamesi, yönetmelikler, tüzük, kurum yönetmelikleri) uygulanır. Çıktı **doğrulanmamış** adaylardır: hiçbiri okunarak kabul edilmemiştir. Kapsam, indirme sırasında diskte bulunan belgelerle sınırlıdır ve sayılar indirme sürdükçe değişir (`results/genis/ozet.json`, `not_` alanı). Hedefi çözülemeyen atıflar (`hedef_bilinmiyor.json`) ve ayrıştırılamayan belgeler (`ayristirilamayan.json`) ayrıca kaydedilir. Geniş tarama adayları ancak ek okumadan geçip kodla kabul edilirse bir bulgu katmanına girer; o da ana 277'ye karışmaz.
