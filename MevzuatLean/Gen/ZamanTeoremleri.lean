import MevzuatLean.Zaman
set_option maxRecDepth 200000
namespace Mevzuat.ZamanBulgular
open Mevzuat Mevzuat.Zaman

/-- 1086 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_1086 : KanunT := ⟨20111001, []⟩

/-- 1412 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_1412 : KanunT := ⟨20050601, []⟩

/-- 1918 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_1918 : KanunT := ⟨20030719, []⟩

/-- 2253 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_2253 : KanunT := ⟨20050715, []⟩

/-- 2820 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_2820 : KanunT := ⟨0, [⟨3800, 19951028⟩]⟩

/-- 2863 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_2863 : KanunT := ⟨0, [⟨5300, 20180709⟩]⟩

/-- 2911 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_2911 : KanunT := ⟨0, [⟨2100, 20020409⟩]⟩

/-- 3005 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_3005 : KanunT := ⟨20050601, []⟩

/-- 4389 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_4389 : KanunT := ⟨20051101, []⟩

/-- 4857 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_4857 : KanunT := ⟨0, [⟨6500, 20080526⟩]⟩

/-- 4926 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_4926 : KanunT := ⟨20070331, []⟩

/-- 5411 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_5411 : KanunT := ⟨0, [⟨7200, 20121230⟩]⟩

/-- 5549 sayılı Kanun (zamanlı): 2 madde mülga tarihiyle. -/
def z_5549 : KanunT := ⟨0, [⟨1900, 20180709⟩, ⟨2000, 20180709⟩]⟩

/-- 5651 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_5651 : KanunT := ⟨0, [⟨900, 20241010⟩]⟩

/-- 5680 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_5680 : KanunT := ⟨20040626, []⟩

/-- 5846 sayılı Kanun (zamanlı): 1 madde mülga tarihiyle. -/
def z_5846 : KanunT := ⟨0, [⟨3900, 20010303⟩]⟩

/-- 6102 sayılı Kanun (zamanlı): 2 madde mülga tarihiyle. -/
def z_6102 : KanunT := ⟨0, [⟨34100, 20120701⟩, ⟨42800, 20180310⟩]⟩

/-- 657 sayılı Kanun (zamanlı): 2 madde mülga tarihiyle. -/
def z_657 : KanunT := ⟨0, [⟨12300, 20110225⟩, ⟨13600, 20110225⟩]⟩

/-- 6831 sayılı Kanun (zamanlı): 2 madde mülga tarihiyle. -/
def z_6831 : KanunT := ⟨0, [⟨7100, 20230405⟩, ⟨7300, 20180428⟩]⟩

/-- 765 sayılı Kanun (zamanlı): bütünüyle mülga. -/
def z_765 : KanunT := ⟨20050601, []⟩

-- Bulgu 4 (kanun 3005, madde bütün): mülga tarihi 20050601.
/-- Bulgu 4: bugün (10/12/2026) atıf kopuk -/
theorem z04_3005_k_bugun : sonucAl z_3005 ⟨1, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 4: mülga gününde (20050601) atıf kopuk -/
theorem z04_3005_k_ilkgun : sonucAl z_3005 ⟨1, 0, 20050601⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 4: bir gün önce (20050531) atıf sağlam -/
theorem z04_3005_k_oncesi : sonucAl z_3005 ⟨1, 0, 20050531⟩ = .tamam := by decide +kernel

/-- Bulgu 4: 20050601 gününden beri kopuk -/
theorem z04_3005_k_beri : kopukGunu z_3005 ⟨1, 0, 20261210⟩ = 20050601 := by decide +kernel

-- Bulgu 5 (kanun 4389, madde bütün): mülga tarihi 20051101.
/-- Bulgu 5: bugün (10/12/2026) atıf kopuk -/
theorem z05_4389_k_bugun : sonucAl z_4389 ⟨2, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 5: mülga gününde (20051101) atıf kopuk -/
theorem z05_4389_k_ilkgun : sonucAl z_4389 ⟨2, 0, 20051101⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 5: bir gün önce (20051031) atıf sağlam -/
theorem z05_4389_k_oncesi : sonucAl z_4389 ⟨2, 0, 20051031⟩ = .tamam := by decide +kernel

/-- Bulgu 5: 20051101 gününden beri kopuk -/
theorem z05_4389_k_beri : kopukGunu z_4389 ⟨2, 0, 20261210⟩ = 20051101 := by decide +kernel

-- Bulgu 6 (kanun 4926, madde bütün): mülga tarihi 20070331.
/-- Bulgu 6: bugün (10/12/2026) atıf kopuk -/
theorem z06_4926_k_bugun : sonucAl z_4926 ⟨3, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 6: mülga gününde (20070331) atıf kopuk -/
theorem z06_4926_k_ilkgun : sonucAl z_4926 ⟨3, 0, 20070331⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 6: bir gün önce (20070330) atıf sağlam -/
theorem z06_4926_k_oncesi : sonucAl z_4926 ⟨3, 0, 20070330⟩ = .tamam := by decide +kernel

/-- Bulgu 6: 20070331 gününden beri kopuk -/
theorem z06_4926_k_beri : kopukGunu z_4926 ⟨3, 0, 20261210⟩ = 20070331 := by decide +kernel

-- Bulgu 7 (kanun 4389, madde bütün): mülga tarihi 20051101.
/-- Bulgu 7: bugün (10/12/2026) atıf kopuk -/
theorem z07_4389_k_bugun : sonucAl z_4389 ⟨4, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 7: mülga gününde (20051101) atıf kopuk -/
theorem z07_4389_k_ilkgun : sonucAl z_4389 ⟨4, 0, 20051101⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 7: bir gün önce (20051031) atıf sağlam -/
theorem z07_4389_k_oncesi : sonucAl z_4389 ⟨4, 0, 20051031⟩ = .tamam := by decide +kernel

/-- Bulgu 7: 20051101 gününden beri kopuk -/
theorem z07_4389_k_beri : kopukGunu z_4389 ⟨4, 0, 20261210⟩ = 20051101 := by decide +kernel

-- Bulgu 8 (kanun 1918, madde bütün): mülga tarihi 20030719.
/-- Bulgu 8: bugün (10/12/2026) atıf kopuk -/
theorem z08_1918_k_bugun : sonucAl z_1918 ⟨5, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 8: mülga gününde (20030719) atıf kopuk -/
theorem z08_1918_k_ilkgun : sonucAl z_1918 ⟨5, 0, 20030719⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 8: bir gün önce (20030718) atıf sağlam -/
theorem z08_1918_k_oncesi : sonucAl z_1918 ⟨5, 0, 20030718⟩ = .tamam := by decide +kernel

/-- Bulgu 8: 20030719 gününden beri kopuk -/
theorem z08_1918_k_beri : kopukGunu z_1918 ⟨5, 0, 20261210⟩ = 20030719 := by decide +kernel

-- Bulgu 9 (kanun 765, madde bütün): mülga tarihi 20050601.
/-- Bulgu 9: bugün (10/12/2026) atıf kopuk -/
theorem z09_765_k_bugun : sonucAl z_765 ⟨6, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 9: mülga gününde (20050601) atıf kopuk -/
theorem z09_765_k_ilkgun : sonucAl z_765 ⟨6, 0, 20050601⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 9: bir gün önce (20050531) atıf sağlam -/
theorem z09_765_k_oncesi : sonucAl z_765 ⟨6, 0, 20050531⟩ = .tamam := by decide +kernel

/-- Bulgu 9: 20050601 gününden beri kopuk -/
theorem z09_765_k_beri : kopukGunu z_765 ⟨6, 0, 20261210⟩ = 20050601 := by decide +kernel

-- Bulgu 9 (kanun 1412, madde bütün): mülga tarihi 20050601.
/-- Bulgu 9: bugün (10/12/2026) atıf kopuk -/
theorem z09_1412_k_bugun : sonucAl z_1412 ⟨7, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 9: mülga gününde (20050601) atıf kopuk -/
theorem z09_1412_k_ilkgun : sonucAl z_1412 ⟨7, 0, 20050601⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 9: bir gün önce (20050531) atıf sağlam -/
theorem z09_1412_k_oncesi : sonucAl z_1412 ⟨7, 0, 20050531⟩ = .tamam := by decide +kernel

/-- Bulgu 9: 20050601 gününden beri kopuk -/
theorem z09_1412_k_beri : kopukGunu z_1412 ⟨7, 0, 20261210⟩ = 20050601 := by decide +kernel

-- Bulgu 10 (kanun 765, madde bütün): mülga tarihi 20050601.
/-- Bulgu 10: bugün (10/12/2026) atıf kopuk -/
theorem z10_765_k_bugun : sonucAl z_765 ⟨8, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 10: mülga gününde (20050601) atıf kopuk -/
theorem z10_765_k_ilkgun : sonucAl z_765 ⟨8, 0, 20050601⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 10: bir gün önce (20050531) atıf sağlam -/
theorem z10_765_k_oncesi : sonucAl z_765 ⟨8, 0, 20050531⟩ = .tamam := by decide +kernel

/-- Bulgu 10: 20050601 gününden beri kopuk -/
theorem z10_765_k_beri : kopukGunu z_765 ⟨8, 0, 20261210⟩ = 20050601 := by decide +kernel

-- Bulgu 11 (kanun 5651, madde 9): mülga tarihi 20241010.
/-- Bulgu 11: bugün (10/12/2026) atıf kopuk -/
theorem z11_5651_9_bugun : sonucAl z_5651 ⟨9, 900, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 11: mülga gününde (20241010) atıf kopuk -/
theorem z11_5651_9_ilkgun : sonucAl z_5651 ⟨9, 900, 20241010⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 11: bir gün önce (20241009) atıf sağlam -/
theorem z11_5651_9_oncesi : sonucAl z_5651 ⟨9, 900, 20241009⟩ = .tamam := by decide +kernel

/-- Bulgu 11: 20241010 gününden beri kopuk -/
theorem z11_5651_9_beri : kopukGunu z_5651 ⟨9, 900, 20261210⟩ = 20241010 := by decide +kernel

-- Bulgu 12 (kanun 5549, madde 19): mülga tarihi 20180709.
/-- Bulgu 12: bugün (10/12/2026) atıf kopuk -/
theorem z12_5549_19_bugun : sonucAl z_5549 ⟨10, 1900, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 12: mülga gününde (20180709) atıf kopuk -/
theorem z12_5549_19_ilkgun : sonucAl z_5549 ⟨10, 1900, 20180709⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 12: bir gün önce (20180708) atıf sağlam -/
theorem z12_5549_19_oncesi : sonucAl z_5549 ⟨10, 1900, 20180708⟩ = .tamam := by decide +kernel

/-- Bulgu 12: 20180709 gününden beri kopuk -/
theorem z12_5549_19_beri : kopukGunu z_5549 ⟨10, 1900, 20261210⟩ = 20180709 := by decide +kernel

-- Bulgu 12 (kanun 5549, madde 20): mülga tarihi 20180709.
/-- Bulgu 12: bugün (10/12/2026) atıf kopuk -/
theorem z12_5549_20_bugun : sonucAl z_5549 ⟨11, 2000, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 12: mülga gününde (20180709) atıf kopuk -/
theorem z12_5549_20_ilkgun : sonucAl z_5549 ⟨11, 2000, 20180709⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 12: bir gün önce (20180708) atıf sağlam -/
theorem z12_5549_20_oncesi : sonucAl z_5549 ⟨11, 2000, 20180708⟩ = .tamam := by decide +kernel

/-- Bulgu 12: 20180709 gününden beri kopuk -/
theorem z12_5549_20_beri : kopukGunu z_5549 ⟨11, 2000, 20261210⟩ = 20180709 := by decide +kernel

-- Bulgu 13 (kanun 5846, madde 39): mülga tarihi 20010303.
/-- Bulgu 13: bugün (10/12/2026) atıf kopuk -/
theorem z13_5846_39_bugun : sonucAl z_5846 ⟨12, 3900, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 13: mülga gününde (20010303) atıf kopuk -/
theorem z13_5846_39_ilkgun : sonucAl z_5846 ⟨12, 3900, 20010303⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 13: bir gün önce (20010302) atıf sağlam -/
theorem z13_5846_39_oncesi : sonucAl z_5846 ⟨12, 3900, 20010302⟩ = .tamam := by decide +kernel

/-- Bulgu 13: 20010303 gününden beri kopuk -/
theorem z13_5846_39_beri : kopukGunu z_5846 ⟨12, 3900, 20261210⟩ = 20010303 := by decide +kernel

-- Bulgu 14 (kanun 2911, madde 21): mülga tarihi 20020409.
/-- Bulgu 14: bugün (10/12/2026) atıf kopuk -/
theorem z14_2911_21_bugun : sonucAl z_2911 ⟨13, 2100, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 14: mülga gününde (20020409) atıf kopuk -/
theorem z14_2911_21_ilkgun : sonucAl z_2911 ⟨13, 2100, 20020409⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 14: bir gün önce (20020408) atıf sağlam -/
theorem z14_2911_21_oncesi : sonucAl z_2911 ⟨13, 2100, 20020408⟩ = .tamam := by decide +kernel

/-- Bulgu 14: 20020409 gününden beri kopuk -/
theorem z14_2911_21_beri : kopukGunu z_2911 ⟨13, 2100, 20261210⟩ = 20020409 := by decide +kernel

-- Bulgu 15 (kanun 5680, madde bütün): mülga tarihi 20040626.
/-- Bulgu 15: bugün (10/12/2026) atıf kopuk -/
theorem z15_5680_k_bugun : sonucAl z_5680 ⟨14, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 15: mülga gününde (20040626) atıf kopuk -/
theorem z15_5680_k_ilkgun : sonucAl z_5680 ⟨14, 0, 20040626⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 15: bir gün önce (20040625) atıf sağlam -/
theorem z15_5680_k_oncesi : sonucAl z_5680 ⟨14, 0, 20040625⟩ = .tamam := by decide +kernel

/-- Bulgu 15: 20040626 gününden beri kopuk -/
theorem z15_5680_k_beri : kopukGunu z_5680 ⟨14, 0, 20261210⟩ = 20040626 := by decide +kernel

-- Bulgu 16 (kanun 2253, madde bütün): mülga tarihi 20050715.
/-- Bulgu 16: bugün (10/12/2026) atıf kopuk -/
theorem z16_2253_k_bugun : sonucAl z_2253 ⟨15, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 16: mülga gününde (20050715) atıf kopuk -/
theorem z16_2253_k_ilkgun : sonucAl z_2253 ⟨15, 0, 20050715⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 16: bir gün önce (20050714) atıf sağlam -/
theorem z16_2253_k_oncesi : sonucAl z_2253 ⟨15, 0, 20050714⟩ = .tamam := by decide +kernel

/-- Bulgu 16: 20050715 gününden beri kopuk -/
theorem z16_2253_k_beri : kopukGunu z_2253 ⟨15, 0, 20261210⟩ = 20050715 := by decide +kernel

-- Bulgu 19 (kanun 1086, madde bütün): mülga tarihi 20111001.
/-- Bulgu 19: bugün (10/12/2026) atıf kopuk -/
theorem z19_1086_k_bugun : sonucAl z_1086 ⟨18, 0, 20261210⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 19: mülga gününde (20111001) atıf kopuk -/
theorem z19_1086_k_ilkgun : sonucAl z_1086 ⟨18, 0, 20111001⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 19: bir gün önce (20110930) atıf sağlam -/
theorem z19_1086_k_oncesi : sonucAl z_1086 ⟨18, 0, 20110930⟩ = .tamam := by decide +kernel

/-- Bulgu 19: 20111001 gününden beri kopuk -/
theorem z19_1086_k_beri : kopukGunu z_1086 ⟨18, 0, 20261210⟩ = 20111001 := by decide +kernel

-- Bulgu 20 (kanun 6102, madde 428): mülga tarihi 20180310.
/-- Bulgu 20: bugün (10/12/2026) atıf kopuk -/
theorem z20_6102_428_bugun : sonucAl z_6102 ⟨19, 42800, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 20: mülga gününde (20180310) atıf kopuk -/
theorem z20_6102_428_ilkgun : sonucAl z_6102 ⟨19, 42800, 20180310⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 20: bir gün önce (20180309) atıf sağlam -/
theorem z20_6102_428_oncesi : sonucAl z_6102 ⟨19, 42800, 20180309⟩ = .tamam := by decide +kernel

/-- Bulgu 20: 20180310 gününden beri kopuk -/
theorem z20_6102_428_beri : kopukGunu z_6102 ⟨19, 42800, 20261210⟩ = 20180310 := by decide +kernel

-- Bulgu 21 (kanun 6102, madde 341): mülga tarihi 20120701.
/-- Bulgu 21: bugün (10/12/2026) atıf kopuk -/
theorem z21_6102_341_bugun : sonucAl z_6102 ⟨20, 34100, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 21: mülga gününde (20120701) atıf kopuk -/
theorem z21_6102_341_ilkgun : sonucAl z_6102 ⟨20, 34100, 20120701⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 21: 20120701 gününden beri kopuk -/
theorem z21_6102_341_beri : kopukGunu z_6102 ⟨20, 34100, 20261210⟩ = 20120701 := by decide +kernel

-- Bulgu 22 (kanun 5411, madde 72): mülga tarihi 20121230.
/-- Bulgu 22: bugün (10/12/2026) atıf kopuk -/
theorem z22_5411_72_bugun : sonucAl z_5411 ⟨21, 7200, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 22: mülga gününde (20121230) atıf kopuk -/
theorem z22_5411_72_ilkgun : sonucAl z_5411 ⟨21, 7200, 20121230⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 22: bir gün önce (20121229) atıf sağlam -/
theorem z22_5411_72_oncesi : sonucAl z_5411 ⟨21, 7200, 20121229⟩ = .tamam := by decide +kernel

/-- Bulgu 22: 20121230 gününden beri kopuk -/
theorem z22_5411_72_beri : kopukGunu z_5411 ⟨21, 7200, 20261210⟩ = 20121230 := by decide +kernel

-- Bulgu 23 (kanun 6831, madde 73): mülga tarihi 20180428.
/-- Bulgu 23: bugün (10/12/2026) atıf kopuk -/
theorem z23_6831_73_bugun : sonucAl z_6831 ⟨22, 7300, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 23: mülga gününde (20180428) atıf kopuk -/
theorem z23_6831_73_ilkgun : sonucAl z_6831 ⟨22, 7300, 20180428⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 23: bir gün önce (20180427) atıf sağlam -/
theorem z23_6831_73_oncesi : sonucAl z_6831 ⟨22, 7300, 20180427⟩ = .tamam := by decide +kernel

/-- Bulgu 23: 20180428 gününden beri kopuk -/
theorem z23_6831_73_beri : kopukGunu z_6831 ⟨22, 7300, 20261210⟩ = 20180428 := by decide +kernel

-- Bulgu 24 (kanun 6831, madde 71): mülga tarihi 20230405.
/-- Bulgu 24: bugün (10/12/2026) atıf kopuk -/
theorem z24_6831_71_bugun : sonucAl z_6831 ⟨23, 7100, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 24: mülga gününde (20230405) atıf kopuk -/
theorem z24_6831_71_ilkgun : sonucAl z_6831 ⟨23, 7100, 20230405⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 24: bir gün önce (20230404) atıf sağlam -/
theorem z24_6831_71_oncesi : sonucAl z_6831 ⟨23, 7100, 20230404⟩ = .tamam := by decide +kernel

/-- Bulgu 24: 20230405 gününden beri kopuk -/
theorem z24_6831_71_beri : kopukGunu z_6831 ⟨23, 7100, 20261210⟩ = 20230405 := by decide +kernel

-- Bulgu 25 (kanun 657, madde 123): mülga tarihi 20110225.
/-- Bulgu 25: bugün (10/12/2026) atıf kopuk -/
theorem z25_657_123_bugun : sonucAl z_657 ⟨24, 12300, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 25: mülga gününde (20110225) atıf kopuk -/
theorem z25_657_123_ilkgun : sonucAl z_657 ⟨24, 12300, 20110225⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 25: bir gün önce (20110224) atıf sağlam -/
theorem z25_657_123_oncesi : sonucAl z_657 ⟨24, 12300, 20110224⟩ = .tamam := by decide +kernel

/-- Bulgu 25: 20110225 gününden beri kopuk -/
theorem z25_657_123_beri : kopukGunu z_657 ⟨24, 12300, 20261210⟩ = 20110225 := by decide +kernel

-- Bulgu 25 (kanun 657, madde 136): mülga tarihi 20110225.
/-- Bulgu 25: bugün (10/12/2026) atıf kopuk -/
theorem z25_657_136_bugun : sonucAl z_657 ⟨25, 13600, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 25: mülga gününde (20110225) atıf kopuk -/
theorem z25_657_136_ilkgun : sonucAl z_657 ⟨25, 13600, 20110225⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 25: bir gün önce (20110224) atıf sağlam -/
theorem z25_657_136_oncesi : sonucAl z_657 ⟨25, 13600, 20110224⟩ = .tamam := by decide +kernel

/-- Bulgu 25: 20110225 gününden beri kopuk -/
theorem z25_657_136_beri : kopukGunu z_657 ⟨25, 13600, 20261210⟩ = 20110225 := by decide +kernel

-- Bulgu 26 (kanun 4857, madde 65): mülga tarihi 20080526.
/-- Bulgu 26: bugün (10/12/2026) atıf kopuk -/
theorem z26_4857_65_bugun : sonucAl z_4857 ⟨26, 6500, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 26: mülga gününde (20080526) atıf kopuk -/
theorem z26_4857_65_ilkgun : sonucAl z_4857 ⟨26, 6500, 20080526⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 26: bir gün önce (20080525) atıf sağlam -/
theorem z26_4857_65_oncesi : sonucAl z_4857 ⟨26, 6500, 20080525⟩ = .tamam := by decide +kernel

/-- Bulgu 26: 20080526 gününden beri kopuk -/
theorem z26_4857_65_beri : kopukGunu z_4857 ⟨26, 6500, 20261210⟩ = 20080526 := by decide +kernel

-- Bulgu 27 (kanun 2820, madde 38): mülga tarihi 19951028.
/-- Bulgu 27: bugün (10/12/2026) atıf kopuk -/
theorem z27_2820_38_bugun : sonucAl z_2820 ⟨27, 3800, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 27: mülga gününde (19951028) atıf kopuk -/
theorem z27_2820_38_ilkgun : sonucAl z_2820 ⟨27, 3800, 19951028⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 27: bir gün önce (19951027) atıf sağlam -/
theorem z27_2820_38_oncesi : sonucAl z_2820 ⟨27, 3800, 19951027⟩ = .tamam := by decide +kernel

/-- Bulgu 27: 19951028 gününden beri kopuk -/
theorem z27_2820_38_beri : kopukGunu z_2820 ⟨27, 3800, 20261210⟩ = 19951028 := by decide +kernel

-- Bulgu 29 (kanun 2863, madde 53): mülga tarihi 20180709.
/-- Bulgu 29: bugün (10/12/2026) atıf kopuk -/
theorem z29_2863_53_bugun : sonucAl z_2863 ⟨29, 5300, 20261210⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 29: mülga gününde (20180709) atıf kopuk -/
theorem z29_2863_53_ilkgun : sonucAl z_2863 ⟨29, 5300, 20180709⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 29: bir gün önce (20180708) atıf sağlam -/
theorem z29_2863_53_oncesi : sonucAl z_2863 ⟨29, 5300, 20180708⟩ = .tamam := by decide +kernel

/-- Bulgu 29: 20180709 gününden beri kopuk -/
theorem z29_2863_53_beri : kopukGunu z_2863 ⟨29, 5300, 20261210⟩ = 20180709 := by decide +kernel

end Mevzuat.ZamanBulgular
