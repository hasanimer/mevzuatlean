# Yol haritası

Durum: 12 Aralık 2026, `platform/genisletme` dalı.

## Bu sürümde yapılanlar

| İş | Durum | Nerede |
|---|---|---|
| Mevcut projenin ve beş dış projenin kod ve veri denetimi | Tamam | [AUDIT.md](AUDIT.md) |
| Ortak veri modeli ve birleşik kayıtlar | Tamam | `scripts/ortak_model.py`, `results/birlesik/` |
| Kanun dışı norm türlerinin indirilmesi: KHK, CBK, CB ve BK yönetmelikleri, tüzükler (kaynak kaydı ve sha256 ile) | Tamam | `scripts/kaynak_indir.py`, `results/kaynak_kaydi/` |
| Yönetmelik envanteri ve web arayüzü | Tamam | 4.406 kayıt, 4.401 erişilen metin, 4.278 ayrıştırılan metin. [Yönetmelik sonuçları](results/yonetmelik/) ve [arama, ayrıntı ve harita](web/README.md) |
| İlk geniş taramada kurum yönetmelikleri (4.048) | Tamam | 4.026 metin alındı (22 belge iki kaynakta da boş); geniş tarama yenilendi: 2.433 doğrulanmamış aday, eleme sonrası 1.536 |
| Geniş tarama (doğrulanmamış adaylar) | Tamam | `results/genis/` |
| Ek okuma: geniş taramadan 256 aday, ikinci okuyucuyla | Tamam | `results/ek_okuma/` |
| Gelişmiş denetim motoru: 17 sorun türü, 8 soru, gerekçeli öncelik | Tamam | `results/denetim/`, [METHODOLOGY.md](METHODOLOGY.md) |
| İnsan inceleme altyapısı: durumlar, kuyruk, form, tabakalı örneklem, güven aralıkları | Altyapı tamam, inceleme yok | `inceleme/`, `scripts/inceleme.py` |
| Genişletilmiş Lean modeli ve atıf ilişkisi teoremleri | Tamam | `MevzuatLean/Hukuk/`, [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md) |
| Negatif kontroller, golden testler, aksiyom denetimi, pytest | Tamam | `scripts/lean_negatif_kontrol.py`, `tests/` |
| CI: Lean, Python, web, haftalık değişiklik kontrolü, statik site | Yazıldı; GitHub'da henüz çalıştırılmadı | `.github/workflows/` |
| Statik web platformu | Tamam | `web/` |

## Öncelikli sonraki işler

1. **İnsan incelemesi.**
   - İlk iş, 112 yollamasız bulgunun bağımsız bir hukukçu tarafından incelenmesidir (`inceleme/kuyruk.json`, `inceleme/inceleme_formu.csv`).
   - İnceleme yapılmadan kesinlik (precision) yayımlanmaz.
   - Pilot örneklem hazır: `inceleme/orneklemler/kesinlik_pilot_60.json`.
2. **Duyarlılık (recall) için bağımsız bir bilinen-pozitif listesi.** Mevcut 38 çiftlik liste aynı süzgeçle ayarlandığı için yansız değildir.
3. **Kurum yönetmeliklerinden çıkan adayların okunması.** Eleme sonrası 1.536 adayın 1.285'i henüz okunmadı (`python3 scripts/ek_okuma.py` ile yeni bir okuma turu; ek okuma kimlikleri donmuş olduğundan yeni tur ayrı bir klasöre yazılmalı).
4. **Ayrıştırıcının düzeltilmesi.** Ana hattın atıf çıkarıcısı şu kalıpları kaçırıyor:
   - ek/geçici madde öneki ("ek 24 üncü madde" `24` olarak çıkar);
   - mükerrer maddeler;
   - toplu mülga başlıkları ("Madde 44 ilâ 52 –");
   - Türkçe harfli ekler.

   Bu kalıplar `scripts/ortak_model.py` ve `scripts/genis_tarama.py` içinde çözüldü, ama ana tarama donmuş adaylara dayandığı için oraya taşınmadı. Taşınırsa yeni adaylar yeni kimliklerle eklenir.
5. **Atfın oluşturulma tarihi.** Kaynak hükmün yürürlüğe girdiği tarih çıkarılmıyor; "atıf yapıldığı tarihte hedef var mıydı" sorusu bu yüzden çoğunlukla kurala dayanıyor.
6. **AYM kararlarının metinleri.** İptal kararlarının yürürlük tarihleri okunmadı (soru 4 çoğunlukla "bilinmiyor").
7. **Külliyatın arşivlenmesi.** Anlık görüntünün DOI'li bir arşive konması gerekiyor (ör. Zenodo). Arşivlemeden önce kullanıcı onayı alınmalı.
8. **Sürüm etiketi** (`v0.2.0`) ve `CITATION.cff` güncellemesi.
9. **Fıkra ve bent düzeyinde tarama.** Ortak model ve Lean modeli bu düzeyi taşıyor, ama atıf çıkarıcı fıkra/bent düzeyinde çalışmıyor.
10. **Cumhurbaşkanlığı kararları (4.361), tebliğler (5.011) ve üniversite yönetmelikleri (5.740).** Henüz kapsam dışı.

## Yayına alma

Yayın kullanıcı onayı gerektirir. Bu dalda hiçbir push ya da yayın yapılmadı. Adımlar:

1. Dalı gözden geçirip commit edin.
2. `git push -u origin platform/genisletme` ve PR açın. CI iş akışları ilk kez burada çalışır.
3. PR birleştirildikten sonra depo ayarlarında **Settings → Pages → Source: GitHub Actions** seçin.
4. **Actions → Statik site → Run workflow** çalıştırın (`pages.yml`).
5. Site adresi: `https://hasanimer.github.io/mevzuat-lean/`. Uygulama hash yönlendirmesi kullandığı için ek sunucu ayarı gerekmez. Vite `base` değeri göreli (`./`) bırakılmalıdır.
