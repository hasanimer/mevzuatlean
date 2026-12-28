# Sınırlılıklar (TASLAK)

> Taslaktır. Bulgu üretim hattının sınırları [docs/YONTEM.md](docs/YONTEM.md) (bölüm 3-5) ve README'nin "Sınırlar" bölümündedir; burada yalnız bulgu denetimi motoru (`scripts/denetim_motoru.py`) ve insan inceleme altyapısının (`scripts/inceleme.py`, `inceleme/`) sınırları ile bu denetim sırasında görülen veri sorunları yazılıdır. Sayılar 12 Aralık 2026, commit `70d29cf` üzerindeki çalışma ağacındandır; inceleme sayıları ile 277 bulguluk kümeye ilişkin sayılar sonradan güncellendi.

## 1. Bağımsız insan doğrulaması yok

- 327 kaydın yalnız 31'i insan eliyle incelendi (13 ve 28 Aralık 2026; 19 yollamasız ve 12 yollamalı tarama bulgusu, tek inceleyici): 25 Doğrulandı, 4 Yanlış pozitif (ML-A173, ML-A174, ML-A183, ML-A1219), 2 Yollama bulundu (ML-A59, ML-A1208). Yanlış pozitif kayıtlar 277 bulgu sayısından düşülmedi. İnceleyen, Claude'un hazırladığı kanıt ve önerileri okuyarak karar verdi; 15 kayıtta karar Claude'un önerisinin onayıdır. Bağımsız ikinci inceleme yoktur. Ayrıca 148 tarama bulgusu yapay zekâ incelemesidir (`rol: yz`): yollamasız 112 bulgunun 96'sı (93 Doğrulandı, 2 Yanlış pozitif, 1 Yollama bulundu) ve 52 yollamalı bulgu (49'unda kayıttaki yollama doğrulandı); bunların altısında insan kararı da vardır. yz incelemeleri hiçbir sayımda insan incelemesi sayılmaz ve bulgu sınıflandırmasını değiştirmez. Kayıtlar `inceleme/kayitlar.jsonl` dosyasındadır; diğer kayıtların durumu "İncelenmedi"dir.
- Kesinlik (precision) bu yüzden ölçülemez; 60 kayıtlık pilot örneklemin yalnız 8'inde insan kararı vardır ve `inceleme.py olc --orneklem kesinlik_pilot_60` `yetersiz veri: n=8 (en az 10 karar gerekir)` döndürür. Duyarlılık (recall) için bağımsız bir bilinen-pozitif listesi yoktur; ölçülemez.
- `model_okumasi` kesinlik düzeyli her sonuç bir dil modelinin okumasıdır (ajan kararı, gerekçesi ya da AYM iptali okuması). İnsan doğrulaması yerine geçmez.

## 2. Kategorilerin sınırları

- **Kural tabanlıdır.** `aday` sonuçlar düzenli ifade ve sözcük eşleşmesine dayanır; yanlış pozitif ve yanlış negatif üretir. Hiçbirinin hata oranı ölçülmedi.
- **`isaret_bulunmadi` yokluk kanıtı değildir.** Alıntılar cümlenin bir parçası olabilir; kurum listesi 7 girdiyle sınırlıdır; AYM dipnot sinyali yalnız külliyattaki hedef metinde aranır.
- **Fıkra ve bent:** Yalnız mevcut kayıtların atıf cümlelerinden çıkarılan fıkra/bent göndermeleri sınanır; külliyattaki bütün fıkra/bent atıfları taranmadı. Numarasız fıkralı eski metinlerde fıkra sayılamaz (`tespit_edilemedi`). Kabul edilmiş 260 kayıt madde ya da kanun düzeyinde sınıflandığı için bu kategorilerde `yok`tur; bu, "fıkra/bent sorunu yok" demek değildir, sorunun madde ya da kanun düzeyinde olduğunu söyler. 327 kaydın hiçbirinde fıkra/bent adayı çıkmadı.
- **Kurum adları:** Liste elle seçilmiştir ve her girdi külliyattaki bir aktarma cümlesine bağlıdır. "Bakanlar Kurulu", "Hazine Müsteşarlığı" gibi adlar için külliyatta bu biçimde bir aktarma cümlesi bulunamadığından listeye alınmadı; bu adlara yapılan atıflar işaretlenmez.
- **Ad-numara uyuşmazlığı:** Kanunun adı sonradan değiştiyse (ör. 4628 sayılı Kanun) de işaret verir; işaret, numaranın yanlış olduğunu değil, adın listedeki adla örtüşmediğini söyler. Ad listesi (`_kanunlar.json`, `_mulga.json`) Bedesten listesinden gelir ve eksiktir (ör. 4389, 3984 mülga listede yok).
- **Mülga kanun kümesi** `_mulga.json` ile kodla doğrulanmış `kanunMulga` hedeflerinden oluşur; eksiktir. `_mulga.json`'daki "YÜRÜRLÜKTEN KALDIRILMIŞ HÜKÜMLERİ" girdileri ve numarası yürürlükteki listede de geçen girdiler kümeye alınmaz (bölüm 5). Mülgalığı bilinmeyen bir kanun mülga sayılmaz; bu yüzden zincir ve eski ad kategorileri yanlış negatif verebilir.
- **Madde numarası değişikliği:** Yalnız "teselsül" notlarına bakılır; notsuz yeniden numaralandırmalar görülmez. Bu çalışmada hiç aday çıkmadı.

## 3. Sekiz sorunun sınırları

- Tarihler değişiklik notlarından ve kanun başlıklarından alınır; bunlar **kabul** tarihleridir, yürürlük tarihi değildir. Soru 1 bu yüzden "büyük olasılıkla" düzeyinde cevaplanır.
- Atfı yapan hükmün ilk yazıldığı tarih (atfın "doğum günü") çıkarılmadı; zaman modelinde de yoktur (docs/YONTEM.md, Zaman.lean notu).
- AYM iptal kararlarının metni ve yürürlük tarihleri okunmadı; soru 4 çoğunlukla "bilinmiyor"dur.
- Karşılık hüküm (soru 6) araştırılmadı; cevaplar yalnız model gerekçesindeki ifadelere dayanır.

## 4. Öncelik derecelendirmesinin sınırları

- Hukuki kesinlik değildir; inceleme sırası içindir.
- "Kritik" düzeyi sözcük eşleşmesine dayanır: atıf cümlesinde ceza/yaptırım sözcüğü geçmesi, hükmün gerçekten bir suç ya da yaptırım tanımına dayandığını göstermez. Örnekler: disiplin cezası (ML-A588) ya da seçilme koşulu olarak "cezalardan herhangi birini almamış olmak" (ML-A583), vergi cezalarının uzlaşmaya konu olması (ML-A736). Tersine, sözcük geçmeyen bir atıf da ağır sonuç doğurabilir.
- İlk sürümde "ceza" sözcüğünün yalnız birkaç çekimi aranıyordu ("cezaların", "cezalardan" kaçıyordu) ve "Ceza infaz kurumları" kurum adı yaptırım sayılıyordu; 12 Aralık 2026'da düzeltildi. Bu düzeltmeyle Kritik sayısı 16'dan 20'ye çıktı (ML-A495-499, ML-A583 girdi; ML-A362, ML-A363 çıktı); sonradan eklenen bulgularla bugün 26'dır.
- Hat öncesi kayıtlarda özgün atıf cümlesi tutulmadığı için bu kayıtlar Kritik olamaz.
- Öncelik kuralları, kesinliği bilinmeyen dil modeli kararlarının (yollamalı/yollamasız) üzerine kuruludur.

## 5. Denetim sırasında görülen veri sorunları

- **Aralık başlığıyla mülga olan maddeler.** 506 ve 5434 sayılı Kanunlar gibi metinlerde yürürlükten kaldırılan maddeler "Madde 98 ilâ 140 - (Mülga: ...)" biçiminde tek bir aralık başlığıyla basılır ve madde ayrıştırıcısı bu başlıkları görmez. 13 Aralık 2026'ya kadar bu yüzden kabul edilmiş 42 `maddeYok` kaydının 31'i yanlış sınıftaydı: hedef madde "hiç yok" değil, aralık başlığıyla mülgaydı. `dogrulanan_uret.py` artık aralık-mülga başlıklarındaki maddeleri ağaca mülga olarak ekler; bu 31 kayıt `maddeMulga` oldu, bulgu sayısı değişmedi. Kalan `maddeYok` kayıtlarında (11; 13 Aralık 2026'da eklenen üçüyle 14) hedef numara 5237 sayılı Kanunda gerçekten yoktur (hepsi 345'ten büyüktür). Yeni eklenen üç kayıtta (ML-A1227-1229) atıf "Türk Ceza Kanunu" adıyla yapılır ve okuyucuya göre numara mülga 765 sayılı Kanuna aittir; çıkarıcı adı yeni Kanuna (5237) çözer. Aynı durum ML-A221-224 ve ML-A226 için de geçerlidir: kayıtta hedef 5237 görünür, ama inceleme notlarına göre atıf 765 sayılı Kanunun maddesinedir. Motor, düz madde numaralarında boşluk bulunan hedefteki `olmayan_madde` kayıtlarını hâlâ `aday`a indirir.
- **Zaman modelinde yürürlüğe giriş yoktur.** "Bir gün önce atıf sağlam" teoremi yalnız "o gün mülga kaydı yok" demektir. Hedef madde o gün hiç yürürlükte değilse iddia olgusal olarak yanlış olur: 6102 sayılı Kanun 1/7/2012'de yürürlüğe girdi ve m. 341 aynı gün mülga edildi. `gen_zaman.py` hedef kanunun yürürlük günü külliyatta doğrulanmış ve mülga gününe eşit ya da sonraysa bu teoremi üretmez (`HEDEF_YURURLUK`; 13 Aralık 2026'da `z21_6102_341_oncesi` kaldırıldı). Öteki hedeflerin yürürlük günü tek tek doğrulanmadı.
- 506 ve 5434'teki bazı "teselsül" notları "Ek Madde N" ve "Geçici Madde N" başlıklarına aittir; düz madde numarasıyla karıştırılmaması için motor önekleri ayırır.
- **`corpus/_mulga.json` yalnız mülga kanunları içermez.** 168 girdinin 73'ü, yürürlükteki bir kanunun yürürlükten kaldırılmış hükümlerini toplayan sayfadır (ör. "TÜRK CEZA KANUNUN YÜRÜRLÜKTEN KALDIRILAN HÜKÜMLERİ", no 5237; ayrıca 2709 Anayasa, 657, 6136). Bunun dışında 5 girdinin numarası yürürlükteki listede de geçer (ör. 7354 Öğretmenlik Meslek Kanunu, 634, 189); numara tek başına hangi belgenin kastedildiğini belirlemez. Bu girdiler numarayla kullanıldığında yürürlükteki kanunlar "bütünüyle mülga" görünür. Motorun ilk sürümü bu yüzden 23 kayıtta yanlış `eski_kanun_adi` adayı, 2 kayıtta yanlış `yollama_zinciri` adayı (657 ve 7354 "mülga" sayılmıştı) ve 15 kayıtta fıkra/bent kategorilerinde yanlış dayanak ("kanun bütünüyle mülga") üretti; 12 Aralık 2026'da düzeltildi. Aynı dosyayı kullanan başka betikler (ör. `tarama_tum.py`, `genis_tarama.py`) bu denetimin kapsamında incelenmedi.
- Kaldıran işlem alanı (`mulga_eden`) dil modelinin yazdığı serbest biçimli bir alandır (ör. "6495/102", "5252 m. 12", "KHK-560/21 (5179/38 ile aynen kabul)"); ayrıştırılamayan biçimler soru 2'de `model_okumasi` ya da `bilinmiyor` olarak işaretlenir.

- **TBMM PDF'lerinde görüntü sayfalar.** 7397 sayılı Kanunun PDF'inde metin katmanı yoktur; metni OCR ile elde edildi (`results/tbmm_kanunlar.json`, `ocr` alanı) ve okuma hataları içerir. Yalnız m. 60-66 ve geçici maddeler sayfa görüntüsünden (Claude tarafından) okundu; öteki maddelerde yollama, iki OCR motorunun metninde arandı. 7079 sayılı Kanunun 47 nci, 7139 sayılı Kanunun 22 ve 23 üncü PDF sayfaları da görüntüdür; bu sayfalar metne girmez, `metinsiz_sayfa` alanında yazılıdır.

## 6. Ek okuma ve geniş tarama

- Ek okuma (`results/ek_okuma/`) dil modeli okumasıdır; kod yalnız alıntıların metinde bulunduğunu denetler, okumanın doğruluğunu denetlemez. İkinci okuyucu da dil modelidir; iki dil modelinin uyuşması insan doğrulaması değildir ve bağımsız bir ölçüm sayılmaz.
- Ek okuma kayıtları ana 277 bulguya, 327 kayıtlık denetime, kuyruğa ve örneklemlere girmez.
- Geniş tarama (`results/genis/`) adayları doğrulanmamıştır; kapsam indirme anında diskte olan belgelerle sınırlıdır ve sayılar değişir. Hedefi çözülemeyen atıflar (`hedef_bilinmiyor.json`) okunmamıştır; "hedef bilinmiyor" bir kopukluk bulgusu değildir.

## 7. Altyapının sınırları

- `inceleme/kayitlar.jsonl` yalnız ekleme yapılarak kullanılmak üzere tasarlanmıştır; dosya sistemi düzeyinde değiştirilmeye karşı korunmaz. Bütünlük için dosyanın git geçmişi esas alınmalıdır.
- `inceleyen` alanı biçim olarak denetlenir (boşluksuz takma ad, e-posta değil); gerçek bir adın yazılması teknik olarak engellenemez.
- Görüş ayrılığı yalnız karar durumları (Doğrulandı, Yanlış pozitif, Yollama bulundu) arasında aranır; "Ek araştırma gerekli" bir karar sayılmaz.
- Tabakalı tahminin aralığı normal yaklaşımlıdır; tabakada p = 0 ya da 1 iken iyimserdir. Küçük örneklemlerde Clopper-Pearson aralığı esas alınmalıdır. İlk sürümde tabaka içi varyansın paydası n_h idi (varyansı küçük gösterir); 12 Aralık 2026'da Cochran'daki n_h − 1'e çevrildi.
- Kesinlik paydası yalnız "Doğrulandı" ve "Yanlış pozitif" kararlarıdır; kararsız kalan kayıtlar rastgele dışarıda kalmıyorsa (ör. zor kayıtlar "Ek araştırma gerekli" diye bırakılıyorsa) tahmin yanlıdır.
- `bulgu_denetimi.json` yeniden üretilirse öncelikler değişebilir; örneklem dosyası eski özeti saklar ve `olc` farkı uyarır.
