-- Bu dosya scripts/gen_yonetmelik_lean.py tarafından üretilir; elle düzenlemeyin.
import MevzuatLean.Hukuk.Yonetmelik
set_option maxRecDepth 400000
set_option synthInstance.maxSize 8192
set_option synthInstance.maxHeartbeats 1000000
namespace Mevzuat.Hukuk.Yonetmelik.Teorem
open Mevzuat.Hukuk Mevzuat.Hukuk.Yonetmelik

/-! Yönetmelik bulguları için biçimsel doğrulama verisi ve teoremleri.
Yalnız `alinti_dogrulandi = true` ve `okuma_durumu = "iki_okuma_uyusuyor"` olan,
hedef durumu külliyattan bağımsız olarak doğrulanabilen kayıtlar teorem alır.
Görüş ayrılığı olan kayıtlar (ML-Y10, ML-Y52) teorem dışındadır. -/

def veriGunu : Gun := 20261212
def yrr : List Olay := [.yururlugeGiris none]
def mlg : List Olay := [.yururlugeGiris none, .ilga none "güncel metindeki mülga notu"]
def ipt : List Olay := [.yururlugeGiris none, .iptal none none]

/-- 72775 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_72775_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 72775, some 5⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 76913 sayılı Yönetmelik: 3 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_76913_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 76913, some 5⟩, yrr, (.dugum (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, mlg, [], false⟩ .bos) 1024 ⟨⟨.madde, 32, 0⟩, yrr, [], false⟩ (.dugum .bos 1440 ⟨⟨.madde, 45, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 84821 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_84821_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 84821, some 5⟩, yrr, (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 85105 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_85105_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 85105, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 836620 sayılı Yönetmelik: 4 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_836620_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 836620, some 5⟩, yrr, (.dugum (.dugum (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos) 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos) 1056 ⟨⟨.madde, 33, 0⟩, yrr, [], false⟩ (.dugum .bos 1088 ⟨⟨.madde, 34, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 848029 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_848029_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 848029, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 859898 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_859898_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 859898, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 946101 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_946101_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 946101, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 968396 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_968396_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 968396, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 968792 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_968792_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 968792, some 5⟩, yrr, (.dugum .bos 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 979637 sayılı Yönetmelik: 4 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_979637_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 979637, some 5⟩, yrr, (.dugum (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos) 1664 ⟨⟨.madde, 52, 0⟩, yrr, [], false⟩ (.dugum .bos 2144 ⟨⟨.madde, 67, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 8610942 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_8610942_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 8610942, some 5⟩, yrr, (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 8913838 sayılı Yönetmelik: 7 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_8913838_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 8913838, some 5⟩, yrr, (.dugum (.dugum (.dugum .bos 576 ⟨⟨.madde, 18, 0⟩, yrr, [], false⟩ .bos) 1088 ⟨⟨.madde, 34, 0⟩, yrr, [], false⟩ (.dugum .bos 1344 ⟨⟨.madde, 42, 0⟩, yrr, [], false⟩ .bos)) 1408 ⟨⟨.madde, 44, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1792 ⟨⟨.madde, 56, 0⟩, yrr, [], false⟩ .bos) 2912 ⟨⟨.madde, 91, 0⟩, yrr, [], false⟩ (.dugum .bos 4160 ⟨⟨.madde, 130, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 20047114 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_20047114_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 20047114, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 20047753 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_20047753_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 20047753, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 20111688 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_20111688_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 20111688, some 5⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 20112512 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_20112512_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 20112512, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 200611068 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_200611068_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 200611068, some 5⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 200611103 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_200611103_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 200611103, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 200915169 sayılı Yönetmelik: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_bkYonetmelik_200915169_t5 : NormVerisi := ⟨⟨.bkYonetmelik, 200915169, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1025 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_1025_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 1025, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1426 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_1426_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 1426, some 5⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3033 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_3033_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 3033, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3584 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_3584_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 3584, some 5⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 74123 sayılı CB Yönetmeliği: 2 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_74123_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 74123, some 5⟩, yrr, (.dugum (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, mlg, [], false⟩ .bos) 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 85488 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_85488_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 85488, some 5⟩, yrr, (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 715754 sayılı CB Yönetmeliği: 3 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_715754_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 715754, some 5⟩, yrr, (.dugum (.dugum .bos 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ .bos) 416 ⟨⟨.madde, 13, 0⟩, yrr, [], false⟩ (.dugum .bos 320288 ⟨⟨.ek, 9, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 848345 sayılı CB Yönetmeliği: 2 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_848345_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 848345, some 5⟩, yrr, (.dugum (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos) 1120 ⟨⟨.madde, 35, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 911779 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_911779_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 911779, some 5⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 20122665 sayılı CB Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbYonetmelik_20122665_t5 : NormVerisi := ⟨⟨.cbYonetmelik, 20122665, some 5⟩, yrr, (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1 sayılı CBK: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbk_1 : NormVerisi := ⟨⟨.cbk, 1, none⟩, yrr, (.dugum .bos 15328 ⟨⟨.madde, 479, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4 sayılı CBK: 2 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_cbk_4 : NormVerisi := ⟨⟨.cbk, 4, none⟩, yrr, (.dugum (.dugum .bos 1248 ⟨⟨.madde, 39, 0⟩, mlg, [], false⟩ .bos) 3744 ⟨⟨.madde, 117, 0⟩, ipt, [], false⟩ .bos), false, veriGunu⟩

/-- 506 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_506 : NormVerisi := ⟨⟨.kanun, 506, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 657 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_657 : NormVerisi := ⟨⟨.kanun, 657, none⟩, yrr, (.dugum (.dugum .bos 1824 ⟨⟨.madde, 57, 0⟩, mlg, [], false⟩ .bos) 6624 ⟨⟨.madde, 207, 0⟩, mlg, [], false⟩ (.dugum .bos 6688 ⟨⟨.madde, 209, 0⟩, mlg, [], false⟩ .bos)), false, veriGunu⟩

/-- 1086 sayılı Kanun: bütünüyle mülga (kaldıran: 6100/450). -/
def n_kanun_1086 : NormVerisi := ⟨⟨.kanun, 1086, none⟩, [.yururlugeGiris none, .ilga none "6100/450"], .bos, false, veriGunu⟩

/-- 1111 sayılı Kanun: bütünüyle mülga (kaldıran: 7179/63). -/
def n_kanun_1111 : NormVerisi := ⟨⟨.kanun, 1111, none⟩, [.yururlugeGiris none, .ilga none "7179/63"], .bos, false, veriGunu⟩

/-- 2162 sayılı Kanun: bütünüyle mülga (kaldıran: 2368/6). -/
def n_kanun_2162 : NormVerisi := ⟨⟨.kanun, 2162, none⟩, [.yururlugeGiris none, .ilga none "2368/6"], .bos, false, veriGunu⟩

/-- 2499 sayılı Kanun: bütünüyle mülga (kaldıran: 6362/139). -/
def n_kanun_2499 : NormVerisi := ⟨⟨.kanun, 2499, none⟩, [.yururlugeGiris none, .ilga none "6362/139"], .bos, false, veriGunu⟩

/-- 2924 sayılı Kanun: bütünüyle mülga (kaldıran: 6292/13). -/
def n_kanun_2924 : NormVerisi := ⟨⟨.kanun, 2924, none⟩, [.yururlugeGiris none, .ilga none "6292/13"], .bos, false, veriGunu⟩

/-- 3046 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_3046 : NormVerisi := ⟨⟨.kanun, 3046, none⟩, yrr, (.dugum .bos 1184 ⟨⟨.madde, 37, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 3056 sayılı Kanun: bütünüyle mülga (kaldıran: 703 KHK/218). -/
def n_kanun_3056 : NormVerisi := ⟨⟨.kanun, 3056, none⟩, [.yururlugeGiris none, .ilga none "703 KHK/218"], .bos, false, veriGunu⟩

/-- 3285 sayılı Kanun: bütünüyle mülga (kaldıran: 5996/47). -/
def n_kanun_3285 : NormVerisi := ⟨⟨.kanun, 3285, none⟩, [.yururlugeGiris none, .ilga none "5996/47"], .bos, false, veriGunu⟩

/-- 4703 sayılı Kanun: bütünüyle mülga (kaldıran: 7223/25). -/
def n_kanun_4703 : NormVerisi := ⟨⟨.kanun, 4703, none⟩, [.yururlugeGiris none, .ilga none "7223/25"], .bos, false, veriGunu⟩

/-- 4857 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_4857 : NormVerisi := ⟨⟨.kanun, 4857, none⟩, yrr, (.dugum .bos 1056 ⟨⟨.madde, 33, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4865 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_4865 : NormVerisi := ⟨⟨.kanun, 4865, none⟩, yrr, (.dugum (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, mlg, [], false⟩ .bos) 416 ⟨⟨.madde, 13, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4954 sayılı Kanun: bütünüyle mülga (kaldıran: KHK-703/2). -/
def n_kanun_4954 : NormVerisi := ⟨⟨.kanun, 4954, none⟩, [.yururlugeGiris none, .ilga none "KHK-703/2"], .bos, false, veriGunu⟩

/-- 5084 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_5084 : NormVerisi := ⟨⟨.kanun, 5084, none⟩, yrr, (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 5237 sayılı Kanun: 349 madde, tam madde dizini. -/
def n_kanun_5237 : NormVerisi := ⟨⟨.kanun, 5237, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos) 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos)) 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos) 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos) 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos))) 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos) 416 ⟨⟨.madde, 13, 0⟩, yrr, [], false⟩ .bos) 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 480 ⟨⟨.madde, 15, 0⟩, yrr, [], false⟩ .bos) 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos)) 544 ⟨⟨.madde, 17, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 576 ⟨⟨.madde, 18, 0⟩, mlg, [], false⟩ .bos) 608 ⟨⟨.madde, 19, 0⟩, yrr, [], false⟩ .bos) 640 ⟨⟨.madde, 20, 0⟩, yrr, [], false⟩ (.dugum .bos 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos)))) 704 ⟨⟨.madde, 22, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 736 ⟨⟨.madde, 23, 0⟩, yrr, [], false⟩ .bos) 768 ⟨⟨.madde, 24, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 832 ⟨⟨.madde, 26, 0⟩, yrr, [], false⟩ .bos) 864 ⟨⟨.madde, 27, 0⟩, yrr, [], false⟩ .bos)) 896 ⟨⟨.madde, 28, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 928 ⟨⟨.madde, 29, 0⟩, yrr, [], false⟩ .bos) 960 ⟨⟨.madde, 30, 0⟩, yrr, [], false⟩ .bos) 992 ⟨⟨.madde, 31, 0⟩, yrr, [], false⟩ (.dugum .bos 1024 ⟨⟨.madde, 32, 0⟩, yrr, [], false⟩ .bos))) 1056 ⟨⟨.madde, 33, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 1088 ⟨⟨.madde, 34, 0⟩, yrr, [], false⟩ .bos) 1120 ⟨⟨.madde, 35, 0⟩, yrr, [], false⟩ .bos) 1152 ⟨⟨.madde, 36, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ .bos) 1216 ⟨⟨.madde, 38, 0⟩, yrr, [], false⟩ .bos)) 1248 ⟨⟨.madde, 39, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 1280 ⟨⟨.madde, 40, 0⟩, yrr, [], false⟩ .bos) 1312 ⟨⟨.madde, 41, 0⟩, yrr, [], false⟩ .bos) 1344 ⟨⟨.madde, 42, 0⟩, yrr, [], false⟩ (.dugum .bos 1376 ⟨⟨.madde, 43, 0⟩, yrr, [], false⟩ .bos))))) 1408 ⟨⟨.madde, 44, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 1440 ⟨⟨.madde, 45, 0⟩, yrr, [], false⟩ .bos) 1472 ⟨⟨.madde, 46, 0⟩, yrr, [], false⟩ .bos) 1504 ⟨⟨.madde, 47, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1536 ⟨⟨.madde, 48, 0⟩, yrr, [], false⟩ .bos) 1568 ⟨⟨.madde, 49, 0⟩, yrr, [], false⟩ .bos)) 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 1632 ⟨⟨.madde, 51, 0⟩, yrr, [], false⟩ .bos) 1664 ⟨⟨.madde, 52, 0⟩, yrr, [], false⟩ .bos) 1696 ⟨⟨.madde, 53, 0⟩, yrr, [], false⟩ (.dugum .bos 1728 ⟨⟨.madde, 54, 0⟩, yrr, [], false⟩ .bos))) 1760 ⟨⟨.madde, 55, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 1792 ⟨⟨.madde, 56, 0⟩, yrr, [], false⟩ .bos) 1824 ⟨⟨.madde, 57, 0⟩, yrr, [], false⟩ .bos) 1856 ⟨⟨.madde, 58, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1888 ⟨⟨.madde, 59, 0⟩, yrr, [], false⟩ .bos) 1920 ⟨⟨.madde, 60, 0⟩, yrr, [], false⟩ .bos)) 1952 ⟨⟨.madde, 61, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 1984 ⟨⟨.madde, 62, 0⟩, yrr, [], false⟩ .bos) 2016 ⟨⟨.madde, 63, 0⟩, yrr, [], false⟩ .bos) 2048 ⟨⟨.madde, 64, 0⟩, yrr, [], false⟩ (.dugum .bos 2080 ⟨⟨.madde, 65, 0⟩, yrr, [], false⟩ .bos)))) 2112 ⟨⟨.madde, 66, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 2144 ⟨⟨.madde, 67, 0⟩, yrr, [], false⟩ .bos) 2176 ⟨⟨.madde, 68, 0⟩, yrr, [], false⟩ .bos) 2208 ⟨⟨.madde, 69, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2240 ⟨⟨.madde, 70, 0⟩, yrr, [], false⟩ .bos) 2272 ⟨⟨.madde, 71, 0⟩, yrr, [], false⟩ .bos)) 2304 ⟨⟨.madde, 72, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 2336 ⟨⟨.madde, 73, 0⟩, yrr, [], false⟩ .bos) 2368 ⟨⟨.madde, 74, 0⟩, yrr, [], false⟩ .bos) 2400 ⟨⟨.madde, 75, 0⟩, yrr, [], false⟩ (.dugum .bos 2432 ⟨⟨.madde, 76, 0⟩, yrr, [], false⟩ .bos))) 2464 ⟨⟨.madde, 77, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 2496 ⟨⟨.madde, 78, 0⟩, yrr, [], false⟩ .bos) 2528 ⟨⟨.madde, 79, 0⟩, yrr, [], false⟩ .bos) 2560 ⟨⟨.madde, 80, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2592 ⟨⟨.madde, 81, 0⟩, yrr, [], false⟩ .bos) 2624 ⟨⟨.madde, 82, 0⟩, yrr, [], false⟩ .bos)) 2656 ⟨⟨.madde, 83, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 2688 ⟨⟨.madde, 84, 0⟩, yrr, [], false⟩ .bos) 2720 ⟨⟨.madde, 85, 0⟩, yrr, [], false⟩ .bos) 2752 ⟨⟨.madde, 86, 0⟩, yrr, [], false⟩ (.dugum .bos 2784 ⟨⟨.madde, 87, 0⟩, yrr, [], false⟩ .bos)))))) 2816 ⟨⟨.madde, 88, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 2848 ⟨⟨.madde, 89, 0⟩, yrr, [], false⟩ .bos) 2880 ⟨⟨.madde, 90, 0⟩, yrr, [], false⟩ .bos) 2912 ⟨⟨.madde, 91, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2944 ⟨⟨.madde, 92, 0⟩, yrr, [], false⟩ .bos) 2976 ⟨⟨.madde, 93, 0⟩, yrr, [], false⟩ .bos)) 3008 ⟨⟨.madde, 94, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3040 ⟨⟨.madde, 95, 0⟩, yrr, [], false⟩ .bos) 3072 ⟨⟨.madde, 96, 0⟩, yrr, [], false⟩ .bos) 3104 ⟨⟨.madde, 97, 0⟩, yrr, [], false⟩ (.dugum .bos 3136 ⟨⟨.madde, 98, 0⟩, yrr, [], false⟩ .bos))) 3168 ⟨⟨.madde, 99, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 3200 ⟨⟨.madde, 100, 0⟩, yrr, [], false⟩ .bos) 3232 ⟨⟨.madde, 101, 0⟩, yrr, [], false⟩ .bos) 3264 ⟨⟨.madde, 102, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3296 ⟨⟨.madde, 103, 0⟩, yrr, [], false⟩ .bos) 3328 ⟨⟨.madde, 104, 0⟩, yrr, [], false⟩ .bos)) 3360 ⟨⟨.madde, 105, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3392 ⟨⟨.madde, 106, 0⟩, yrr, [], false⟩ .bos) 3424 ⟨⟨.madde, 107, 0⟩, yrr, [], false⟩ .bos) 3456 ⟨⟨.madde, 108, 0⟩, yrr, [], false⟩ (.dugum .bos 3488 ⟨⟨.madde, 109, 0⟩, yrr, [], false⟩ .bos)))) 3520 ⟨⟨.madde, 110, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 3552 ⟨⟨.madde, 111, 0⟩, yrr, [], false⟩ .bos) 3584 ⟨⟨.madde, 112, 0⟩, yrr, [], false⟩ .bos) 3616 ⟨⟨.madde, 113, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3648 ⟨⟨.madde, 114, 0⟩, yrr, [], false⟩ .bos) 3680 ⟨⟨.madde, 115, 0⟩, yrr, [], false⟩ .bos)) 3712 ⟨⟨.madde, 116, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3744 ⟨⟨.madde, 117, 0⟩, yrr, [], false⟩ .bos) 3776 ⟨⟨.madde, 118, 0⟩, yrr, [], false⟩ .bos) 3808 ⟨⟨.madde, 119, 0⟩, yrr, [], false⟩ (.dugum .bos 3840 ⟨⟨.madde, 120, 0⟩, yrr, [], false⟩ .bos))) 3872 ⟨⟨.madde, 121, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 3904 ⟨⟨.madde, 122, 0⟩, yrr, [], false⟩ .bos) 3936 ⟨⟨.madde, 123, 0⟩, yrr, [], false⟩ .bos) 3937 ⟨⟨.madde, 123, 1⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3968 ⟨⟨.madde, 124, 0⟩, yrr, [], false⟩ .bos) 4000 ⟨⟨.madde, 125, 0⟩, yrr, [], false⟩ .bos)) 4032 ⟨⟨.madde, 126, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 4064 ⟨⟨.madde, 127, 0⟩, yrr, [], false⟩ .bos) 4096 ⟨⟨.madde, 128, 0⟩, yrr, [], false⟩ .bos) 4128 ⟨⟨.madde, 129, 0⟩, yrr, [], false⟩ (.dugum .bos 4160 ⟨⟨.madde, 130, 0⟩, yrr, [], false⟩ .bos))))) 4192 ⟨⟨.madde, 131, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 4224 ⟨⟨.madde, 132, 0⟩, yrr, [], false⟩ .bos) 4256 ⟨⟨.madde, 133, 0⟩, yrr, [], false⟩ .bos) 4288 ⟨⟨.madde, 134, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 4320 ⟨⟨.madde, 135, 0⟩, yrr, [], false⟩ .bos) 4352 ⟨⟨.madde, 136, 0⟩, yrr, [], false⟩ .bos)) 4384 ⟨⟨.madde, 137, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 4416 ⟨⟨.madde, 138, 0⟩, yrr, [], false⟩ .bos) 4448 ⟨⟨.madde, 139, 0⟩, yrr, [], false⟩ .bos) 4480 ⟨⟨.madde, 140, 0⟩, yrr, [], false⟩ (.dugum .bos 4512 ⟨⟨.madde, 141, 0⟩, yrr, [], false⟩ .bos))) 4544 ⟨⟨.madde, 142, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 4576 ⟨⟨.madde, 143, 0⟩, yrr, [], false⟩ .bos) 4608 ⟨⟨.madde, 144, 0⟩, yrr, [], false⟩ .bos) 4640 ⟨⟨.madde, 145, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 4672 ⟨⟨.madde, 146, 0⟩, yrr, [], false⟩ .bos) 4704 ⟨⟨.madde, 147, 0⟩, yrr, [], false⟩ .bos)) 4736 ⟨⟨.madde, 148, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 4768 ⟨⟨.madde, 149, 0⟩, yrr, [], false⟩ .bos) 4800 ⟨⟨.madde, 150, 0⟩, yrr, [], false⟩ .bos) 4832 ⟨⟨.madde, 151, 0⟩, yrr, [], false⟩ (.dugum .bos 4864 ⟨⟨.madde, 152, 0⟩, yrr, [], false⟩ .bos)))) 4896 ⟨⟨.madde, 153, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 4928 ⟨⟨.madde, 154, 0⟩, yrr, [], false⟩ .bos) 4960 ⟨⟨.madde, 155, 0⟩, yrr, [], false⟩ .bos) 4992 ⟨⟨.madde, 156, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 5024 ⟨⟨.madde, 157, 0⟩, yrr, [], false⟩ .bos) 5056 ⟨⟨.madde, 158, 0⟩, yrr, [], false⟩ .bos)) 5088 ⟨⟨.madde, 159, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5120 ⟨⟨.madde, 160, 0⟩, yrr, [], false⟩ .bos) 5152 ⟨⟨.madde, 161, 0⟩, yrr, [], false⟩ .bos) 5184 ⟨⟨.madde, 162, 0⟩, yrr, [], false⟩ (.dugum .bos 5216 ⟨⟨.madde, 163, 0⟩, yrr, [], false⟩ .bos))) 5248 ⟨⟨.madde, 164, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 5280 ⟨⟨.madde, 165, 0⟩, yrr, [], false⟩ .bos) 5312 ⟨⟨.madde, 166, 0⟩, yrr, [], false⟩ .bos) 5344 ⟨⟨.madde, 167, 0⟩, yrr, [], false⟩ (.dugum .bos 5376 ⟨⟨.madde, 168, 0⟩, yrr, [], false⟩ .bos)) 5408 ⟨⟨.madde, 169, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5440 ⟨⟨.madde, 170, 0⟩, yrr, [], false⟩ .bos) 5472 ⟨⟨.madde, 171, 0⟩, yrr, [], false⟩ .bos) 5504 ⟨⟨.madde, 172, 0⟩, yrr, [], false⟩ (.dugum .bos 5536 ⟨⟨.madde, 173, 0⟩, yrr, [], false⟩ .bos))))))) 5568 ⟨⟨.madde, 174, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 5600 ⟨⟨.madde, 175, 0⟩, yrr, [], false⟩ .bos) 5632 ⟨⟨.madde, 176, 0⟩, yrr, [], false⟩ .bos) 5664 ⟨⟨.madde, 177, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 5696 ⟨⟨.madde, 178, 0⟩, yrr, [], false⟩ .bos) 5728 ⟨⟨.madde, 179, 0⟩, yrr, [], false⟩ .bos)) 5760 ⟨⟨.madde, 180, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5792 ⟨⟨.madde, 181, 0⟩, yrr, [], false⟩ .bos) 5824 ⟨⟨.madde, 182, 0⟩, yrr, [], false⟩ .bos) 5856 ⟨⟨.madde, 183, 0⟩, yrr, [], false⟩ (.dugum .bos 5888 ⟨⟨.madde, 184, 0⟩, yrr, [], false⟩ .bos))) 5920 ⟨⟨.madde, 185, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 5952 ⟨⟨.madde, 186, 0⟩, yrr, [], false⟩ .bos) 5984 ⟨⟨.madde, 187, 0⟩, yrr, [], false⟩ .bos) 6016 ⟨⟨.madde, 188, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 6048 ⟨⟨.madde, 189, 0⟩, yrr, [], false⟩ .bos) 6080 ⟨⟨.madde, 190, 0⟩, yrr, [], false⟩ .bos)) 6112 ⟨⟨.madde, 191, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6144 ⟨⟨.madde, 192, 0⟩, yrr, [], false⟩ .bos) 6176 ⟨⟨.madde, 193, 0⟩, yrr, [], false⟩ .bos) 6208 ⟨⟨.madde, 194, 0⟩, yrr, [], false⟩ (.dugum .bos 6240 ⟨⟨.madde, 195, 0⟩, yrr, [], false⟩ .bos)))) 6272 ⟨⟨.madde, 196, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 6304 ⟨⟨.madde, 197, 0⟩, yrr, [], false⟩ .bos) 6336 ⟨⟨.madde, 198, 0⟩, yrr, [], false⟩ .bos) 6368 ⟨⟨.madde, 199, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 6400 ⟨⟨.madde, 200, 0⟩, yrr, [], false⟩ .bos) 6432 ⟨⟨.madde, 201, 0⟩, yrr, [], false⟩ .bos)) 6464 ⟨⟨.madde, 202, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6496 ⟨⟨.madde, 203, 0⟩, yrr, [], false⟩ .bos) 6528 ⟨⟨.madde, 204, 0⟩, yrr, [], false⟩ .bos) 6560 ⟨⟨.madde, 205, 0⟩, yrr, [], false⟩ (.dugum .bos 6592 ⟨⟨.madde, 206, 0⟩, yrr, [], false⟩ .bos))) 6624 ⟨⟨.madde, 207, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 6656 ⟨⟨.madde, 208, 0⟩, yrr, [], false⟩ .bos) 6688 ⟨⟨.madde, 209, 0⟩, yrr, [], false⟩ .bos) 6720 ⟨⟨.madde, 210, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 6752 ⟨⟨.madde, 211, 0⟩, yrr, [], false⟩ .bos) 6784 ⟨⟨.madde, 212, 0⟩, yrr, [], false⟩ .bos)) 6816 ⟨⟨.madde, 213, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6848 ⟨⟨.madde, 214, 0⟩, yrr, [], false⟩ .bos) 6880 ⟨⟨.madde, 215, 0⟩, yrr, [], false⟩ .bos) 6912 ⟨⟨.madde, 216, 0⟩, yrr, [], false⟩ (.dugum .bos 6944 ⟨⟨.madde, 217, 0⟩, yrr, [], false⟩ .bos))))) 6945 ⟨⟨.madde, 217, 1⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 6976 ⟨⟨.madde, 218, 0⟩, yrr, [], false⟩ .bos) 7008 ⟨⟨.madde, 219, 0⟩, yrr, [], false⟩ .bos) 7040 ⟨⟨.madde, 220, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7072 ⟨⟨.madde, 221, 0⟩, yrr, [], false⟩ .bos) 7104 ⟨⟨.madde, 222, 0⟩, mlg, [], false⟩ .bos)) 7136 ⟨⟨.madde, 223, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7168 ⟨⟨.madde, 224, 0⟩, yrr, [], false⟩ .bos) 7200 ⟨⟨.madde, 225, 0⟩, yrr, [], false⟩ .bos) 7232 ⟨⟨.madde, 226, 0⟩, yrr, [], false⟩ (.dugum .bos 7264 ⟨⟨.madde, 227, 0⟩, yrr, [], false⟩ .bos))) 7296 ⟨⟨.madde, 228, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 7328 ⟨⟨.madde, 229, 0⟩, yrr, [], false⟩ .bos) 7360 ⟨⟨.madde, 230, 0⟩, yrr, [], false⟩ .bos) 7392 ⟨⟨.madde, 231, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7424 ⟨⟨.madde, 232, 0⟩, yrr, [], false⟩ .bos) 7456 ⟨⟨.madde, 233, 0⟩, yrr, [], false⟩ .bos)) 7488 ⟨⟨.madde, 234, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7520 ⟨⟨.madde, 235, 0⟩, yrr, [], false⟩ .bos) 7552 ⟨⟨.madde, 236, 0⟩, yrr, [], false⟩ .bos) 7584 ⟨⟨.madde, 237, 0⟩, yrr, [], false⟩ (.dugum .bos 7616 ⟨⟨.madde, 238, 0⟩, yrr, [], false⟩ .bos)))) 7648 ⟨⟨.madde, 239, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 7680 ⟨⟨.madde, 240, 0⟩, yrr, [], false⟩ .bos) 7712 ⟨⟨.madde, 241, 0⟩, yrr, [], false⟩ .bos) 7744 ⟨⟨.madde, 242, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7776 ⟨⟨.madde, 243, 0⟩, yrr, [], false⟩ .bos) 7808 ⟨⟨.madde, 244, 0⟩, yrr, [], false⟩ .bos)) 7840 ⟨⟨.madde, 245, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7841 ⟨⟨.madde, 245, 1⟩, yrr, [], false⟩ .bos) 7872 ⟨⟨.madde, 246, 0⟩, yrr, [], false⟩ .bos) 7904 ⟨⟨.madde, 247, 0⟩, yrr, [], false⟩ (.dugum .bos 7936 ⟨⟨.madde, 248, 0⟩, yrr, [], false⟩ .bos))) 7968 ⟨⟨.madde, 249, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 8000 ⟨⟨.madde, 250, 0⟩, yrr, [], false⟩ .bos) 8032 ⟨⟨.madde, 251, 0⟩, yrr, [], false⟩ .bos) 8064 ⟨⟨.madde, 252, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 8096 ⟨⟨.madde, 253, 0⟩, yrr, [], false⟩ .bos) 8128 ⟨⟨.madde, 254, 0⟩, yrr, [], false⟩ .bos)) 8160 ⟨⟨.madde, 255, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 8192 ⟨⟨.madde, 256, 0⟩, yrr, [], false⟩ .bos) 8224 ⟨⟨.madde, 257, 0⟩, yrr, [], false⟩ .bos) 8256 ⟨⟨.madde, 258, 0⟩, yrr, [], false⟩ (.dugum .bos 8288 ⟨⟨.madde, 259, 0⟩, yrr, [], false⟩ .bos)))))) 8320 ⟨⟨.madde, 260, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 8352 ⟨⟨.madde, 261, 0⟩, yrr, [], false⟩ .bos) 8384 ⟨⟨.madde, 262, 0⟩, yrr, [], false⟩ .bos) 8416 ⟨⟨.madde, 263, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 8448 ⟨⟨.madde, 264, 0⟩, yrr, [], false⟩ .bos) 8480 ⟨⟨.madde, 265, 0⟩, yrr, [], false⟩ .bos)) 8512 ⟨⟨.madde, 266, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 8544 ⟨⟨.madde, 267, 0⟩, yrr, [], false⟩ .bos) 8576 ⟨⟨.madde, 268, 0⟩, yrr, [], false⟩ .bos) 8608 ⟨⟨.madde, 269, 0⟩, yrr, [], false⟩ (.dugum .bos 8640 ⟨⟨.madde, 270, 0⟩, yrr, [], false⟩ .bos))) 8672 ⟨⟨.madde, 271, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 8704 ⟨⟨.madde, 272, 0⟩, yrr, [], false⟩ .bos) 8736 ⟨⟨.madde, 273, 0⟩, yrr, [], false⟩ .bos) 8768 ⟨⟨.madde, 274, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 8800 ⟨⟨.madde, 275, 0⟩, yrr, [], false⟩ .bos) 8832 ⟨⟨.madde, 276, 0⟩, yrr, [], false⟩ .bos)) 8864 ⟨⟨.madde, 277, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 8896 ⟨⟨.madde, 278, 0⟩, yrr, [], false⟩ .bos) 8928 ⟨⟨.madde, 279, 0⟩, yrr, [], false⟩ .bos) 8960 ⟨⟨.madde, 280, 0⟩, yrr, [], false⟩ (.dugum .bos 8992 ⟨⟨.madde, 281, 0⟩, yrr, [], false⟩ .bos)))) 9024 ⟨⟨.madde, 282, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 9056 ⟨⟨.madde, 283, 0⟩, yrr, [], false⟩ .bos) 9088 ⟨⟨.madde, 284, 0⟩, yrr, [], false⟩ .bos) 9120 ⟨⟨.madde, 285, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 9152 ⟨⟨.madde, 286, 0⟩, yrr, [], false⟩ .bos) 9184 ⟨⟨.madde, 287, 0⟩, yrr, [], false⟩ .bos)) 9216 ⟨⟨.madde, 288, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 9248 ⟨⟨.madde, 289, 0⟩, yrr, [], false⟩ .bos) 9280 ⟨⟨.madde, 290, 0⟩, yrr, [], false⟩ .bos) 9312 ⟨⟨.madde, 291, 0⟩, yrr, [], false⟩ (.dugum .bos 9344 ⟨⟨.madde, 292, 0⟩, yrr, [], false⟩ .bos))) 9376 ⟨⟨.madde, 293, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 9408 ⟨⟨.madde, 294, 0⟩, yrr, [], false⟩ .bos) 9440 ⟨⟨.madde, 295, 0⟩, yrr, [], false⟩ .bos) 9472 ⟨⟨.madde, 296, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 9504 ⟨⟨.madde, 297, 0⟩, yrr, [], false⟩ .bos) 9536 ⟨⟨.madde, 298, 0⟩, yrr, [], false⟩ .bos)) 9568 ⟨⟨.madde, 299, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 9600 ⟨⟨.madde, 300, 0⟩, yrr, [], false⟩ .bos) 9632 ⟨⟨.madde, 301, 0⟩, yrr, [], false⟩ .bos) 9664 ⟨⟨.madde, 302, 0⟩, yrr, [], false⟩ (.dugum .bos 9696 ⟨⟨.madde, 303, 0⟩, yrr, [], false⟩ .bos))))) 9728 ⟨⟨.madde, 304, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 9760 ⟨⟨.madde, 305, 0⟩, yrr, [], false⟩ .bos) 9792 ⟨⟨.madde, 306, 0⟩, yrr, [], false⟩ .bos) 9824 ⟨⟨.madde, 307, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 9856 ⟨⟨.madde, 308, 0⟩, yrr, [], false⟩ .bos) 9888 ⟨⟨.madde, 309, 0⟩, yrr, [], false⟩ .bos)) 9920 ⟨⟨.madde, 310, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 9952 ⟨⟨.madde, 311, 0⟩, yrr, [], false⟩ .bos) 9984 ⟨⟨.madde, 312, 0⟩, yrr, [], false⟩ .bos) 10016 ⟨⟨.madde, 313, 0⟩, yrr, [], false⟩ (.dugum .bos 10048 ⟨⟨.madde, 314, 0⟩, yrr, [], false⟩ .bos))) 10080 ⟨⟨.madde, 315, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 10112 ⟨⟨.madde, 316, 0⟩, yrr, [], false⟩ .bos) 10144 ⟨⟨.madde, 317, 0⟩, yrr, [], false⟩ .bos) 10176 ⟨⟨.madde, 318, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 10208 ⟨⟨.madde, 319, 0⟩, yrr, [], false⟩ .bos) 10240 ⟨⟨.madde, 320, 0⟩, yrr, [], false⟩ .bos)) 10272 ⟨⟨.madde, 321, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10304 ⟨⟨.madde, 322, 0⟩, yrr, [], false⟩ .bos) 10336 ⟨⟨.madde, 323, 0⟩, yrr, [], false⟩ .bos) 10368 ⟨⟨.madde, 324, 0⟩, yrr, [], false⟩ (.dugum .bos 10400 ⟨⟨.madde, 325, 0⟩, yrr, [], false⟩ .bos)))) 10432 ⟨⟨.madde, 326, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 10464 ⟨⟨.madde, 327, 0⟩, yrr, [], false⟩ .bos) 10496 ⟨⟨.madde, 328, 0⟩, yrr, [], false⟩ .bos) 10528 ⟨⟨.madde, 329, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 10560 ⟨⟨.madde, 330, 0⟩, yrr, [], false⟩ .bos) 10592 ⟨⟨.madde, 331, 0⟩, yrr, [], false⟩ .bos)) 10624 ⟨⟨.madde, 332, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10656 ⟨⟨.madde, 333, 0⟩, yrr, [], false⟩ .bos) 10688 ⟨⟨.madde, 334, 0⟩, yrr, [], false⟩ .bos) 10720 ⟨⟨.madde, 335, 0⟩, yrr, [], false⟩ (.dugum .bos 10752 ⟨⟨.madde, 336, 0⟩, yrr, [], false⟩ .bos))) 10784 ⟨⟨.madde, 337, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 10816 ⟨⟨.madde, 338, 0⟩, yrr, [], false⟩ .bos) 10848 ⟨⟨.madde, 339, 0⟩, yrr, [], false⟩ .bos) 10880 ⟨⟨.madde, 340, 0⟩, yrr, [], false⟩ (.dugum .bos 10912 ⟨⟨.madde, 341, 0⟩, yrr, [], false⟩ .bos)) 10944 ⟨⟨.madde, 342, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10976 ⟨⟨.madde, 343, 0⟩, yrr, [], false⟩ .bos) 11008 ⟨⟨.madde, 344, 0⟩, yrr, [], false⟩ .bos) 11040 ⟨⟨.madde, 345, 0⟩, yrr, [], false⟩ (.dugum .bos 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos)))))))), true, veriGunu⟩

/-- 5237 sayılı Kanun: madde ağacı sıralı ve anahtarlar tutarlı. -/
theorem n_kanun_5237_dizin : n_kanun_5237.maddeler.sirali = true ∧
    n_kanun_5237.maddeler.elemanlar.all (fun p => p.1 == p.2.no.kod && p.2.no.gecerli) = true := by decide +kernel

/-- 5422 sayılı Kanun: bütünüyle mülga (kaldıran: 5520/36). -/
def n_kanun_5422 : NormVerisi := ⟨⟨.kanun, 5422, none⟩, [.yururlugeGiris none, .ilga none "5520/36"], .bos, false, veriGunu⟩

/-- 5434 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_5434 : NormVerisi := ⟨⟨.kanun, 5434, none⟩, yrr, (.dugum .bos 320160 ⟨⟨.ek, 5, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 5590 sayılı Kanun: bütünüyle mülga (kaldıran: 5174/103). -/
def n_kanun_5590 : NormVerisi := ⟨⟨.kanun, 5590, none⟩, [.yururlugeGiris none, .ilga none "5174/103"], .bos, false, veriGunu⟩

/-- 6004 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_6004 : NormVerisi := ⟨⟨.kanun, 6004, none⟩, yrr, (.dugum .bos 640192 ⟨⟨.gecici, 6, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 6200 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kanun_6200 : NormVerisi := ⟨⟨.kanun, 6200, none⟩, yrr, (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 6762 sayılı Kanun: bütünüyle mülga (kaldıran: 6102/1533). -/
def n_kanun_6762 : NormVerisi := ⟨⟨.kanun, 6762, none⟩, [.yururlugeGiris none, .ilga none "6102/1533"], .bos, false, veriGunu⟩

/-- 178 sayılı KHK: bütünüyle mülga (kaldıran: 703/13). -/
def n_khk_178 : NormVerisi := ⟨⟨.khk, 178, none⟩, [.yururlugeGiris none, .ilga none "703/13"], .bos, false, veriGunu⟩

/-- 189 sayılı KHK: bütünüyle mülga (kaldıran: 703/58). -/
def n_khk_189 : NormVerisi := ⟨⟨.khk, 189, none⟩, [.yururlugeGiris none, .ilga none "703/58"], .bos, false, veriGunu⟩

/-- 190 sayılı KHK: bütünüyle mülga (kaldıran: 703 KHK geçici m. 9). -/
def n_khk_190 : NormVerisi := ⟨⟨.khk, 190, none⟩, [.yururlugeGiris none, .ilga none "703 KHK geçici m. 9"], .bos, false, veriGunu⟩

/-- 217 sayılı KHK: bütünüyle mülga (kaldıran: 703 KHK m. 123). -/
def n_khk_217 : NormVerisi := ⟨⟨.khk, 217, none⟩, [.yururlugeGiris none, .ilga none "703 KHK m. 123"], .bos, false, veriGunu⟩

/-- 633 sayılı KHK: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_khk_633 : NormVerisi := ⟨⟨.khk, 633, none⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 40734 sayılı Kurum Yönetmeliği: 2 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kurumYonetmeligi_40734_t5 : NormVerisi := ⟨⟨.kurumYonetmeligi, 40734, some 5⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 40819 sayılı Kurum Yönetmeliği: 1 madde (yalnız gereken maddeler; dizin tam değil). -/
def n_kurumYonetmeligi_40819_t5 : NormVerisi := ⟨⟨.kurumYonetmeligi, 40819, some 5⟩, yrr, (.dugum .bos 1024 ⟨⟨.madde, 32, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- Kayıtlı yollamalar (liste tam değildir: kayıt bulunmaması yollama yokluğunu kanıtlamaz). -/
def yollamalar : List Yollama := [
  ⟨.genel, .norm ⟨.kanun, 1086, none⟩, none, "6100 m. 447/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 1111, none⟩, none, "7179 m. 63/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2499, none⟩, none, "6362 m. 139", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2924, none⟩, none, "6292 m. 14/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 3285, none⟩, none, "5996 m. 48/3", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.kanun, 4703, none⟩, none, "7223 m. 25/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 5422, none⟩, none, "5520 geçici m. 1/5", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 5590, none⟩, none, "5174 m. 103", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 6762, none⟩, none, "6103 m. 7", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.khk, 190, none⟩, none, "2 sayılı CBK m. 15", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.khk, 217, none⟩, none, "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)", none, veriGunu⟩,
  ⟨.belirtilmedi, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 3, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 516, 0⟩, none, none⟩, none, "5252 m. 3/1", none, veriGunu⟩
]

/-- Yönetmelik doğrulama veritabanı (normListesiTam = false, yollamaListesiTam = false). -/
def db : Veritabani := ⟨[n_bkYonetmelik_72775_t5, n_bkYonetmelik_76913_t5, n_bkYonetmelik_84821_t5, n_bkYonetmelik_85105_t5, n_bkYonetmelik_836620_t5, n_bkYonetmelik_848029_t5, n_bkYonetmelik_859898_t5, n_bkYonetmelik_946101_t5, n_bkYonetmelik_968396_t5, n_bkYonetmelik_968792_t5, n_bkYonetmelik_979637_t5, n_bkYonetmelik_8610942_t5, n_bkYonetmelik_8913838_t5, n_bkYonetmelik_20047114_t5, n_bkYonetmelik_20047753_t5, n_bkYonetmelik_20111688_t5, n_bkYonetmelik_20112512_t5, n_bkYonetmelik_200611068_t5, n_bkYonetmelik_200611103_t5, n_bkYonetmelik_200915169_t5, n_cbYonetmelik_1025_t5, n_cbYonetmelik_1426_t5, n_cbYonetmelik_3033_t5, n_cbYonetmelik_3584_t5, n_cbYonetmelik_74123_t5, n_cbYonetmelik_85488_t5, n_cbYonetmelik_715754_t5, n_cbYonetmelik_848345_t5, n_cbYonetmelik_911779_t5, n_cbYonetmelik_20122665_t5, n_cbk_1, n_cbk_4, n_kanun_506, n_kanun_657, n_kanun_1086, n_kanun_1111, n_kanun_2162, n_kanun_2499, n_kanun_2924, n_kanun_3046, n_kanun_3056, n_kanun_3285, n_kanun_4703, n_kanun_4857, n_kanun_4865, n_kanun_4954, n_kanun_5084, n_kanun_5237, n_kanun_5422, n_kanun_5434, n_kanun_5590, n_kanun_6004, n_kanun_6200, n_kanun_6762, n_khk_178, n_khk_189, n_khk_190, n_khk_217, n_khk_633, n_kurumYonetmeligi_40734_t5, n_kurumYonetmeligi_40819_t5], false, yollamalar, false, []⟩

/-- 72775 sayılı Yönetmelik m. 11: çıkarılan 4 atıf. -/
def kh_bkYonetmelik_72775_m11 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 72775, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 155, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 155, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 516, 0⟩, none, none⟩⟩]⟩

/-- 76913 sayılı Yönetmelik m. 32: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_76913_m32 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 76913, some 5⟩, ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 207, 0⟩, none, none⟩⟩]⟩

/-- 76913 sayılı Yönetmelik m. 45: çıkarılan 1 atıf. -/
def kh_bkYonetmelik_76913_m45 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 76913, some 5⟩, ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, [⟨⟨.bkYonetmelik, 76913, some 5⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 84821 sayılı Yönetmelik m. 4: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_84821_m4 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 84821, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩]⟩

/-- 85105 sayılı Yönetmelik m. 3: çıkarılan 9 atıf. -/
def kh_bkYonetmelik_85105_m3 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 85105, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 1101, none⟩, none⟩, ⟨⟨.kanun, 2333, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 85105, some 5⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 836620 sayılı Yönetmelik m. 1: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_836620_m1 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 836620, some 5⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5590, none⟩, none⟩, ⟨⟨.kanun, 2567, none⟩, none⟩, ⟨⟨.kanun, 5590, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩]⟩

/-- 836620 sayılı Yönetmelik m. 21: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_836620_m21 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 836620, some 5⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 836620 sayılı Yönetmelik m. 33: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_836620_m33 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 836620, some 5⟩, ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2771, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩]⟩

/-- 836620 sayılı Yönetmelik m. 34: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_836620_m34 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 836620, some 5⟩, ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5590, none⟩, none⟩, ⟨⟨.kanun, 5590, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩]⟩

/-- 848029 sayılı Yönetmelik m. 2: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_848029_m2 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 848029, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.khk, 190, none⟩, none⟩, ⟨⟨.khk, 190, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.khk, 190, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 859898 sayılı Yönetmelik m. 2: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_859898_m2 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 859898, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.khk, 189, none⟩, none⟩, ⟨⟨.khk, 189, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩

/-- 946101 sayılı Yönetmelik m. 2: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_946101_m2 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 946101, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5590, none⟩, none⟩, ⟨⟨.kanun, 2567, none⟩, none⟩, ⟨⟨.kanun, 5590, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩]⟩

/-- 968396 sayılı Yönetmelik m. 3: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_968396_m3 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 968396, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3046, none⟩, none⟩, ⟨⟨.kanun, 3046, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩]⟩

/-- 968792 sayılı Yönetmelik m. 14: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_968792_m14 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 968792, some 5⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1111, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩]⟩

/-- 979637 sayılı Yönetmelik m. 3: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_979637_m3 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 979637, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2924, none⟩, none⟩, ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩]⟩

/-- 979637 sayılı Yönetmelik m. 25: çıkarılan 9 atıf. -/
def kh_bkYonetmelik_979637_m25 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 979637, some 5⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2924, none⟩, none⟩, ⟨⟨.kanun, 3402, none⟩, none⟩, ⟨⟨.kanun, 6831, none⟩, none⟩, ⟨⟨.kanun, 1744, none⟩, none⟩, ⟨⟨.kanun, 3302, none⟩, none⟩, ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3402, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1744, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3302, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 979637 sayılı Yönetmelik m. 52: çıkarılan 10 atıf. -/
def kh_bkYonetmelik_979637_m52 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 979637, some 5⟩, ⟨⟨.madde, 52, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2924, none⟩, none⟩, ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩, ⟨⟨.bkYonetmelik, 979637, some 5⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩]⟩

/-- 979637 sayılı Yönetmelik m. 67: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_979637_m67 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 979637, some 5⟩, ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2924, none⟩, none⟩, ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩]⟩

/-- 8610942 sayılı Yönetmelik m. 1: çıkarılan 5 atıf. -/
def kh_bkYonetmelik_8610942_m1 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8610942, some 5⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 93, none⟩, none⟩, ⟨⟨.kanun, 5422, none⟩, none⟩, ⟨⟨.kanun, 3239, none⟩, none⟩, ⟨⟨.kanun, 93, none⟩, some ⟨⟨.madde, 89, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 18: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_8913838_m18 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 34: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_8913838_m34 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 42: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_8913838_m42 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 44: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_8913838_m44 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 44, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 56: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_8913838_m56 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 56, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 91: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_8913838_m91 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 91, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 41, 0⟩, none, none⟩⟩]⟩

/-- 8913838 sayılı Yönetmelik m. 130: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_8913838_m130 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 8913838, some 5⟩, ⟨⟨.madde, 130, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3285, none⟩, none⟩, ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩]⟩

/-- 20047114 sayılı Yönetmelik m. 2: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_20047114_m2 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 20047114, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5084, none⟩, none⟩, ⟨⟨.kanun, 5084, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 20047753 sayılı Yönetmelik m. 3: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_20047753_m3 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 20047753, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4857, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩]⟩

/-- 20111688 sayılı Yönetmelik m. 11: çıkarılan 2 atıf. -/
def kh_bkYonetmelik_20111688_m11 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 20111688, some 5⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩]⟩

/-- 20112512 sayılı Yönetmelik m. 2: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_20112512_m2 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 20112512, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5510, none⟩, none⟩, ⟨⟨.khk, 633, none⟩, none⟩, ⟨⟨.khk, 633, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩]⟩

/-- 200611068 sayılı Yönetmelik m. 8: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_200611068_m8 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 200611068, some 5⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6200, none⟩, none⟩, ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 200611103 sayılı Yönetmelik m. 3: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_200611103_m3 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 200611103, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4865, none⟩, none⟩, ⟨⟨.kanun, 4865, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4865, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩]⟩

/-- 200915169 sayılı Yönetmelik m. 2: çıkarılan 3 atıf. -/
def kh_bkYonetmelik_200915169_m2 : KaynakHukum := ⟨⟨⟨.bkYonetmelik, 200915169, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3056, none⟩, none⟩, ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩]⟩

/-- 1025 sayılı CB Yönetmeliği m. 3: çıkarılan 2 atıf. -/
def kh_cbYonetmelik_1025_m3 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 1025, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.khk, 217, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 1426 sayılı CB Yönetmeliği m. 2: çıkarılan 7 atıf. -/
def kh_cbYonetmelik_1426_m2 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 1426, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 618, none⟩, none⟩, ⟨⟨.kanun, 4922, none⟩, none⟩, ⟨⟨.cbk, 1, none⟩, none⟩, ⟨⟨.kanun, 618, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4922, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 474, 0⟩, none, none⟩⟩, ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 479, 0⟩, none, none⟩⟩]⟩

/-- 3033 sayılı CB Yönetmeliği m. 3: çıkarılan 2 atıf. -/
def kh_cbYonetmelik_3033_m3 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 3033, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 4, none⟩, none⟩, ⟨⟨.cbk, 4, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩]⟩

/-- 3584 sayılı CB Yönetmeliği m. 3: çıkarılan 2 atıf. -/
def kh_cbYonetmelik_3584_m3 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 3584, some 5⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4703, none⟩, none⟩, ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩]⟩

/-- 74123 sayılı CB Yönetmeliği m. 21: çıkarılan 2 atıf. -/
def kh_cbYonetmelik_74123_m21 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 74123, some 5⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6245, none⟩, none⟩, ⟨⟨.cbYonetmelik, 74123, some 5⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 85488 sayılı CB Yönetmeliği m. 10: çıkarılan 2 atıf. -/
def kh_cbYonetmelik_85488_m10 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 85488, some 5⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 715754 sayılı CB Yönetmeliği m. 9: çıkarılan 2 atıf. -/
def kh_cbYonetmelik_715754_m9 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 715754, some 5⟩, ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, [⟨⟨.khk, 217, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 715754 sayılı CB Yönetmeliği m. 13: çıkarılan 3 atıf. -/
def kh_cbYonetmelik_715754_m13 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 715754, some 5⟩, ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2162, none⟩, none⟩, ⟨⟨.kanun, 2162, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2162, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩

/-- 715754 sayılı CB Yönetmeliği ek m. 9: çıkarılan 12 atıf. -/
def kh_cbYonetmelik_715754_ek9 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 715754, some 5⟩, ⟨⟨.ek, 9, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4046, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 1, none⟩, none⟩, ⟨⟨.kanun, 2, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, none⟩, ⟨⟨.kanun, 7201, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, none⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.cbYonetmelik, 715754, some 5⟩, some ⟨⟨.ek, 3, 0⟩, none, none⟩⟩]⟩

/-- 848345 sayılı CB Yönetmeliği m. 6: çıkarılan 4 atıf. -/
def kh_cbYonetmelik_848345_m6 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 848345, some 5⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.khk, 178, none⟩, none⟩, ⟨⟨.kanun, 1050, none⟩, none⟩, ⟨⟨.khk, 178, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1050, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩]⟩

/-- 848345 sayılı CB Yönetmeliği m. 35: çıkarılan 4 atıf. -/
def kh_cbYonetmelik_848345_m35 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 848345, some 5⟩, ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, [⟨⟨.khk, 178, none⟩, none⟩, ⟨⟨.kanun, 634, none⟩, none⟩, ⟨⟨.khk, 178, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.cbYonetmelik, 848345, some 5⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩]⟩

/-- 911779 sayılı CB Yönetmeliği m. 8: çıkarılan 13 atıf. -/
def kh_cbYonetmelik_911779_m8 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 911779, some 5⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 2004, none⟩, none⟩, ⟨⟨.kanun, 442, none⟩, none⟩, ⟨⟨.kanun, 2972, none⟩, none⟩, ⟨⟨.kanun, 5673, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.cbYonetmelik, 911779, some 5⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1467, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 442, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 442, none⟩, some ⟨⟨.ek, 16, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5673, none⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, ⟨⟨.cbYonetmelik, 911779, some 5⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩

/-- 20122665 sayılı CB Yönetmeliği m. 1: çıkarılan 26 atıf. -/
def kh_cbYonetmelik_20122665_m1 : KaynakHukum := ⟨⟨⟨.cbYonetmelik, 20122665, some 5⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 5393, none⟩, none⟩, ⟨⟨.kanun, 5302, none⟩, none⟩, ⟨⟨.kanun, 5355, none⟩, none⟩, ⟨⟨.khk, 375, none⟩, none⟩, ⟨⟨.kanun, 2876, none⟩, none⟩, ⟨⟨.kanun, 3289, none⟩, none⟩, ⟨⟨.kanun, 4954, none⟩, none⟩, ⟨⟨.kanun, 6004, none⟩, none⟩, ⟨⟨.kanun, 209, none⟩, none⟩, ⟨⟨.kanun, 2547, none⟩, none⟩, ⟨⟨.kanun, 4458, none⟩, none⟩, ⟨⟨.kanun, 969, none⟩, none⟩, ⟨⟨.cbYonetmelik, 20122665, some 5⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5393, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5302, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5355, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2876, none⟩, some ⟨⟨.madde, 97, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3289, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4954, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6004, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 209, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2547, none⟩, some ⟨⟨.madde, 58, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4458, none⟩, some ⟨⟨.madde, 221, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 969, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 40734 sayılı Kurum Yönetmeliği m. 2: çıkarılan 2 atıf. -/
def kh_kurumYonetmeligi_40734_m2 : KaynakHukum := ⟨⟨⟨.kurumYonetmeligi, 40734, some 5⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 4, none⟩, none⟩, ⟨⟨.cbk, 4, none⟩, some ⟨⟨.madde, 117, 0⟩, none, none⟩⟩]⟩

/-- 40734 sayılı Kurum Yönetmeliği m. 4: çıkarılan 2 atıf. -/
def kh_kurumYonetmeligi_40734_m4 : KaynakHukum := ⟨⟨⟨.kurumYonetmeligi, 40734, some 5⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.cbk, 4, none⟩, none⟩, ⟨⟨.cbk, 4, none⟩, some ⟨⟨.madde, 117, 0⟩, none, none⟩⟩]⟩

/-- 40819 sayılı Kurum Yönetmeliği m. 32: çıkarılan 3 atıf. -/
def kh_kurumYonetmeligi_40819_m32 : KaynakHukum := ⟨⟨⟨.kurumYonetmeligi, 40819, some 5⟩, ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 56, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 57, 0⟩, none, none⟩⟩]⟩

/-- ML-Y1 (cby-116910): 1426 sayılı CB Yönetmeliği m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 1 sayılı CBK m. 479 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y1 :
    degerlendir db kh_cbYonetmelik_1426_m2 ⟨⟨.cbk, 1, none⟩, some ⟨⟨.madde, 479, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y2 (cby-116946): 3033 sayılı CB Yönetmeliği m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 4 sayılı CBK m. 39 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y2 :
    degerlendir db kh_cbYonetmelik_3033_m3 ⟨⟨.cbk, 4, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y3 (kky-223076): 40734 sayılı Kurum Yönetmeliği m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 4 sayılı CBK m. 117 var; hedef veri gününde iptal edilmiş; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y3 :
    degerlendir db kh_kurumYonetmeligi_40734_m2 ⟨⟨.cbk, 4, none⟩, some ⟨⟨.madde, 117, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .iptal, false, .kayitYok, .kopuk .iptal false false⟩ := by decide +kernel

/-- ML-Y4 (kky-223076): 40734 sayılı Kurum Yönetmeliği m. 4 (yürürlükte yönetmelik maddesi) atıf listesinde 4 sayılı CBK m. 117 var; hedef veri gününde iptal edilmiş; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y4 :
    degerlendir db kh_kurumYonetmeligi_40734_m4 ⟨⟨.cbk, 4, none⟩, some ⟨⟨.madde, 117, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .iptal, false, .kayitYok, .kopuk .iptal false false⟩ := by decide +kernel

/-- ML-Y5 (cby-116868): 74123 sayılı CB Yönetmeliği m. 21 (yürürlükte yönetmelik maddesi) atıf listesinde 74123 sayılı CB Yönetmeliği m. 8 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y5 :
    degerlendir db kh_cbYonetmelik_74123_m21 ⟨⟨.cbYonetmelik, 74123, some 5⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y6 (bky-103187): 968396 sayılı Yönetmelik m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 3046 sayılı Kanun m. 37 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y6 :
    degerlendir db kh_bkYonetmelik_968396_m3 ⟨⟨.kanun, 3046, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y7 (bky-103153): 20047753 sayılı Yönetmelik m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 4857 sayılı Kanun m. 33 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y7 :
    degerlendir db kh_bkYonetmelik_20047753_m3 ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y8 (bky-103130): 200611103 sayılı Yönetmelik m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 4865 sayılı Kanun m. 12 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y8 :
    degerlendir db kh_bkYonetmelik_200611103_m3 ⟨⟨.kanun, 4865, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y9 (bky-103130): 200611103 sayılı Yönetmelik m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 4865 sayılı Kanun m. 13 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y9 :
    degerlendir db kh_bkYonetmelik_200611103_m3 ⟨⟨.kanun, 4865, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y11 (bky-103157): 20047114 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 5084 sayılı Kanun m. 5 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y11 :
    degerlendir db kh_bkYonetmelik_20047114_m2 ⟨⟨.kanun, 5084, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y12 (bky-103010): 85105 sayılı Yönetmelik m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 5434 sayılı Kanun ek m. 5 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y12 :
    degerlendir db kh_bkYonetmelik_85105_m3 ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 5, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y13 (cby-116746): 20122665 sayılı CB Yönetmeliği m. 1 (yürürlükte yönetmelik maddesi) atıf listesinde 6004 sayılı Kanun geçici m. 6 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y13 :
    degerlendir db kh_cbYonetmelik_20122665_m1 ⟨⟨.kanun, 6004, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y14 (bky-103134): 200611068 sayılı Yönetmelik m. 8 (yürürlükte yönetmelik maddesi) atıf listesinde 6200 sayılı Kanun m. 1 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y14 :
    degerlendir db kh_bkYonetmelik_200611068_m8 ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y15 (kky-227677): 40819 sayılı Kurum Yönetmeliği m. 32 (yürürlükte yönetmelik maddesi) atıf listesinde 657 sayılı Kanun m. 57 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y15 :
    degerlendir db kh_kurumYonetmeligi_40819_m32 ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 57, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y16 (bky-103351): 76913 sayılı Yönetmelik m. 32 (yürürlükte yönetmelik maddesi) atıf listesinde 657 sayılı Kanun m. 207 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y16 :
    degerlendir db kh_bkYonetmelik_76913_m32 ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 207, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y17 (bky-103027): 836620 sayılı Yönetmelik m. 33 (yürürlükte yönetmelik maddesi) atıf listesinde 657 sayılı Kanun m. 209 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y17 :
    degerlendir db kh_bkYonetmelik_836620_m33 ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y18 (bky-103096): 20112512 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 633 sayılı KHK m. 11 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y18 :
    degerlendir db kh_bkYonetmelik_20112512_m2 ⟨⟨.khk, 633, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y19 (bky-103351): 76913 sayılı Yönetmelik m. 45 (yürürlükte yönetmelik maddesi) atıf listesinde 76913 sayılı Yönetmelik m. 5 var; hedef veri gününde mülga; kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y19 :
    degerlendir db kh_bkYonetmelik_76913_m45 ⟨⟨.bkYonetmelik, 76913, some 5⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .kayitYok, .kopuk .mulga false false⟩ := by decide +kernel

/-- ML-Y20 (bky-103105): 20111688 sayılı Yönetmelik m. 11 (yürürlükte yönetmelik maddesi) atıf listesinde 1086 sayılı Kanun m. 245 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6100 m. 447/2) hedefi kapsıyor. -/
theorem ml_y20 :
    degerlendir db kh_bkYonetmelik_20111688_m11 ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6100 m. 447/2" none, .yollamaylaCozuldu "6100 m. 447/2" none⟩ := by decide +kernel

/-- ML-Y21 (bky-103181): 968792 sayılı Yönetmelik m. 14 (yürürlükte yönetmelik maddesi) atıf listesinde 1111 sayılı Kanun m. 17 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (7179 m. 63/2) hedefi kapsıyor. -/
theorem ml_y21 :
    degerlendir db kh_bkYonetmelik_968792_m14 ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "7179 m. 63/2" none, .yollamaylaCozuldu "7179 m. 63/2" none⟩ := by decide +kernel

/-- ML-Y22 (cby-116750): 715754 sayılı CB Yönetmeliği m. 13 (yürürlükte yönetmelik maddesi) atıf listesinde 2162 sayılı Kanun m. 6 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil) ∧ 715754 sayılı CB Yönetmeliği m. 13 (yürürlükte yönetmelik maddesi) atıf listesinde 2162 sayılı Kanun m. 7 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y22 :
    degerlendir db kh_cbYonetmelik_715754_m13 ⟨⟨.kanun, 2162, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ ∧
    degerlendir db kh_cbYonetmelik_715754_m13 ⟨⟨.kanun, 2162, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ := by decide +kernel

/-- ML-Y23 (bky-103331): 84821 sayılı Yönetmelik m. 4 (yürürlükte yönetmelik maddesi) atıf listesinde 2499 sayılı Kanun m. 29 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6362 m. 139) hedefi kapsıyor. -/
theorem ml_y23 :
    degerlendir db kh_bkYonetmelik_84821_m4 ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6362 m. 139" none, .yollamaylaCozuldu "6362 m. 139" none⟩ := by decide +kernel

/-- ML-Y24 (bky-103167): 979637 sayılı Yönetmelik m. 25 (yürürlükte yönetmelik maddesi) atıf listesinde 2924 sayılı Kanun m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6292 m. 14/1) hedefi kapsıyor. -/
theorem ml_y24 :
    degerlendir db kh_bkYonetmelik_979637_m25 ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6292 m. 14/1" none, .yollamaylaCozuldu "6292 m. 14/1" none⟩ := by decide +kernel

/-- ML-Y25 (bky-103167): 979637 sayılı Yönetmelik m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 2924 sayılı Kanun m. 21 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6292 m. 14/1) hedefi kapsıyor. -/
theorem ml_y25 :
    degerlendir db kh_bkYonetmelik_979637_m3 ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6292 m. 14/1" none, .yollamaylaCozuldu "6292 m. 14/1" none⟩ := by decide +kernel

/-- ML-Y26 (bky-103167): 979637 sayılı Yönetmelik m. 52 (yürürlükte yönetmelik maddesi) atıf listesinde 2924 sayılı Kanun m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6292 m. 14/1) hedefi kapsıyor. -/
theorem ml_y26 :
    degerlendir db kh_bkYonetmelik_979637_m52 ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6292 m. 14/1" none, .yollamaylaCozuldu "6292 m. 14/1" none⟩ := by decide +kernel

/-- ML-Y27 (bky-103167): 979637 sayılı Yönetmelik m. 67 (yürürlükte yönetmelik maddesi) atıf listesinde 2924 sayılı Kanun m. 20 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6292 m. 14/1) hedefi kapsıyor. -/
theorem ml_y27 :
    degerlendir db kh_bkYonetmelik_979637_m67 ⟨⟨.kanun, 2924, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6292 m. 14/1" none, .yollamaylaCozuldu "6292 m. 14/1" none⟩ := by decide +kernel

/-- ML-Y28 (bky-103007): 200915169 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 3056 sayılı Kanun m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil) ∧ 200915169 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 3056 sayılı Kanun m. 33 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y28 :
    degerlendir db kh_bkYonetmelik_200915169_m2 ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ ∧
    degerlendir db kh_bkYonetmelik_200915169_m2 ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ := by decide +kernel

/-- ML-Y29 (bky-103209): 8913838 sayılı Yönetmelik m. 130 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 51 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y29 :
    degerlendir db kh_bkYonetmelik_8913838_m130 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y30 (bky-103209): 8913838 sayılı Yönetmelik m. 18 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 5 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y30 :
    degerlendir db kh_bkYonetmelik_8913838_m18 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y31 (bky-103209): 8913838 sayılı Yönetmelik m. 34 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 9 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y31 :
    degerlendir db kh_bkYonetmelik_8913838_m34 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y32 (bky-103209): 8913838 sayılı Yönetmelik m. 42 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 46 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y32 :
    degerlendir db kh_bkYonetmelik_8913838_m42 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y33 (bky-103209): 8913838 sayılı Yönetmelik m. 44 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 4 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y33 :
    degerlendir db kh_bkYonetmelik_8913838_m44 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y34 (bky-103209): 8913838 sayılı Yönetmelik m. 44 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 49 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y34 :
    degerlendir db kh_bkYonetmelik_8913838_m44 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y35 (bky-103209): 8913838 sayılı Yönetmelik m. 56 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 46 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y35 :
    degerlendir db kh_bkYonetmelik_8913838_m56 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y36 (bky-103209): 8913838 sayılı Yönetmelik m. 91 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 4 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y36 :
    degerlendir db kh_bkYonetmelik_8913838_m91 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y37 (bky-103209): 8913838 sayılı Yönetmelik m. 91 (yürürlükte yönetmelik maddesi) atıf listesinde 3285 sayılı Kanun m. 41 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5996 m. 48/3) hedefi kapsıyor. -/
theorem ml_y37 :
    degerlendir db kh_bkYonetmelik_8913838_m91 ⟨⟨.kanun, 3285, none⟩, some ⟨⟨.madde, 41, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5996 m. 48/3" none, .yollamaylaCozuldu "5996 m. 48/3" none⟩ := by decide +kernel

/-- ML-Y38 (cby-116960): 3584 sayılı CB Yönetmeliği m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 4703 sayılı Kanun m. 14 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (7223 m. 25/2) hedefi kapsıyor. -/
theorem ml_y38 :
    degerlendir db kh_cbYonetmelik_3584_m3 ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "7223 m. 25/2" none, .yollamaylaCozuldu "7223 m. 25/2" none⟩ := by decide +kernel

/-- ML-Y39 (cby-116746): 20122665 sayılı CB Yönetmeliği m. 1 (yürürlükte yönetmelik maddesi) atıf listesinde 4954 sayılı Kanun m. 24 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y39 :
    degerlendir db kh_cbYonetmelik_20122665_m1 ⟨⟨.kanun, 4954, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ := by decide +kernel

/-- ML-Y40 (bky-103257): 8610942 sayılı Yönetmelik m. 1 (yürürlükte yönetmelik maddesi) atıf listesinde 5422 sayılı Kanun m. 4 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5520 geçici m. 1/5) hedefi kapsıyor. -/
theorem ml_y40 :
    degerlendir db kh_bkYonetmelik_8610942_m1 ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5520 geçici m. 1/5" none, .yollamaylaCozuldu "5520 geçici m. 1/5" none⟩ := by decide +kernel

/-- ML-Y41 (bky-103027): 836620 sayılı Yönetmelik m. 1 (yürürlükte yönetmelik maddesi) atıf listesinde 5590 sayılı Kanun m. 86 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5174 m. 103) hedefi kapsıyor. -/
theorem ml_y41 :
    degerlendir db kh_bkYonetmelik_836620_m1 ⟨⟨.kanun, 5590, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5174 m. 103" none, .yollamaylaCozuldu "5174 m. 103" none⟩ := by decide +kernel

/-- ML-Y42 (bky-103027): 836620 sayılı Yönetmelik m. 34 (yürürlükte yönetmelik maddesi) atıf listesinde 5590 sayılı Kanun m. 85 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5174 m. 103) hedefi kapsıyor. -/
theorem ml_y42 :
    degerlendir db kh_bkYonetmelik_836620_m34 ⟨⟨.kanun, 5590, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5174 m. 103" none, .yollamaylaCozuldu "5174 m. 103" none⟩ := by decide +kernel

/-- ML-Y43 (bky-103199): 946101 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 5590 sayılı Kanun m. 86 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (5174 m. 103) hedefi kapsıyor. -/
theorem ml_y43 :
    degerlendir db kh_bkYonetmelik_946101_m2 ⟨⟨.kanun, 5590, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "5174 m. 103" none, .yollamaylaCozuldu "5174 m. 103" none⟩ := by decide +kernel

/-- ML-Y44 (cby-116820): 911779 sayılı CB Yönetmeliği m. 8 (yürürlükte yönetmelik maddesi) atıf listesinde 6762 sayılı Kanun m. 1467 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (6103 m. 7) hedefi kapsıyor. -/
theorem ml_y44 :
    degerlendir db kh_cbYonetmelik_911779_m8 ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1467, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "6103 m. 7" none, .yollamaylaCozuldu "6103 m. 7" none⟩ := by decide +kernel

/-- ML-Y45 (cby-117057): 848345 sayılı CB Yönetmeliği m. 35 (yürürlükte yönetmelik maddesi) atıf listesinde 178 sayılı KHK m. 13 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y45 :
    degerlendir db kh_cbYonetmelik_848345_m35 ⟨⟨.khk, 178, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ := by decide +kernel

/-- ML-Y46 (cby-117057): 848345 sayılı CB Yönetmeliği m. 6 (yürürlükte yönetmelik maddesi) atıf listesinde 178 sayılı KHK m. 13 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y46 :
    degerlendir db kh_cbYonetmelik_848345_m6 ⟨⟨.khk, 178, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ := by decide +kernel

/-- ML-Y47 (bky-103259): 859898 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 189 sayılı KHK m. 15 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama yok (yollama yokluğu kanıtlı değil). -/
theorem ml_y47 :
    degerlendir db kh_bkYonetmelik_859898_m2 ⟨⟨.khk, 189, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .kayitYok, .kopuk .mulga true false⟩ := by decide +kernel

/-- ML-Y48 (bky-103284): 848029 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 190 sayılı KHK m. 6 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (2 sayılı CBK m. 15) hedefi kapsıyor ∧ 848029 sayılı Yönetmelik m. 2 (yürürlükte yönetmelik maddesi) atıf listesinde 190 sayılı KHK m. 8 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (2 sayılı CBK m. 15) hedefi kapsıyor. -/
theorem ml_y48 :
    degerlendir db kh_bkYonetmelik_848029_m2 ⟨⟨.khk, 190, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "2 sayılı CBK m. 15" none, .yollamaylaCozuldu "2 sayılı CBK m. 15" none⟩ ∧
    degerlendir db kh_bkYonetmelik_848029_m2 ⟨⟨.khk, 190, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "2 sayılı CBK m. 15" none, .yollamaylaCozuldu "2 sayılı CBK m. 15" none⟩ := by decide +kernel

/-- ML-Y49 (cby-116892): 1025 sayılı CB Yönetmeliği m. 3 (yürürlükte yönetmelik maddesi) atıf listesinde 217 sayılı KHK m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (375 sayılı KHK geçici m. 30 (703/179 ile eklendi)) hedefi kapsıyor. -/
theorem ml_y49 :
    degerlendir db kh_cbYonetmelik_1025_m3 ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none, .yollamaylaCozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none⟩ := by decide +kernel

/-- ML-Y50 (cby-116750): 715754 sayılı CB Yönetmeliği m. 9 (yürürlükte yönetmelik maddesi) atıf listesinde 217 sayılı KHK m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (375 sayılı KHK geçici m. 30 (703/179 ile eklendi)) hedefi kapsıyor. -/
theorem ml_y50 :
    degerlendir db kh_cbYonetmelik_715754_m9 ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none, .yollamaylaCozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none⟩ := by decide +kernel

/-- ML-Y51 (cby-116750): 715754 sayılı CB Yönetmeliği ek m. 9 (yürürlükte yönetmelik maddesi) atıf listesinde 217 sayılı KHK m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (375 sayılı KHK geçici m. 30 (703/179 ile eklendi)) hedefi kapsıyor. -/
theorem ml_y51 :
    degerlendir db kh_cbYonetmelik_715754_ek9 ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none, .yollamaylaCozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none⟩ := by decide +kernel

/-- ML-Y53 (bky-103027): 836620 sayılı Yönetmelik m. 21 (yürürlükte yönetmelik maddesi) atıf listesinde 217 sayılı KHK m. 2 var; hedef veri gününde mülga (norm bütünüyle); kayıtlı yollama (375 sayılı KHK geçici m. 30 (703/179 ile eklendi)) hedefi kapsıyor. -/
theorem ml_y53 :
    degerlendir db kh_bkYonetmelik_836620_m21 ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, true, .cozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none, .yollamaylaCozuldu "375 sayılı KHK geçici m. 30 (703/179 ile eklendi)" none⟩ := by decide +kernel

/-- ML-Y54 (cby-347844): 85488 sayılı CB Yönetmeliği m. 10 (yürürlükte yönetmelik maddesi) atıf listesinde 506 sayılı Kanun m. 3 var; hedef veri gününde mülga; kayıtlı yollama (5510 m. 104) hedefi kapsıyor. -/
theorem ml_y54 :
    degerlendir db kh_cbYonetmelik_85488_m10 ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .mulga, false, .cozuldu "5510 m. 104" none, .yollamaylaCozuldu "5510 m. 104" none⟩ := by decide +kernel

/-- ML-Y55 (bky-103371): 72775 sayılı Yönetmelik m. 11 (yürürlükte yönetmelik maddesi) atıf listesinde 5237 sayılı Kanun m. 516 var; hedef veri gününde tam madde dizininde yok; kayıtlı yollama (5252 m. 3/1) hedefi kapsıyor. -/
theorem ml_y55 :
    degerlendir db kh_bkYonetmelik_72775_m11 ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 516, 0⟩, none, none⟩⟩ veriGunu = ⟨true, true, .yururlukte, .yok, false, .cozuldu "5252 m. 3/1" none, .yollamaylaCozuldu "5252 m. 3/1" none⟩ := by decide +kernel

end Mevzuat.Hukuk.Yonetmelik.Teorem
