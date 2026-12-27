# MevzuatLean web arayüzü

Statik bir React uygulamasıdır: Vite, TypeScript, Tailwind CSS ve Sigma.js ile yazılmıştır. Sunucu gerektirmez; hash yönlendirmesi kullandığı için GitHub Pages'te çalışır.

## Geliştirme

```bash
pnpm install
```

```bash
pnpm veri
```

`pnpm veri`, depodaki sonuç dosyalarından `public/veri/` altına parçalı JSON üretir (`scripts/web_veri_uret.py`). Madde metinleri için yerel külliyat (`corpus/`, git dışı) gerekir. Külliyat yoksa ilgili bölümler "veri yok" gösterir.

```bash
pnpm dev
```

## Test ve derleme

```bash
pnpm test
```

```bash
pnpm build
```

Veri üreticisinin testleri depo kökünden çalıştırılır:

```bash
uv run --no-project --with pytest python -m pytest web/testler_py -q
```

## Sayfalar

| Yol | İçerik |
|---|---|
| `#/` | Arama, sayaçlar, dağılımlar, ana sayılara eklenmeyen katmanlar |
| `#/yonetmelik`, `#/yonetmelik/cby-116910` | Ad, kurum, RG sayısı veya kimlikle arama, dayanaklar, adaylar ve bulgular |
| `#/harita?yonetmelik=cby-116910` | Seçilen yönetmeliğe gelen ve yönetmelikten çıkan atıflar |
| `#/harita` | Kanunlar arası atıf ağı (tablo alternatifiyle) |
| `#/kanun`, `#/kanun/<no>`, `#/kanun/<no>/m/<madde>` | Kanun kontrolü ve kanun sayfası. Desteklenen arama biçimleri: `657 m. 210`, `TBK 344`, `CMK 250`. |
| `#/bulgu/<kimlik>` | Bulgu detayı (ör. `#/bulgu/ML-A29`) |
| `#/cbk`, `#/cbk/<no>/m/<madde>` | Cumhurbaşkanlığı kararnameleri dizini ve madde sayfası |
| `#/ek` | Ek okuma turu ve geniş tarama adayları (ana sayılara eklenmez) |
| `#/indir` | Excel, CSV, JSON, SQLite, Lean dosyaları, veri sözlüğü, lisanslar |
| `#/yontem` | Yöntem ve sınırlılıklar |

## İlkeler

- Sayaçlar yalnız veriden gelir. Veri yoksa sayı uydurulmaz, "veri yok" yazılır.
- Dil modeli okuması insan incelemesi olarak gösterilmez. İnsan inceleme sayısı yalnız `inceleme/kayitlar.jsonl` içindeki `rol: insan` satırlarından hesaplanır.
- Açık ve koyu tema desteklenir. Sayfalar klavyeyle gezilebilir. `prefers-reduced-motion` tercihine uyulur. Dar ekranda tablolar yatay kaydırılır.

## Yönetmelik verisi

Depo kökünden `python3 -I scripts/web_veri_uret.py --yalniz-yonetmelik` komutu yalnızca `web/public/veri/yonetmelik/` altını günceller. Tam üretim de bu adımı içerir. Girdiler `results/yonetmelik/` altındaki envanter, atıf, dayanak, aday, okuma ve teorem dosyalarıdır.

Ana sayfa yalnızca özeti yükler. Yönetmelik araması dizini, harita kimliğin son iki hanesine ait atıf listesini kullanır. Ayrıntı sayfası ayrıca ilgili `.json.gz` dosyasını indirir. Tarayıcı dosyayı DecompressionStream ile açar. Sunucu gzip kodlamasını kendisi bildirirse açılmış JSON da okunur.

Kanun sayfalarındaki eşleşmeler numaraya dayanır. Aynı numaranın birden fazla tertibi olabilir. Yönetmelik kimliği kaynak sistemin belge kimliğine dayanır. MevzuatNo resmî yönetmelik numarası olarak kullanılmaz. Metinler bütünüyle yayımlanmaz. Adaylar ve dil modeli bulguları ana kanun sayılarına eklenmez.

### Atıf akışı

[awesome-dataviz](https://github.com/hal9ai/awesome-dataviz) listesindeki Sankey örneklerinden esinlenen SVG diyagramı, gelen ve giden atıfları mevzuat türüne göre toplar. İki yön aynı ölçeği kullanır. Toplamlar birbirinden bağımsızdır. Bir tür seçildiğinde iki bağlantı listesi de süzülür. İç atıflar ve çözülemeyenler ayrı gösterilir. Kanun haritasında her yönün çubukları o yöndeki en yüksek atıf sayısına göre ölçeklenir.

### İnceleme grafı

`#/harita?inceleme=ML-A1` adresinde kaynak, hedef, değişiklik ve yollama bilgileriyle birlikte dil modeli okumasını, Lean teoremlerini ve insan incelemesini açabilirsiniz. ML-A tarama kayıtlarını, ML-H ilk incelemeyi, ML-Y yönetmelik bulgularını gösterir. Örneğin `#/harita?inceleme=ML-Y10` iki okumanın ayrıştığı bir kayıttır.

Graf mevcut kayıtlardaki ilişkileri gösterir. Düğümlerin konumu kronolojik sıra veya hukuki kesinlik ifade etmez. Eksik alıntı, ilgili hükmün bulunmadığı anlamına gelmez. İnceleme grafı [ARTEX](https://github.com/BaaRai/ARTEX) projesinde inceleme kayıtlarının ayrı bir ağda gösterilmesinden ve [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) projesinin kanıt raporlama yaklaşımından esinlenmiştir.

### Cumhurbaşkanlığı kararnameleri

`#/cbk` yerel kararname dizinini, `#/cbk/1/m/254` ise seçili maddeyi açar. Ana aramada “CBK 1 m. 254” veya “CBK 4” kullanılabilir. Belge sayfası yönetmelik atıflarını ve dayanakları birlikte gösterir. Madde sayfasında yalnızca o maddeyi açıkça dayanak gösteren yönetmelikler listelenir.

`--yalniz-yonetmelik` seçeneği bağlantılı CBK dizinini de günceller. Metinler yerel `kulliyat_genis/CB_KARARNAME/` dizininden alınır. Ayrıştırma sonucu bir yürürlük tespiti değildir. Eksik kayıtlarda resmî metin bağlantısı kullanılır.
