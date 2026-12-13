# Denetim raporu (AUDIT)

Platform genişletmesine başlamadan önce mevcut projenin gerçek kodu ve üretilmiş verisi incelendi. Bu belge o incelemenin özetidir.

> Yayımlanan sürüm notu: Özgün raporda başka projelerin incelenmesine ayrılan bölümler ve o projelerin verisine dayanan maddeler bu sürümden çıkarıldı; numaralar bu yüzden atlıyor olabilir. README beyanlarıyla yetinilmedi; sayılar dosyalardan yeniden sayıldı.

- Tarih: 12 Aralık 2026.
- İncelenen MevzuatLean commit'i: `70d29cf` (`denetim/aym-iptali`), yerel külliyat manifest özeti `55f7adeb…`.
- İnceleme yöntemi: altı inceleme ajanı (dil modeli), her birinin çıktısını ayrı bir denetçi ajan bağımsız betiklerle yeniden saydı. Dış depoların kodu çalıştırılmadı; yalnız dosyaları okundu.
- Bu belgedeki "doğrulandı", dosyadan yeniden sayıldı demektir. Hukuki doğruluk iddiası değildir.
- **Bu belge tarihli bir kayıttır; sayıları `70d29cf` durumunu gösterir ve güncellenmez.** Güncel sayılar README.md'de ve `scripts/tutarlilik.py` çıktısındadır. Sonraki değişikliklerden bazıları: 13 Aralık 2026'da aralık başlıklarıyla mülga 31 kayıt `maddeYok`tan `maddeMulga`ya geçti, bir zaman teoremi kaldırıldı ve ayrıştırma hatası yüzünden okunmamış 36 aday okunup 18'i ana kümeye eklendi (bulgu 259 → 277).

## 1. Başlangıç durumu

| Denetim | Sonuç |
|---|---|
| `lake build` | Geçti (23 iş) |
| `scripts/tutarlilik.py` | 26/26 geçti |
| `scripts/AksiyomDenetimi.lean` | 790 sabit; projenin 376 teoreminin hiçbiri aksiyoma dayanmıyor. Aksiyom kullanan 7 sabit, Lean'in yapılar için ürettiği `injEq` eşitlikleri (yalnız `propext`). `sorryAx` ve `Lean.ofReduceBool` yok. |
| CI | Yalnız `main` dalında: yasak sözcük taraması ve `lake build`. Aksiyom denetimi ve Python denetimleri CI'da çalışmıyordu. |
| Python testleri | Yoktu. |
| Lean bağımlılığı | Yok (`lake-manifest.json`: `packages: []`, Mathlib yok). Araç zinciri `leanprover/lean4:v4.36.0`. |

### 1.1 Sayılar (dosyalardan yeniden sayıldı)

| Ölçü | Değer | Tanım |
|---|---:|---|
| Okunan aday | 1.194 | `results/adaylar_tum/v2/v3.json` |
| Bulgu (tarama) | 259 | `dogrulanan.json` → `kabul` |
| Yollamalı / yollamasız | 162 / 97 | `karar` |
| Belirsiz / sahte | 21 / 914 | `reddedilen` |
| Hat öncesi kayıt | 29 (28 bulgu + 1 belirsiz) | `bulgular.json` |
| Teorem (tarama / hat öncesi / zaman) | 243 / 29 / 104 = 376 | Hat öncesindeki 29'un biri kontrol teoremidir (CMK m. 250 `tamam`). |
| Benzersiz önerme (hedef, madde, sonuç) | 136 | Teoremli 243 kayıt |
| Benzersiz atıf çifti | 254 | 5 kayıt başka bir kaydın yinelemesi |
| Benzersiz kaynak / hedef kanun | 127 / 94 | |
| Kanundan kanuna mülga madde atfı | 87 | `sonuc = maddeMulga`, kaynak ve hedef kanun, benzersiz (kaynak kanun, madde, hedef kanun, madde). **64'ü aynı kanun içi**; iki ayrı metin arasındaki 24, Anayasa hariç 20. |

## 2. Bulunan sorunlar

### 2.1 Model ve ayrıştırma

1. **Ek, geçici ve mükerrer maddeler modelde ifade edilemiyor.** `Desig = numara * 100 + harf` yalnız `\d+(/[A-Z])?` biçimini kabul eder. Külliyattaki madde başlıklarının yaklaşık %18'i (6.092 ek/geçici başlık) Lean madde ağacına girmez. Altı bulgu bu yüzden teoremsizdir.
2. **Türkçe harfli ekler düşüyor.** 4/Ç, 41/İ ve 8/Ğ gibi yedi başlık ağaçtan düşer. Atıf çıkarıcı da yalnız ASCII `[A-Z]` tanıdığı için "41/İ" atfını `41` olarak çıkarır.
3. **Atıf çıkarıcı "ek 24 üncü madde" ifadesini `24` olarak çıkarır.** Ek ya da geçici öneki atılır, hedef numara yanlış olur. Doğrulama aşaması bunları alıntıdan yakalayıp teoremsiz bırakır ya da sahte sayar.
4. **Mükerrer maddeler ayrıştırılmıyor.** 9 dosyada 131 başlık var; bunların gövdesi önceki maddeye karışır.
5. **Fıkra ve bent modellenmiyor.** "Madde yürürlükte, bent mülga" durumu görünmez.
6. **Üç bulgu KHK'ye gidiyor ama kanun olarak modellenmiş.** Aday 118, 681 (KHK 217) ve 683 (KHK 227). README'deki "KHK'lere yapılan atıflar taranmadı (tek istisna KHK 90)" cümlesiyle çelişir. Önerme (mülga) doğrudur, tür etiketi yanlıştır.
7. **Aynı numaralı Kanun ile KHK ayrılmıyor.** Örnek: 644 sayılı Kanun (1965) ve 644 sayılı KHK (2011). Lean'de ikisi de `t_644` adını alır.
8. **Madde ağacının sıralılığı Lean'de tanımlanmamış ve kanıtlanmamış.** Bozuk bir ağaç sahte `maddeYok` doğurabilir.
9. **`Python 'Geçici'.upper()` noktasız I üretir.** Kabul listesinde hem `GEÇICI` hem `GEÇİCİ` anahtarları var.

### 2.2 Yeniden üretilebilirlik

1. Külliyat git dışıdır ve arşivlenmiş bir anlık görüntüsü (DOI) yoktur. Manifest yalnız "aynı mı" sorusunu yanıtlar.
2. Dil modeli kararları yeniden üretilemez. Girdi partilerini bölen betik depoda yok.
3. `corpus/_ayristirma.pkl` önbelleği külliyat değişince geçersizleşmez. Pickle güvenilmeyen dosyada kod çalıştırma riski taşır.
4. `dogrulanan_uret.py` ve `tutarlilik.py` eksik mülga metni ağdan indirebilir, yazabilir ya da silebilir. `tutarlilik.py` "salt okunur" der, bu yan etki belgelenmemiştir.
6. `results/adaylar_ham.json` git dışıdır. Duyarlılığın "ham" aşaması ve `tarama_ozeti.json` klondan yeniden üretilemez.

### 2.3 Belge ile veri uyuşmazlıkları

- "Her push'ta CI çalışır" ifadesi yalnız `main` için doğrudur.
- "25 bulgunun teoremi var (29 teorem)" ifadesinde teoremlerden biri kontrol teoremidir.
- README, liste kaynağını mevzuat.gov.tr diye anar; liste aslında Bedesten servisinden (bedesten.adalet.gov.tr) alınır.
- 3392, 4749 ve 6326 numara çakışması örnekleri `cakisan_numaralar.json` içinde yok; çakışma denetimi yalnız ikisi de yürürlükte görünen numaraları kapsıyor.

### 2.4 Lisans

`MevzuatLean/Model.lean`, `Zaman.lean` ve `Metin.lean` DVNS Law'ın (MIT) `Model.lean`, `Storico.lean` ve `Testo.lean` dosyalarının yapısını uyarlar. README'de atıf vardı ama MIT bildirimi yoktu. Bildirim [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) dosyasına eklendi.

## 4. Bu denetimden çıkan düzeltme listesi

Bu genişletme (`platform/genisletme` dalı) aşağıdakileri ele alır; her birinin durumu [ROADMAP.md](ROADMAP.md) dosyasındadır:

1. Ek, geçici ve mükerrer maddeleri ve Türkçe harfli ekleri ifade eden yeni Lean modeli (`MevzuatLean/Hukuk/`). Eski model değiştirilmedi.
2. KHK hedeflerinin ortak veri modelinde ayrı türle işaretlenmesi (`results/birlesik/`).
3. CI'a aksiyom denetimi, Python testleri, negatif kontroller ve golden testler.
6. İnsan inceleme altyapısı. Şu an hiçbir kayıt insan tarafından incelenmemiştir.
