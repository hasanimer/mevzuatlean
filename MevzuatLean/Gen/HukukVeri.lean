-- Bu dosya scripts/gen_hukuk.py tarafından üretilir; elle düzenlemeyin.
import MevzuatLean.Hukuk
set_option maxRecDepth 400000
namespace Mevzuat.Hukuk.Veri
open Mevzuat.Hukuk

/-- Veri günü: kaynak metinlerin alındığı gün (results/korpus_manifest.json, "10-11 Aralık 2026"). -/
def veriGunu : Gun := 20261211

def yrr : List Olay := [.yururlugeGiris none]
def mlg : List Olay := [.yururlugeGiris none, .ilga none "güncel metindeki mülga notu"]
def ipt : List Olay := [.yururlugeGiris none, .iptal none none]

/-- Anayasa: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_anayasa_2709 : NormVerisi := ⟨⟨.anayasa, 2709, none⟩, yrr, (.dugum (.dugum (.dugum .bos 2912 ⟨⟨.madde, 91, 0⟩, mlg, [], false⟩ .bos) 3840 ⟨⟨.madde, 120, 0⟩, mlg, [], false⟩ .bos) 3872 ⟨⟨.madde, 121, 0⟩, mlg, [], false⟩ (.dugum .bos 5184 ⟨⟨.madde, 162, 0⟩, mlg, [], false⟩ .bos)), false, veriGunu⟩

/-- 151 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_151 : NormVerisi := ⟨⟨.kanun, 151, none⟩, yrr, (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 193 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_193 : NormVerisi := ⟨⟨.kanun, 193, none⟩, yrr, (.dugum (.dugum (.dugum .bos 1024 ⟨⟨.madde, 32, 0⟩, mlg, [], false⟩ .bos) 2016 ⟨⟨.madde, 63, 0⟩, yrr, [], false⟩ .bos) 642336 ⟨⟨.gecici, 73, 0⟩, yrr, [], false⟩ (.dugum .bos 642560 ⟨⟨.gecici, 80, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 195 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_195 : NormVerisi := ⟨⟨.kanun, 195, none⟩, yrr, (.dugum .bos 992 ⟨⟨.madde, 31, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 211 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_211 : NormVerisi := ⟨⟨.kanun, 211, none⟩, yrr, (.dugum .bos 2208 ⟨⟨.madde, 69, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 213 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_213 : NormVerisi := ⟨⟨.kanun, 213, none⟩, yrr, (.dugum (.dugum .bos 4832 ⟨⟨.madde, 151, 0⟩, yrr, [], false⟩ .bos) 320384 ⟨⟨.ek, 12, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 224 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_224 : NormVerisi := ⟨⟨.kanun, 224, none⟩, yrr, (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, mlg, [], false⟩ .bos) 608 ⟨⟨.madde, 19, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 244 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_244 : NormVerisi := ⟨⟨.kanun, 244, none⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, mlg, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 298 sayılı Kanun: 11 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_298 : NormVerisi := ⟨⟨.kanun, 298, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 928 ⟨⟨.madde, 29, 0⟩, mlg, [], false⟩ .bos) 992 ⟨⟨.madde, 31, 0⟩, mlg, [], false⟩ .bos) 1761 ⟨⟨.madde, 55, 1⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2656 ⟨⟨.madde, 83, 0⟩, mlg, [], false⟩ .bos) 2688 ⟨⟨.madde, 84, 0⟩, mlg, [], false⟩ .bos)) 2721 ⟨⟨.madde, 85, 1⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3488 ⟨⟨.madde, 109, 0⟩, yrr, [], false⟩ .bos) 4448 ⟨⟨.madde, 139, 0⟩, mlg, [], false⟩ .bos) 4640 ⟨⟨.madde, 145, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 4769 ⟨⟨.madde, 149, 1⟩, mlg, [], false⟩ .bos) 640352 ⟨⟨.gecici, 11, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 406 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_406 : NormVerisi := ⟨⟨.kanun, 406, none⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 442 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_442 : NormVerisi := ⟨⟨.kanun, 442, none⟩, yrr, (.dugum (.dugum .bos 640 ⟨⟨.madde, 20, 0⟩, yrr, [], false⟩ .bos) 768 ⟨⟨.madde, 24, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 492 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_492 : NormVerisi := ⟨⟨.kanun, 492, none⟩, yrr, (.dugum (.dugum .bos 960 ⟨⟨.madde, 30, 0⟩, yrr, [], false⟩ .bos) 1088 ⟨⟨.madde, 34, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 506 sayılı Kanun: 13 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_506 : NormVerisi := ⟨⟨.kanun, 506, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 736 ⟨⟨.madde, 23, 0⟩, mlg, [], false⟩ .bos) 768 ⟨⟨.madde, 24, 0⟩, mlg, [], false⟩ (.dugum .bos 1120 ⟨⟨.madde, 35, 0⟩, mlg, [], false⟩ .bos)) 1344 ⟨⟨.madde, 42, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 1920 ⟨⟨.madde, 60, 0⟩, mlg, [], false⟩ .bos) 2016 ⟨⟨.madde, 63, 0⟩, mlg, [], false⟩ .bos)) 2304 ⟨⟨.madde, 72, 0⟩, mlg, [], false⟩ (.dugum (.dugum (.dugum .bos 2336 ⟨⟨.madde, 73, 0⟩, mlg, [], false⟩ .bos) 2496 ⟨⟨.madde, 78, 0⟩, mlg, [], false⟩ (.dugum .bos 2720 ⟨⟨.madde, 85, 0⟩, mlg, [], false⟩ .bos)) 2752 ⟨⟨.madde, 86, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 4480 ⟨⟨.madde, 140, 0⟩, mlg, [], false⟩ .bos) 320768 ⟨⟨.ek, 24, 0⟩, mlg, [], false⟩ .bos))), false, veriGunu⟩

/-- 507 sayılı Kanun: bütünüyle mülga (kaldıran: 5362/76). Madde verisi yok. -/
def n_kanun_507 : NormVerisi := ⟨⟨.kanun, 507, none⟩, [.yururlugeGiris none, .ilga none "5362/76"], .bos, false, veriGunu⟩

/-- 644 sayılı Kanun: bütünüyle mülga (kaldıran: 2937 m. 33). Madde verisi yok. -/
def n_kanun_644 : NormVerisi := ⟨⟨.kanun, 644, none⟩, [.yururlugeGiris none, .ilga none "2937 m. 33"], .bos, false, veriGunu⟩

/-- 657 sayılı Kanun: 11 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_657 : NormVerisi := ⟨⟨.kanun, 657, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 2176 ⟨⟨.madde, 68, 0⟩, yrr, [], false⟩ .bos) 2464 ⟨⟨.madde, 77, 0⟩, yrr, [], false⟩ .bos) 2976 ⟨⟨.madde, 93, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3936 ⟨⟨.madde, 123, 0⟩, mlg, [], false⟩ .bos) 4352 ⟨⟨.madde, 136, 0⟩, mlg, [], false⟩ .bos)) 4704 ⟨⟨.madde, 147, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6080 ⟨⟨.madde, 190, 0⟩, mlg, [], false⟩ .bos) 6688 ⟨⟨.madde, 209, 0⟩, mlg, [], false⟩ .bos) 6720 ⟨⟨.madde, 210, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7232 ⟨⟨.madde, 226, 0⟩, mlg, [], false⟩ .bos) 7456 ⟨⟨.madde, 233, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 765 sayılı Kanun: bütünüyle mülga (kaldıran: 5252/12). Madde verisi yok. -/
def n_kanun_765 : NormVerisi := ⟨⟨.kanun, 765, none⟩, [.yururlugeGiris none, .ilga none "5252/12"], .bos, false, veriGunu⟩

/-- 775 sayılı Kanun: 7 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_775 : NormVerisi := ⟨⟨.kanun, 775, none⟩, yrr, (.dugum (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, mlg, [], false⟩ .bos) 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos)) 448 ⟨⟨.madde, 14, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 480 ⟨⟨.madde, 15, 0⟩, mlg, [], false⟩ .bos) 1088 ⟨⟨.madde, 34, 0⟩, yrr, [], false⟩ (.dugum .bos 1280 ⟨⟨.madde, 40, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 818 sayılı Kanun: bütünüyle mülga (kaldıran: 6098 m. 647). Madde verisi yok. -/
def n_kanun_818 : NormVerisi := ⟨⟨.kanun, 818, none⟩, [.yururlugeGiris none, .ilga none "6098 m. 647"], .bos, false, veriGunu⟩

/-- 832 sayılı Kanun: bütünüyle mülga (kaldıran: 6085/82). Madde verisi yok. -/
def n_kanun_832 : NormVerisi := ⟨⟨.kanun, 832, none⟩, [.yururlugeGiris none, .ilga none "6085/82"], .bos, false, veriGunu⟩

/-- 926 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_926 : NormVerisi := ⟨⟨.kanun, 926, none⟩, yrr, (.dugum (.dugum .bos 3520 ⟨⟨.madde, 110, 0⟩, mlg, [], false⟩ .bos) 320320 ⟨⟨.ek, 10, 0⟩, yrr, [], false⟩ (.dugum .bos 320736 ⟨⟨.ek, 23, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 991 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_991 : NormVerisi := ⟨⟨.kanun, 991, none⟩, yrr, (.dugum .bos 320064 ⟨⟨.ek, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1005 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1005 : NormVerisi := ⟨⟨.kanun, 1005, none⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 1053 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1053 : NormVerisi := ⟨⟨.kanun, 1053, none⟩, yrr, (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1086 sayılı Kanun: bütünüyle mülga (kaldıran: 6100/450). Madde verisi yok. -/
def n_kanun_1086 : NormVerisi := ⟨⟨.kanun, 1086, none⟩, [.yururlugeGiris none, .ilga none "6100/450"], .bos, false, veriGunu⟩

/-- 1111 sayılı Kanun: bütünüyle mülga (kaldıran: 7179/63). Madde verisi yok. -/
def n_kanun_1111 : NormVerisi := ⟨⟨.kanun, 1111, none⟩, [.yururlugeGiris none, .ilga none "7179/63"], .bos, false, veriGunu⟩

/-- 1117 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1117 : NormVerisi := ⟨⟨.kanun, 1117, none⟩, yrr, (.dugum (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ (.dugum .bos 320064 ⟨⟨.ek, 2, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 1136 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1136 : NormVerisi := ⟨⟨.kanun, 1136, none⟩, yrr, (.dugum .bos 6080 ⟨⟨.madde, 190, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1163 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1163 : NormVerisi := ⟨⟨.kanun, 1163, none⟩, yrr, (.dugum .bos 3008 ⟨⟨.madde, 94, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 1164 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1164 : NormVerisi := ⟨⟨.kanun, 1164, none⟩, yrr, (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1211 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1211 : NormVerisi := ⟨⟨.kanun, 1211, none⟩, yrr, (.dugum (.dugum .bos 576 ⟨⟨.madde, 18, 0⟩, yrr, [], false⟩ .bos) 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1219 sayılı Kanun: 8 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1219 : NormVerisi := ⟨⟨.kanun, 1219, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 1056 ⟨⟨.madde, 33, 0⟩, mlg, [], false⟩ .bos) 1184 ⟨⟨.madde, 37, 0⟩, mlg, [], false⟩ .bos) 1408 ⟨⟨.madde, 44, 0⟩, yrr, [], false⟩ (.dugum .bos 1568 ⟨⟨.madde, 49, 0⟩, mlg, [], false⟩ .bos)) 1696 ⟨⟨.madde, 53, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 1760 ⟨⟨.madde, 55, 0⟩, yrr, [], false⟩ .bos) 2048 ⟨⟨.madde, 64, 0⟩, mlg, [], false⟩ (.dugum .bos 2176 ⟨⟨.madde, 68, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 1402 sayılı Kanun: bütünüyle mülga (kaldıran: 7145 m. 3). Madde verisi yok. -/
def n_kanun_1402 : NormVerisi := ⟨⟨.kanun, 1402, none⟩, [.yururlugeGiris none, .ilga none "7145 m. 3"], .bos, false, veriGunu⟩

/-- 1412 sayılı Kanun: bütünüyle mülga (kaldıran: 5320/18). Madde verisi yok. -/
def n_kanun_1412 : NormVerisi := ⟨⟨.kanun, 1412, none⟩, [.yururlugeGiris none, .ilga none "5320/18"], .bos, false, veriGunu⟩

/-- 1475 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1475 : NormVerisi := ⟨⟨.kanun, 1475, none⟩, yrr, (.dugum (.dugum .bos 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos) 2208 ⟨⟨.madde, 69, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 1479 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1479 : NormVerisi := ⟨⟨.kanun, 1479, none⟩, yrr, (.dugum (.dugum .bos 2560 ⟨⟨.madde, 80, 0⟩, mlg, [], false⟩ .bos) 640608 ⟨⟨.gecici, 19, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 1512 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1512 : NormVerisi := ⟨⟨.kanun, 1512, none⟩, yrr, (.dugum (.dugum .bos 576 ⟨⟨.madde, 18, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 1581 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1581 : NormVerisi := ⟨⟨.kanun, 1581, none⟩, yrr, (.dugum .bos 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1593 sayılı Kanun: 7 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1593 : NormVerisi := ⟨⟨.kanun, 1593, none⟩, yrr, (.dugum (.dugum (.dugum .bos 4096 ⟨⟨.madde, 128, 0⟩, ipt, [], false⟩ .bos) 4192 ⟨⟨.madde, 131, 0⟩, yrr, [], false⟩ (.dugum .bos 5856 ⟨⟨.madde, 183, 0⟩, mlg, [], false⟩ .bos)) 5920 ⟨⟨.madde, 185, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 5952 ⟨⟨.madde, 186, 0⟩, yrr, [], false⟩ .bos) 6208 ⟨⟨.madde, 194, 0⟩, yrr, [], false⟩ (.dugum .bos 320096 ⟨⟨.ek, 3, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 1632 sayılı Kanun: 6 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1632 : NormVerisi := ⟨⟨.kanun, 1632, none⟩, yrr, (.dugum (.dugum (.dugum .bos 1152 ⟨⟨.madde, 36, 0⟩, mlg, [], false⟩ .bos) 2656 ⟨⟨.madde, 83, 0⟩, mlg, [], false⟩ (.dugum .bos 2752 ⟨⟨.madde, 86, 0⟩, mlg, [], false⟩ .bos)) 2944 ⟨⟨.madde, 92, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3712 ⟨⟨.madde, 116, 0⟩, mlg, [], false⟩ .bos) 4672 ⟨⟨.madde, 146, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 1738 sayılı Kanun: bütünüyle mülga (kaldıran: 703 m. 105). Madde verisi yok. -/
def n_kanun_1738 : NormVerisi := ⟨⟨.kanun, 1738, none⟩, [.yururlugeGiris none, .ilga none "703 m. 105"], .bos, false, veriGunu⟩

/-- 1861 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_1861 : NormVerisi := ⟨⟨.kanun, 1861, none⟩, yrr, (.dugum .bos 640 ⟨⟨.madde, 20, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 1918 sayılı Kanun: bütünüyle mülga (kaldıran: 4926/38). Madde verisi yok. -/
def n_kanun_1918 : NormVerisi := ⟨⟨.kanun, 1918, none⟩, [.yururlugeGiris none, .ilga none "4926/38"], .bos, false, veriGunu⟩

/-- 2004 sayılı Kanun: 7 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2004 : NormVerisi := ⟨⟨.kanun, 2004, none⟩, yrr, (.dugum (.dugum (.dugum .bos 1440 ⟨⟨.madde, 45, 0⟩, yrr, [], false⟩ .bos) 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ (.dugum .bos 4096 ⟨⟨.madde, 128, 0⟩, yrr, [], false⟩ .bos)) 4288 ⟨⟨.madde, 134, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 5088 ⟨⟨.madde, 159, 0⟩, yrr, [], false⟩ .bos) 8288 ⟨⟨.madde, 259, 0⟩, yrr, [], false⟩ (.dugum .bos 9952 ⟨⟨.madde, 311, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 2022 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2022 : NormVerisi := ⟨⟨.kanun, 2022, none⟩, yrr, (.dugum .bos 640064 ⟨⟨.gecici, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2219 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2219 : NormVerisi := ⟨⟨.kanun, 2219, none⟩, yrr, (.dugum (.dugum .bos 1120 ⟨⟨.madde, 35, 0⟩, mlg, [], false⟩ .bos) 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2253 sayılı Kanun: bütünüyle mülga (kaldıran: 5395 m. 48/1). Madde verisi yok. -/
def n_kanun_2253 : NormVerisi := ⟨⟨.kanun, 2253, none⟩, [.yururlugeGiris none, .ilga none "5395 m. 48/1"], .bos, false, veriGunu⟩

/-- 2330 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2330 : NormVerisi := ⟨⟨.kanun, 2330, none⟩, yrr, (.dugum .bos 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2499 sayılı Kanun: bütünüyle mülga (kaldıran: 6362 m. 139). Madde verisi yok. -/
def n_kanun_2499 : NormVerisi := ⟨⟨.kanun, 2499, none⟩, [.yururlugeGiris none, .ilga none "6362 m. 139"], .bos, false, veriGunu⟩

/-- 2559 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2559 : NormVerisi := ⟨⟨.kanun, 2559, none⟩, yrr, (.dugum .bos 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2575 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2575 : NormVerisi := ⟨⟨.kanun, 2575, none⟩, yrr, (.dugum .bos 1728 ⟨⟨.madde, 54, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2613 sayılı Kanun: bütünüyle mülga (kaldıran: 3402/48). Madde verisi yok. -/
def n_kanun_2613 : NormVerisi := ⟨⟨.kanun, 2613, none⟩, [.yururlugeGiris none, .ilga none "3402/48"], .bos, false, veriGunu⟩

/-- 2634 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2634 : NormVerisi := ⟨⟨.kanun, 2634, none⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2797 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2797 : NormVerisi := ⟨⟨.kanun, 2797, none⟩, yrr, (.dugum .bos 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2813 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2813 : NormVerisi := ⟨⟨.kanun, 2813, none⟩, yrr, (.dugum (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos) 640256 ⟨⟨.gecici, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2820 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2820 : NormVerisi := ⟨⟨.kanun, 2820, none⟩, yrr, (.dugum (.dugum (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos) 1216 ⟨⟨.madde, 38, 0⟩, mlg, [], false⟩ .bos) 1536 ⟨⟨.madde, 48, 0⟩, yrr, [], false⟩ (.dugum .bos 1632 ⟨⟨.madde, 51, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 2821 sayılı Kanun: bütünüyle mülga (kaldıran: 6356/81). Madde verisi yok. -/
def n_kanun_2821 : NormVerisi := ⟨⟨.kanun, 2821, none⟩, [.yururlugeGiris none, .ilga none "6356/81"], .bos, false, veriGunu⟩

/-- 2829 sayılı Kanun: bütünüyle mülga (kaldıran: 5510/106). Madde verisi yok. -/
def n_kanun_2829 : NormVerisi := ⟨⟨.kanun, 2829, none⟩, [.yururlugeGiris none, .ilga none "5510/106"], .bos, false, veriGunu⟩

/-- 2839 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2839 : NormVerisi := ⟨⟨.kanun, 2839, none⟩, yrr, (.dugum (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos) 608 ⟨⟨.madde, 19, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2863 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2863 : NormVerisi := ⟨⟨.kanun, 2863, none⟩, yrr, (.dugum (.dugum .bos 1696 ⟨⟨.madde, 53, 0⟩, mlg, [], false⟩ .bos) 1728 ⟨⟨.madde, 54, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2908 sayılı Kanun: bütünüyle mülga (kaldıran: 5253/38). Madde verisi yok. -/
def n_kanun_2908 : NormVerisi := ⟨⟨.kanun, 2908, none⟩, [.yururlugeGiris none, .ilga none "5253/38"], .bos, false, veriGunu⟩

/-- 2911 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2911 : NormVerisi := ⟨⟨.kanun, 2911, none⟩, yrr, (.dugum (.dugum .bos 672 ⟨⟨.madde, 21, 0⟩, mlg, [], false⟩ .bos) 736 ⟨⟨.madde, 23, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2918 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2918 : NormVerisi := ⟨⟨.kanun, 2918, none⟩, yrr, (.dugum (.dugum .bos 2656 ⟨⟨.madde, 83, 0⟩, yrr, [], false⟩ .bos) 4000 ⟨⟨.madde, 125, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2925 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2925 : NormVerisi := ⟨⟨.kanun, 2925, none⟩, yrr, (.dugum .bos 992 ⟨⟨.madde, 31, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2935 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2935 : NormVerisi := ⟨⟨.kanun, 2935, none⟩, yrr, (.dugum (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos) 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2937 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2937 : NormVerisi := ⟨⟨.kanun, 2937, none⟩, yrr, (.dugum .bos 992 ⟨⟨.madde, 31, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2942 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2942 : NormVerisi := ⟨⟨.kanun, 2942, none⟩, yrr, (.dugum .bos 1056 ⟨⟨.madde, 33, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 2954 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_2954 : NormVerisi := ⟨⟨.kanun, 2954, none⟩, yrr, (.dugum (.dugum (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, mlg, [], false⟩ .bos) 992 ⟨⟨.madde, 31, 0⟩, mlg, [], false⟩ .bos) 1984 ⟨⟨.madde, 62, 0⟩, yrr, [], false⟩ (.dugum .bos 320032 ⟨⟨.ek, 1, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 2978 sayılı Kanun: bütünüyle mülga (kaldıran: 5454/10). Madde verisi yok. -/
def n_kanun_2978 : NormVerisi := ⟨⟨.kanun, 2978, none⟩, [.yururlugeGiris none, .ilga none "5454/10"], .bos, false, veriGunu⟩

/-- 3005 sayılı Kanun: bütünüyle mülga (kaldıran: 5320/18). Madde verisi yok. -/
def n_kanun_3005 : NormVerisi := ⟨⟨.kanun, 3005, none⟩, [.yururlugeGiris none, .ilga none "5320/18"], .bos, false, veriGunu⟩

/-- 3056 sayılı Kanun: bütünüyle mülga (kaldıran: KHK 703 m. 218). Madde verisi yok. -/
def n_kanun_3056 : NormVerisi := ⟨⟨.kanun, 3056, none⟩, [.yururlugeGiris none, .ilga none "KHK 703 m. 218"], .bos, false, veriGunu⟩

/-- 3065 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3065 : NormVerisi := ⟨⟨.kanun, 3065, none⟩, yrr, (.dugum .bos 640928 ⟨⟨.gecici, 29, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3083 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3083 : NormVerisi := ⟨⟨.kanun, 3083, none⟩, yrr, (.dugum .bos 768 ⟨⟨.madde, 24, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3160 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3160 : NormVerisi := ⟨⟨.kanun, 3160, none⟩, yrr, (.dugum .bos 480 ⟨⟨.madde, 15, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3194 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3194 : NormVerisi := ⟨⟨.kanun, 3194, none⟩, yrr, (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3225 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3225 : NormVerisi := ⟨⟨.kanun, 3225, none⟩, yrr, (.dugum .bos 320032 ⟨⟨.ek, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3226 sayılı Kanun: bütünüyle mülga (kaldıran: 6361/52). Madde verisi yok. -/
def n_kanun_3226 : NormVerisi := ⟨⟨.kanun, 3226, none⟩, [.yururlugeGiris none, .ilga none "6361/52"], .bos, false, veriGunu⟩

/-- 3238 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3238 : NormVerisi := ⟨⟨.kanun, 3238, none⟩, yrr, (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3269 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3269 : NormVerisi := ⟨⟨.kanun, 3269, none⟩, yrr, (.dugum (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos) 544 ⟨⟨.madde, 17, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3292 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3292 : NormVerisi := ⟨⟨.kanun, 3292, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3308 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3308 : NormVerisi := ⟨⟨.kanun, 3308, none⟩, yrr, (.dugum (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3346 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3346 : NormVerisi := ⟨⟨.kanun, 3346, none⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3359 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3359 : NormVerisi := ⟨⟨.kanun, 3359, none⟩, yrr, (.dugum .bos 320224 ⟨⟨.ek, 7, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 3466 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3466 : NormVerisi := ⟨⟨.kanun, 3466, none⟩, yrr, (.dugum (.dugum .bos 480 ⟨⟨.madde, 15, 0⟩, mlg, [], false⟩ .bos) 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ (.dugum .bos 832 ⟨⟨.madde, 26, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 3480 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3480 : NormVerisi := ⟨⟨.kanun, 3480, none⟩, yrr, (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, mlg, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3497 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3497 : NormVerisi := ⟨⟨.kanun, 3497, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3568 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3568 : NormVerisi := ⟨⟨.kanun, 3568, none⟩, yrr, (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3628 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3628 : NormVerisi := ⟨⟨.kanun, 3628, none⟩, yrr, (.dugum .bos 544 ⟨⟨.madde, 17, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3634 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3634 : NormVerisi := ⟨⟨.kanun, 3634, none⟩, yrr, (.dugum (.dugum (.dugum .bos 1472 ⟨⟨.madde, 46, 0⟩, mlg, [], false⟩ .bos) 1536 ⟨⟨.madde, 48, 0⟩, yrr, [], false⟩ .bos) 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ (.dugum .bos 1728 ⟨⟨.madde, 54, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 3671 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3671 : NormVerisi := ⟨⟨.kanun, 3671, none⟩, yrr, (.dugum (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, mlg, [], false⟩ (.dugum .bos 640256 ⟨⟨.gecici, 8, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 3713 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3713 : NormVerisi := ⟨⟨.kanun, 3713, none⟩, yrr, (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3780 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3780 : NormVerisi := ⟨⟨.kanun, 3780, none⟩, yrr, (.dugum .bos 2176 ⟨⟨.madde, 68, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3816 sayılı Kanun: bütünüyle mülga (kaldıran: 5510/106). Madde verisi yok. -/
def n_kanun_3816 : NormVerisi := ⟨⟨.kanun, 3816, none⟩, [.yururlugeGiris none, .ilga none "5510/106"], .bos, false, veriGunu⟩

/-- 3867 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_3867 : NormVerisi := ⟨⟨.kanun, 3867, none⟩, yrr, (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 3984 sayılı Kanun: bütünüyle mülga (kaldıran: 6112/48). Madde verisi yok. -/
def n_kanun_3984 : NormVerisi := ⟨⟨.kanun, 3984, none⟩, [.yururlugeGiris none, .ilga none "6112/48"], .bos, false, veriGunu⟩

/-- 4046 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4046 : NormVerisi := ⟨⟨.kanun, 4046, none⟩, yrr, (.dugum (.dugum (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, mlg, [], false⟩ .bos) 576 ⟨⟨.madde, 18, 0⟩, yrr, [], false⟩ .bos) 704 ⟨⟨.madde, 22, 0⟩, yrr, [], false⟩ (.dugum .bos 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 4059 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4059 : NormVerisi := ⟨⟨.kanun, 4059, none⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4077 sayılı Kanun: bütünüyle mülga (kaldıran: 6502/86). Madde verisi yok. -/
def n_kanun_4077 : NormVerisi := ⟨⟨.kanun, 4077, none⟩, [.yururlugeGiris none, .ilga none "6502/86"], .bos, false, veriGunu⟩

/-- 4081 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4081 : NormVerisi := ⟨⟨.kanun, 4081, none⟩, yrr, (.dugum (.dugum .bos 544 ⟨⟨.madde, 17, 0⟩, mlg, [], false⟩ .bos) 576 ⟨⟨.madde, 18, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4109 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4109 : NormVerisi := ⟨⟨.kanun, 4109, none⟩, yrr, (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4250 sayılı Kanun: 9 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4250 : NormVerisi := ⟨⟨.kanun, 4250, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 768 ⟨⟨.madde, 24, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos) 896 ⟨⟨.madde, 28, 0⟩, mlg, [], false⟩ (.dugum .bos 928 ⟨⟨.madde, 29, 0⟩, mlg, [], false⟩ .bos)) 992 ⟨⟨.madde, 31, 0⟩, mlg, [], false⟩ (.dugum (.dugum (.dugum .bos 1024 ⟨⟨.madde, 32, 0⟩, mlg, [], false⟩ .bos) 1056 ⟨⟨.madde, 33, 0⟩, mlg, [], false⟩ .bos) 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ (.dugum .bos 1216 ⟨⟨.madde, 38, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 4306 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4306 : NormVerisi := ⟨⟨.kanun, 4306, none⟩, yrr, (.dugum .bos 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4308 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4308 : NormVerisi := ⟨⟨.kanun, 4308, none⟩, yrr, (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4325 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4325 : NormVerisi := ⟨⟨.kanun, 4325, none⟩, yrr, (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4357 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4357 : NormVerisi := ⟨⟨.kanun, 4357, none⟩, yrr, (.dugum (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, mlg, [], false⟩ .bos) 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4389 sayılı Kanun: bütünüyle mülga (kaldıran: 5411/168). Madde verisi yok. -/
def n_kanun_4389 : NormVerisi := ⟨⟨.kanun, 4389, none⟩, [.yururlugeGiris none, .ilga none "5411/168"], .bos, false, veriGunu⟩

/-- 4422 sayılı Kanun: bütünüyle mülga (kaldıran: 5320 m. 18). Madde verisi yok. -/
def n_kanun_4422 : NormVerisi := ⟨⟨.kanun, 4422, none⟩, [.yururlugeGiris none, .ilga none "5320 m. 18"], .bos, false, veriGunu⟩

/-- 4483 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4483 : NormVerisi := ⟨⟨.kanun, 4483, none⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4502 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4502 : NormVerisi := ⟨⟨.kanun, 4502, none⟩, yrr, (.dugum .bos 640192 ⟨⟨.gecici, 6, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4539 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4539 : NormVerisi := ⟨⟨.kanun, 4539, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4572 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4572 : NormVerisi := ⟨⟨.kanun, 4572, none⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4603 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4603 : NormVerisi := ⟨⟨.kanun, 4603, none⟩, yrr, (.dugum (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos) 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 4628 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4628 : NormVerisi := ⟨⟨.kanun, 4628, none⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4634 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4634 : NormVerisi := ⟨⟨.kanun, 4634, none⟩, yrr, (.dugum (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, mlg, [], false⟩ .bos) 640192 ⟨⟨.gecici, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4646 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4646 : NormVerisi := ⟨⟨.kanun, 4646, none⟩, yrr, (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4678 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4678 : NormVerisi := ⟨⟨.kanun, 4678, none⟩, yrr, (.dugum (.dugum .bos 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos) 576 ⟨⟨.madde, 18, 0⟩, yrr, [], false⟩ (.dugum .bos 736 ⟨⟨.madde, 23, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 4688 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4688 : NormVerisi := ⟨⟨.kanun, 4688, none⟩, yrr, (.dugum (.dugum (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos) 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos) 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ (.dugum .bos 1280 ⟨⟨.madde, 40, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 4691 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4691 : NormVerisi := ⟨⟨.kanun, 4691, none⟩, yrr, (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4703 sayılı Kanun: bütünüyle mülga (kaldıran: 7223 m. 25/1). Madde verisi yok. -/
def n_kanun_4703 : NormVerisi := ⟨⟨.kanun, 4703, none⟩, [.yururlugeGiris none, .ilga none "7223 m. 25/1"], .bos, false, veriGunu⟩

/-- 4706 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4706 : NormVerisi := ⟨⟨.kanun, 4706, none⟩, yrr, (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, ipt, [], false⟩ .bos) 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4733 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4733 : NormVerisi := ⟨⟨.kanun, 4733, none⟩, yrr, (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4734 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4734 : NormVerisi := ⟨⟨.kanun, 4734, none⟩, yrr, (.dugum .bos 704 ⟨⟨.madde, 22, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4760 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4760 : NormVerisi := ⟨⟨.kanun, 4760, none⟩, yrr, (.dugum .bos 544 ⟨⟨.madde, 17, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4817 sayılı Kanun: bütünüyle mülga (kaldıran: 6735 m. 27/7). Madde verisi yok. -/
def n_kanun_4817 : NormVerisi := ⟨⟨.kanun, 4817, none⟩, [.yururlugeGiris none, .ilga none "6735 m. 27/7"], .bos, false, veriGunu⟩

/-- 4857 sayılı Kanun: 5 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4857 : NormVerisi := ⟨⟨.kanun, 4857, none⟩, yrr, (.dugum (.dugum (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos) 1760 ⟨⟨.madde, 55, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2080 ⟨⟨.madde, 65, 0⟩, mlg, [], false⟩ .bos) 2944 ⟨⟨.madde, 92, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 4904 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4904 : NormVerisi := ⟨⟨.kanun, 4904, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 4912 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4912 : NormVerisi := ⟨⟨.kanun, 4912, none⟩, yrr, (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 4926 sayılı Kanun: bütünüyle mülga (kaldıran: 5607 m. 25). Madde verisi yok. -/
def n_kanun_4926 : NormVerisi := ⟨⟨.kanun, 4926, none⟩, [.yururlugeGiris none, .ilga none "5607 m. 25"], .bos, false, veriGunu⟩

/-- 4959 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_4959 : NormVerisi := ⟨⟨.kanun, 4959, none⟩, yrr, (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5015 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5015 : NormVerisi := ⟨⟨.kanun, 5015, none⟩, yrr, (.dugum .bos 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5084 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5084 : NormVerisi := ⟨⟨.kanun, 5084, none⟩, yrr, (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5147 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5147 : NormVerisi := ⟨⟨.kanun, 5147, none⟩, yrr, (.dugum .bos 608 ⟨⟨.madde, 19, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5174 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5174 : NormVerisi := ⟨⟨.kanun, 5174, none⟩, yrr, (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5176 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5176 : NormVerisi := ⟨⟨.kanun, 5176, none⟩, yrr, (.dugum .bos 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5187 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5187 : NormVerisi := ⟨⟨.kanun, 5187, none⟩, yrr, (.dugum (.dugum .bos 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5225 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5225 : NormVerisi := ⟨⟨.kanun, 5225, none⟩, yrr, (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5237 sayılı Kanun: 349 madde, tam madde dizini (yokluk iddiası yapılabilir); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5237 : NormVerisi := ⟨⟨.kanun, 5237, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos) 64 ⟨⟨.madde, 2, 0⟩, yrr, [], false⟩ .bos) 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos) 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos)) 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos) 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos) 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ (.dugum .bos 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos))) 352 ⟨⟨.madde, 11, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos) 416 ⟨⟨.madde, 13, 0⟩, yrr, [], false⟩ .bos) 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 480 ⟨⟨.madde, 15, 0⟩, yrr, [], false⟩ .bos) 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos)) 544 ⟨⟨.madde, 17, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 576 ⟨⟨.madde, 18, 0⟩, mlg, [], false⟩ .bos) 608 ⟨⟨.madde, 19, 0⟩, yrr, [], false⟩ .bos) 640 ⟨⟨.madde, 20, 0⟩, yrr, [], false⟩ (.dugum .bos 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos)))) 704 ⟨⟨.madde, 22, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 736 ⟨⟨.madde, 23, 0⟩, yrr, [], false⟩ .bos) 768 ⟨⟨.madde, 24, 0⟩, yrr, [], false⟩ .bos) 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 832 ⟨⟨.madde, 26, 0⟩, yrr, [], false⟩ .bos) 864 ⟨⟨.madde, 27, 0⟩, yrr, [], false⟩ .bos)) 896 ⟨⟨.madde, 28, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 928 ⟨⟨.madde, 29, 0⟩, yrr, [], false⟩ .bos) 960 ⟨⟨.madde, 30, 0⟩, yrr, [], false⟩ .bos) 992 ⟨⟨.madde, 31, 0⟩, yrr, [], false⟩ (.dugum .bos 1024 ⟨⟨.madde, 32, 0⟩, yrr, [], false⟩ .bos))) 1056 ⟨⟨.madde, 33, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 1088 ⟨⟨.madde, 34, 0⟩, yrr, [], false⟩ .bos) 1120 ⟨⟨.madde, 35, 0⟩, yrr, [], false⟩ .bos) 1152 ⟨⟨.madde, 36, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ .bos) 1216 ⟨⟨.madde, 38, 0⟩, yrr, [], false⟩ .bos)) 1248 ⟨⟨.madde, 39, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 1280 ⟨⟨.madde, 40, 0⟩, yrr, [], false⟩ .bos) 1312 ⟨⟨.madde, 41, 0⟩, yrr, [], false⟩ .bos) 1344 ⟨⟨.madde, 42, 0⟩, yrr, [], false⟩ (.dugum .bos 1376 ⟨⟨.madde, 43, 0⟩, yrr, [], false⟩ .bos))))) 1408 ⟨⟨.madde, 44, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 1440 ⟨⟨.madde, 45, 0⟩, yrr, [], false⟩ .bos) 1472 ⟨⟨.madde, 46, 0⟩, yrr, [], false⟩ .bos) 1504 ⟨⟨.madde, 47, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1536 ⟨⟨.madde, 48, 0⟩, yrr, [], false⟩ .bos) 1568 ⟨⟨.madde, 49, 0⟩, yrr, [], false⟩ .bos)) 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 1632 ⟨⟨.madde, 51, 0⟩, yrr, [], false⟩ .bos) 1664 ⟨⟨.madde, 52, 0⟩, yrr, [], false⟩ .bos) 1696 ⟨⟨.madde, 53, 0⟩, yrr, [], false⟩ (.dugum .bos 1728 ⟨⟨.madde, 54, 0⟩, yrr, [], false⟩ .bos))) 1760 ⟨⟨.madde, 55, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 1792 ⟨⟨.madde, 56, 0⟩, yrr, [], false⟩ .bos) 1824 ⟨⟨.madde, 57, 0⟩, yrr, [], false⟩ .bos) 1856 ⟨⟨.madde, 58, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1888 ⟨⟨.madde, 59, 0⟩, yrr, [], false⟩ .bos) 1920 ⟨⟨.madde, 60, 0⟩, yrr, [], false⟩ .bos)) 1952 ⟨⟨.madde, 61, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 1984 ⟨⟨.madde, 62, 0⟩, yrr, [], false⟩ .bos) 2016 ⟨⟨.madde, 63, 0⟩, yrr, [], false⟩ .bos) 2048 ⟨⟨.madde, 64, 0⟩, yrr, [], false⟩ (.dugum .bos 2080 ⟨⟨.madde, 65, 0⟩, yrr, [], false⟩ .bos)))) 2112 ⟨⟨.madde, 66, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 2144 ⟨⟨.madde, 67, 0⟩, yrr, [], false⟩ .bos) 2176 ⟨⟨.madde, 68, 0⟩, yrr, [], false⟩ .bos) 2208 ⟨⟨.madde, 69, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2240 ⟨⟨.madde, 70, 0⟩, yrr, [], false⟩ .bos) 2272 ⟨⟨.madde, 71, 0⟩, yrr, [], false⟩ .bos)) 2304 ⟨⟨.madde, 72, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 2336 ⟨⟨.madde, 73, 0⟩, yrr, [], false⟩ .bos) 2368 ⟨⟨.madde, 74, 0⟩, yrr, [], false⟩ .bos) 2400 ⟨⟨.madde, 75, 0⟩, yrr, [], false⟩ (.dugum .bos 2432 ⟨⟨.madde, 76, 0⟩, yrr, [], false⟩ .bos))) 2464 ⟨⟨.madde, 77, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 2496 ⟨⟨.madde, 78, 0⟩, yrr, [], false⟩ .bos) 2528 ⟨⟨.madde, 79, 0⟩, yrr, [], false⟩ .bos) 2560 ⟨⟨.madde, 80, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2592 ⟨⟨.madde, 81, 0⟩, yrr, [], false⟩ .bos) 2624 ⟨⟨.madde, 82, 0⟩, yrr, [], false⟩ .bos)) 2656 ⟨⟨.madde, 83, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 2688 ⟨⟨.madde, 84, 0⟩, yrr, [], false⟩ .bos) 2720 ⟨⟨.madde, 85, 0⟩, yrr, [], false⟩ .bos) 2752 ⟨⟨.madde, 86, 0⟩, yrr, [], false⟩ (.dugum .bos 2784 ⟨⟨.madde, 87, 0⟩, yrr, [], false⟩ .bos)))))) 2816 ⟨⟨.madde, 88, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 2848 ⟨⟨.madde, 89, 0⟩, yrr, [], false⟩ .bos) 2880 ⟨⟨.madde, 90, 0⟩, yrr, [], false⟩ .bos) 2912 ⟨⟨.madde, 91, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2944 ⟨⟨.madde, 92, 0⟩, yrr, [], false⟩ .bos) 2976 ⟨⟨.madde, 93, 0⟩, yrr, [], false⟩ .bos)) 3008 ⟨⟨.madde, 94, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3040 ⟨⟨.madde, 95, 0⟩, yrr, [], false⟩ .bos) 3072 ⟨⟨.madde, 96, 0⟩, yrr, [], false⟩ .bos) 3104 ⟨⟨.madde, 97, 0⟩, yrr, [], false⟩ (.dugum .bos 3136 ⟨⟨.madde, 98, 0⟩, yrr, [], false⟩ .bos))) 3168 ⟨⟨.madde, 99, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 3200 ⟨⟨.madde, 100, 0⟩, yrr, [], false⟩ .bos) 3232 ⟨⟨.madde, 101, 0⟩, yrr, [], false⟩ .bos) 3264 ⟨⟨.madde, 102, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3296 ⟨⟨.madde, 103, 0⟩, yrr, [], false⟩ .bos) 3328 ⟨⟨.madde, 104, 0⟩, yrr, [], false⟩ .bos)) 3360 ⟨⟨.madde, 105, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3392 ⟨⟨.madde, 106, 0⟩, yrr, [], false⟩ .bos) 3424 ⟨⟨.madde, 107, 0⟩, yrr, [], false⟩ .bos) 3456 ⟨⟨.madde, 108, 0⟩, yrr, [], false⟩ (.dugum .bos 3488 ⟨⟨.madde, 109, 0⟩, yrr, [], false⟩ .bos)))) 3520 ⟨⟨.madde, 110, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 3552 ⟨⟨.madde, 111, 0⟩, yrr, [], false⟩ .bos) 3584 ⟨⟨.madde, 112, 0⟩, yrr, [], false⟩ .bos) 3616 ⟨⟨.madde, 113, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3648 ⟨⟨.madde, 114, 0⟩, yrr, [], false⟩ .bos) 3680 ⟨⟨.madde, 115, 0⟩, yrr, [], false⟩ .bos)) 3712 ⟨⟨.madde, 116, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 3744 ⟨⟨.madde, 117, 0⟩, yrr, [], false⟩ .bos) 3776 ⟨⟨.madde, 118, 0⟩, yrr, [], false⟩ .bos) 3808 ⟨⟨.madde, 119, 0⟩, yrr, [], false⟩ (.dugum .bos 3840 ⟨⟨.madde, 120, 0⟩, yrr, [], false⟩ .bos))) 3872 ⟨⟨.madde, 121, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 3904 ⟨⟨.madde, 122, 0⟩, yrr, [], false⟩ .bos) 3936 ⟨⟨.madde, 123, 0⟩, yrr, [], false⟩ .bos) 3937 ⟨⟨.madde, 123, 1⟩, yrr, [], false⟩ (.dugum (.dugum .bos 3968 ⟨⟨.madde, 124, 0⟩, yrr, [], false⟩ .bos) 4000 ⟨⟨.madde, 125, 0⟩, yrr, [], false⟩ .bos)) 4032 ⟨⟨.madde, 126, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 4064 ⟨⟨.madde, 127, 0⟩, yrr, [], false⟩ .bos) 4096 ⟨⟨.madde, 128, 0⟩, yrr, [], false⟩ .bos) 4128 ⟨⟨.madde, 129, 0⟩, yrr, [], false⟩ (.dugum .bos 4160 ⟨⟨.madde, 130, 0⟩, yrr, [], false⟩ .bos))))) 4192 ⟨⟨.madde, 131, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 4224 ⟨⟨.madde, 132, 0⟩, yrr, [], false⟩ .bos) 4256 ⟨⟨.madde, 133, 0⟩, yrr, [], false⟩ .bos) 4288 ⟨⟨.madde, 134, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 4320 ⟨⟨.madde, 135, 0⟩, yrr, [], false⟩ .bos) 4352 ⟨⟨.madde, 136, 0⟩, yrr, [], false⟩ .bos)) 4384 ⟨⟨.madde, 137, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 4416 ⟨⟨.madde, 138, 0⟩, yrr, [], false⟩ .bos) 4448 ⟨⟨.madde, 139, 0⟩, yrr, [], false⟩ .bos) 4480 ⟨⟨.madde, 140, 0⟩, yrr, [], false⟩ (.dugum .bos 4512 ⟨⟨.madde, 141, 0⟩, yrr, [], false⟩ .bos))) 4544 ⟨⟨.madde, 142, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 4576 ⟨⟨.madde, 143, 0⟩, yrr, [], false⟩ .bos) 4608 ⟨⟨.madde, 144, 0⟩, yrr, [], false⟩ .bos) 4640 ⟨⟨.madde, 145, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 4672 ⟨⟨.madde, 146, 0⟩, yrr, [], false⟩ .bos) 4704 ⟨⟨.madde, 147, 0⟩, yrr, [], false⟩ .bos)) 4736 ⟨⟨.madde, 148, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 4768 ⟨⟨.madde, 149, 0⟩, yrr, [], false⟩ .bos) 4800 ⟨⟨.madde, 150, 0⟩, yrr, [], false⟩ .bos) 4832 ⟨⟨.madde, 151, 0⟩, yrr, [], false⟩ (.dugum .bos 4864 ⟨⟨.madde, 152, 0⟩, yrr, [], false⟩ .bos)))) 4896 ⟨⟨.madde, 153, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 4928 ⟨⟨.madde, 154, 0⟩, yrr, [], false⟩ .bos) 4960 ⟨⟨.madde, 155, 0⟩, yrr, [], false⟩ .bos) 4992 ⟨⟨.madde, 156, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 5024 ⟨⟨.madde, 157, 0⟩, yrr, [], false⟩ .bos) 5056 ⟨⟨.madde, 158, 0⟩, yrr, [], false⟩ .bos)) 5088 ⟨⟨.madde, 159, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5120 ⟨⟨.madde, 160, 0⟩, yrr, [], false⟩ .bos) 5152 ⟨⟨.madde, 161, 0⟩, yrr, [], false⟩ .bos) 5184 ⟨⟨.madde, 162, 0⟩, yrr, [], false⟩ (.dugum .bos 5216 ⟨⟨.madde, 163, 0⟩, yrr, [], false⟩ .bos))) 5248 ⟨⟨.madde, 164, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 5280 ⟨⟨.madde, 165, 0⟩, yrr, [], false⟩ .bos) 5312 ⟨⟨.madde, 166, 0⟩, yrr, [], false⟩ .bos) 5344 ⟨⟨.madde, 167, 0⟩, yrr, [], false⟩ (.dugum .bos 5376 ⟨⟨.madde, 168, 0⟩, yrr, [], false⟩ .bos)) 5408 ⟨⟨.madde, 169, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5440 ⟨⟨.madde, 170, 0⟩, yrr, [], false⟩ .bos) 5472 ⟨⟨.madde, 171, 0⟩, yrr, [], false⟩ .bos) 5504 ⟨⟨.madde, 172, 0⟩, yrr, [], false⟩ (.dugum .bos 5536 ⟨⟨.madde, 173, 0⟩, yrr, [], false⟩ .bos))))))) 5568 ⟨⟨.madde, 174, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 5600 ⟨⟨.madde, 175, 0⟩, yrr, [], false⟩ .bos) 5632 ⟨⟨.madde, 176, 0⟩, yrr, [], false⟩ .bos) 5664 ⟨⟨.madde, 177, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 5696 ⟨⟨.madde, 178, 0⟩, yrr, [], false⟩ .bos) 5728 ⟨⟨.madde, 179, 0⟩, yrr, [], false⟩ .bos)) 5760 ⟨⟨.madde, 180, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 5792 ⟨⟨.madde, 181, 0⟩, yrr, [], false⟩ .bos) 5824 ⟨⟨.madde, 182, 0⟩, yrr, [], false⟩ .bos) 5856 ⟨⟨.madde, 183, 0⟩, yrr, [], false⟩ (.dugum .bos 5888 ⟨⟨.madde, 184, 0⟩, yrr, [], false⟩ .bos))) 5920 ⟨⟨.madde, 185, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 5952 ⟨⟨.madde, 186, 0⟩, yrr, [], false⟩ .bos) 5984 ⟨⟨.madde, 187, 0⟩, yrr, [], false⟩ .bos) 6016 ⟨⟨.madde, 188, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 6048 ⟨⟨.madde, 189, 0⟩, yrr, [], false⟩ .bos) 6080 ⟨⟨.madde, 190, 0⟩, yrr, [], false⟩ .bos)) 6112 ⟨⟨.madde, 191, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6144 ⟨⟨.madde, 192, 0⟩, yrr, [], false⟩ .bos) 6176 ⟨⟨.madde, 193, 0⟩, yrr, [], false⟩ .bos) 6208 ⟨⟨.madde, 194, 0⟩, yrr, [], false⟩ (.dugum .bos 6240 ⟨⟨.madde, 195, 0⟩, yrr, [], false⟩ .bos)))) 6272 ⟨⟨.madde, 196, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 6304 ⟨⟨.madde, 197, 0⟩, yrr, [], false⟩ .bos) 6336 ⟨⟨.madde, 198, 0⟩, yrr, [], false⟩ .bos) 6368 ⟨⟨.madde, 199, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 6400 ⟨⟨.madde, 200, 0⟩, yrr, [], false⟩ .bos) 6432 ⟨⟨.madde, 201, 0⟩, yrr, [], false⟩ .bos)) 6464 ⟨⟨.madde, 202, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6496 ⟨⟨.madde, 203, 0⟩, yrr, [], false⟩ .bos) 6528 ⟨⟨.madde, 204, 0⟩, yrr, [], false⟩ .bos) 6560 ⟨⟨.madde, 205, 0⟩, yrr, [], false⟩ (.dugum .bos 6592 ⟨⟨.madde, 206, 0⟩, yrr, [], false⟩ .bos))) 6624 ⟨⟨.madde, 207, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 6656 ⟨⟨.madde, 208, 0⟩, yrr, [], false⟩ .bos) 6688 ⟨⟨.madde, 209, 0⟩, yrr, [], false⟩ .bos) 6720 ⟨⟨.madde, 210, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 6752 ⟨⟨.madde, 211, 0⟩, yrr, [], false⟩ .bos) 6784 ⟨⟨.madde, 212, 0⟩, yrr, [], false⟩ .bos)) 6816 ⟨⟨.madde, 213, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 6848 ⟨⟨.madde, 214, 0⟩, yrr, [], false⟩ .bos) 6880 ⟨⟨.madde, 215, 0⟩, yrr, [], false⟩ .bos) 6912 ⟨⟨.madde, 216, 0⟩, yrr, [], false⟩ (.dugum .bos 6944 ⟨⟨.madde, 217, 0⟩, yrr, [], false⟩ .bos))))) 6945 ⟨⟨.madde, 217, 1⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 6976 ⟨⟨.madde, 218, 0⟩, yrr, [], false⟩ .bos) 7008 ⟨⟨.madde, 219, 0⟩, yrr, [], false⟩ .bos) 7040 ⟨⟨.madde, 220, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7072 ⟨⟨.madde, 221, 0⟩, yrr, [], false⟩ .bos) 7104 ⟨⟨.madde, 222, 0⟩, mlg, [], false⟩ .bos)) 7136 ⟨⟨.madde, 223, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7168 ⟨⟨.madde, 224, 0⟩, yrr, [], false⟩ .bos) 7200 ⟨⟨.madde, 225, 0⟩, yrr, [], false⟩ .bos) 7232 ⟨⟨.madde, 226, 0⟩, yrr, [], false⟩ (.dugum .bos 7264 ⟨⟨.madde, 227, 0⟩, yrr, [], false⟩ .bos))) 7296 ⟨⟨.madde, 228, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 7328 ⟨⟨.madde, 229, 0⟩, yrr, [], false⟩ .bos) 7360 ⟨⟨.madde, 230, 0⟩, yrr, [], false⟩ .bos) 7392 ⟨⟨.madde, 231, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7424 ⟨⟨.madde, 232, 0⟩, yrr, [], false⟩ .bos) 7456 ⟨⟨.madde, 233, 0⟩, yrr, [], false⟩ .bos)) 7488 ⟨⟨.madde, 234, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7520 ⟨⟨.madde, 235, 0⟩, yrr, [], false⟩ .bos) 7552 ⟨⟨.madde, 236, 0⟩, yrr, [], false⟩ .bos) 7584 ⟨⟨.madde, 237, 0⟩, yrr, [], false⟩ (.dugum .bos 7616 ⟨⟨.madde, 238, 0⟩, yrr, [], false⟩ .bos)))) 7648 ⟨⟨.madde, 239, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 7680 ⟨⟨.madde, 240, 0⟩, yrr, [], false⟩ .bos) 7712 ⟨⟨.madde, 241, 0⟩, yrr, [], false⟩ .bos) 7744 ⟨⟨.madde, 242, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7776 ⟨⟨.madde, 243, 0⟩, yrr, [], false⟩ .bos) 7808 ⟨⟨.madde, 244, 0⟩, yrr, [], false⟩ .bos)) 7840 ⟨⟨.madde, 245, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 7841 ⟨⟨.madde, 245, 1⟩, yrr, [], false⟩ .bos) 7872 ⟨⟨.madde, 246, 0⟩, yrr, [], false⟩ .bos) 7904 ⟨⟨.madde, 247, 0⟩, yrr, [], false⟩ (.dugum .bos 7936 ⟨⟨.madde, 248, 0⟩, yrr, [], false⟩ .bos))) 7968 ⟨⟨.madde, 249, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 8000 ⟨⟨.madde, 250, 0⟩, yrr, [], false⟩ .bos) 8032 ⟨⟨.madde, 251, 0⟩, yrr, [], false⟩ .bos) 8064 ⟨⟨.madde, 252, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 8096 ⟨⟨.madde, 253, 0⟩, yrr, [], false⟩ .bos) 8128 ⟨⟨.madde, 254, 0⟩, yrr, [], false⟩ .bos)) 8160 ⟨⟨.madde, 255, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 8192 ⟨⟨.madde, 256, 0⟩, yrr, [], false⟩ .bos) 8224 ⟨⟨.madde, 257, 0⟩, yrr, [], false⟩ .bos) 8256 ⟨⟨.madde, 258, 0⟩, yrr, [], false⟩ (.dugum .bos 8288 ⟨⟨.madde, 259, 0⟩, yrr, [], false⟩ .bos)))))) 8320 ⟨⟨.madde, 260, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 8352 ⟨⟨.madde, 261, 0⟩, yrr, [], false⟩ .bos) 8384 ⟨⟨.madde, 262, 0⟩, yrr, [], false⟩ .bos) 8416 ⟨⟨.madde, 263, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 8448 ⟨⟨.madde, 264, 0⟩, yrr, [], false⟩ .bos) 8480 ⟨⟨.madde, 265, 0⟩, yrr, [], false⟩ .bos)) 8512 ⟨⟨.madde, 266, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 8544 ⟨⟨.madde, 267, 0⟩, yrr, [], false⟩ .bos) 8576 ⟨⟨.madde, 268, 0⟩, yrr, [], false⟩ .bos) 8608 ⟨⟨.madde, 269, 0⟩, yrr, [], false⟩ (.dugum .bos 8640 ⟨⟨.madde, 270, 0⟩, yrr, [], false⟩ .bos))) 8672 ⟨⟨.madde, 271, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 8704 ⟨⟨.madde, 272, 0⟩, yrr, [], false⟩ .bos) 8736 ⟨⟨.madde, 273, 0⟩, yrr, [], false⟩ .bos) 8768 ⟨⟨.madde, 274, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 8800 ⟨⟨.madde, 275, 0⟩, yrr, [], false⟩ .bos) 8832 ⟨⟨.madde, 276, 0⟩, yrr, [], false⟩ .bos)) 8864 ⟨⟨.madde, 277, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 8896 ⟨⟨.madde, 278, 0⟩, yrr, [], false⟩ .bos) 8928 ⟨⟨.madde, 279, 0⟩, yrr, [], false⟩ .bos) 8960 ⟨⟨.madde, 280, 0⟩, yrr, [], false⟩ (.dugum .bos 8992 ⟨⟨.madde, 281, 0⟩, yrr, [], false⟩ .bos)))) 9024 ⟨⟨.madde, 282, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 9056 ⟨⟨.madde, 283, 0⟩, yrr, [], false⟩ .bos) 9088 ⟨⟨.madde, 284, 0⟩, yrr, [], false⟩ .bos) 9120 ⟨⟨.madde, 285, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 9152 ⟨⟨.madde, 286, 0⟩, yrr, [], false⟩ .bos) 9184 ⟨⟨.madde, 287, 0⟩, yrr, [], false⟩ .bos)) 9216 ⟨⟨.madde, 288, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 9248 ⟨⟨.madde, 289, 0⟩, yrr, [], false⟩ .bos) 9280 ⟨⟨.madde, 290, 0⟩, yrr, [], false⟩ .bos) 9312 ⟨⟨.madde, 291, 0⟩, yrr, [], false⟩ (.dugum .bos 9344 ⟨⟨.madde, 292, 0⟩, yrr, [], false⟩ .bos))) 9376 ⟨⟨.madde, 293, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 9408 ⟨⟨.madde, 294, 0⟩, yrr, [], false⟩ .bos) 9440 ⟨⟨.madde, 295, 0⟩, yrr, [], false⟩ .bos) 9472 ⟨⟨.madde, 296, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 9504 ⟨⟨.madde, 297, 0⟩, yrr, [], false⟩ .bos) 9536 ⟨⟨.madde, 298, 0⟩, yrr, [], false⟩ .bos)) 9568 ⟨⟨.madde, 299, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 9600 ⟨⟨.madde, 300, 0⟩, yrr, [], false⟩ .bos) 9632 ⟨⟨.madde, 301, 0⟩, yrr, [], false⟩ .bos) 9664 ⟨⟨.madde, 302, 0⟩, yrr, [], false⟩ (.dugum .bos 9696 ⟨⟨.madde, 303, 0⟩, yrr, [], false⟩ .bos))))) 9728 ⟨⟨.madde, 304, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum (.dugum .bos 9760 ⟨⟨.madde, 305, 0⟩, yrr, [], false⟩ .bos) 9792 ⟨⟨.madde, 306, 0⟩, yrr, [], false⟩ .bos) 9824 ⟨⟨.madde, 307, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 9856 ⟨⟨.madde, 308, 0⟩, yrr, [], false⟩ .bos) 9888 ⟨⟨.madde, 309, 0⟩, yrr, [], false⟩ .bos)) 9920 ⟨⟨.madde, 310, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 9952 ⟨⟨.madde, 311, 0⟩, yrr, [], false⟩ .bos) 9984 ⟨⟨.madde, 312, 0⟩, yrr, [], false⟩ .bos) 10016 ⟨⟨.madde, 313, 0⟩, yrr, [], false⟩ (.dugum .bos 10048 ⟨⟨.madde, 314, 0⟩, yrr, [], false⟩ .bos))) 10080 ⟨⟨.madde, 315, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 10112 ⟨⟨.madde, 316, 0⟩, yrr, [], false⟩ .bos) 10144 ⟨⟨.madde, 317, 0⟩, yrr, [], false⟩ .bos) 10176 ⟨⟨.madde, 318, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 10208 ⟨⟨.madde, 319, 0⟩, yrr, [], false⟩ .bos) 10240 ⟨⟨.madde, 320, 0⟩, yrr, [], false⟩ .bos)) 10272 ⟨⟨.madde, 321, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10304 ⟨⟨.madde, 322, 0⟩, yrr, [], false⟩ .bos) 10336 ⟨⟨.madde, 323, 0⟩, yrr, [], false⟩ .bos) 10368 ⟨⟨.madde, 324, 0⟩, yrr, [], false⟩ (.dugum .bos 10400 ⟨⟨.madde, 325, 0⟩, yrr, [], false⟩ .bos)))) 10432 ⟨⟨.madde, 326, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum (.dugum .bos 10464 ⟨⟨.madde, 327, 0⟩, yrr, [], false⟩ .bos) 10496 ⟨⟨.madde, 328, 0⟩, yrr, [], false⟩ .bos) 10528 ⟨⟨.madde, 329, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 10560 ⟨⟨.madde, 330, 0⟩, yrr, [], false⟩ .bos) 10592 ⟨⟨.madde, 331, 0⟩, yrr, [], false⟩ .bos)) 10624 ⟨⟨.madde, 332, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10656 ⟨⟨.madde, 333, 0⟩, yrr, [], false⟩ .bos) 10688 ⟨⟨.madde, 334, 0⟩, yrr, [], false⟩ .bos) 10720 ⟨⟨.madde, 335, 0⟩, yrr, [], false⟩ (.dugum .bos 10752 ⟨⟨.madde, 336, 0⟩, yrr, [], false⟩ .bos))) 10784 ⟨⟨.madde, 337, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum (.dugum .bos 10816 ⟨⟨.madde, 338, 0⟩, yrr, [], false⟩ .bos) 10848 ⟨⟨.madde, 339, 0⟩, yrr, [], false⟩ .bos) 10880 ⟨⟨.madde, 340, 0⟩, yrr, [], false⟩ (.dugum .bos 10912 ⟨⟨.madde, 341, 0⟩, yrr, [], false⟩ .bos)) 10944 ⟨⟨.madde, 342, 0⟩, yrr, [], false⟩ (.dugum (.dugum (.dugum .bos 10976 ⟨⟨.madde, 343, 0⟩, yrr, [], false⟩ .bos) 11008 ⟨⟨.madde, 344, 0⟩, yrr, [], false⟩ .bos) 11040 ⟨⟨.madde, 345, 0⟩, yrr, [], false⟩ (.dugum .bos 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos)))))))), true, veriGunu⟩

/-- 5237 sayılı Kanun: madde ağacı sıralı ve her anahtar kaydın madde numarasının kodu. -/
theorem n_kanun_5237_dizin : n_kanun_5237.maddeler.sirali = true ∧
    n_kanun_5237.maddeler.elemanlar.all (fun p => p.1 == p.2.no.kod && p.2.no.gecerli) = true := by decide +kernel

/-- 5271 sayılı Kanun: 6 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5271 : NormVerisi := ⟨⟨.kanun, 5271, none⟩, yrr, (.dugum (.dugum (.dugum .bos 3200 ⟨⟨.madde, 100, 0⟩, yrr, [], false⟩ .bos) 4096 ⟨⟨.madde, 128, 0⟩, yrr, [], false⟩ (.dugum .bos 4256 ⟨⟨.madde, 133, 0⟩, yrr, [], false⟩ .bos)) 4320 ⟨⟨.madde, 135, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 7936 ⟨⟨.madde, 248, 0⟩, yrr, [], false⟩ .bos) 10592 ⟨⟨.madde, 331, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5275 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5275 : NormVerisi := ⟨⟨.kanun, 5275, none⟩, yrr, (.dugum .bos 3744 ⟨⟨.madde, 117, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5312 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5312 : NormVerisi := ⟨⟨.kanun, 5312, none⟩, yrr, (.dugum .bos 608 ⟨⟨.madde, 19, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5362 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5362 : NormVerisi := ⟨⟨.kanun, 5362, none⟩, yrr, (.dugum .bos 2016 ⟨⟨.madde, 63, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5363 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5363 : NormVerisi := ⟨⟨.kanun, 5363, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5395 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5395 : NormVerisi := ⟨⟨.kanun, 5395, none⟩, yrr, (.dugum .bos 1320 ⟨⟨.madde, 41, 8⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5411 sayılı Kanun: 6 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5411 : NormVerisi := ⟨⟨.kanun, 5411, none⟩, yrr, (.dugum (.dugum (.dugum .bos 2304 ⟨⟨.madde, 72, 0⟩, mlg, [], false⟩ .bos) 2496 ⟨⟨.madde, 78, 0⟩, yrr, [], false⟩ (.dugum .bos 3264 ⟨⟨.madde, 102, 0⟩, yrr, [], false⟩ .bos)) 4000 ⟨⟨.madde, 125, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 4064 ⟨⟨.madde, 127, 0⟩, yrr, [], false⟩ .bos) 4288 ⟨⟨.madde, 134, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5422 sayılı Kanun: bütünüyle mülga (kaldıran: 5520/36). Madde verisi yok. -/
def n_kanun_5422 : NormVerisi := ⟨⟨.kanun, 5422, none⟩, [.yururlugeGiris none, .ilga none "5520/36"], .bos, false, veriGunu⟩

/-- 5434 sayılı Kanun: 11 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5434 : NormVerisi := ⟨⟨.kanun, 5434, none⟩, yrr, (.dugum (.dugum (.dugum (.dugum .bos 992 ⟨⟨.madde, 31, 0⟩, mlg, [], false⟩ .bos) 1024 ⟨⟨.madde, 32, 0⟩, mlg, [], false⟩ .bos) 1152 ⟨⟨.madde, 36, 0⟩, mlg, [], false⟩ (.dugum (.dugum .bos 1760 ⟨⟨.madde, 55, 0⟩, mlg, [], false⟩ .bos) 1920 ⟨⟨.madde, 60, 0⟩, yrr, [], false⟩ .bos)) 2144 ⟨⟨.madde, 67, 0⟩, mlg, [], false⟩ (.dugum (.dugum (.dugum .bos 3264 ⟨⟨.madde, 102, 0⟩, mlg, [], false⟩ .bos) 3328 ⟨⟨.madde, 104, 0⟩, mlg, [], false⟩ .bos) 320992 ⟨⟨.ek, 31, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 322176 ⟨⟨.ek, 68, 0⟩, mlg, [], false⟩ .bos) 322336 ⟨⟨.ek, 73, 0⟩, yrr, [], false⟩ .bos))), false, veriGunu⟩

/-- 5449 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5449 : NormVerisi := ⟨⟨.kanun, 5449, none⟩, yrr, (.dugum .bos 800 ⟨⟨.madde, 25, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5454 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5454 : NormVerisi := ⟨⟨.kanun, 5454, none⟩, yrr, (.dugum .bos 128 ⟨⟨.madde, 4, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5458 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5458 : NormVerisi := ⟨⟨.kanun, 5458, none⟩, yrr, (.dugum (.dugum .bos 32 ⟨⟨.madde, 1, 0⟩, yrr, [], false⟩ .bos) 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5464 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5464 : NormVerisi := ⟨⟨.kanun, 5464, none⟩, yrr, (.dugum (.dugum .bos 832 ⟨⟨.madde, 26, 0⟩, yrr, [], false⟩ .bos) 1408 ⟨⟨.madde, 44, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5510 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5510 : NormVerisi := ⟨⟨.kanun, 5510, none⟩, yrr, (.dugum (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos) 2656 ⟨⟨.madde, 83, 0⟩, mlg, [], false⟩ (.dugum .bos 320032 ⟨⟨.ek, 1, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5520 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5520 : NormVerisi := ⟨⟨.kanun, 5520, none⟩, yrr, (.dugum .bos 384 ⟨⟨.madde, 12, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5521 sayılı Kanun: bütünüyle mülga (kaldıran: 7036/10). Madde verisi yok. -/
def n_kanun_5521 : NormVerisi := ⟨⟨.kanun, 5521, none⟩, [.yururlugeGiris none, .ilga none "7036/10"], .bos, false, veriGunu⟩

/-- 5543 sayılı Kanun: 5 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5543 : NormVerisi := ⟨⟨.kanun, 5543, none⟩, yrr, (.dugum (.dugum (.dugum .bos 416 ⟨⟨.madde, 13, 0⟩, ipt, [], false⟩ .bos) 448 ⟨⟨.madde, 14, 0⟩, yrr, [], false⟩ .bos) 480 ⟨⟨.madde, 15, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 1056 ⟨⟨.madde, 33, 0⟩, yrr, [], false⟩ .bos) 1472 ⟨⟨.madde, 46, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5549 sayılı Kanun: 3 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5549 : NormVerisi := ⟨⟨.kanun, 5549, none⟩, yrr, (.dugum (.dugum .bos 608 ⟨⟨.madde, 19, 0⟩, mlg, [], false⟩ .bos) 640 ⟨⟨.madde, 20, 0⟩, mlg, [], false⟩ (.dugum .bos 864 ⟨⟨.madde, 27, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5627 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5627 : NormVerisi := ⟨⟨.kanun, 5627, none⟩, yrr, (.dugum (.dugum .bos 192 ⟨⟨.madde, 6, 0⟩, yrr, [], false⟩ .bos) 320 ⟨⟨.madde, 10, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5651 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5651 : NormVerisi := ⟨⟨.kanun, 5651, none⟩, yrr, (.dugum (.dugum (.dugum .bos 160 ⟨⟨.madde, 5, 0⟩, yrr, [], false⟩ .bos) 288 ⟨⟨.madde, 9, 0⟩, ipt, [], false⟩ .bos) 320032 ⟨⟨.ek, 1, 0⟩, yrr, [], false⟩ (.dugum .bos 320128 ⟨⟨.ek, 4, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5653 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5653 : NormVerisi := ⟨⟨.kanun, 5653, none⟩, yrr, (.dugum .bos 96 ⟨⟨.madde, 3, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5680 sayılı Kanun: bütünüyle mülga (kaldıran: 5187/30). Madde verisi yok. -/
def n_kanun_5680 : NormVerisi := ⟨⟨.kanun, 5680, none⟩, [.yururlugeGiris none, .ilga none "5187/30"], .bos, false, veriGunu⟩

/-- 5682 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5682 : NormVerisi := ⟨⟨.kanun, 5682, none⟩, yrr, (.dugum (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, mlg, [], false⟩ .bos) 672 ⟨⟨.madde, 21, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5684 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5684 : NormVerisi := ⟨⟨.kanun, 5684, none⟩, yrr, (.dugum (.dugum .bos 704 ⟨⟨.madde, 22, 0⟩, yrr, [], false⟩ .bos) 736 ⟨⟨.madde, 23, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5710 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5710 : NormVerisi := ⟨⟨.kanun, 5710, none⟩, yrr, (.dugum .bos 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5774 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5774 : NormVerisi := ⟨⟨.kanun, 5774, none⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5809 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5809 : NormVerisi := ⟨⟨.kanun, 5809, none⟩, yrr, (.dugum .bos 1920 ⟨⟨.madde, 60, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5846 sayılı Kanun: 6 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5846 : NormVerisi := ⟨⟨.kanun, 5846, none⟩, yrr, (.dugum (.dugum (.dugum .bos 224 ⟨⟨.madde, 7, 0⟩, yrr, [], false⟩ .bos) 1152 ⟨⟨.madde, 36, 0⟩, yrr, [], false⟩ (.dugum .bos 1248 ⟨⟨.madde, 39, 0⟩, mlg, [], false⟩ .bos)) 1344 ⟨⟨.madde, 42, 0⟩, yrr, [], false⟩ (.dugum (.dugum .bos 2144 ⟨⟨.madde, 67, 0⟩, yrr, [], false⟩ .bos) 2656 ⟨⟨.madde, 83, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 5941 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5941 : NormVerisi := ⟨⟨.kanun, 5941, none⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 5996 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_5996 : NormVerisi := ⟨⟨.kanun, 5996, none⟩, yrr, (.dugum (.dugum .bos 1184 ⟨⟨.madde, 37, 0⟩, yrr, [], false⟩ .bos) 1248 ⟨⟨.madde, 39, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6023 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6023 : NormVerisi := ⟨⟨.kanun, 6023, none⟩, yrr, (.dugum (.dugum .bos 1248 ⟨⟨.madde, 39, 0⟩, ipt, [], false⟩ .bos) 1344 ⟨⟨.madde, 42, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6085 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6085 : NormVerisi := ⟨⟨.kanun, 6085, none⟩, yrr, (.dugum (.dugum .bos 2528 ⟨⟨.madde, 79, 0⟩, ipt, [], false⟩ .bos) 640032 ⟨⟨.gecici, 1, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6102 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6102 : NormVerisi := ⟨⟨.kanun, 6102, none⟩, yrr, (.dugum (.dugum (.dugum .bos 10624 ⟨⟨.madde, 332, 0⟩, yrr, [], false⟩ .bos) 10912 ⟨⟨.madde, 341, 0⟩, mlg, [], false⟩ .bos) 13696 ⟨⟨.madde, 428, 0⟩, mlg, [], false⟩ (.dugum .bos 42848 ⟨⟨.madde, 1339, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 6112 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6112 : NormVerisi := ⟨⟨.kanun, 6112, none⟩, yrr, (.dugum .bos 960 ⟨⟨.madde, 30, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6136 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6136 : NormVerisi := ⟨⟨.kanun, 6136, none⟩, yrr, (.dugum .bos 512 ⟨⟨.madde, 16, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6200 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6200 : NormVerisi := ⟨⟨.kanun, 6200, none⟩, yrr, (.dugum .bos 1184 ⟨⟨.madde, 37, 0⟩, mlg, [], false⟩ .bos), false, veriGunu⟩

/-- 6235 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6235 : NormVerisi := ⟨⟨.kanun, 6235, none⟩, yrr, (.dugum (.dugum .bos 832 ⟨⟨.madde, 26, 0⟩, ipt, [], false⟩ .bos) 864 ⟨⟨.madde, 27, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6245 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6245 : NormVerisi := ⟨⟨.kanun, 6245, none⟩, yrr, (.dugum (.dugum .bos 1600 ⟨⟨.madde, 50, 0⟩, yrr, [], false⟩ .bos) 1664 ⟨⟨.madde, 52, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6331 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6331 : NormVerisi := ⟨⟨.kanun, 6331, none⟩, yrr, (.dugum .bos 288 ⟨⟨.madde, 9, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6343 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6343 : NormVerisi := ⟨⟨.kanun, 6343, none⟩, yrr, (.dugum (.dugum .bos 1376 ⟨⟨.madde, 43, 0⟩, mlg, [], false⟩ .bos) 2144 ⟨⟨.madde, 67, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6362 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6362 : NormVerisi := ⟨⟨.kanun, 6362, none⟩, yrr, (.dugum (.dugum .bos 960 ⟨⟨.madde, 30, 0⟩, yrr, [], false⟩ .bos) 2752 ⟨⟨.madde, 86, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6458 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6458 : NormVerisi := ⟨⟨.kanun, 6458, none⟩, yrr, (.dugum (.dugum .bos 864 ⟨⟨.madde, 27, 0⟩, yrr, [], false⟩ .bos) 1920 ⟨⟨.madde, 60, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6762 sayılı Kanun: bütünüyle mülga (kaldıran: 6102/1533). Madde verisi yok. -/
def n_kanun_6762 : NormVerisi := ⟨⟨.kanun, 6762, none⟩, [.yururlugeGiris none, .ilga none "6102/1533"], .bos, false, veriGunu⟩

/-- 6802 sayılı Kanun: 2 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6802 : NormVerisi := ⟨⟨.kanun, 6802, none⟩, yrr, (.dugum (.dugum .bos 896 ⟨⟨.madde, 28, 0⟩, yrr, [], false⟩ .bos) 928 ⟨⟨.madde, 29, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 6830 sayılı Kanun: bütünüyle mülga (kaldıran: 2942/40). Madde verisi yok. -/
def n_kanun_6830 : NormVerisi := ⟨⟨.kanun, 6830, none⟩, [.yururlugeGiris none, .ilga none "2942/40"], .bos, false, veriGunu⟩

/-- 6831 sayılı Kanun: 4 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_6831 : NormVerisi := ⟨⟨.kanun, 6831, none⟩, yrr, (.dugum (.dugum (.dugum .bos 2208 ⟨⟨.madde, 69, 0⟩, yrr, [], false⟩ .bos) 2272 ⟨⟨.madde, 71, 0⟩, mlg, [], false⟩ .bos) 2336 ⟨⟨.madde, 73, 0⟩, mlg, [], false⟩ (.dugum .bos 3392 ⟨⟨.madde, 106, 0⟩, yrr, [], false⟩ .bos)), false, veriGunu⟩

/-- 7201 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_7201 : NormVerisi := ⟨⟨.kanun, 7201, none⟩, yrr, (.dugum .bos 1088 ⟨⟨.madde, 34, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 7397 sayılı Kanun: bütünüyle mülga (kaldıran: 5684/45). Madde verisi yok. -/
def n_kanun_7397 : NormVerisi := ⟨⟨.kanun, 7397, none⟩, [.yururlugeGiris none, .ilga none "5684/45"], .bos, false, veriGunu⟩

/-- 7462 sayılı Kanun: 1 madde (yalnız gereken maddeler; dizin tam değil); güncel mevzuat.gov.tr metninden. -/
def n_kanun_7462 : NormVerisi := ⟨⟨.kanun, 7462, none⟩, yrr, (.dugum .bos 256 ⟨⟨.madde, 8, 0⟩, yrr, [], false⟩ .bos), false, veriGunu⟩

/-- 90 sayılı KHK: bütünüyle mülga (kaldıran: 6361/52). Madde verisi yok. -/
def n_khk_90 : NormVerisi := ⟨⟨.khk, 90, none⟩, [.yururlugeGiris none, .ilga none "6361/52"], .bos, false, veriGunu⟩

/-- 217 sayılı KHK: bütünüyle mülga (kaldıran: KHK-703/123). Madde verisi yok. -/
def n_khk_217 : NormVerisi := ⟨⟨.khk, 217, none⟩, [.yururlugeGiris none, .ilga none "KHK-703/123"], .bos, false, veriGunu⟩

/-- 227 sayılı KHK: bütünüyle mülga (kaldıran: 5737/80). Madde verisi yok. -/
def n_khk_227 : NormVerisi := ⟨⟨.khk, 227, none⟩, [.yururlugeGiris none, .ilga none "5737/80"], .bos, false, veriGunu⟩

/-- 3056 sayılı KHK: bütünüyle mülga (kaldıran: KHK-703/218). Madde verisi yok. -/
def n_khk_3056 : NormVerisi := ⟨⟨.khk, 3056, none⟩, [.yururlugeGiris none, .ilga none "KHK-703/218"], .bos, false, veriGunu⟩

/-- Kayıtlı yollamalar (dayanak metni ajan kaydından ya da hat öncesi bulgu metninden; kapsadığı atıf
    okumaya dayanır). Liste tam değildir: kayıt bulunmaması yollama yokluğunu göstermez. -/
def yollamalar : List Yollama := [
  ⟨.genel, .hukum ⟨.kanun, 1005, none⟩ ⟨⟨.madde, 2, 0⟩, none, none⟩, none, "6495 m. 102/2", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 4628, none⟩ ⟨⟨.madde, 11, 0⟩, none, none⟩, none, "6446 m. 31/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 298, none⟩ ⟨⟨.madde, 31, 0⟩, none, none⟩, none, "7062 m. 12/7", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 104, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.belirtilmedi, .hukum ⟨.kanun, 3359, none⟩ ⟨⟨.ek, 7, 0⟩, none, none⟩, none, "6428 m. 12", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 55, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 102, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.khk, 217, none⟩, none, "375 sayılı KHK geçici m. 30", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 507, none⟩, none, "5362 m. 76", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 765, none⟩, none, "5252 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 832, none⟩, none, "6085 geçici m. 3/5", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 1086, none⟩, none, "6100 m. 447/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 1111, none⟩, none, "7179 m. 63/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 1412, none⟩, none, "5320 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 1918, none⟩, none, "5607 geçici m. 1/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2613, none⟩, none, "3402 m. 48", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2821, none⟩, none, "6356 m. 81/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2908, none⟩, none, "5253 m. 34", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 3984, none⟩, none, "6112 Geçici m. 6", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.kanun, 3984, none⟩, none, "6112 geçici m. 4", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 4077, none⟩, none, "6502 m. 86", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 4389, none⟩, none, "5411 m. 169", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 5422, none⟩, none, "5520 geçici m. 1/5", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 5521, none⟩, none, "7036 m. 10/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 6762, none⟩, none, "6103 m. 7/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 6830, none⟩, none, "2942 m. 41", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 7397, none⟩, none, "5684 m. 37/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 6762, none⟩, none, "6103 m. 7", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2499, none⟩, none, "6362 m. 139", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 4926, none⟩, none, "5607 Geçici m. 1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 406, none⟩ ⟨⟨.madde, 11, 0⟩, none, none⟩, none, "5809 m. 65", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 63, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 140, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 60, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 23, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 24, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 35, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 42, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.ek, 24, 0⟩, none, none⟩, none, "5510 m. 104", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 1475, none⟩ ⟨⟨.madde, 69, 0⟩, none, none⟩, none, "4857 geçici m. 1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 426, 0⟩, none, none⟩, none, "5252 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 565, 0⟩, none, none⟩, none, "5252 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 31, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 32, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 36, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.madde, 67, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.ek, 68, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5434, none⟩ ⟨⟨.ek, 73, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 3226, none⟩, none, "6361 m. 52/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.khk, 90, none⟩, none, "6361 m. 52/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 4817, none⟩, none, "6735 m. 26/1", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.khk, 217, none⟩, none, "375 sayılı KHK Geçici m. 30 (corpus dışı; mevzuat.gov.tr)", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.kanun, 4703, none⟩, none, "7223 m. 25/2", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 818, none⟩, none, "6101 m. 8/1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 832, none⟩, none, "6085 Geçici m. 3/5", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 402, 0⟩, none, none⟩, none, "5252 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 455, 0⟩, none, none⟩, none, "5252 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 459, 0⟩, none, none⟩, none, "5252 m. 3/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 85, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 86, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 1479, none⟩ ⟨⟨.gecici, 19, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 140, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 1479, none⟩ ⟨⟨.madde, 80, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 72, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 73, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 506, none⟩ ⟨⟨.madde, 78, 0⟩, none, none⟩, none, "5510 m. 104/1", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 536, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 537, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 522, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 426, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 427, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 428, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.genel, .hukum ⟨.kanun, 298, none⟩ ⟨⟨.madde, 29, 0⟩, none, none⟩, none, "7062 m. 12/7", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 4926, none⟩, none, "5607 geçici m. 1", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 1918, none⟩, none, "5607 geçici m. 1", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.kanun, 765, none⟩, none, "5252 m. 3", none, veriGunu⟩,
  ⟨.belirtilmedi, .norm ⟨.kanun, 1412, none⟩, none, "5320 m. 3", none, veriGunu⟩,
  ⟨.genel, .norm ⟨.kanun, 2253, none⟩, none, "5395 m. 48/2", none, veriGunu⟩,
  ⟨.belirtilmedi, .hukum ⟨.kanun, 5237, none⟩ ⟨⟨.madde, 565, 0⟩, none, none⟩, none, "5252 m. 3", none, veriGunu⟩
]

/-- Bütün veri. Norm listesi ve yollama listesi tam değildir. -/
def db : Veritabani := ⟨[n_anayasa_2709, n_kanun_151, n_kanun_193, n_kanun_195, n_kanun_211, n_kanun_213, n_kanun_224, n_kanun_244, n_kanun_298, n_kanun_406, n_kanun_442, n_kanun_492, n_kanun_506, n_kanun_507, n_kanun_644, n_kanun_657, n_kanun_765, n_kanun_775, n_kanun_818, n_kanun_832, n_kanun_926, n_kanun_991, n_kanun_1005, n_kanun_1053, n_kanun_1086, n_kanun_1111, n_kanun_1117, n_kanun_1136, n_kanun_1163, n_kanun_1164, n_kanun_1211, n_kanun_1219, n_kanun_1402, n_kanun_1412, n_kanun_1475, n_kanun_1479, n_kanun_1512, n_kanun_1581, n_kanun_1593, n_kanun_1632, n_kanun_1738, n_kanun_1861, n_kanun_1918, n_kanun_2004, n_kanun_2022, n_kanun_2219, n_kanun_2253, n_kanun_2330, n_kanun_2499, n_kanun_2559, n_kanun_2575, n_kanun_2613, n_kanun_2634, n_kanun_2797, n_kanun_2813, n_kanun_2820, n_kanun_2821, n_kanun_2829, n_kanun_2839, n_kanun_2863, n_kanun_2908, n_kanun_2911, n_kanun_2918, n_kanun_2925, n_kanun_2935, n_kanun_2937, n_kanun_2942, n_kanun_2954, n_kanun_2978, n_kanun_3005, n_kanun_3056, n_kanun_3065, n_kanun_3083, n_kanun_3160, n_kanun_3194, n_kanun_3225, n_kanun_3226, n_kanun_3238, n_kanun_3269, n_kanun_3292, n_kanun_3308, n_kanun_3346, n_kanun_3359, n_kanun_3466, n_kanun_3480, n_kanun_3497, n_kanun_3568, n_kanun_3628, n_kanun_3634, n_kanun_3671, n_kanun_3713, n_kanun_3780, n_kanun_3816, n_kanun_3867, n_kanun_3984, n_kanun_4046, n_kanun_4059, n_kanun_4077, n_kanun_4081, n_kanun_4109, n_kanun_4250, n_kanun_4306, n_kanun_4308, n_kanun_4325, n_kanun_4357, n_kanun_4389, n_kanun_4422, n_kanun_4483, n_kanun_4502, n_kanun_4539, n_kanun_4572, n_kanun_4603, n_kanun_4628, n_kanun_4634, n_kanun_4646, n_kanun_4678, n_kanun_4688, n_kanun_4691, n_kanun_4703, n_kanun_4706, n_kanun_4733, n_kanun_4734, n_kanun_4760, n_kanun_4817, n_kanun_4857, n_kanun_4904, n_kanun_4912, n_kanun_4926, n_kanun_4959, n_kanun_5015, n_kanun_5084, n_kanun_5147, n_kanun_5174, n_kanun_5176, n_kanun_5187, n_kanun_5225, n_kanun_5237, n_kanun_5271, n_kanun_5275, n_kanun_5312, n_kanun_5362, n_kanun_5363, n_kanun_5395, n_kanun_5411, n_kanun_5422, n_kanun_5434, n_kanun_5449, n_kanun_5454, n_kanun_5458, n_kanun_5464, n_kanun_5510, n_kanun_5520, n_kanun_5521, n_kanun_5543, n_kanun_5549, n_kanun_5627, n_kanun_5651, n_kanun_5653, n_kanun_5680, n_kanun_5682, n_kanun_5684, n_kanun_5710, n_kanun_5774, n_kanun_5809, n_kanun_5846, n_kanun_5941, n_kanun_5996, n_kanun_6023, n_kanun_6085, n_kanun_6102, n_kanun_6112, n_kanun_6136, n_kanun_6200, n_kanun_6235, n_kanun_6245, n_kanun_6331, n_kanun_6343, n_kanun_6362, n_kanun_6458, n_kanun_6762, n_kanun_6802, n_kanun_6830, n_kanun_6831, n_kanun_7201, n_kanun_7397, n_kanun_7462, n_khk_90, n_khk_217, n_khk_227, n_khk_3056], false, yollamalar, false, []⟩

/-- 151 sayılı Kanun m. 7: metinden çıkarılan 2 atıf. -/
def kh_kanun_151_m7 : KaynakHukum := ⟨⟨⟨.kanun, 151, none⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1412, none⟩, none⟩, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 193 sayılı Kanun m. 63: metinden çıkarılan 4 atıf. -/
def kh_kanun_193_m63 : KaynakHukum := ⟨⟨⟨.kanun, 193, none⟩, ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 190, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.gecici, 20, 0⟩, none, none⟩⟩]⟩

/-- 193 sayılı Kanun geçici m. 73: metinden çıkarılan 3 atıf. -/
def kh_kanun_193_gec73 : KaynakHukum := ⟨⟨⟨.kanun, 193, none⟩, ⟨⟨.gecici, 73, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5084, none⟩, none⟩, ⟨⟨.kanun, 5084, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 193 sayılı Kanun geçici m. 80: metinden çıkarılan 1 atıf. -/
def kh_kanun_193_gec80 : KaynakHukum := ⟨⟨⟨.kanun, 193, none⟩, ⟨⟨.gecici, 80, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 195 sayılı Kanun m. 31: metinden çıkarılan 3 atıf. -/
def kh_kanun_195_m31 : KaynakHukum := ⟨⟨⟨.kanun, 195, none⟩, ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩]⟩

/-- 213 sayılı Kanun m. 151: metinden çıkarılan 2 atıf. -/
def kh_kanun_213_m151 : KaynakHukum := ⟨⟨⟨.kanun, 213, none⟩, ⟨⟨.madde, 151, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1412, none⟩, none⟩, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩]⟩

/-- 213 sayılı Kanun ek m. 12: metinden çıkarılan 2 atıf. -/
def kh_kanun_213_ek12 : KaynakHukum := ⟨⟨⟨.kanun, 213, none⟩, ⟨⟨.ek, 12, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2978, none⟩, none⟩, ⟨⟨.kanun, 2978, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩]⟩

/-- 224 sayılı Kanun m. 19: metinden çıkarılan 2 atıf. -/
def kh_kanun_224_m19 : KaynakHukum := ⟨⟨⟨.kanun, 224, none⟩, ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 224, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 224, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩]⟩

/-- 244 sayılı Kanun m. 5: metinden çıkarılan 1 atıf. -/
def kh_kanun_244_m5 : KaynakHukum := ⟨⟨⟨.kanun, 244, none⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 244, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 298 sayılı Kanun m. 55/A: metinden çıkarılan 6 atıf. -/
def kh_kanun_298_m55h1 : KaynakHukum := ⟨⟨⟨.kanun, 298, none⟩, ⟨⟨.madde, 55, 1⟩, none, none⟩⟩, [⟨⟨.kanun, 2954, none⟩, none⟩, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩]⟩

/-- 298 sayılı Kanun m. 85/A: metinden çıkarılan 5 atıf. -/
def kh_kanun_298_m85h1 : KaynakHukum := ⟨⟨⟨.kanun, 298, none⟩, ⟨⟨.madde, 85, 1⟩, none, none⟩⟩, [⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 81, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 82, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩]⟩

/-- 298 sayılı Kanun m. 109: metinden çıkarılan 3 atıf. -/
def kh_kanun_298_m109 : KaynakHukum := ⟨⟨⟨.kanun, 298, none⟩, ⟨⟨.madde, 109, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 82, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩]⟩

/-- 298 sayılı Kanun m. 145: metinden çıkarılan 1 atıf. -/
def kh_kanun_298_m145 : KaynakHukum := ⟨⟨⟨.kanun, 298, none⟩, ⟨⟨.madde, 145, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 139, 0⟩, none, none⟩⟩]⟩

/-- 298 sayılı Kanun geçici m. 11: metinden çıkarılan 2 atıf. -/
def kh_kanun_298_gec11 : KaynakHukum := ⟨⟨⟨.kanun, 298, none⟩, ⟨⟨.gecici, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩]⟩

/-- 442 sayılı Kanun m. 20: metinden çıkarılan 1 atıf. -/
def kh_kanun_442_m20 : KaynakHukum := ⟨⟨⟨.kanun, 442, none⟩, ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 442, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩]⟩

/-- 492 sayılı Kanun m. 30: metinden çıkarılan 2 atıf. -/
def kh_kanun_492_m30 : KaynakHukum := ⟨⟨⟨.kanun, 492, none⟩, ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩]⟩

/-- 657 sayılı Kanun m. 68: metinden çıkarılan 3 atıf. -/
def kh_kanun_657_m68 : KaynakHukum := ⟨⟨⟨.kanun, 657, none⟩, ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, [⟨⟨.khk, 217, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩]⟩

/-- 657 sayılı Kanun m. 77: metinden çıkarılan 2 atıf. -/
def kh_kanun_657_m77 : KaynakHukum := ⟨⟨⟨.kanun, 657, none⟩, ⟨⟨.madde, 77, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩]⟩

/-- 657 sayılı Kanun m. 93: metinden çıkarılan 3 atıf. -/
def kh_kanun_657_m93 : KaynakHukum := ⟨⟨⟨.kanun, 657, none⟩, ⟨⟨.madde, 93, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 104, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 92, 0⟩, none, none⟩⟩]⟩

/-- 657 sayılı Kanun m. 147: metinden çıkarılan 3 atıf. -/
def kh_kanun_657_m147 : KaynakHukum := ⟨⟨⟨.kanun, 657, none⟩, ⟨⟨.madde, 147, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 178, 0⟩, none, none⟩⟩]⟩

/-- 657 sayılı Kanun m. 210: metinden çıkarılan 2 atıf. -/
def kh_kanun_657_m210 : KaynakHukum := ⟨⟨⟨.kanun, 657, none⟩, ⟨⟨.madde, 210, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩]⟩

/-- 657 sayılı Kanun m. 233: metinden çıkarılan 2 atıf. -/
def kh_kanun_657_m233 : KaynakHukum := ⟨⟨⟨.kanun, 657, none⟩, ⟨⟨.madde, 233, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 124, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 136, 0⟩, none, none⟩⟩]⟩

/-- 775 sayılı Kanun m. 4: metinden çıkarılan 1 atıf. -/
def kh_kanun_775_m4 : KaynakHukum := ⟨⟨⟨.kanun, 775, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 775 sayılı Kanun m. 12: metinden çıkarılan 6 atıf. -/
def kh_kanun_775_m12 : KaynakHukum := ⟨⟨⟨.kanun, 775, none⟩, ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7367, none⟩, none⟩, ⟨⟨.kanun, 1580, none⟩, none⟩, ⟨⟨.kanun, 5116, none⟩, none⟩, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5116, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩

/-- 775 sayılı Kanun m. 34: metinden çıkarılan 3 atıf. -/
def kh_kanun_775_m34 : KaynakHukum := ⟨⟨⟨.kanun, 775, none⟩, ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 27, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩]⟩

/-- 775 sayılı Kanun m. 40: metinden çıkarılan 2 atıf. -/
def kh_kanun_775_m40 : KaynakHukum := ⟨⟨⟨.kanun, 775, none⟩, ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6830, none⟩, none⟩, ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩]⟩

/-- 926 sayılı Kanun ek m. 10: metinden çıkarılan 3 atıf. -/
def kh_kanun_926_ek10 : KaynakHukum := ⟨⟨⟨.kanun, 926, none⟩, ⟨⟨.ek, 10, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 205, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩]⟩

/-- 926 sayılı Kanun ek m. 23: metinden çıkarılan 3 atıf. -/
def kh_kanun_926_ek23 : KaynakHukum := ⟨⟨⟨.kanun, 926, none⟩, ⟨⟨.ek, 23, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 109, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩]⟩

/-- 991 sayılı Kanun ek m. 2: metinden çıkarılan 4 atıf. -/
def kh_kanun_991_ek2 : KaynakHukum := ⟨⟨⟨.kanun, 991, none⟩, ⟨⟨.ek, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 991, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 991, none⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩]⟩

/-- 1053 sayılı Kanun m. 1: metinden çıkarılan 2 atıf. -/
def kh_kanun_1053_m1 : KaynakHukum := ⟨⟨⟨.kanun, 1053, none⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6200, none⟩, none⟩, ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩]⟩

/-- 1117 sayılı Kanun m. 2: metinden çıkarılan 6 atıf. -/
def kh_kanun_1117_m2 : KaynakHukum := ⟨⟨⟨.kanun, 1117, none⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1739, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 1117, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 427, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩]⟩

/-- 1117 sayılı Kanun m. 8: metinden çıkarılan 2 atıf. -/
def kh_kanun_1117_m8 : KaynakHukum := ⟨⟨⟨.kanun, 1117, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5680, none⟩, none⟩, ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩]⟩

/-- 1117 sayılı Kanun ek m. 2: metinden çıkarılan 2 atıf. -/
def kh_kanun_1117_ek2 : KaynakHukum := ⟨⟨⟨.kanun, 1117, none⟩, ⟨⟨.ek, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩]⟩

/-- 1136 sayılı Kanun m. 190: metinden çıkarılan 2 atıf. -/
def kh_kanun_1136_m190 : KaynakHukum := ⟨⟨⟨.kanun, 1136, none⟩, ⟨⟨.madde, 190, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩]⟩

/-- 1164 sayılı Kanun m. 6: metinden çıkarılan 4 atıf. -/
def kh_kanun_1164_m6 : KaynakHukum := ⟨⟨⟨.kanun, 1164, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1050, none⟩, none⟩, ⟨⟨.kanun, 2886, none⟩, none⟩, ⟨⟨.kanun, 832, none⟩, none⟩, ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩]⟩

/-- 1211 sayılı Kanun m. 18: metinden çıkarılan 3 atıf. -/
def kh_kanun_1211_m18 : KaynakHukum := ⟨⟨⟨.kanun, 1211, none⟩, ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 414, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩]⟩

/-- 1211 sayılı Kanun m. 21: metinden çıkarılan 2 atıf. -/
def kh_kanun_1211_m21 : KaynakHukum := ⟨⟨⟨.kanun, 1211, none⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩]⟩

/-- 1219 sayılı Kanun m. 44: metinden çıkarılan 7 atıf. -/
def kh_kanun_1219_m44 : KaynakHukum := ⟨⟨⟨.kanun, 1219, none⟩, ⟨⟨.madde, 44, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩]⟩

/-- 1219 sayılı Kanun m. 55: metinden çıkarılan 4 atıf. -/
def kh_kanun_1219_m55 : KaynakHukum := ⟨⟨⟨.kanun, 1219, none⟩, ⟨⟨.madde, 55, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩]⟩

/-- 1219 sayılı Kanun m. 68: metinden çıkarılan 2 atıf. -/
def kh_kanun_1219_m68 : KaynakHukum := ⟨⟨⟨.kanun, 1219, none⟩, ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩]⟩

/-- 1475 sayılı Kanun m. 14: metinden çıkarılan 11 atıf. -/
def kh_kanun_1475_m14 : KaynakHukum := ⟨⟨⟨.kanun, 1475, none⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 468, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.gecici, 81, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 468, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩]⟩

/-- 1512 sayılı Kanun m. 18: metinden çıkarılan 1 atıf. -/
def kh_kanun_1512_m18 : KaynakHukum := ⟨⟨⟨.kanun, 1512, none⟩, ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1512, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩]⟩

/-- 1581 sayılı Kanun m. 21: metinden çıkarılan 18 atıf. -/
def kh_kanun_1581_m21 : KaynakHukum := ⟨⟨⟨.kanun, 1581, none⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 440, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 1327, none⟩, none⟩, ⟨⟨.kanun, 1163, none⟩, none⟩, ⟨⟨.kanun, 2279, none⟩, none⟩, ⟨⟨.kanun, 7397, none⟩, none⟩, ⟨⟨.kanun, 5015, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 440, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1327, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 94, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 7397, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5015, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 87, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩]⟩

/-- 1593 sayılı Kanun m. 131: metinden çıkarılan 1 atıf. -/
def kh_kanun_1593_m131 : KaynakHukum := ⟨⟨⟨.kanun, 1593, none⟩, ⟨⟨.madde, 131, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 128, 0⟩, none, none⟩⟩]⟩

/-- 1593 sayılı Kanun m. 185: metinden çıkarılan 1 atıf. -/
def kh_kanun_1593_m185 : KaynakHukum := ⟨⟨⟨.kanun, 1593, none⟩, ⟨⟨.madde, 185, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩]⟩

/-- 1593 sayılı Kanun m. 186: metinden çıkarılan 1 atıf. -/
def kh_kanun_1593_m186 : KaynakHukum := ⟨⟨⟨.kanun, 1593, none⟩, ⟨⟨.madde, 186, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩]⟩

/-- 1593 sayılı Kanun m. 194: metinden çıkarılan 1 atıf. -/
def kh_kanun_1593_m194 : KaynakHukum := ⟨⟨⟨.kanun, 1593, none⟩, ⟨⟨.madde, 194, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩]⟩

/-- 1593 sayılı Kanun ek m. 3: metinden çıkarılan 6 atıf. -/
def kh_kanun_1593_ek3 : KaynakHukum := ⟨⟨⟨.kanun, 1593, none⟩, ⟨⟨.ek, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3005, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 402, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩]⟩

/-- 1632 sayılı Kanun m. 92: metinden çıkarılan 14 atıf. -/
def kh_kanun_1632_m92 : KaynakHukum := ⟨⟨⟨.kanun, 1632, none⟩, ⟨⟨.madde, 92, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 82, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 87, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 89, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 116, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 117, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 118, 0⟩, none, none⟩⟩]⟩

/-- 1632 sayılı Kanun m. 146: metinden çıkarılan 3 atıf. -/
def kh_kanun_1632_m146 : KaynakHukum := ⟨⟨⟨.kanun, 1632, none⟩, ⟨⟨.madde, 146, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 455, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 459, 0⟩, none, none⟩⟩]⟩

/-- 1861 sayılı Kanun m. 20: metinden çıkarılan 15 atıf. -/
def kh_kanun_1861_m20 : KaynakHukum := ⟨⟨⟨.kanun, 1861, none⟩, ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1632, none⟩, none⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 87, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 89, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 97, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 150, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 151, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 152, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 153, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 45: metinden çıkarılan 4 atıf. -/
def kh_kanun_2004_m45 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 167, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 50: metinden çıkarılan 2 atıf. -/
def kh_kanun_2004_m50 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 128: metinden çıkarılan 7 atıf. -/
def kh_kanun_2004_m128 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 128, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 97, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 129, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 134: metinden çıkarılan 8 atıf. -/
def kh_kanun_2004_m134 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 134, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6098, none⟩, none⟩, ⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 356, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6098, none⟩, some ⟨⟨.madde, 281, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 130, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 159: metinden çıkarılan 2 atıf. -/
def kh_kanun_2004_m159 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 159, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 259: metinden çıkarılan 2 atıf. -/
def kh_kanun_2004_m259 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 259, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩]⟩

/-- 2004 sayılı Kanun m. 311: metinden çıkarılan 2 atıf. -/
def kh_kanun_2004_m311 : KaynakHukum := ⟨⟨⟨.kanun, 2004, none⟩, ⟨⟨.madde, 311, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩]⟩

/-- 2022 sayılı Kanun geçici m. 2: metinden çıkarılan 4 atıf. -/
def kh_kanun_2022_gec2 : KaynakHukum := ⟨⟨⟨.kanun, 2022, none⟩, ⟨⟨.gecici, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5510, none⟩, none⟩, ⟨⟨.kanun, 3816, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3816, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 2219 sayılı Kanun m. 37: metinden çıkarılan 1 atıf. -/
def kh_kanun_2219_m37 : KaynakHukum := ⟨⟨⟨.kanun, 2219, none⟩, ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2219, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩]⟩

/-- 2330 sayılı Kanun m. 9: metinden çıkarılan 2 atıf. -/
def kh_kanun_2330_m9 : KaynakHukum := ⟨⟨⟨.kanun, 2330, none⟩, ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 644, none⟩, none⟩, ⟨⟨.kanun, 644, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩]⟩

/-- 2559 sayılı Kanun m. 14: metinden çıkarılan 1 atıf. -/
def kh_kanun_2559_m14 : KaynakHukum := ⟨⟨⟨.kanun, 2559, none⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2559, none⟩, some ⟨⟨.madde, 546, 0⟩, none, none⟩⟩]⟩

/-- 2575 sayılı Kanun m. 54: metinden çıkarılan 2 atıf. -/
def kh_kanun_2575_m54 : KaynakHukum := ⟨⟨⟨.kanun, 2575, none⟩, ⟨⟨.madde, 54, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 226, 0⟩, none, none⟩⟩]⟩

/-- 2634 sayılı Kanun m. 8: metinden çıkarılan 10 atıf. -/
def kh_kanun_2634_m8 : KaynakHukum := ⟨⟨⟨.kanun, 2634, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4342, none⟩, none⟩, ⟨⟨.kanun, 6831, none⟩, none⟩, ⟨⟨.kanun, 6830, none⟩, none⟩, ⟨⟨.kanun, 2873, none⟩, none⟩, ⟨⟨.kanun, 2886, none⟩, none⟩, ⟨⟨.kanun, 442, none⟩, none⟩, ⟨⟨.kanun, 2644, none⟩, none⟩, ⟨⟨.kanun, 2942, none⟩, none⟩, ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2942, none⟩, some ⟨⟨.madde, 27, 0⟩, none, none⟩⟩]⟩

/-- 2797 sayılı Kanun m. 14: metinden çıkarılan 4 atıf. -/
def kh_kanun_2797_m14 : KaynakHukum := ⟨⟨⟨.kanun, 2797, none⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 818, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 6098, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 186, 0⟩, none, none⟩⟩]⟩

/-- 2813 sayılı Kanun m. 8: metinden çıkarılan 5 atıf. -/
def kh_kanun_2813_m8 : KaynakHukum := ⟨⟨⟨.kanun, 2813, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩]⟩

/-- 2813 sayılı Kanun geçici m. 8: metinden çıkarılan 2 atıf. -/
def kh_kanun_2813_gec8 : KaynakHukum := ⟨⟨⟨.kanun, 2813, none⟩, ⟨⟨.gecici, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4502, none⟩, none⟩, ⟨⟨.kanun, 4502, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩]⟩

/-- 2820 sayılı Kanun m. 10: metinden çıkarılan 3 atıf. -/
def kh_kanun_2820_m10 : KaynakHukum := ⟨⟨⟨.kanun, 2820, none⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 298, none⟩, none⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 182, 0⟩, none, none⟩⟩]⟩

/-- 2820 sayılı Kanun m. 48: metinden çıkarılan 1 atıf. -/
def kh_kanun_2820_m48 : KaynakHukum := ⟨⟨⟨.kanun, 2820, none⟩, ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩]⟩

/-- 2820 sayılı Kanun m. 51: metinden çıkarılan 1 atıf. -/
def kh_kanun_2820_m51 : KaynakHukum := ⟨⟨⟨.kanun, 2820, none⟩, ⟨⟨.madde, 51, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩]⟩

/-- 2839 sayılı Kanun m. 11: metinden çıkarılan 3 atıf. -/
def kh_kanun_2839_m11 : KaynakHukum := ⟨⟨⟨.kanun, 2839, none⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩]⟩

/-- 2839 sayılı Kanun m. 19: metinden çıkarılan 3 atıf. -/
def kh_kanun_2839_m19 : KaynakHukum := ⟨⟨⟨.kanun, 2839, none⟩, ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1402, none⟩, none⟩, ⟨⟨.kanun, 2839, none⟩, some ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1402, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 2863 sayılı Kanun m. 54: metinden çıkarılan 1 atıf. -/
def kh_kanun_2863_m54 : KaynakHukum := ⟨⟨⟨.kanun, 2863, none⟩, ⟨⟨.madde, 54, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩]⟩

/-- 2911 sayılı Kanun m. 23: metinden çıkarılan 15 atıf. -/
def kh_kanun_2911_m23 : KaynakHukum := ⟨⟨⟨.kanun, 2911, none⟩, ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 2918 sayılı Kanun m. 83: metinden çıkarılan 2 atıf. -/
def kh_kanun_2918_m83 : KaynakHukum := ⟨⟨⟨.kanun, 2918, none⟩, ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩]⟩

/-- 2918 sayılı Kanun m. 125: metinden çıkarılan 2 atıf. -/
def kh_kanun_2918_m125 : KaynakHukum := ⟨⟨⟨.kanun, 2918, none⟩, ⟨⟨.madde, 125, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3984, none⟩, none⟩, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩]⟩

/-- 2925 sayılı Kanun m. 31: metinden çıkarılan 3 atıf. -/
def kh_kanun_2925_m31 : KaynakHukum := ⟨⟨⟨.kanun, 2925, none⟩, ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 2925, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩]⟩

/-- 2935 sayılı Kanun m. 4: metinden çıkarılan 1 atıf. -/
def kh_kanun_2935_m4 : KaynakHukum := ⟨⟨⟨.kanun, 2935, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩]⟩

/-- 2935 sayılı Kanun m. 11: metinden çıkarılan 3 atıf. -/
def kh_kanun_2935_m11 : KaynakHukum := ⟨⟨⟨.kanun, 2935, none⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2935, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2935, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 121, 0⟩, none, none⟩⟩]⟩

/-- 2937 sayılı Kanun m. 31: metinden çıkarılan 2 atıf. -/
def kh_kanun_2937_m31 : KaynakHukum := ⟨⟨⟨.kanun, 2937, none⟩, ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 2942 sayılı Kanun m. 33: metinden çıkarılan 3 atıf. -/
def kh_kanun_2942_m33 : KaynakHukum := ⟨⟨⟨.kanun, 2942, none⟩, ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 765, none⟩, none⟩, ⟨⟨.kanun, 2942, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩]⟩

/-- 2954 sayılı Kanun m. 62: metinden çıkarılan 1 atıf. -/
def kh_kanun_2954_m62 : KaynakHukum := ⟨⟨⟨.kanun, 2954, none⟩, ⟨⟨.madde, 62, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩]⟩

/-- 2954 sayılı Kanun ek m. 1: metinden çıkarılan 2 atıf. -/
def kh_kanun_2954_ek1 : KaynakHukum := ⟨⟨⟨.kanun, 2954, none⟩, ⟨⟨.ek, 1, 0⟩, none, none⟩⟩, [⟨⟨.khk, 3056, none⟩, none⟩, ⟨⟨.khk, 3056, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩]⟩

/-- 3065 sayılı Kanun geçici m. 29: metinden çıkarılan 6 atıf. -/
def kh_kanun_3065_gec29 : KaynakHukum := ⟨⟨⟨.kanun, 3065, none⟩, ⟨⟨.gecici, 29, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3996, none⟩, none⟩, ⟨⟨.kanun, 3359, none⟩, none⟩, ⟨⟨.khk, 652, none⟩, none⟩, ⟨⟨.kanun, 3359, none⟩, some ⟨⟨.ek, 7, 0⟩, none, none⟩⟩, ⟨⟨.khk, 652, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3065, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 3083 sayılı Kanun m. 24: metinden çıkarılan 4 atıf. -/
def kh_kanun_3083_m24 : KaynakHukum := ⟨⟨⟨.kanun, 3083, none⟩, ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 312, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩]⟩

/-- 3160 sayılı Kanun m. 15: metinden çıkarılan 4 atıf. -/
def kh_kanun_3160_m15 : KaynakHukum := ⟨⟨⟨.kanun, 3160, none⟩, ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩]⟩

/-- 3194 sayılı Kanun m. 7: metinden çıkarılan 2 atıf. -/
def kh_kanun_3194_m7 : KaynakHukum := ⟨⟨⟨.kanun, 3194, none⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2613, none⟩, none⟩, ⟨⟨.kanun, 2613, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩

/-- 3225 sayılı Kanun ek m. 1: metinden çıkarılan 3 atıf. -/
def kh_kanun_3225_ek1 : KaynakHukum := ⟨⟨⟨.kanun, 3225, none⟩, ⟨⟨.ek, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 211, none⟩, none⟩, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩]⟩

/-- 3238 sayılı Kanun m. 12: metinden çıkarılan 6 atıf. -/
def kh_kanun_3238_m12 : KaynakHukum := ⟨⟨⟨.kanun, 3238, none⟩, ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1473, none⟩, none⟩, ⟨⟨.kanun, 2634, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, none⟩, ⟨⟨.kanun, 2380, none⟩, none⟩, ⟨⟨.kanun, 2634, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩]⟩

/-- 3269 sayılı Kanun m. 11: metinden çıkarılan 2 atıf. -/
def kh_kanun_3269_m11 : KaynakHukum := ⟨⟨⟨.kanun, 3269, none⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1111, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩]⟩

/-- 3269 sayılı Kanun m. 17: metinden çıkarılan 2 atıf. -/
def kh_kanun_3269_m17 : KaynakHukum := ⟨⟨⟨.kanun, 3269, none⟩, ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 3292 sayılı Kanun m. 3: metinden çıkarılan 4 atıf. -/
def kh_kanun_3292_m3 : KaynakHukum := ⟨⟨⟨.kanun, 3292, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3292, none⟩, some ⟨⟨.madde, 75, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3292, none⟩, some ⟨⟨.madde, 108, 0⟩, none, none⟩⟩]⟩

/-- 3308 sayılı Kanun m. 12: metinden çıkarılan 2 atıf. -/
def kh_kanun_3308_m12 : KaynakHukum := ⟨⟨⟨.kanun, 3308, none⟩, ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1475, none⟩, none⟩, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩]⟩

/-- 3308 sayılı Kanun m. 25: metinden çıkarılan 5 atıf. -/
def kh_kanun_3308_m25 : KaynakHukum := ⟨⟨⟨.kanun, 3308, none⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩]⟩

/-- 3346 sayılı Kanun m. 2: metinden çıkarılan 1 atıf. -/
def kh_kanun_3346_m2 : KaynakHukum := ⟨⟨⟨.kanun, 3346, none⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 162, 0⟩, none, none⟩⟩]⟩

/-- 3466 sayılı Kanun m. 16: metinden çıkarılan 3 atıf. -/
def kh_kanun_3466_m16 : KaynakHukum := ⟨⟨⟨.kanun, 3466, none⟩, ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1632, none⟩, none⟩, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 131, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3466, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩

/-- 3466 sayılı Kanun m. 26: metinden çıkarılan 3 atıf. -/
def kh_kanun_3466_m26 : KaynakHukum := ⟨⟨⟨.kanun, 3466, none⟩, ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 205, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 3480 sayılı Kanun m. 5: metinden çıkarılan 1 atıf. -/
def kh_kanun_3480_m5 : KaynakHukum := ⟨⟨⟨.kanun, 3480, none⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3480, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 3497 sayılı Kanun m. 3: metinden çıkarılan 3 atıf. -/
def kh_kanun_3497_m3 : KaynakHukum := ⟨⟨⟨.kanun, 3497, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2330, none⟩, none⟩, ⟨⟨.kanun, 1918, none⟩, none⟩, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩]⟩

/-- 3568 sayılı Kanun m. 6: metinden çıkarılan 11 atıf. -/
def kh_kanun_3568_m6 : KaynakHukum := ⟨⟨⟨.kanun, 3568, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4059, none⟩, none⟩, ⟨⟨.kanun, 5411, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.khk, 3056, none⟩, none⟩, ⟨⟨.khk, 178, none⟩, none⟩, ⟨⟨.kanun, 3143, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.ek, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3568, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 3628 sayılı Kanun m. 17: metinden çıkarılan 2 atıf. -/
def kh_kanun_3628_m17 : KaynakHukum := ⟨⟨⟨.kanun, 3628, none⟩, ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4389, none⟩, none⟩, ⟨⟨.kanun, 4483, none⟩, none⟩]⟩

/-- 3634 sayılı Kanun m. 48: metinden çıkarılan 1 atıf. -/
def kh_kanun_3634_m48 : KaynakHukum := ⟨⟨⟨.kanun, 3634, none⟩, ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩]⟩

/-- 3634 sayılı Kanun m. 50: metinden çıkarılan 2 atıf. -/
def kh_kanun_3634_m50 : KaynakHukum := ⟨⟨⟨.kanun, 3634, none⟩, ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩]⟩

/-- 3634 sayılı Kanun m. 54: metinden çıkarılan 2 atıf. -/
def kh_kanun_3634_m54 : KaynakHukum := ⟨⟨⟨.kanun, 3634, none⟩, ⟨⟨.madde, 54, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩]⟩

/-- 3671 sayılı Kanun m. 4: metinden çıkarılan 1 atıf. -/
def kh_kanun_3671_m4 : KaynakHukum := ⟨⟨⟨.kanun, 3671, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 3671 sayılı Kanun geçici m. 8: metinden çıkarılan 3 atıf. -/
def kh_kanun_3671_gec8 : KaynakHukum := ⟨⟨⟨.kanun, 3671, none⟩, ⟨⟨.gecici, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩]⟩

/-- 3713 sayılı Kanun m. 4: metinden çıkarılan 60 atıf. -/
def kh_kanun_3713_m4 : KaynakHukum := ⟨⟨⟨.kanun, 3713, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6136, none⟩, none⟩, ⟨⟨.kanun, 6831, none⟩, none⟩, ⟨⟨.kanun, 4926, none⟩, none⟩, ⟨⟨.kanun, 2863, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 3713, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 79, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 81, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 82, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 87, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 106, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 107, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 108, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 109, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 112, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 113, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 114, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 115, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 116, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 117, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 118, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 142, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 148, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 149, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 151, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 152, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 170, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 172, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 173, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 174, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 185, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 188, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 199, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 200, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 202, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 204, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 210, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 213, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 214, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 215, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 223, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 224, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 243, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 244, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 265, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 294, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 300, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 316, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 317, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 318, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 319, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3713, none⟩, some ⟨⟨.madde, 310, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 120, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩]⟩

/-- 3780 sayılı Kanun m. 68: metinden çıkarılan 4 atıf. -/
def kh_kanun_3780_m68 : KaynakHukum := ⟨⟨⟨.kanun, 3780, none⟩, ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3005, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩]⟩

/-- 3867 sayılı Kanun m. 6: metinden çıkarılan 2 atıf. -/
def kh_kanun_3867_m6 : KaynakHukum := ⟨⟨⟨.kanun, 3867, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 529, 0⟩, none, none⟩⟩]⟩

/-- 4046 sayılı Kanun m. 18: metinden çıkarılan 2 atıf. -/
def kh_kanun_4046_m18 : KaynakHukum := ⟨⟨⟨.kanun, 4046, none⟩, ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4721, none⟩, none⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩]⟩

/-- 4046 sayılı Kanun m. 22: metinden çıkarılan 10 atıf. -/
def kh_kanun_4046_m22 : KaynakHukum := ⟨⟨⟨.kanun, 4046, none⟩, ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.khk, 190, none⟩, none⟩, ⟨⟨.khk, 399, none⟩, none⟩, ⟨⟨.kanun, 7201, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.gecici, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 62, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 73, 0⟩, none, none⟩⟩]⟩

/-- 4046 sayılı Kanun m. 37: metinden çıkarılan 5 atıf. -/
def kh_kanun_4046_m37 : KaynakHukum := ⟨⟨⟨.kanun, 4046, none⟩, ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, [⟨⟨.khk, 233, none⟩, none⟩, ⟨⟨.kanun, 815, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 823, 0⟩, none, none⟩⟩]⟩

/-- 4081 sayılı Kanun m. 18: metinden çıkarılan 3 atıf. -/
def kh_kanun_4081_m18 : KaynakHukum := ⟨⟨⟨.kanun, 4081, none⟩, ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩

/-- 4109 sayılı Kanun m. 6: metinden çıkarılan 4 atıf. -/
def kh_kanun_4109_m6 : KaynakHukum := ⟨⟨⟨.kanun, 4109, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1076, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩]⟩

/-- 4250 sayılı Kanun m. 24: metinden çıkarılan 2 atıf. -/
def kh_kanun_4250_m24 : KaynakHukum := ⟨⟨⟨.kanun, 4250, none⟩, ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1918, none⟩, none⟩, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩]⟩

/-- 4250 sayılı Kanun m. 25: metinden çıkarılan 2 atıf. -/
def kh_kanun_4250_m25 : KaynakHukum := ⟨⟨⟨.kanun, 4250, none⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1918, none⟩, none⟩, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩]⟩

/-- 4250 sayılı Kanun m. 37: metinden çıkarılan 2 atıf. -/
def kh_kanun_4250_m37 : KaynakHukum := ⟨⟨⟨.kanun, 4250, none⟩, ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1918, none⟩, none⟩, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩]⟩

/-- 4250 sayılı Kanun m. 38: metinden çıkarılan 10 atıf. -/
def kh_kanun_4250_m38 : KaynakHukum := ⟨⟨⟨.kanun, 4250, none⟩, ⟨⟨.madde, 38, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3437, none⟩, none⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3437, none⟩, some ⟨⟨.madde, 107, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3437, none⟩, some ⟨⟨.madde, 109, 0⟩, none, none⟩⟩]⟩

/-- 4306 sayılı Kanun geçici m. 1: metinden çıkarılan 23 atıf. -/
def kh_kanun_4306_gec1 : KaynakHukum := ⟨⟨⟨.kanun, 4306, none⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3984, none⟩, none⟩, ⟨⟨.kanun, 213, none⟩, none⟩, ⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 488, none⟩, none⟩, ⟨⟨.kanun, 492, none⟩, none⟩, ⟨⟨.kanun, 6802, none⟩, none⟩, ⟨⟨.kanun, 3418, none⟩, none⟩, ⟨⟨.kanun, 4054, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.kanun, 4033, none⟩, none⟩, ⟨⟨.kanun, 1050, none⟩, none⟩, ⟨⟨.kanun, 2886, none⟩, none⟩, ⟨⟨.kanun, 832, none⟩, none⟩, ⟨⟨.khk, 180, none⟩, none⟩, ⟨⟨.kanun, 6802, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3418, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4054, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4033, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, ⟨⟨.khk, 180, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩]⟩

/-- 4308 sayılı Kanun m. 1: metinden çıkarılan 2 atıf. -/
def kh_kanun_4308_m1 : KaynakHukum := ⟨⟨⟨.kanun, 4308, none⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩]⟩

/-- 4325 sayılı Kanun m. 6: metinden çıkarılan 3 atıf. -/
def kh_kanun_4325_m6 : KaynakHukum := ⟨⟨⟨.kanun, 4325, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩]⟩

/-- 4357 sayılı Kanun m. 14: metinden çıkarılan 3 atıf. -/
def kh_kanun_4357_m14 : KaynakHukum := ⟨⟨⟨.kanun, 4357, none⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1683, none⟩, none⟩, ⟨⟨.kanun, 4357, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4357, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩]⟩

/-- 4483 sayılı Kanun m. 2: metinden çıkarılan 6 atıf. -/
def kh_kanun_4483_m2 : KaynakHukum := ⟨⟨⟨.kanun, 4483, none⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 765, none⟩, none⟩, ⟨⟨.kanun, 1412, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 243, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 154, 0⟩, none, none⟩⟩]⟩

/-- 4539 sayılı Kanun m. 3: metinden çıkarılan 5 atıf. -/
def kh_kanun_4539_m3 : KaynakHukum := ⟨⟨⟨.kanun, 4539, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 3454, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 468, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3454, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 4572 sayılı Kanun m. 8: metinden çıkarılan 15 atıf. -/
def kh_kanun_4572_m8 : KaynakHukum := ⟨⟨⟨.kanun, 4572, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2834, none⟩, none⟩, ⟨⟨.khk, 3186, none⟩, none⟩, ⟨⟨.kanun, 1196, none⟩, none⟩, ⟨⟨.kanun, 1163, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 657, none⟩, none⟩, ⟨⟨.kanun, 132, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 55, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.ek, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 132, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩]⟩

/-- 4603 sayılı Kanun m. 1: metinden çıkarılan 15 atıf. -/
def kh_kanun_4603_m1 : KaynakHukum := ⟨⟨⟨.kanun, 4603, none⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4389, none⟩, none⟩, ⟨⟨.khk, 233, none⟩, none⟩, ⟨⟨.khk, 399, none⟩, none⟩, ⟨⟨.kanun, 2886, none⟩, none⟩, ⟨⟨.kanun, 6245, none⟩, none⟩, ⟨⟨.kanun, 237, none⟩, none⟩, ⟨⟨.kanun, 4046, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 2946, none⟩, none⟩, ⟨⟨.kanun, 195, none⟩, none⟩, ⟨⟨.kanun, 631, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 277, 0⟩, none, none⟩⟩]⟩

/-- 4603 sayılı Kanun m. 2: metinden çıkarılan 10 atıf. -/
def kh_kanun_4603_m2 : KaynakHukum := ⟨⟨⟨.kanun, 4603, none⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4059, none⟩, none⟩, ⟨⟨.kanun, 4046, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 4059, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4603, none⟩, some ⟨⟨.ek, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4603, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩]⟩

/-- 4603 sayılı Kanun m. 3: metinden çıkarılan 7 atıf. -/
def kh_kanun_4603_m3 : KaynakHukum := ⟨⟨⟨.kanun, 4603, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.khk, 3572, none⟩, none⟩, ⟨⟨.kanun, 2464, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, ⟨⟨.khk, 3572, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2464, none⟩, some ⟨⟨.madde, 81, 0⟩, none, none⟩⟩]⟩

/-- 4634 sayılı Kanun geçici m. 6: metinden çıkarılan 1 atıf. -/
def kh_kanun_4634_gec6 : KaynakHukum := ⟨⟨⟨.kanun, 4634, none⟩, ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4634, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 4646 sayılı Kanun m. 4: metinden çıkarılan 6 atıf. -/
def kh_kanun_4646_m4 : KaynakHukum := ⟨⟨⟨.kanun, 4646, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6326, none⟩, none⟩, ⟨⟨.kanun, 3194, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 4646, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 275, 0⟩, none, none⟩⟩]⟩

/-- 4678 sayılı Kanun m. 16: metinden çıkarılan 12 atıf. -/
def kh_kanun_4678_m16 : KaynakHukum := ⟨⟨⟨.kanun, 4678, none⟩, ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 211, none⟩, none⟩, ⟨⟨.khk, 375, none⟩, none⟩, ⟨⟨.kanun, 500, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, ⟨⟨.khk, 375, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.gecici, 4, 0⟩, none, none⟩⟩]⟩

/-- 4678 sayılı Kanun m. 18: metinden çıkarılan 9 atıf. -/
def kh_kanun_4678_m18 : KaynakHukum := ⟨⟨⟨.kanun, 4678, none⟩, ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, [⟨⟨.khk, 375, none⟩, none⟩, ⟨⟨.kanun, 500, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 2829, none⟩, none⟩, ⟨⟨.kanun, 926, none⟩, none⟩, ⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 4678, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩]⟩

/-- 4678 sayılı Kanun m. 23: metinden çıkarılan 3 atıf. -/
def kh_kanun_4678_m23 : KaynakHukum := ⟨⟨⟨.kanun, 4678, none⟩, ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1076, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 4688 sayılı Kanun m. 11: metinden çıkarılan 3 atıf. -/
def kh_kanun_4688_m11 : KaynakHukum := ⟨⟨⟨.kanun, 4688, none⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2821, none⟩, none⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 52, 0⟩, none, none⟩⟩]⟩

/-- 4688 sayılı Kanun m. 16: metinden çıkarılan 2 atıf. -/
def kh_kanun_4688_m16 : KaynakHukum := ⟨⟨⟨.kanun, 4688, none⟩, ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2821, none⟩, none⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩]⟩

/-- 4688 sayılı Kanun m. 37: metinden çıkarılan 2 atıf. -/
def kh_kanun_4688_m37 : KaynakHukum := ⟨⟨⟨.kanun, 4688, none⟩, ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2908, none⟩, none⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩]⟩

/-- 4688 sayılı Kanun m. 40: metinden çıkarılan 2 atıf. -/
def kh_kanun_4688_m40 : KaynakHukum := ⟨⟨⟨.kanun, 4688, none⟩, ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2821, none⟩, none⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩]⟩

/-- 4691 sayılı Kanun m. 7: metinden çıkarılan 7 atıf. -/
def kh_kanun_4691_m7 : KaynakHukum := ⟨⟨⟨.kanun, 4691, none⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4875, none⟩, none⟩, ⟨⟨.kanun, 4817, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 2547, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2547, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2547, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩]⟩

/-- 4706 sayılı Kanun m. 7: metinden çıkarılan 6 atıf. -/
def kh_kanun_4706_m7 : KaynakHukum := ⟨⟨⟨.kanun, 4706, none⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2886, none⟩, none⟩, ⟨⟨.kanun, 4734, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 4734 sayılı Kanun m. 22: metinden çıkarılan 8 atıf. -/
def kh_kanun_4734_m22 : KaynakHukum := ⟨⟨⟨.kanun, 4734, none⟩, ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4353, none⟩, none⟩, ⟨⟨.kanun, 4904, none⟩, none⟩, ⟨⟨.kanun, 4447, none⟩, none⟩, ⟨⟨.kanun, 4353, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4353, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4904, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4734, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩]⟩

/-- 4760 sayılı Kanun m. 17: metinden çıkarılan 3 atıf. -/
def kh_kanun_4760_m17 : KaynakHukum := ⟨⟨⟨.kanun, 4760, none⟩, ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3238, none⟩, none⟩, ⟨⟨.kanun, 4733, none⟩, none⟩, ⟨⟨.kanun, 4733, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩]⟩

/-- 4857 sayılı Kanun m. 4: metinden çıkarılan 2 atıf. -/
def kh_kanun_4857_m4 : KaynakHukum := ⟨⟨⟨.kanun, 4857, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 507, none⟩, none⟩, ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 4857 sayılı Kanun m. 5: metinden çıkarılan 3 atıf. -/
def kh_kanun_4857_m5 : KaynakHukum := ⟨⟨⟨.kanun, 4857, none⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2821, none⟩, none⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩]⟩

/-- 4857 sayılı Kanun m. 55: metinden çıkarılan 6 atıf. -/
def kh_kanun_4857_m55 : KaynakHukum := ⟨⟨⟨.kanun, 4857, none⟩, ⟨⟨.madde, 55, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3153, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩]⟩

/-- 4857 sayılı Kanun m. 92: metinden çıkarılan 4 atıf. -/
def kh_kanun_4857_m92 : KaynakHukum := ⟨⟨⟨.kanun, 4857, none⟩, ⟨⟨.madde, 92, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5521, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 93, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5521, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 4912 sayılı Kanun m. 7: metinden çıkarılan 2 atıf. -/
def kh_kanun_4912_m7 : KaynakHukum := ⟨⟨⟨.kanun, 4912, none⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1412, none⟩, none⟩, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 112, 0⟩, none, none⟩⟩]⟩

/-- 4959 sayılı Kanun m. 6: metinden çıkarılan 2 atıf. -/
def kh_kanun_4959_m6 : KaynakHukum := ⟨⟨⟨.kanun, 4959, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4422, none⟩, none⟩, ⟨⟨.kanun, 4422, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩

/-- 5015 sayılı Kanun m. 11: metinden çıkarılan 3 atıf. -/
def kh_kanun_5015_m11 : KaynakHukum := ⟨⟨⟨.kanun, 5015, none⟩, ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2942, none⟩, none⟩, ⟨⟨.kanun, 406, none⟩, none⟩, ⟨⟨.kanun, 406, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩]⟩

/-- 5084 sayılı Kanun m. 4: metinden çıkarılan 5 atıf. -/
def kh_kanun_5084_m4 : KaynakHukum := ⟨⟨⟨.kanun, 5084, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 5084, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5084, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩]⟩

/-- 5147 sayılı Kanun m. 19: metinden çıkarılan 5 atıf. -/
def kh_kanun_5147_m19 : KaynakHukum := ⟨⟨⟨.kanun, 5147, none⟩, ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5590, none⟩, none⟩, ⟨⟨.kanun, 507, none⟩, none⟩, ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5147, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩]⟩

/-- 5174 sayılı Kanun m. 12: metinden çıkarılan 5 atıf. -/
def kh_kanun_5174_m12 : KaynakHukum := ⟨⟨⟨.kanun, 5174, none⟩, ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 507, none⟩, none⟩, ⟨⟨.kanun, 3308, none⟩, none⟩, ⟨⟨.kanun, 3218, none⟩, none⟩, ⟨⟨.kanun, 5174, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 125, 0⟩, none, none⟩⟩]⟩

/-- 5176 sayılı Kanun m. 2: metinden çıkarılan 4 atıf. -/
def kh_kanun_5176_m2 : KaynakHukum := ⟨⟨⟨.kanun, 5176, none⟩, ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 6245, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩]⟩

/-- 5187 sayılı Kanun m. 21: metinden çıkarılan 12 atıf. -/
def kh_kanun_5187_m21 : KaynakHukum := ⟨⟨⟨.kanun, 5187, none⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4721, none⟩, none⟩, ⟨⟨.kanun, 765, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 414, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 415, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 416, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 421, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 423, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 429, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 430, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 435, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 436, 0⟩, none, none⟩⟩]⟩

/-- 5187 sayılı Kanun m. 25: metinden çıkarılan 11 atıf. -/
def kh_kanun_5187_m25 : KaynakHukum := ⟨⟨⟨.kanun, 5187, none⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5816, none⟩, none⟩, ⟨⟨.kanun, 765, none⟩, none⟩, ⟨⟨.kanun, 3713, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 174, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 146, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 153, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 155, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 311, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5187, none⟩, some ⟨⟨.madde, 312, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3713, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩

/-- 5225 sayılı Kanun m. 5: metinden çıkarılan 5 atıf. -/
def kh_kanun_5225_m5 : KaynakHukum := ⟨⟨⟨.kanun, 5225, none⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5018, none⟩, none⟩, ⟨⟨.kanun, 2886, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩]⟩

/-- 5271 sayılı Kanun m. 100: metinden çıkarılan 15 atıf. -/
def kh_kanun_5271_m100 : KaynakHukum := ⟨⟨⟨.kanun, 5271, none⟩, ⟨⟨.madde, 100, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, none⟩, ⟨⟨.kanun, 4389, none⟩, none⟩, ⟨⟨.kanun, 4926, none⟩, none⟩, ⟨⟨.kanun, 2863, none⟩, none⟩, ⟨⟨.kanun, 6831, none⟩, none⟩, ⟨⟨.kanun, 2911, none⟩, none⟩, ⟨⟨.kanun, 3713, none⟩, none⟩, ⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3713, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩

/-- 5271 sayılı Kanun m. 128: metinden çıkarılan 8 atıf. -/
def kh_kanun_5271_m128 : KaynakHukum := ⟨⟨⟨.kanun, 5271, none⟩, ⟨⟨.madde, 128, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 289, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 133, 0⟩, none, none⟩⟩]⟩

/-- 5271 sayılı Kanun m. 133: metinden çıkarılan 11 atıf. -/
def kh_kanun_5271_m133 : KaynakHukum := ⟨⟨⟨.kanun, 5271, none⟩, ⟨⟨.madde, 133, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4721, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 142, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 144, 0⟩, none, none⟩⟩]⟩

/-- 5271 sayılı Kanun m. 135: metinden çıkarılan 6 atıf. -/
def kh_kanun_5271_m135 : KaynakHukum := ⟨⟨⟨.kanun, 5271, none⟩, ⟨⟨.madde, 135, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩]⟩

/-- 5271 sayılı Kanun m. 248: metinden çıkarılan 7 atıf. -/
def kh_kanun_5271_m248 : KaynakHukum := ⟨⟨⟨.kanun, 5271, none⟩, ⟨⟨.madde, 248, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, none⟩, ⟨⟨.kanun, 6136, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5607, none⟩, some ⟨⟨.madde, 74, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5271, none⟩, some ⟨⟨.madde, 246, 0⟩, none, none⟩⟩]⟩

/-- 5271 sayılı Kanun m. 331: metinden çıkarılan 1 atıf. -/
def kh_kanun_5271_m331 : KaynakHukum := ⟨⟨⟨.kanun, 5271, none⟩, ⟨⟨.madde, 331, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3005, none⟩, none⟩]⟩

/-- 5275 sayılı Kanun m. 117: metinden çıkarılan 2 atıf. -/
def kh_kanun_5275_m117 : KaynakHukum := ⟨⟨⟨.kanun, 5275, none⟩, ⟨⟨.madde, 117, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1111, none⟩, none⟩, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩]⟩

/-- 5312 sayılı Kanun m. 19: metinden çıkarılan 3 atıf. -/
def kh_kanun_5312_m19 : KaynakHukum := ⟨⟨⟨.kanun, 5312, none⟩, ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3056, none⟩, none⟩, ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 11, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 5312, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩]⟩

/-- 5362 sayılı Kanun m. 63: metinden çıkarılan 3 atıf. -/
def kh_kanun_5362_m63 : KaynakHukum := ⟨⟨⟨.kanun, 5362, none⟩, ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1463, 0⟩, none, none⟩⟩]⟩

/-- 5363 sayılı Kanun m. 3: metinden çıkarılan 4 atıf. -/
def kh_kanun_5363_m3 : KaynakHukum := ⟨⟨⟨.kanun, 5363, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7397, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1319, 0⟩, none, none⟩⟩]⟩

/-- 5395 sayılı Kanun m. 41/G: metinden çıkarılan 2 atıf. -/
def kh_kanun_5395_m41h8 : KaynakHukum := ⟨⟨⟨.kanun, 5395, none⟩, ⟨⟨.madde, 41, 8⟩, none, none⟩⟩, [⟨⟨.kanun, 5651, none⟩, none⟩, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩

/-- 5411 sayılı Kanun m. 78: metinden çıkarılan 40 atıf. -/
def kh_kanun_5411_m78 : KaynakHukum := ⟨⟨⟨.kanun, 5411, none⟩, ⟨⟨.madde, 78, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 18, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 41, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 44, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 93, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 95, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩]⟩

/-- 5411 sayılı Kanun m. 102: metinden çıkarılan 3 atıf. -/
def kh_kanun_5411_m102 : KaynakHukum := ⟨⟨⟨.kanun, 5411, none⟩, ⟨⟨.madde, 102, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 2829, none⟩, none⟩, ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 5411 sayılı Kanun m. 125: metinden çıkarılan 3 atıf. -/
def kh_kanun_5411_m125 : KaynakHukum := ⟨⟨⟨.kanun, 5411, none⟩, ⟨⟨.madde, 125, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 2829, none⟩, none⟩, ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 5411 sayılı Kanun m. 127: metinden çıkarılan 12 atıf. -/
def kh_kanun_5411_m127 : KaynakHukum := ⟨⟨⟨.kanun, 5411, none⟩, ⟨⟨.madde, 127, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3182, none⟩, none⟩, ⟨⟨.kanun, 4389, none⟩, none⟩, ⟨⟨.kanun, 2004, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 3182, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3182, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 134, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 345, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩]⟩

/-- 5411 sayılı Kanun m. 134: metinden çıkarılan 12 atıf. -/
def kh_kanun_5411_m134 : KaynakHukum := ⟨⟨⟨.kanun, 5411, none⟩, ⟨⟨.madde, 134, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 3984, none⟩, none⟩, ⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 4389, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 324, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6183, none⟩, some ⟨⟨.madde, 206, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 105, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6183, none⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩]⟩

/-- 5434 sayılı Kanun m. 60: metinden çıkarılan 2 atıf. -/
def kh_kanun_5434_m60 : KaynakHukum := ⟨⟨⟨.kanun, 5434, none⟩, ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 56, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 55, 0⟩, none, none⟩⟩]⟩

/-- 5434 sayılı Kanun ek m. 31: metinden çıkarılan 6 atıf. -/
def kh_kanun_5434_ek31 : KaynakHukum := ⟨⟨⟨.kanun, 5434, none⟩, ⟨⟨.ek, 31, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5434, none⟩, none⟩, ⟨⟨.kanun, 1, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, none⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 102, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.gecici, 20, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩]⟩

/-- 5449 sayılı Kanun m. 25: metinden çıkarılan 5 atıf. -/
def kh_kanun_5449_m25 : KaynakHukum := ⟨⟨⟨.kanun, 5449, none⟩, ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩]⟩

/-- 5454 sayılı Kanun m. 4: metinden çıkarılan 10 atıf. -/
def kh_kanun_5454_m4 : KaynakHukum := ⟨⟨⟨.kanun, 5454, none⟩, ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4857, none⟩, none⟩, ⟨⟨.kanun, 4447, none⟩, none⟩, ⟨⟨.kanun, 4904, none⟩, none⟩, ⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 1479, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 101, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4904, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩]⟩

/-- 5458 sayılı Kanun m. 1: metinden çıkarılan 10 atıf. -/
def kh_kanun_5458_m1 : KaynakHukum := ⟨⟨⟨.kanun, 5458, none⟩, ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 506, none⟩, none⟩, ⟨⟨.kanun, 5272, none⟩, none⟩, ⟨⟨.kanun, 5393, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 3568, none⟩, none⟩, ⟨⟨.kanun, 5272, none⟩, some ⟨⟨.gecici, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5393, none⟩, some ⟨⟨.gecici, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5458, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 5458 sayılı Kanun m. 3: metinden çıkarılan 7 atıf. -/
def kh_kanun_5458_m3 : KaynakHukum := ⟨⟨⟨.kanun, 5458, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 4958, none⟩, none⟩, ⟨⟨.kanun, 1479, none⟩, none⟩, ⟨⟨.kanun, 5458, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6183, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4958, none⟩, some ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.gecici, 19, 0⟩, none, none⟩⟩]⟩

/-- 5464 sayılı Kanun m. 26: metinden çıkarılan 2 atıf. -/
def kh_kanun_5464_m26 : KaynakHukum := ⟨⟨⟨.kanun, 5464, none⟩, ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩]⟩

/-- 5464 sayılı Kanun m. 44: metinden çıkarılan 4 atıf. -/
def kh_kanun_5464_m44 : KaynakHukum := ⟨⟨⟨.kanun, 5464, none⟩, ⟨⟨.madde, 44, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩]⟩

/-- 5510 sayılı Kanun m. 3: metinden çıkarılan 15 atıf. -/
def kh_kanun_5510_m3 : KaynakHukum := ⟨⟨⟨.kanun, 5510, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3308, none⟩, none⟩, ⟨⟨.kanun, 818, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, none⟩, ⟨⟨.kanun, 5018, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6098, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 818, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5018, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩]⟩

/-- 5510 sayılı Kanun ek m. 1: metinden çıkarılan 12 atıf. -/
def kh_kanun_5510_ek1 : KaynakHukum := ⟨⟨⟨.kanun, 5510, none⟩, ⟨⟨.ek, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5953, none⟩, none⟩, ⟨⟨.kanun, 2821, none⟩, none⟩, ⟨⟨.kanun, 4447, none⟩, none⟩, ⟨⟨.kanun, 4857, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5953, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 62, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4447, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.gecici, 20, 0⟩, none, none⟩⟩]⟩

/-- 5520 sayılı Kanun m. 12: metinden çıkarılan 4 atıf. -/
def kh_kanun_5520_m12 : KaynakHukum := ⟨⟨⟨.kanun, 5520, none⟩, ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5411, none⟩, none⟩, ⟨⟨.kanun, 3226, none⟩, none⟩, ⟨⟨.khk, 90, none⟩, none⟩, ⟨⟨.kanun, 213, none⟩, none⟩]⟩

/-- 5543 sayılı Kanun m. 14: metinden çıkarılan 4 atıf. -/
def kh_kanun_5543_m14 : KaynakHukum := ⟨⟨⟨.kanun, 5543, none⟩, ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩]⟩

/-- 5543 sayılı Kanun m. 15: metinden çıkarılan 3 atıf. -/
def kh_kanun_5543_m15 : KaynakHukum := ⟨⟨⟨.kanun, 5543, none⟩, ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩]⟩

/-- 5543 sayılı Kanun m. 33: metinden çıkarılan 2 atıf. -/
def kh_kanun_5543_m33 : KaynakHukum := ⟨⟨⟨.kanun, 5543, none⟩, ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩]⟩

/-- 5543 sayılı Kanun m. 46: metinden çıkarılan 4 atıf. -/
def kh_kanun_5543_m46 : KaynakHukum := ⟨⟨⟨.kanun, 5543, none⟩, ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩]⟩

/-- 5549 sayılı Kanun m. 27: metinden çıkarılan 10 atıf. -/
def kh_kanun_5549_m27 : KaynakHukum := ⟨⟨⟨.kanun, 5549, none⟩, ⟨⟨.madde, 27, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩]⟩

/-- 5627 sayılı Kanun m. 6: metinden çıkarılan 2 atıf. -/
def kh_kanun_5627_m6 : KaynakHukum := ⟨⟨⟨.kanun, 5627, none⟩, ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3984, none⟩, none⟩, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩]⟩

/-- 5627 sayılı Kanun m. 10: metinden çıkarılan 10 atıf. -/
def kh_kanun_5627_m10 : KaynakHukum := ⟨⟨⟨.kanun, 5627, none⟩, ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3984, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 5627, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5627, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5627, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5627, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5627, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩]⟩

/-- 5651 sayılı Kanun m. 5: metinden çıkarılan 2 atıf. -/
def kh_kanun_5651_m5 : KaynakHukum := ⟨⟨⟨.kanun, 5651, none⟩, ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩

/-- 5651 sayılı Kanun ek m. 1: metinden çıkarılan 3 atıf. -/
def kh_kanun_5651_ek1 : KaynakHukum := ⟨⟨⟨.kanun, 5651, none⟩, ⟨⟨.ek, 1, 0⟩, none, none⟩⟩, [⟨⟨.khk, 217, none⟩, none⟩, ⟨⟨.kanun, 5651, none⟩, none⟩, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩]⟩

/-- 5651 sayılı Kanun ek m. 4: metinden çıkarılan 5 atıf. -/
def kh_kanun_5651_ek4 : KaynakHukum := ⟨⟨⟨.kanun, 5651, none⟩, ⟨⟨.ek, 4, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5271, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 8, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩

/-- 5653 sayılı Kanun m. 3: metinden çıkarılan 2 atıf. -/
def kh_kanun_5653_m3 : KaynakHukum := ⟨⟨⟨.kanun, 5653, none⟩, ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, [⟨⟨.khk, 227, none⟩, none⟩, ⟨⟨.khk, 227, none⟩, some ⟨⟨.ek, 3, 0⟩, none, none⟩⟩]⟩

/-- 5682 sayılı Kanun m. 21: metinden çıkarılan 5 atıf. -/
def kh_kanun_5682_m21 : KaynakHukum := ⟨⟨⟨.kanun, 5682, none⟩, ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩]⟩

/-- 5684 sayılı Kanun m. 22: metinden çıkarılan 4 atıf. -/
def kh_kanun_5684_m22 : KaynakHukum := ⟨⟨⟨.kanun, 5684, none⟩, ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 5580, none⟩, none⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5684, none⟩, some ⟨⟨.madde, 99, 0⟩, none, none⟩⟩]⟩

/-- 5684 sayılı Kanun m. 23: metinden çıkarılan 3 atıf. -/
def kh_kanun_5684_m23 : KaynakHukum := ⟨⟨⟨.kanun, 5684, none⟩, ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 4, 1⟩, none, none⟩⟩]⟩

/-- 5710 sayılı Kanun m. 9: metinden çıkarılan 2 atıf. -/
def kh_kanun_5710_m9 : KaynakHukum := ⟨⟨⟨.kanun, 5710, none⟩, ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4628, none⟩, none⟩, ⟨⟨.kanun, 4628, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩]⟩

/-- 5774 sayılı Kanun m. 8: metinden çıkarılan 5 atıf. -/
def kh_kanun_5774_m8 : KaynakHukum := ⟨⟨⟨.kanun, 5774, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5682, none⟩, none⟩, ⟨⟨.kanun, 1005, none⟩, none⟩, ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 14, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.ek, 1, 0⟩, none, none⟩⟩]⟩

/-- 5809 sayılı Kanun m. 60: metinden çıkarılan 10 atıf. -/
def kh_kanun_5809_m60 : KaynakHukum := ⟨⟨⟨.kanun, 5809, none⟩, ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4703, none⟩, none⟩, ⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 5809, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5809, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5809, none⟩, some ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5809, none⟩, some ⟨⟨.madde, 57, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6183, none⟩, some ⟨⟨.madde, 51, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5809, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩]⟩

/-- 5846 sayılı Kanun m. 7: metinden çıkarılan 2 atıf. -/
def kh_kanun_5846_m7 : KaynakHukum := ⟨⟨⟨.kanun, 5846, none⟩, ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5680, none⟩, none⟩, ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 5846 sayılı Kanun m. 36: metinden çıkarılan 1 atıf. -/
def kh_kanun_5846_m36 : KaynakHukum := ⟨⟨⟨.kanun, 5846, none⟩, ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩]⟩

/-- 5846 sayılı Kanun m. 42: metinden çıkarılan 19 atıf. -/
def kh_kanun_5846_m42 : KaynakHukum := ⟨⟨⟨.kanun, 5846, none⟩, ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2908, none⟩, none⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 52, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 44, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩]⟩

/-- 5846 sayılı Kanun m. 67: metinden çıkarılan 8 atıf. -/
def kh_kanun_5846_m67 : KaynakHukum := ⟨⟨⟨.kanun, 5846, none⟩, ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩]⟩

/-- 5846 sayılı Kanun m. 83: metinden çıkarılan 1 atıf. -/
def kh_kanun_5846_m83 : KaynakHukum := ⟨⟨⟨.kanun, 5846, none⟩, ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩]⟩

/-- 5941 sayılı Kanun m. 8: metinden çıkarılan 4 atıf. -/
def kh_kanun_5941_m8 : KaynakHukum := ⟨⟨⟨.kanun, 5941, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6762, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 710, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5941, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩]⟩

/-- 5996 sayılı Kanun m. 37: metinden çıkarılan 5 atıf. -/
def kh_kanun_5996_m37 : KaynakHukum := ⟨⟨⟨.kanun, 5996, none⟩, ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.kanun, 5996, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5996, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩]⟩

/-- 5996 sayılı Kanun m. 39: metinden çıkarılan 4 atıf. -/
def kh_kanun_5996_m39 : KaynakHukum := ⟨⟨⟨.kanun, 5996, none⟩, ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5607, none⟩, none⟩, ⟨⟨.kanun, 4077, none⟩, none⟩, ⟨⟨.kanun, 5996, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩]⟩

/-- 6023 sayılı Kanun m. 42: metinden çıkarılan 1 atıf. -/
def kh_kanun_6023_m42 : KaynakHukum := ⟨⟨⟨.kanun, 6023, none⟩, ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6023, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩]⟩

/-- 6085 sayılı Kanun geçici m. 1: metinden çıkarılan 1 atıf. -/
def kh_kanun_6085_gec1 : KaynakHukum := ⟨⟨⟨.kanun, 6085, none⟩, ⟨⟨.gecici, 1, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6085, none⟩, some ⟨⟨.madde, 79, 0⟩, none, none⟩⟩]⟩

/-- 6102 sayılı Kanun m. 332: metinden çıkarılan 3 atıf. -/
def kh_kanun_6102_m332 : KaynakHukum := ⟨⟨⟨.kanun, 6102, none⟩, ⟨⟨.madde, 332, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 2499, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩]⟩

/-- 6102 sayılı Kanun m. 1339: metinden çıkarılan 4 atıf. -/
def kh_kanun_6102_m1339 : KaynakHukum := ⟨⟨⟨.kanun, 6102, none⟩, ⟨⟨.madde, 1339, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩]⟩

/-- 6112 sayılı Kanun m. 30: metinden çıkarılan 2 atıf. -/
def kh_kanun_6112_m30 : KaynakHukum := ⟨⟨⟨.kanun, 6112, none⟩, ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 298, none⟩, none⟩, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 149, 1⟩, none, none⟩⟩]⟩

/-- 6136 sayılı Kanun m. 16: metinden çıkarılan 1 atıf. -/
def kh_kanun_6136_m16 : KaynakHukum := ⟨⟨⟨.kanun, 6136, none⟩, ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1918, none⟩, none⟩]⟩

/-- 6235 sayılı Kanun m. 27: metinden çıkarılan 1 atıf. -/
def kh_kanun_6235_m27 : KaynakHukum := ⟨⟨⟨.kanun, 6235, none⟩, ⟨⟨.madde, 27, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6235, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩]⟩

/-- 6245 sayılı Kanun m. 50: metinden çıkarılan 3 atıf. -/
def kh_kanun_6245_m50 : KaynakHukum := ⟨⟨⟨.kanun, 6245, none⟩, ⟨⟨.madde, 50, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1738, none⟩, none⟩, ⟨⟨.kanun, 1738, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6245, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 6245 sayılı Kanun m. 52: metinden çıkarılan 5 atıf. -/
def kh_kanun_6245_m52 : KaynakHukum := ⟨⟨⟨.kanun, 6245, none⟩, ⟨⟨.madde, 52, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 7201, none⟩, none⟩, ⟨⟨.kanun, 198, none⟩, none⟩, ⟨⟨.kanun, 492, none⟩, none⟩, ⟨⟨.kanun, 492, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 492, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩]⟩

/-- 6331 sayılı Kanun m. 9: metinden çıkarılan 2 atıf. -/
def kh_kanun_6331_m9 : KaynakHukum := ⟨⟨⟨.kanun, 6331, none⟩, ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5510, none⟩, none⟩, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩]⟩

/-- 6343 sayılı Kanun m. 67: metinden çıkarılan 8 atıf. -/
def kh_kanun_6343_m67 : KaynakHukum := ⟨⟨⟨.kanun, 6343, none⟩, ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩]⟩

/-- 6362 sayılı Kanun m. 30: metinden çıkarılan 2 atıf. -/
def kh_kanun_6362_m30 : KaynakHukum := ⟨⟨⟨.kanun, 6362, none⟩, ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩]⟩

/-- 6362 sayılı Kanun m. 86: metinden çıkarılan 11 atıf. -/
def kh_kanun_6362_m86 : KaynakHukum := ⟨⟨⟨.kanun, 6362, none⟩, ⟨⟨.madde, 86, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6102, none⟩, none⟩, ⟨⟨.kanun, 2004, none⟩, none⟩, ⟨⟨.kanun, 6183, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, some ⟨⟨.madde, 82, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6362, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6362, none⟩, some ⟨⟨.madde, 133, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 345, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 278, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 279, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2004, none⟩, some ⟨⟨.madde, 280, 0⟩, none, none⟩⟩]⟩

/-- 6458 sayılı Kanun m. 27: metinden çıkarılan 3 atıf. -/
def kh_kanun_6458_m27 : KaynakHukum := ⟨⟨⟨.kanun, 6458, none⟩, ⟨⟨.madde, 27, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4817, none⟩, none⟩, ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6458, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩]⟩

/-- 6458 sayılı Kanun m. 60: metinden çıkarılan 2 atıf. -/
def kh_kanun_6458_m60 : KaynakHukum := ⟨⟨⟨.kanun, 6458, none⟩, ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4817, none⟩, none⟩, ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩]⟩

/-- 6802 sayılı Kanun m. 28: metinden çıkarılan 2 atıf. -/
def kh_kanun_6802_m28 : KaynakHukum := ⟨⟨⟨.kanun, 6802, none⟩, ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 3226, none⟩, none⟩, ⟨⟨.khk, 90, none⟩, none⟩]⟩

/-- 6802 sayılı Kanun m. 29: metinden çıkarılan 16 atıf. -/
def kh_kanun_6802_m29 : KaynakHukum := ⟨⟨⟨.kanun, 6802, none⟩, ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 4749, none⟩, none⟩, ⟨⟨.kanun, 5842, none⟩, none⟩, ⟨⟨.kanun, 6266, none⟩, none⟩, ⟨⟨.kanun, 6362, none⟩, none⟩, ⟨⟨.kanun, 5422, none⟩, none⟩, ⟨⟨.kanun, 6948, none⟩, none⟩, ⟨⟨.kanun, 4749, none⟩, some ⟨⟨.madde, 7, 1⟩, none, none⟩⟩, ⟨⟨.kanun, 5842, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5842, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5842, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5842, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5842, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6802, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6802, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6362, none⟩, some ⟨⟨.madde, 57, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩]⟩

/-- 6831 sayılı Kanun m. 69: metinden çıkarılan 1 atıf. -/
def kh_kanun_6831_m69 : KaynakHukum := ⟨⟨⟨.kanun, 6831, none⟩, ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩]⟩

/-- 6831 sayılı Kanun m. 106: metinden çıkarılan 4 atıf. -/
def kh_kanun_6831_m106 : KaynakHukum := ⟨⟨⟨.kanun, 6831, none⟩, ⟨⟨.madde, 106, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5237, none⟩, none⟩, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 257, 0⟩, none, none⟩⟩]⟩

/-- 7201 sayılı Kanun m. 34: metinden çıkarılan 3 atıf. -/
def kh_kanun_7201_m34 : KaynakHukum := ⟨⟨⟨.kanun, 7201, none⟩, ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 1086, none⟩, none⟩, ⟨⟨.kanun, 7201, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩]⟩

/-- 7462 sayılı Kanun m. 8: metinden çıkarılan 4 atıf. -/
def kh_kanun_7462_m8 : KaynakHukum := ⟨⟨⟨.kanun, 7462, none⟩, ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, [⟨⟨.kanun, 5422, none⟩, none⟩, ⟨⟨.kanun, 5421, none⟩, none⟩, ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 5421, none⟩, some ⟨⟨.madde, 82, 0⟩, none, none⟩⟩]⟩

end Mevzuat.Hukuk.Veri
