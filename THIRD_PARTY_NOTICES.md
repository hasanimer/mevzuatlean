# Üçüncü taraf bildirimleri

MevzuatLean'in kendi kodu MIT ([LICENSE](LICENSE)), kendi verisi CC BY 4.0 ([LICENSE-DATA.md](LICENSE-DATA.md)) lisanslıdır. Bu dosya, projenin yararlandığı başka çalışmaları ve onların lisans yükümlülüklerini listeler. Başka projelerin verisi bu depoda yer almaz.

Aşağıdaki projelerin lisans dosyaları, incelenen commit'teki hâliyle aynen [`third_party/`](third_party) klasöründe tutulur. Bu projelerden türetilen bir dosya dağıtıldığında o klasör de birlikte dağıtılmalıdır.

İncelenen sürümler (12 Aralık 2026, sığ klon):

| Proje | Commit | Lisans | Bu projede nasıl kullanıldı |
|---|---|---|---|
| [dg996/dvns-law](https://github.com/dg996/dvns-law) (DVNS Law, İtalyan hukuku) | `0c6524680b155b730f91d0dabf8e101d3e83c64d` | Kod MIT; veri CC BY 4.0 (`LICENSE-DATI`) | Fikir ve yapı. `MevzuatLean/Model.lean`, `Zaman.lean` ve `Metin.lean` dosyaları DVNS'in `Model.lean`, `Storico.lean` ve `Testo.lean` dosyalarının yapısını ve işlevlerini Türkçeye uyarlar. Telif bildirimi bu yüzden aşağıda aynen verilmiştir. DVNS verisi alınmamıştır. |
| [lexifina/lean-us-law](https://github.com/lexifina/lean-us-law) | `07d1dc154aefdea4e156a0fdb794ed8ac71d43cc` | CC0 1.0 | Tasarım fikirleri: yürürlük aralığı, kanıtlanan/okunan ayrımı, tam liste ile yokluk iddiası, mutasyon testi. Kod ve veri alınmamıştır. CC0 hukuki yükümlülük doğurmaz; atıf akademik dürüstlük gereğidir. |

Kanun metinleri mevzuat.gov.tr, Resmî Gazete, TBMM ve bakanlık sitelerinden alınmıştır. 5846 sayılı Fikir ve Sanat Eserleri Kanununun 31 inci maddesi uyarınca kanun ve resmî düzenlemeler serbestçe çoğaltılabilir; külliyat depoya konmaz, yalnız sha256 manifesti yayımlanır.

## Yazı tipleri

Web arayüzü iki yazı tipini kendi alan adından sunar. Dosyalar değiştirilmemiştir; lisans metinleri [`web/public/yazitipi/`](web/public/yazitipi) klasöründedir ve siteyle birlikte yayımlanır.

| Yazı tipi | Lisans |
|---|---|
| Hanken Grotesk | SIL Open Font License 1.1 ([metin](web/public/yazitipi/HankenGrotesk-OFL.txt)) |
| Source Serif 4 | SIL Open Font License 1.1 ([metin](web/public/yazitipi/SourceSerif4-OFL.txt)) |

## DVNS Law: MIT bildirimi (aynen)

```
MIT License

Copyright (c) 2026 Dove Vanno I Nostri Soldi

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Web arayüzü bağımlılıkları

`web/` altındaki uygulamanın npm bağımlılıkları ve lisansları `web/package.json` ve `web/pnpm-lock.yaml` dosyalarındadır (React, Vite, Tailwind CSS, Sigma.js, graphology, D3; hepsi MIT ya da ISC/BSD türü izin lisansları). Derlenmiş pakette bu bağımlılıkların lisans bildirimleri korunur.
