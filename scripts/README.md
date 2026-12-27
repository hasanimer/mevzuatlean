# Betikler

| Betik | Ne yapar |
|---|---|
| `fetch.py`, `parse.py`, `scan.py` | İlk 29 bulgunun taramasında yazılan indirme, ayrıştırma ve atıf çıkarma betikleri. `parse.py` kanun metni klasörünü `MEVZUAT_TXT` ortam değişkeninden okur. `scan.py` Anayasayı (2709) da çözer: "Anayasa" kısa adı Anayasaya, "Anayasa Mahkemesi/Düzenleme/Değişik" ibareleri ayrı bir yer tutucuya (AYM) gider; gövdesi silinip kenar başlığı kalmış mülga maddeler (`(Mülga: g/a/y-NNNN/N md.)`) tam mülga sayılır. |
| `gen_lean.py`, `gen_zaman.py` | 29 hat öncesi bulgunun Lean dosyalarını, sonuç JSON'unu ve zaman teoremlerini üretir. |
| `tarama_tum.py`, `tarama_v2.py` | 903 kanunun tamamını indirir ve tarar. v1 aday listesi elemelidir ve donmuştur; v2 her adaya etiket yazar, eleme politikası ayrıdır. `degistiren_mi` değiştiren kanunları adından seçer; KHK'yi kabul eden kanunlar (metni KHK'nin özgün hükümleridir) bu etiketi almaz. |
| `t3_cakisma.py` | Numarası iki kanunda ortak olan (1960 öncesi ve sonrası) eski kanunların ikinci sürümünü indirir. |
| `tbmm.py`, `mevzuat_metin.py` | mevzuat.gov.tr sayfası boş döndüğünde ikinci kaynaktan metin alır: TBMM Kanunlar Dergisi (özgün metin) ve mevzuat.gov.tr'nin Word/PDF adresi. |
| `dogrulanan_uret.py`, `kanit_kontrol.py` | Ajan kararlarını kodla kabul eder (alıntıları külliyatta birebir arar), Lean teoremlerini üretir. `kanit_kontrol.py` ajanların bitirmeden koşturduğu öz-kontroldür. |
| `yollama_tarama.py` | Yollamasız bulgular için kaldıran kanun ya da KHK metnini okur, atıf cümlelerini çıkarır. |
| `duyarlilik.py` | Hat öncesi bulunmuş atıf çiftlerinin hangi aşamada kaybolduğunu ölçer. |
| `xlsx_uret.py`, `grafik_uret.py` | Excel çıktısını, README grafiklerini ve README'yi üretir. |
| `resmi_kaynak.py` | Resmî Gazete arşivinden (`resmigazete.gov.tr/eskiler`; 1982 gibi eski sayılar için taranmış `resmigazete.gov.tr/arsiv/<sayı>.pdf`) ve bakanlık sitelerinden kanun ve KHK metni indirir: 6771 sayılı Anayasa değişikliği (`corpus/kaldiran/6771.txt`), KHK 696, 2595 sayılı Kanun (RG 17606; taranmış PDF: Resmî Gazetenin metin katmanı ve OCR ile okunur, sha256 sabitlenmiştir) ve T.C. Sağlık Bakanlığı sitesinden KHK 560. Beklenen imza dizgilerini arar, kurum sayfası kabuğunu atar, mümkünse külliyatla çapraz sınar (KHK 560 m. 21 ↔ 4250'nin mülga notları; 2595 m. 19/a ↔ 657'nin `2595/19-a` notları); kurum, adres, indirme tarihi, bayt, sha256 ve metin özetini `results/resmi_kaynak.json`'a yazar; mevcut dosyayı ezmez. |
| `tbmm_khk.py` | TBMM'nin Geçmiş Dönem KHK kayıtlarını sorgular (KHK 560: 21. ve 22. dönem, 5179 sayılı Kanunla kanunlaşma), TBMM'ye sunulan taranmış nüshayı okur ve m. 21'in 4250 satırını Sağlık Bakanlığı sayfası ile külliyatla karşılaştırır (`results/tbmm_khk.json`). |
| `ocr.py`, `ocr_vision.swift` | Taranmış PDF sayfalarını okur: macOS Vision (Türkçe) varsa o, yoksa tesseract. Rakamlarda hata yapabilir; belirleyici ifadeler sayfa görüntüsünden elle doğrulanır. |
| `anayasa_kapsam.py` | Anayasa ayrıştırmasını bağımsız bir kaynakla sınar (Anayasadaki `6771/16` notlu maddeler ↔ 6771 m. 16/E listesi) ve Anayasaya ve Anayasadan çıkan atıfları sayar (`results/anayasa_kapsam.json`). |
| `ortak_bicim.py` | Bulguları awesome-formal-law ortak biçiminde yazar (`formalisation.json`, `results/faults.*`, `results/summary.json`). `--dogrula` dosya yazmadan güncelliği denetler. |
| `korpus_manifest.py` | Külliyatın (`corpus/`) sha256 manifestini yazar (`results/korpus_manifest.json`) ya da `--dogrula` ile yerel külliyatı manifestle karşılaştırır. Sonuçların hangi metin anlık görüntüsüne dayandığını sabitler. |
| `tutarlilik.py`, `AksiyomDenetimi.lean` | Sayıların ve kanıtların dosyalarla tutarlılığını denetler (kararlar, teorem sayıları, README/rozet/Excel, külliyattaki alıntılar, madde sonuçlarının yeniden türetilmesi, manifest, kaldıran metin kaynak kayıtları) ve bütün Lean teoremlerinin aksiyonlarını listeler (`sorryAx`, `native_decide` yok). Salt okunur. |
| `numarasiz_atif_arama.py` | Madde numarasız atıflar için hedefli arama (3226 sayılı Kanun, 90 sayılı KHK): her eşleşmeyi ve kararını yazar. |
