# Aday atıf doğrulama talimatı

Proje: `~/Developer/mevzuat-lean`. Önce `~/Developer/AGENTS.md` oku (yeni global kurulum yok, Türkçe yaz,
commit ve push YOK, yalnızca kendi çıktı dosyanı yaz).

## Amaç

Türk kanunlarında **mülga veya karşılığı değişmiş hükümlere yapılan atıfları** bulmak. Otomatik tarayıcı aday
listesi çıkardı. Adayların çoğu SAHTE pozitiftir (ilk 203 adayın %66'sı). Senin işin her adayı **metinden okuyup**
karar vermek. Tahmin yürütme, okuduğunu yaz.

## Veri

- Yürürlükteki bütün kanunların düz metni: `corpus/<kanun_no>.txt` (örn. `corpus/5510.txt`). 903 kanun.
- Bütünüyle mülga kanunların metni: `corpus/mulga/<kanun_no>.txt` (önceden indirildi, varsa orayı oku).
  Orada yoksa: `curl -sL -m 60 -A 'Mozilla/5.0' 'https://www.mevzuat.gov.tr/anasayfa/MevzuatFihristDetayIframe?MevzuatTur=5&MevzuatNo=<no>&MevzuatTertip=<tertip>'`
  (tertip için `corpus/_mulga.json`; script ve etiketleri sök, `html.unescape`, istekler arası ≥1 sn bekle,
  çok sayıda kanun indirme).
- Aday dosyan: `results/dogrulama/girdi_<K>.json`. Her aday: `id`, `kaynak_kanun`, `kaynak_madde`, `hedef_kanun`,
  `hedef_madde`, `tur`, `atif_biçimi`, `baglam` (kısa), `etiketler`.
- Madde başlığı biçimleri: `Madde 12-`, `MADDE 12 –`, `Madde 59 .-`, `Geçici Madde 3`, `EK MADDE 1`, `Madde 12/A`.
  Mülga madde: gövdesi `(Mülga: GG/AA/YYYY-NNNN/NN md.)` ya da `(İptal: Anayasa Mahkemesinin ...)` dışında boştur.
  Aralıklı mülga başlık: `Madde 53 – 55 – (Mülga ...)`, `MADDE 4 ila 7-`, `Madde 1 ilâ 96`.

## Karar sınıfları

| karar | ne zaman |
|---|---|
| `gercek_yollamasiz` | Atıf yapılan madde/kanun gerçekten mülga (veya hiç yok), atıf canlı bir **işleyen hüküm** içinde ve atfı yeni hükme yönlendiren bir yollama hükmü **bulunamadı**. |
| `gercek_yollamali` | Aynısı, ama mülga edici kanunda veya başka kanunda genel bir yollama var ("... atıflar ... yapılmış sayılır"). Yollamayı kanun/madde ve birebir alıntıyla ver. |
| `sahte` | Aşağıdaki sahte pozitif kalıplarından biri. |
| `belirsiz` | Kanıtla karar veremedin. Nedenini yaz. |

## Sahte pozitiflerin tipik nedenleri (ilk turdan)

1. **Ayrıştırma hatası**: `Geçici Madde 20`, `Ek Madde 37`, `ek 81` atfı düz `20`, `37`, `81` diye aranmış; hedefte o madde var ve mülga değil.
2. **Bent/fıkra işareti madde sanılmış**: `4/B` = 4. maddenin (B) bendi; `m. 12/c`; fıkra numarası.
3. **Yanlış hedef kanun**: "aynı Kanunun", "Anayasanın", "Türk Ceza Kanununun", "Kültür ve Tabiat Varlıklarını Koruma Kanunu" gibi ifadeden hedef yanlış çözülmüş (ör. 5607 değil 2863). Cümleden gerçek hedefi çıkar.
4. **Kaynak kaldırma/değiştirme/geçiş maddesi**: kaynak madde bir "yürürlükten kaldırılan hükümler" listesi (örn. 5510 m. 106, 213 m. 415, 6940 m. 25), "değişik ... madde" cümlesi ya da değiştiren kanunun kendi madde numarası. Bunlar canlı atıf değil.
5. **Bilinçli geçiş/tarihsel atıf**: "... yürürlükte iken", "... uyarınca", belirli bir tarihe kadar uygulanan geçici hüküm; kaldıran kanunun kendi geçici maddesi hedefi bilerek anıyor.
6. **Hedef madde var ve yürürlükte**; ayrıştırıcı başlığı bulamamış ya da numara yeni içerikle yeniden kullanılmış (`Mülga` + `Başlığı ile Birlikte Yeniden Düzenleme`). Numara yeni içerikle sürüyorsa sahtedir; anlam kayması varsa `belirsiz` yaz ve açıkla.
7. **Liste/aralık**: "28, 37-46, 50-57 ... ve 111 inci maddeler" gibi aralıklı listede ayrıştırıcının ürettiği sahte numara.
8. **Kısmen yürürlükteki eski kanun**: 506, 5434, 1479, 2925 gibi kanunlarda bazı maddeler hâlâ yürürlüktedir; "bütünüyle mülga" demek için kaldıran hükmü oku. Aralıklı mülga başlıkta (`Madde 1 ilâ 96 – (Mülga)`) kalan bir maddeye atıf **gerçek** bulgudur.

## Her aday için

1. Kaynak maddenin metnini `corpus/<kaynak_kanun>.txt` içinde bul. Atfın cümlesini oku. Gerçekten hangi kanunun hangi maddesine atıf yapılıyor?
2. Hedef maddeyi (veya mülga kanunu) hedef metinde bul. Mülga mı, yok mu, yürürlükte mi? Mülga eden kanun/maddeyi not et.
3. Atıf canlı bir işleyen hüküm mü, yoksa yukarıdaki sahte kalıplardan biri mi?
4. Gerçekse yollama hükmü ara (mülga edici kanunda, kaynak kanunda, genel yollama maddelerinde).

**Verimlilik:** adaylar hedef kanuna göre sıralı. Aynı hedef için mülgalık kanıtını ve yollamayı bir kez bul, sonra
her adayın atıf cümlesini ayrı oku. Dosyayı her 10 adayda bir güncelle (yarıda kalırsa iş kaybolmasın).

## Çıktı

`results/dogrulama/cikti_<K>.json`: JSON listesi, **her aday için bir nesne**:

```json
{"id": 123, "karar": "gercek_yollamali", "neden": "1-2 cümle Türkçe",
 "alinti_atif": "kaynak kanun metninden BİREBİR alıntı, 40-300 karakter, atfı gösteren cümle",
 "alinti_mulga": "mülgalığı/yokluğu gösteren BİREBİR alıntı (en az 25 karakter): hedef madde başlığı + (Mülga: ...) notu, ya da kaldıran cümle",
 "mulga_eden": "7099/23", "yollama": {"hukum": "6502 m. 87", "alinti": "birebir"}}
```

- `sahte` kararında `alinti_mulga` boş olabilir; `alinti_atif` ve `neden` gerekir.
- `yollama` yoksa `null`.
- Alıntılar kanun metinlerinden **kelimesi kelimesine** kopyalanır (boşluk farkı önemsiz, `[12]` gibi dipnot imleri
  yok sayılır). Kısaltma, `...`, yeniden yazım yok.
- Uydurma tarih, madde numarası ya da alıntı kesinlikle yasak. Doğrulayamadığını `belirsiz` yaz.

## Bitirmeden önce (zorunlu)

```
python3 scripts/kanit_kontrol.py results/dogrulama/cikti_<K>.json
```

Bu betik gerçek bulgu dediğin kayıtların alıntılarını külliyatta arar ve bulamadıklarını listeler. Hata veren her alıntıyı
külliyat metninden birebir kopyalayarak düzelt (düzeltemiyorsan kararı `belirsiz` yap). Betik sıfır sorunla bitene kadar
tekrarla. Ana oturum aynı kontrolü yapacak; kanıtı bulunamayan kayıt reddedilir.

## Son rapor

Kaç `gercek_yollamasiz` / `gercek_yollamali` / `sahte` / `belirsiz`, ve en güçlü 5 gerçek bulgu (id, kaynak → hedef).
