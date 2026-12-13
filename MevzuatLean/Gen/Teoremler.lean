import MevzuatLean.Gen.Hedefler
set_option maxRecDepth 200000
namespace Mevzuat.Bulgular
open Mevzuat Mevzuat.Gen

/-- Bulgu 4: CMK m. 331/3 mülga 3005 sayılı Kanuna gönderiyor -/
theorem b04_3005_k : sonuc k_3005 ⟨1, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 5: CMK m. 100, 128, 133, 135, 248 mülga 4389 sayılı Kanuna gönderiyor -/
theorem b05_4389_k : sonuc k_4389 ⟨2, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 6: CMK katalogları ve 3713 m. 4 mülga 4926 sayılı Kanuna gönderiyor -/
theorem b06_4926_k : sonuc k_4926 ⟨3, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 7: 3628 m. 17 mülga 4389 sayılı Kanuna gönderiyor -/
theorem b07_4389_k : sonuc k_4389 ⟨4, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 8: 6136 m. 16 mülga 1918 sayılı Kanuna gönderiyor -/
theorem b08_1918_k : sonuc k_1918 ⟨5, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 9: 4483 m. 2 mülga 765 sayılı TCK m. 243 ve 245'e gönderiyor -/
theorem b09_765_k : sonuc k_765 ⟨6, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 9: 4483 m. 2 mülga 1412 sayılı CMUK m. 154/4'e gönderiyor -/
theorem b09_1412_k : sonuc k_1412 ⟨7, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 10: 2559 m. 14 mülga 765 sayılı TCK m. 546'ya gönderiyor -/
theorem b10_765_k : sonuc k_765 ⟨8, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 11: 5651 m. 5/2, Ek m. 4/9 ve 5395 m. 41/G, AYM kararıyla iptal edilen m. 9'a gönderiyor -/
theorem b11_5651_9 : sonuc k_5651 ⟨9, 900⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 12: 5549 m. 27 mülga m. 19'a gönderiyor -/
theorem b12_5549_19 : sonuc k_5549 ⟨10, 1900⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 12: 5549 m. 27 mülga m. 20'ye gönderiyor -/
theorem b12_5549_20 : sonuc k_5549 ⟨11, 2000⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 13: 5846 m. 67 mülga m. 39'a gönderiyor -/
theorem b13_5846_39 : sonuc k_5846 ⟨12, 3900⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 14: 2911 m. 23/k mülga m. 21'e gönderiyor -/
theorem b14_2911_21 : sonuc k_2911 ⟨13, 2100⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 15: 5846 m. 7, 36, 83 mülga 5680 sayılı Basın Kanununa gönderiyor -/
theorem b15_5680_k : sonuc k_5680 ⟨14, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 16: Yakalama, Gözaltına Alma ve İfade Alma Yönetmeliği m. 3 mülga 2253 sayılı Kanunu dayanak sayıyor -/
theorem b16_2253_k : sonuc k_2253 ⟨15, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 17: İİK m. 311 "TCK m. 522"ye gönderiyor; 5237'de m. 522 yok (765 TCK m. 522 kastedilmiş) -/
theorem b17_5237_522 : sonuc k_5237 ⟨16, 52200⟩ = .maddeYok := by decide +kernel

/-- Bulgu 18: 2918 m. 83 "TCK m. 565"e gönderiyor; 5237'de m. 565 yok (765 TCK m. 565 kastedilmiş) -/
theorem b18_5237_565 : sonuc k_5237 ⟨17, 56500⟩ = .maddeYok := by decide +kernel

/-- Bulgu 19: İİK m. 50 mülga 1086 sayılı HUMK m. 25'e gönderiyor -/
theorem b19_1086_k : sonuc k_1086 ⟨18, 0⟩ = .kanunMulga := by decide +kernel

/-- Bulgu 20: 6362 m. 30/4 mülga TTK m. 428'e gönderiyor -/
theorem b20_6102_428 : sonuc k_6102 ⟨19, 42800⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 21: 6362 m. 86 mülga TTK m. 341'e gönderiyor -/
theorem b21_6102_341 : sonuc k_6102 ⟨20, 34100⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 22: 5411 m. 78 listesi mülga m. 72'yi sayıyor -/
theorem b22_5411_72 : sonuc k_5411 ⟨21, 7200⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 23: 6831 m. 106 mülga m. 73'e gönderiyor -/
theorem b23_6831_73 : sonuc k_6831 ⟨22, 7300⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 24: 6831 m. 69 mülga m. 71'e gönderiyor -/
theorem b24_6831_71 : sonuc k_6831 ⟨23, 7100⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 25: 657 m. 147 mülga m. 123'e gönderiyor -/
theorem b25_657_123 : sonuc k_657 ⟨24, 12300⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 25: 657 m. 233 mülga m. 136'ya gönderiyor -/
theorem b25_657_136 : sonuc k_657 ⟨25, 13600⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 26: 4857 m. 55 mülga m. 65'e gönderiyor -/
theorem b26_4857_65 : sonuc k_4857 ⟨26, 6500⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 27: 2820 m. 48 ve 51 mülga m. 38'e gönderiyor -/
theorem b27_2820_38 : sonuc k_2820 ⟨27, 3800⟩ = .maddeMulga := by decide +kernel

/-- Bulgu 29: 2863 m. 54 mülga m. 53'e gönderiyor -/
theorem b29_2863_53 : sonuc k_2863 ⟨28, 5300⟩ = .maddeMulga := by decide +kernel

/-- Kontrol: CMK m. 250 yürürlükte (yeniden düzenlendi); Lean 3713 m. 20, CMK m. 85 ve 2803 Ek m. 5'teki anlam kaymasını yakalayamaz -/
theorem kontrol_5271_250 : sonuc k_5271 ⟨901, 25000⟩ = .tamam := by decide +kernel

end Mevzuat.Bulgular
