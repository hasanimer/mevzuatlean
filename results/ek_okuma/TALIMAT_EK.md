# Ek okuma talimatı (results/dogrulama/TALIMAT.md'ye ek)

Önce `results/dogrulama/TALIMAT.md` dosyasını oku. Karar sınıfları, sahte pozitif kalıpları ve alıntı kuralları aynen geçerlidir. Bu ek yalnız şu farkları getirir.

## Girdi ve çıktı

- Girdi: `results/ek_okuma/girdi_<K>.json`.
- Çıktı: `results/ek_okuma/cikti_<K>.json`. Biçim TALIMAT.md'deki ile aynıdır. `id` alanı dizgedir (`"G301"`).
- Yalnız kendi çıktı dosyanı yaz. Başka hiçbir dosyayı değiştirme. Commit ya da push yok.

## Aday türü

> Yayımlanan sürüm notu: Talimatın ilk hâlinde başka bir projenin verisinden türetilen `E…` adayları için bir bölüm de vardı. O adaylar ve bölüm bu sürümden çıkarıldı.

**`G…` (kume: `genis`).** Kaynak kanun değil; bir KHK, Cumhurbaşkanlığı kararnamesi, Cumhurbaşkanlığı ya da Bakanlar Kurulu yönetmeliği, tüzük ya da kurum yönetmeliğidir.

- Kaynak metin: `kulliyat_genis/<kaynak_tur>/<kaynak_no>_<kaynak_tertip>.txt`.
- Hedef `hedef_tur` alanındadır:
  - `kanun` → `corpus/<no>.txt`;
  - `khk` → `kulliyat_genis/KHK/<no>_5.txt`, yoksa `corpus/khk/<no>.txt`, yoksa `corpus/mulga/<no>.txt`;
  - `cb_kararname` → `kulliyat_genis/CB_KARARNAME/`;
  - `cb_yonetmelik`, `yonetmelik`, `tuzuk` → ilgili klasör.
- Yönetmeliklerde sık görülen sahte kalıplar:
  - **Dayanak maddesi** ("Bu Yönetmelik, … Kanunun 12 nci maddesine dayanılarak hazırlanmıştır"). Dayanak hükmü mülgaysa bu gerçek bir bulgu olabilir, çünkü yönetmeliğin dayanağı kalkmıştır. Ancak dayanak maddesindeki atıf tarihsel bir kayıt da sayılabilir. Böyle bir kaydı `gercek_…` diye sınıflandırabilirsin, ama `neden` alanında "dayanak maddesi" diye açıkça belirt.
  - **Yürürlükten kaldırılan yönetmelik listesi.**
  - **"(Değişik: …)" notları.**
- "Mülga belgeye atıf" türünde hedef bütünüyle mülga bir KHK ya da kanundur. Kaldıran hükmü alıntıla.

## Hedef metin bulunamazsa

Ağdan indirme yapma. Kanıtı bulunamayan kaydı `belirsiz` yap ve nedenini yaz.

## Bitirmeden önce (zorunlu)

```
python3 scripts/ek_okuma.py kontrol results/ek_okuma/cikti_<K>.json
```

Sıfır sorunla bitene kadar alıntıları düzelt. Düzeltemiyorsan kararı `belirsiz` yap. Ana oturum aynı denetimi yapacak; kanıtı tutmayan kayıt reddedilir.

## Son rapor

Karar dağılımını ver. Gerçek bulguların her biri için bir satır yaz: id, kaynak → hedef ve kısa gerekçe.
