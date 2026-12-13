-- Bu dosya scripts/gen_hukuk.py tarafından üretilir; elle düzenlemeyin.
import MevzuatLean.Gen.HukukVeri
set_option maxRecDepth 400000
-- Çok hedefli bulgularda önerme uzun bir birleşimdir; Decidable örneği için sınır yükseltilir.
set_option synthInstance.maxSize 8192
set_option synthInstance.maxHeartbeats 1000000
namespace Mevzuat.Hukuk.Teorem
open Mevzuat.Hukuk Mevzuat.Hukuk.Veri

/-! Her bulgu için bir teorem. Önerme: kaynak hükmün çıkarılmış atıf listesinde hedef var ∧ kaynak hüküm
yürürlükte ∧ hedef durumu ∧ yollama çözümü ∧ atıf sonucu. `kayitYok`: kayıtlı yollama yok (yollama yokluğu
kanıtlanmış değildir). -/

/-- ML-A1: 5774 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 1005 sayılı Kanun m. 2 var ∧ 5774 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 1005 sayılı Kanun m. 2 veri gününde mülga ∧ kayıtlı yollama (6495 m. 102/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1 :
    kh_kanun_5774_m8.atifVar ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5774_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6495 m. 102/2" none ∧
    atifSonucu db ⟨kh_kanun_5774_m8.yer, ⟨⟨.kanun, 1005, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6495 m. 102/2" none := by decide +kernel

/-- ML-A2: 5710 sayılı Kanun m. 9 metninden çıkarılan atıf listesinde 4628 sayılı Kanun m. 11 var ∧ 5710 sayılı Kanun m. 9 veri gününde yürürlükte ∧ 4628 sayılı Kanun m. 11 veri gününde mülga ∧ kayıtlı yollama (6446 m. 31/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a2 :
    kh_kanun_5710_m9.atifVar ⟨⟨.kanun, 4628, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5710_m9.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4628, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4628, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6446 m. 31/1" none ∧
    atifSonucu db ⟨kh_kanun_5710_m9.yer, ⟨⟨.kanun, 4628, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6446 m. 31/1" none := by decide +kernel

/-- ML-A9: 4678 sayılı Kanun m. 16 metninden çıkarılan atıf listesinde 211 sayılı Kanun m. 69 var ∧ 4678 sayılı Kanun m. 16 veri gününde yürürlükte ∧ 211 sayılı Kanun m. 69 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a9 :
    kh_kanun_4678_m16.atifVar ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4678_m16.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4678_m16.yer, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A14: 2820 sayılı Kanun m. 10 metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 31 var ∧ 2820 sayılı Kanun m. 10 veri gününde yürürlükte ∧ 298 sayılı Kanun m. 31 veri gününde mülga ∧ kayıtlı yollama (7062 m. 12/7) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a14 :
    kh_kanun_2820_m10.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2820_m10.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7062 m. 12/7" none ∧
    atifSonucu db ⟨kh_kanun_2820_m10.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7062 m. 12/7" none := by decide +kernel

/-- ML-A20: 6331 sayılı Kanun m. 9 metninden çıkarılan atıf listesinde 5510 sayılı Kanun m. 83 var ∧ 6331 sayılı Kanun m. 9 veri gününde yürürlükte ∧ 5510 sayılı Kanun m. 83 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a20 :
    kh_kanun_6331_m9.atifVar ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6331_m9.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6331_m9.yer, ⟨⟨.kanun, 5510, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A23: 193 sayılı Kanun m. 63 metninden çıkarılan atıf listesinde 657 sayılı Kanun m. 190 var ∧ 193 sayılı Kanun m. 63 veri gününde yürürlükte ∧ 657 sayılı Kanun m. 190 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a23 :
    kh_kanun_193_m63.atifVar ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 190, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_193_m63.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 190, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 190, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_193_m63.yer, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 190, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A26: 6112 sayılı Kanun m. 30 metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 149/A var ∧ 6112 sayılı Kanun m. 30 veri gününde yürürlükte ∧ 298 sayılı Kanun m. 149/A veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a26 :
    kh_kanun_6112_m30.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 149, 1⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6112_m30.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 149, 1⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 149, 1⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6112_m30.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 149, 1⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A28: 6245 sayılı Kanun m. 52 metninden çıkarılan atıf listesinde 492 sayılı Kanun m. 34 var ∧ 6245 sayılı Kanun m. 52 veri gününde yürürlükte ∧ 492 sayılı Kanun m. 34 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a28 :
    kh_kanun_6245_m52.atifVar ⟨⟨.kanun, 492, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6245_m52.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 492, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 492, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6245_m52.yer, ⟨⟨.kanun, 492, none⟩, some ⟨⟨.madde, 34, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A29: 657 sayılı Kanun m. 93 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 104 var ∧ 657 sayılı Kanun m. 93 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 104 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a29 :
    kh_kanun_657_m93.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 104, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m93.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 104, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 104, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_657_m93.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 104, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A36: 2575 sayılı Kanun m. 54 metninden çıkarılan atıf listesinde 657 sayılı Kanun m. 226 var ∧ 2575 sayılı Kanun m. 54 veri gününde yürürlükte ∧ 657 sayılı Kanun m. 226 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a36 :
    kh_kanun_2575_m54.atifVar ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 226, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2575_m54.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 226, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 226, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2575_m54.yer, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 226, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A37: 4760 sayılı Kanun m. 17 metninden çıkarılan atıf listesinde 4733 sayılı Kanun m. 5 var ∧ 4760 sayılı Kanun m. 17 veri gününde yürürlükte ∧ 4733 sayılı Kanun m. 5 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a37 :
    kh_kanun_4760_m17.atifVar ⟨⟨.kanun, 4733, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4760_m17.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4733, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4733, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4760_m17.yer, ⟨⟨.kanun, 4733, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A46: 5395 sayılı Kanun m. 41/G metninden çıkarılan atıf listesinde 5651 sayılı Kanun m. 9 var ∧ 5395 sayılı Kanun m. 41/G veri gününde yürürlükte ∧ 5651 sayılı Kanun m. 9 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a46 :
    kh_kanun_5395_m41h8.atifVar ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5395_m41h8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5395_m41h8.yer, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A47: 3065 sayılı Kanun geçici m. 29 metninden çıkarılan atıf listesinde 3359 sayılı Kanun ek m. 7 var ∧ 3065 sayılı Kanun geçici m. 29 veri gününde yürürlükte ∧ 3359 sayılı Kanun ek m. 7 veri gününde mülga ∧ kayıtlı yollama (6428 m. 12) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a47 :
    kh_kanun_3065_gec29.atifVar ⟨⟨.kanun, 3359, none⟩, some ⟨⟨.ek, 7, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3065_gec29.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3359, none⟩, some ⟨⟨.ek, 7, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3359, none⟩, some ⟨⟨.ek, 7, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6428 m. 12" none ∧
    atifSonucu db ⟨kh_kanun_3065_gec29.yer, ⟨⟨.kanun, 3359, none⟩, some ⟨⟨.ek, 7, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6428 m. 12" none := by decide +kernel

/-- ML-A48: 298 sayılı Kanun m. 55/A metninden çıkarılan atıf listesinde 2954 sayılı Kanun m. 31 var ∧ 298 sayılı Kanun m. 55/A veri gününde yürürlükte ∧ 2954 sayılı Kanun m. 31 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a48 :
    kh_kanun_298_m55h1.atifVar ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_m55h1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_298_m55h1.yer, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A444: 3466 sayılı Kanun m. 16 metninden çıkarılan atıf listesinde 3466 sayılı Kanun m. 15 var ∧ 3466 sayılı Kanun m. 16 veri gününde yürürlükte ∧ 3466 sayılı Kanun m. 15 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a444 :
    kh_kanun_3466_m16.atifVar ⟨⟨.kanun, 3466, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3466_m16.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3466, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3466, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3466_m16.yer, ⟨⟨.kanun, 3466, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A445: 3480 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 3480 sayılı Kanun m. 3 var ∧ 3480 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 3480 sayılı Kanun m. 3 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a445 :
    kh_kanun_3480_m5.atifVar ⟨⟨.kanun, 3480, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3480_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3480, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3480, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3480_m5.yer, ⟨⟨.kanun, 3480, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A452: 3634 sayılı Kanun m. 48 metninden çıkarılan atıf listesinde 3634 sayılı Kanun m. 46 var ∧ 3634 sayılı Kanun m. 48 veri gününde yürürlükte ∧ 3634 sayılı Kanun m. 46 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a452 :
    kh_kanun_3634_m48.atifVar ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3634_m48.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3634_m48.yer, ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A453: 3634 sayılı Kanun m. 50 metninden çıkarılan atıf listesinde 3634 sayılı Kanun m. 46 var ∧ 3634 sayılı Kanun m. 50 veri gününde yürürlükte ∧ 3634 sayılı Kanun m. 46 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a453 :
    kh_kanun_3634_m50.atifVar ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3634_m50.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3634_m50.yer, ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A454: 3634 sayılı Kanun m. 54 metninden çıkarılan atıf listesinde 3634 sayılı Kanun m. 46 var ∧ 3634 sayılı Kanun m. 54 veri gününde yürürlükte ∧ 3634 sayılı Kanun m. 46 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a454 :
    kh_kanun_3634_m54.atifVar ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3634_m54.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3634_m54.yer, ⟨⟨.kanun, 3634, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A456: 3671 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 3671 sayılı Kanun m. 5 var ∧ 3671 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 3671 sayılı Kanun m. 5 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a456 :
    kh_kanun_3671_m4.atifVar ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3671_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3671_m4.yer, ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A457: 3671 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 3671 sayılı Kanun m. 5 var ∧ 3671 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 3671 sayılı Kanun m. 5 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a457 :
    kh_kanun_3671_m4.atifVar ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3671_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3671_m4.yer, ⟨⟨.kanun, 3671, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A474: 4046 sayılı Kanun m. 18 metninden çıkarılan atıf listesinde 4046 sayılı Kanun m. 4 var ∧ 4046 sayılı Kanun m. 18 veri gününde yürürlükte ∧ 4046 sayılı Kanun m. 4 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a474 :
    kh_kanun_4046_m18.atifVar ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4046_m18.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4046_m18.yer, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A477: 4603 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 4046 sayılı Kanun m. 4 var ∧ 4603 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 4046 sayılı Kanun m. 4 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a477 :
    kh_kanun_4603_m2.atifVar ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4603_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4603_m2.yer, ⟨⟨.kanun, 4046, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A481: 4603 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 4059 sayılı Kanun m. 2 var ∧ 4603 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 4059 sayılı Kanun m. 2 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a481 :
    kh_kanun_4603_m2.atifVar ⟨⟨.kanun, 4059, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4603_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4059, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4059, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4603_m2.yer, ⟨⟨.kanun, 4059, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A482: 4081 sayılı Kanun m. 18 metninden çıkarılan atıf listesinde 4081 sayılı Kanun m. 17 var ∧ 4081 sayılı Kanun m. 18 veri gününde yürürlükte ∧ 4081 sayılı Kanun m. 17 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a482 :
    kh_kanun_4081_m18.atifVar ⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4081_m18.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4081_m18.yer, ⟨⟨.kanun, 4081, none⟩, some ⟨⟨.madde, 17, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A495: 4250 sayılı Kanun m. 38 metninden çıkarılan atıf listesinde 4250 sayılı Kanun m. 28 var ∧ 4250 sayılı Kanun m. 38 veri gününde yürürlükte ∧ 4250 sayılı Kanun m. 28 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a495 :
    kh_kanun_4250_m38.atifVar ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m38.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4250_m38.yer, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 28, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A496: 4250 sayılı Kanun m. 38 metninden çıkarılan atıf listesinde 4250 sayılı Kanun m. 29 var ∧ 4250 sayılı Kanun m. 38 veri gününde yürürlükte ∧ 4250 sayılı Kanun m. 29 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a496 :
    kh_kanun_4250_m38.atifVar ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m38.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4250_m38.yer, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A497: 4250 sayılı Kanun m. 38 metninden çıkarılan atıf listesinde 4250 sayılı Kanun m. 31 var ∧ 4250 sayılı Kanun m. 38 veri gününde yürürlükte ∧ 4250 sayılı Kanun m. 31 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a497 :
    kh_kanun_4250_m38.atifVar ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m38.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4250_m38.yer, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A498: 4250 sayılı Kanun m. 38 metninden çıkarılan atıf listesinde 4250 sayılı Kanun m. 32 var ∧ 4250 sayılı Kanun m. 38 veri gününde yürürlükte ∧ 4250 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a498 :
    kh_kanun_4250_m38.atifVar ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m38.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4250_m38.yer, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A499: 4250 sayılı Kanun m. 38 metninden çıkarılan atıf listesinde 4250 sayılı Kanun m. 33 var ∧ 4250 sayılı Kanun m. 38 veri gününde yürürlükte ∧ 4250 sayılı Kanun m. 33 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a499 :
    kh_kanun_4250_m38.atifVar ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m38.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4250_m38.yer, ⟨⟨.kanun, 4250, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A514: 4634 sayılı Kanun geçici m. 6 metninden çıkarılan atıf listesinde 4634 sayılı Kanun m. 8 var ∧ 4634 sayılı Kanun geçici m. 6 veri gününde yürürlükte ∧ 4634 sayılı Kanun m. 8 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a514 :
    kh_kanun_4634_gec6.atifVar ⟨⟨.kanun, 4634, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4634_gec6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4634, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4634, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4634_gec6.yer, ⟨⟨.kanun, 4634, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A517: 4706 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 4706 sayılı Kanun m. 3 var ∧ 4706 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 4706 sayılı Kanun m. 3 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a517 :
    kh_kanun_4706_m7.atifVar ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4706_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4706_m7.yer, ⟨⟨.kanun, 4706, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A522: 4857 sayılı Kanun m. 55 metninden çıkarılan atıf listesinde 4857 sayılı Kanun m. 65 var ∧ 4857 sayılı Kanun m. 55 veri gününde yürürlükte ∧ 4857 sayılı Kanun m. 65 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a522 :
    kh_kanun_4857_m55.atifVar ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4857_m55.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4857_m55.yer, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A544: 5411 sayılı Kanun m. 78 metninden çıkarılan atıf listesinde 5411 sayılı Kanun m. 72 var ∧ 5411 sayılı Kanun m. 78 veri gününde yürürlükte ∧ 5411 sayılı Kanun m. 72 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a544 :
    kh_kanun_5411_m78.atifVar ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m78.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5411_m78.yer, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A547: 5434 sayılı Kanun m. 60 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 55 var ∧ 5434 sayılı Kanun m. 60 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 55 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a547 :
    kh_kanun_5434_m60.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 55, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5434_m60.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 55, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 55, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5434_m60.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 55, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A549: 5434 sayılı Kanun ek m. 31 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 102 var ∧ 5434 sayılı Kanun ek m. 31 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 102 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a549 :
    kh_kanun_5434_ek31.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 102, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5434_ek31.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 102, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 102, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5434_ek31.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 102, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A569: 5543 sayılı Kanun m. 14 metninden çıkarılan atıf listesinde 5543 sayılı Kanun m. 13 var ∧ 5543 sayılı Kanun m. 14 veri gününde yürürlükte ∧ 5543 sayılı Kanun m. 13 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a569 :
    kh_kanun_5543_m14.atifVar ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5543_m14.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5543_m14.yer, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A570: 5543 sayılı Kanun m. 15 metninden çıkarılan atıf listesinde 5543 sayılı Kanun m. 13 var ∧ 5543 sayılı Kanun m. 15 veri gününde yürürlükte ∧ 5543 sayılı Kanun m. 13 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a570 :
    kh_kanun_5543_m15.atifVar ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5543_m15.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5543_m15.yer, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A571: 5543 sayılı Kanun m. 33 metninden çıkarılan atıf listesinde 5543 sayılı Kanun m. 13 var ∧ 5543 sayılı Kanun m. 33 veri gününde yürürlükte ∧ 5543 sayılı Kanun m. 13 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a571 :
    kh_kanun_5543_m33.atifVar ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5543_m33.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5543_m33.yer, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A572: 5543 sayılı Kanun m. 46 metninden çıkarılan atıf listesinde 5543 sayılı Kanun m. 13 var ∧ 5543 sayılı Kanun m. 46 veri gününde yürürlükte ∧ 5543 sayılı Kanun m. 13 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a572 :
    kh_kanun_5543_m46.atifVar ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5543_m46.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5543_m46.yer, ⟨⟨.kanun, 5543, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A573: 5549 sayılı Kanun m. 27 metninden çıkarılan atıf listesinde 5549 sayılı Kanun m. 19 var ∧ 5549 sayılı Kanun m. 27 veri gününde yürürlükte ∧ 5549 sayılı Kanun m. 19 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a573 :
    kh_kanun_5549_m27.atifVar ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5549_m27.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5549_m27.yer, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A574: 5549 sayılı Kanun m. 27 metninden çıkarılan atıf listesinde 5549 sayılı Kanun m. 20 var ∧ 5549 sayılı Kanun m. 27 veri gününde yürürlükte ∧ 5549 sayılı Kanun m. 20 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a574 :
    kh_kanun_5549_m27.atifVar ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5549_m27.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5549_m27.yer, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A576: 5651 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 5651 sayılı Kanun m. 9 var ∧ 5651 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 5651 sayılı Kanun m. 9 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a576 :
    kh_kanun_5651_m5.atifVar ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5651_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5651_m5.yer, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A577: 5651 sayılı Kanun ek m. 4 metninden çıkarılan atıf listesinde 5651 sayılı Kanun m. 9 var ∧ 5651 sayılı Kanun ek m. 4 veri gününde yürürlükte ∧ 5651 sayılı Kanun m. 9 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a577 :
    kh_kanun_5651_ek4.atifVar ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5651_ek4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5651_ek4.yer, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A578: 5682 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 5682 sayılı Kanun m. 7 var ∧ 5682 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 5682 sayılı Kanun m. 7 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a578 :
    kh_kanun_5682_m21.atifVar ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5682_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5682_m21.yer, ⟨⟨.kanun, 5682, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A580: 5846 sayılı Kanun m. 67 metninden çıkarılan atıf listesinde 5846 sayılı Kanun m. 39 var ∧ 5846 sayılı Kanun m. 67 veri gününde yürürlükte ∧ 5846 sayılı Kanun m. 39 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a580 :
    kh_kanun_5846_m67.atifVar ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m67.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5846_m67.yer, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A583: 6023 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 6023 sayılı Kanun m. 39 var ∧ 6023 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 6023 sayılı Kanun m. 39 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a583 :
    kh_kanun_6023_m42.atifVar ⟨⟨.kanun, 6023, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6023_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6023, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6023, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6023_m42.yer, ⟨⟨.kanun, 6023, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A584: 6085 sayılı Kanun geçici m. 1 metninden çıkarılan atıf listesinde 6085 sayılı Kanun m. 79 var ∧ 6085 sayılı Kanun geçici m. 1 veri gününde yürürlükte ∧ 6085 sayılı Kanun m. 79 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a584 :
    kh_kanun_6085_gec1.atifVar ⟨⟨.kanun, 6085, none⟩, some ⟨⟨.madde, 79, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6085_gec1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6085, none⟩, some ⟨⟨.madde, 79, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6085, none⟩, some ⟨⟨.madde, 79, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6085_gec1.yer, ⟨⟨.kanun, 6085, none⟩, some ⟨⟨.madde, 79, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A585: 1211 sayılı Kanun m. 18 metninden çıkarılan atıf listesinde 6102 sayılı Kanun m. 428 var ∧ 1211 sayılı Kanun m. 18 veri gününde yürürlükte ∧ 6102 sayılı Kanun m. 428 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a585 :
    kh_kanun_1211_m18.atifVar ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1211_m18.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1211_m18.yer, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A586: 6362 sayılı Kanun m. 30 metninden çıkarılan atıf listesinde 6102 sayılı Kanun m. 428 var ∧ 6362 sayılı Kanun m. 30 veri gününde yürürlükte ∧ 6102 sayılı Kanun m. 428 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a586 :
    kh_kanun_6362_m30.atifVar ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6362_m30.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6362_m30.yer, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A587: 6362 sayılı Kanun m. 86 metninden çıkarılan atıf listesinde 6102 sayılı Kanun m. 341 var ∧ 6362 sayılı Kanun m. 86 veri gününde yürürlükte ∧ 6102 sayılı Kanun m. 341 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a587 :
    kh_kanun_6362_m86.atifVar ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6362_m86.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6362_m86.yer, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A588: 6235 sayılı Kanun m. 27 metninden çıkarılan atıf listesinde 6235 sayılı Kanun m. 26 var ∧ 6235 sayılı Kanun m. 27 veri gününde yürürlükte ∧ 6235 sayılı Kanun m. 26 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a588 :
    kh_kanun_6235_m27.atifVar ⟨⟨.kanun, 6235, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6235_m27.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6235, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6235, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6235_m27.yer, ⟨⟨.kanun, 6235, none⟩, some ⟨⟨.madde, 26, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A589: 6343 sayılı Kanun m. 67 metninden çıkarılan atıf listesinde 6343 sayılı Kanun m. 43 var ∧ 6343 sayılı Kanun m. 67 veri gününde yürürlükte ∧ 6343 sayılı Kanun m. 43 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a589 :
    kh_kanun_6343_m67.atifVar ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6343_m67.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6343_m67.yer, ⟨⟨.kanun, 6343, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A608: 6831 sayılı Kanun m. 106 metninden çıkarılan atıf listesinde 6831 sayılı Kanun m. 73 var ∧ 6831 sayılı Kanun m. 106 veri gününde yürürlükte ∧ 6831 sayılı Kanun m. 73 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a608 :
    kh_kanun_6831_m106.atifVar ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6831_m106.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6831_m106.yer, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A609: 6831 sayılı Kanun m. 69 metninden çıkarılan atıf listesinde 6831 sayılı Kanun m. 71 var ∧ 6831 sayılı Kanun m. 69 veri gününde yürürlükte ∧ 6831 sayılı Kanun m. 71 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a609 :
    kh_kanun_6831_m69.atifVar ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6831_m69.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6831_m69.yer, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A681: 5651 sayılı Kanun ek m. 1 metninden çıkarılan atıf listesinde 217 sayılı KHK m. 2 var ∧ 5651 sayılı Kanun ek m. 1 veri gününde yürürlükte ∧ 217 sayılı KHK m. 2 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (375 sayılı KHK geçici m. 30) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a681 :
    kh_kanun_5651_ek1.atifVar ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5651_ek1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "375 sayılı KHK geçici m. 30" none ∧
    atifSonucu db ⟨kh_kanun_5651_ek1.yer, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "375 sayılı KHK geçici m. 30" none := by decide +kernel

/-- ML-A683: 5653 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 227 sayılı KHK ek m. 3 var ∧ 5653 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 227 sayılı KHK ek m. 3 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a683 :
    kh_kanun_5653_m3.atifVar ⟨⟨.khk, 227, none⟩, some ⟨⟨.ek, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5653_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.khk, 227, none⟩, some ⟨⟨.ek, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.khk, 227, none⟩, some ⟨⟨.ek, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5653_m3.yer, ⟨⟨.khk, 227, none⟩, some ⟨⟨.ek, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A833: 4857 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 507 sayılı Kanun m. 2 var ∧ 4857 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 507 sayılı Kanun m. 2 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5362 m. 76) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a833 :
    kh_kanun_4857_m4.atifVar ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4857_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5362 m. 76" none ∧
    atifSonucu db ⟨kh_kanun_4857_m4.yer, ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5362 m. 76" none := by decide +kernel

/-- ML-A834: 5147 sayılı Kanun m. 19 metninden çıkarılan atıf listesinde 507 sayılı Kanun var ∧ 5147 sayılı Kanun m. 19 veri gününde yürürlükte ∧ 507 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5362 m. 76) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a834 :
    kh_kanun_5147_m19.atifVar ⟨⟨.kanun, 507, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5147_m19.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 507, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 507, none⟩, none⟩ veriGunu = .cozuldu "5362 m. 76" none ∧
    atifSonucu db ⟨kh_kanun_5147_m19.yer, ⟨⟨.kanun, 507, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5362 m. 76" none := by decide +kernel

/-- ML-A835: 5174 sayılı Kanun m. 12 metninden çıkarılan atıf listesinde 507 sayılı Kanun m. 125 var ∧ 5174 sayılı Kanun m. 12 veri gününde yürürlükte ∧ 507 sayılı Kanun m. 125 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5362 m. 76) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a835 :
    kh_kanun_5174_m12.atifVar ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 125, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5174_m12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 125, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 125, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5362 m. 76" none ∧
    atifSonucu db ⟨kh_kanun_5174_m12.yer, ⟨⟨.kanun, 507, none⟩, some ⟨⟨.madde, 125, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5362 m. 76" none := by decide +kernel

/-- ML-A908: 4483 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 243 var ∧ 4483 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 243 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 4483 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 245 var ∧ 4483 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 245 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a908 :
    kh_kanun_4483_m2.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 243, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4483_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 243, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 243, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_4483_m2.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 243, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_4483_m2.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4483_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_4483_m2.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A911: 4306 sayılı Kanun geçici m. 1 metninden çıkarılan atıf listesinde 832 sayılı Kanun m. 30 var ∧ 4306 sayılı Kanun geçici m. 1 veri gününde yürürlükte ∧ 832 sayılı Kanun m. 30 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6085 geçici m. 3/5) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 4306 sayılı Kanun geçici m. 1 metninden çıkarılan atıf listesinde 832 sayılı Kanun m. 37 var ∧ 4306 sayılı Kanun geçici m. 1 veri gününde yürürlükte ∧ 832 sayılı Kanun m. 37 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6085 geçici m. 3/5) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a911 :
    kh_kanun_4306_gec1.atifVar ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4306_gec1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6085 geçici m. 3/5" none ∧
    atifSonucu db ⟨kh_kanun_4306_gec1.yer, ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6085 geçici m. 3/5" none ∧
    kh_kanun_4306_gec1.atifVar ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4306_gec1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6085 geçici m. 3/5" none ∧
    atifSonucu db ⟨kh_kanun_4306_gec1.yer, ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6085 geçici m. 3/5" none := by decide +kernel

/-- ML-A633: 492 sayılı Kanun m. 30 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 409 var ∧ 492 sayılı Kanun m. 30 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 409 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a633 :
    kh_kanun_492_m30.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_492_m30.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_492_m30.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A626: 1211 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 245 var ∧ 1211 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 245 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a626 :
    kh_kanun_1211_m21.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1211_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_1211_m21.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A627: 2004 sayılı Kanun m. 159 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 96 var ∧ 2004 sayılı Kanun m. 159 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 96 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a627 :
    kh_kanun_2004_m159.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m159.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_2004_m159.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A628: 2004 sayılı Kanun m. 259 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 96 var ∧ 2004 sayılı Kanun m. 259 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 96 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a628 :
    kh_kanun_2004_m259.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m259.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_2004_m259.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 96, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A629: 2004 sayılı Kanun m. 50 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 25 var ∧ 2004 sayılı Kanun m. 50 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 25 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a629 :
    kh_kanun_2004_m50.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m50.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_2004_m50.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A630: 3867 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 529 var ∧ 3867 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 529 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a630 :
    kh_kanun_3867_m6.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 529, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3867_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 529, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 529, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_3867_m6.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 529, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A631: 4308 sayılı Kanun m. 1 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 465 var ∧ 4308 sayılı Kanun m. 1 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 465 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a631 :
    kh_kanun_4308_m1.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4308_m1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_4308_m1.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A634: 6102 sayılı Kanun m. 1339 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 49 var ∧ 6102 sayılı Kanun m. 1339 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 49 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a634 :
    kh_kanun_6102_m1339.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6102_m1339.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_6102_m1339.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A635: 6102 sayılı Kanun m. 1339 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 53 var ∧ 6102 sayılı Kanun m. 1339 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 53 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a635 :
    kh_kanun_6102_m1339.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6102_m1339.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_6102_m1339.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A636: 7201 sayılı Kanun m. 34 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 409 var ∧ 7201 sayılı Kanun m. 34 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 409 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a636 :
    kh_kanun_7201_m34.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_7201_m34.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_7201_m34.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 409, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A638: 3238 sayılı Kanun m. 12 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 10 var ∧ 3238 sayılı Kanun m. 12 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 10 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a638 :
    kh_kanun_3238_m12.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3238_m12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_3238_m12.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A639: 3269 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 78 var ∧ 3269 sayılı Kanun m. 11 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 78 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a639 :
    kh_kanun_3269_m11.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3269_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_3269_m11.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A641: 4109 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 63 var ∧ 4109 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 63 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 4109 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 64 var ∧ 4109 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 64 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a641 :
    kh_kanun_4109_m6.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4109_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_4109_m6.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none ∧
    kh_kanun_4109_m6.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4109_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_4109_m6.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A642: 4678 sayılı Kanun m. 23 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 5 var ∧ 4678 sayılı Kanun m. 23 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 5 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a642 :
    kh_kanun_4678_m23.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4678_m23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_4678_m23.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A643: 4678 sayılı Kanun m. 23 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 5 var ∧ 4678 sayılı Kanun m. 23 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 5 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a643 :
    kh_kanun_4678_m23.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4678_m23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_4678_m23.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A644: 4678 sayılı Kanun m. 23 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 5 var ∧ 4678 sayılı Kanun m. 23 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 5 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a644 :
    kh_kanun_4678_m23.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4678_m23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_4678_m23.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 5, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A645: 5275 sayılı Kanun m. 117 metninden çıkarılan atıf listesinde 1111 sayılı Kanun m. 39 var ∧ 5275 sayılı Kanun m. 117 veri gününde yürürlükte ∧ 1111 sayılı Kanun m. 39 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7179 m. 63/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a645 :
    kh_kanun_5275_m117.atifVar ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5275_m117.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7179 m. 63/2" none ∧
    atifSonucu db ⟨kh_kanun_5275_m117.yer, ⟨⟨.kanun, 1111, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7179 m. 63/2" none := by decide +kernel

/-- ML-A649: 151 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 1412 sayılı Kanun m. 3 var ∧ 151 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 1412 sayılı Kanun m. 3 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5320 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a649 :
    kh_kanun_151_m7.atifVar ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_151_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5320 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_151_m7.yer, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5320 m. 3/1" none := by decide +kernel

/-- ML-A650: 213 sayılı Kanun m. 151 metninden çıkarılan atıf listesinde 1412 sayılı Kanun m. 88 var ∧ 213 sayılı Kanun m. 151 veri gününde yürürlükte ∧ 1412 sayılı Kanun m. 88 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5320 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a650 :
    kh_kanun_213_m151.atifVar ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_213_m151.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5320 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_213_m151.yer, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 88, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5320 m. 3/1" none := by decide +kernel

/-- ML-A651: 4483 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 1412 sayılı Kanun m. 154 var ∧ 4483 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 1412 sayılı Kanun m. 154 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5320 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a651 :
    kh_kanun_4483_m2.atifVar ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 154, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4483_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 154, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 154, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5320 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_4483_m2.yer, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 154, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5320 m. 3/1" none := by decide +kernel

/-- ML-A653: 4912 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 1412 sayılı Kanun m. 112 var ∧ 4912 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 1412 sayılı Kanun m. 112 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5320 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a653 :
    kh_kanun_4912_m7.atifVar ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 112, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4912_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 112, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 112, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5320 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_4912_m7.yer, ⟨⟨.kanun, 1412, none⟩, some ⟨⟨.madde, 112, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5320 m. 3/1" none := by decide +kernel

/-- ML-A672: 3497 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 1918 sayılı Kanun m. 60 var ∧ 3497 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 1918 sayılı Kanun m. 60 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5607 geçici m. 1/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a672 :
    kh_kanun_3497_m3.atifVar ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3497_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5607 geçici m. 1/1" none ∧
    atifSonucu db ⟨kh_kanun_3497_m3.yer, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 geçici m. 1/1" none := by decide +kernel

/-- ML-A673: 4250 sayılı Kanun m. 24 metninden çıkarılan atıf listesinde 1918 sayılı Kanun m. 25 var ∧ 4250 sayılı Kanun m. 24 veri gününde yürürlükte ∧ 1918 sayılı Kanun m. 25 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5607 geçici m. 1/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a673 :
    kh_kanun_4250_m24.atifVar ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m24.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5607 geçici m. 1/1" none ∧
    atifSonucu db ⟨kh_kanun_4250_m24.yer, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 geçici m. 1/1" none := by decide +kernel

/-- ML-A674: 4250 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 1918 sayılı Kanun m. 14 var ∧ 4250 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 1918 sayılı Kanun m. 14 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5607 geçici m. 1/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a674 :
    kh_kanun_4250_m25.atifVar ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5607 geçici m. 1/1" none ∧
    atifSonucu db ⟨kh_kanun_4250_m25.yer, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 geçici m. 1/1" none := by decide +kernel

/-- ML-A675: 4250 sayılı Kanun m. 37 metninden çıkarılan atıf listesinde 1918 sayılı Kanun m. 14 var ∧ 4250 sayılı Kanun m. 37 veri gününde yürürlükte ∧ 1918 sayılı Kanun m. 14 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5607 geçici m. 1/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a675 :
    kh_kanun_4250_m37.atifVar ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4250_m37.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5607 geçici m. 1/1" none ∧
    atifSonucu db ⟨kh_kanun_4250_m37.yer, ⟨⟨.kanun, 1918, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 geçici m. 1/1" none := by decide +kernel

/-- ML-A695: 3194 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 2613 sayılı Kanun m. 7 var ∧ 3194 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 2613 sayılı Kanun m. 7 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (3402 m. 48) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a695 :
    kh_kanun_3194_m7.atifVar ⟨⟨.kanun, 2613, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3194_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2613, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2613, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "3402 m. 48" none ∧
    atifSonucu db ⟨kh_kanun_3194_m7.yer, ⟨⟨.kanun, 2613, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "3402 m. 48" none := by decide +kernel

/-- ML-A697: 4857 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 2821 sayılı Kanun m. 31 var ∧ 4857 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 2821 sayılı Kanun m. 31 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6356 m. 81/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a697 :
    kh_kanun_4857_m5.atifVar ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4857_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6356 m. 81/2" none ∧
    atifSonucu db ⟨kh_kanun_4857_m5.yer, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6356 m. 81/2" none := by decide +kernel

/-- ML-A699: 5510 sayılı Kanun ek m. 1 metninden çıkarılan atıf listesinde 2821 sayılı Kanun m. 62 var ∧ 5510 sayılı Kanun ek m. 1 veri gününde yürürlükte ∧ 2821 sayılı Kanun m. 62 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6356 m. 81/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a699 :
    kh_kanun_5510_ek1.atifVar ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 62, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5510_ek1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 62, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 62, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6356 m. 81/2" none ∧
    atifSonucu db ⟨kh_kanun_5510_ek1.yer, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 62, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6356 m. 81/2" none := by decide +kernel

/-- ML-A702: 5411 sayılı Kanun m. 102 metninden çıkarılan atıf listesinde 2829 sayılı Kanun m. 8 var ∧ 5411 sayılı Kanun m. 102 veri gününde yürürlükte ∧ 2829 sayılı Kanun m. 8 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a702 :
    kh_kanun_5411_m102.atifVar ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m102.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5411_m102.yer, ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A703: 5411 sayılı Kanun m. 125 metninden çıkarılan atıf listesinde 2829 sayılı Kanun m. 8 var ∧ 5411 sayılı Kanun m. 125 veri gününde yürürlükte ∧ 2829 sayılı Kanun m. 8 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a703 :
    kh_kanun_5411_m125.atifVar ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m125.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5411_m125.yer, ⟨⟨.kanun, 2829, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A712: 4688 sayılı Kanun m. 37 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 54 var ∧ 4688 sayılı Kanun m. 37 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 54 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a712 :
    kh_kanun_4688_m37.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4688_m37.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_4688_m37.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 54, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none := by decide +kernel

/-- ML-A714: 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 21 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 21 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a714 :
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none := by decide +kernel

/-- ML-A715: 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 30 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 30 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 37 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 37 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 40 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 40 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 42 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 42 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 43 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 43 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 44 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 44 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 45 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 45 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 48 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 48 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 65 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 65 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 66 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 66 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 67 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 67 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 68 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 68 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 69 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 69 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 70 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 70 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5846 sayılı Kanun m. 42 metninden çıkarılan atıf listesinde 2908 sayılı Kanun m. 90 var ∧ 5846 sayılı Kanun m. 42 veri gününde yürürlükte ∧ 2908 sayılı Kanun m. 90 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5253 m. 34) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a715 :
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 43, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 44, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 44, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 44, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 44, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 45, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 66, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 68, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 70, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none ∧
    kh_kanun_5846_m42.atifVar ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m42.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5253 m. 34" none ∧
    atifSonucu db ⟨kh_kanun_5846_m42.yer, ⟨⟨.kanun, 2908, none⟩, some ⟨⟨.madde, 90, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5253 m. 34" none := by decide +kernel

/-- ML-A736: 213 sayılı Kanun ek m. 12 metninden çıkarılan atıf listesinde 2978 sayılı Kanun m. 6 var ∧ 213 sayılı Kanun ek m. 12 veri gününde yürürlükte ∧ 2978 sayılı Kanun m. 6 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a736 :
    kh_kanun_213_ek12.atifVar ⟨⟨.kanun, 2978, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_213_ek12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2978, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2978, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_213_ek12.yer, ⟨⟨.kanun, 2978, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A740: 3780 sayılı Kanun m. 68 metninden çıkarılan atıf listesinde 3005 sayılı Kanun m. 6 var ∧ 3780 sayılı Kanun m. 68 veri gününde yürürlükte ∧ 3005 sayılı Kanun m. 6 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a740 :
    kh_kanun_3780_m68.atifVar ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3780_m68.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3780_m68.yer, ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A743: 2954 sayılı Kanun ek m. 1 metninden çıkarılan atıf listesinde 3056 sayılı KHK m. 31 var ∧ 2954 sayılı Kanun ek m. 1 veri gününde yürürlükte ∧ 3056 sayılı KHK m. 31 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a743 :
    kh_kanun_2954_ek1.atifVar ⟨⟨.khk, 3056, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2954_ek1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.khk, 3056, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.khk, 3056, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2954_ek1.yer, ⟨⟨.khk, 3056, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A785: 2022 sayılı Kanun geçici m. 2 metninden çıkarılan atıf listesinde 3816 sayılı Kanun m. 2 var ∧ 2022 sayılı Kanun geçici m. 2 veri gününde yürürlükte ∧ 3816 sayılı Kanun m. 2 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a785 :
    kh_kanun_2022_gec2.atifVar ⟨⟨.kanun, 3816, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2022_gec2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3816, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3816, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2022_gec2.yer, ⟨⟨.kanun, 3816, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A790: 2918 sayılı Kanun m. 125 metninden çıkarılan atıf listesinde 3984 sayılı Kanun m. 4 var ∧ 2918 sayılı Kanun m. 125 veri gününde yürürlükte ∧ 3984 sayılı Kanun m. 4 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6112 Geçici m. 6) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a790 :
    kh_kanun_2918_m125.atifVar ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2918_m125.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6112 Geçici m. 6" none ∧
    atifSonucu db ⟨kh_kanun_2918_m125.yer, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6112 Geçici m. 6" none := by decide +kernel

/-- ML-A793: 5411 sayılı Kanun m. 134 metninden çıkarılan atıf listesinde 3984 sayılı Kanun geçici m. 6 var ∧ 5411 sayılı Kanun m. 134 veri gününde yürürlükte ∧ 3984 sayılı Kanun geçici m. 6 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6112 Geçici m. 6) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a793 :
    kh_kanun_5411_m134.atifVar ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m134.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6112 Geçici m. 6" none ∧
    atifSonucu db ⟨kh_kanun_5411_m134.yer, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6112 Geçici m. 6" none := by decide +kernel

/-- ML-A794: 5411 sayılı Kanun m. 134 metninden çıkarılan atıf listesinde 3984 sayılı Kanun geçici m. 6 var ∧ 5411 sayılı Kanun m. 134 veri gününde yürürlükte ∧ 3984 sayılı Kanun geçici m. 6 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6112 Geçici m. 6) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a794 :
    kh_kanun_5411_m134.atifVar ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m134.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6112 Geçici m. 6" none ∧
    atifSonucu db ⟨kh_kanun_5411_m134.yer, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6112 Geçici m. 6" none := by decide +kernel

/-- ML-A795: 5627 sayılı Kanun m. 10 metninden çıkarılan atıf listesinde 3984 sayılı Kanun m. 6 var ∧ 5627 sayılı Kanun m. 10 veri gününde yürürlükte ∧ 3984 sayılı Kanun m. 6 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6112 Geçici m. 6) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a795 :
    kh_kanun_5627_m10.atifVar ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5627_m10.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6112 Geçici m. 6" none ∧
    atifSonucu db ⟨kh_kanun_5627_m10.yer, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6112 Geçici m. 6" none := by decide +kernel

/-- ML-A796: 5627 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 3984 sayılı Kanun m. 31 var ∧ 5627 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 3984 sayılı Kanun m. 31 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6112 Geçici m. 6) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a796 :
    kh_kanun_5627_m6.atifVar ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5627_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6112 Geçici m. 6" none ∧
    atifSonucu db ⟨kh_kanun_5627_m6.yer, ⟨⟨.kanun, 3984, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6112 Geçici m. 6" none := by decide +kernel

/-- ML-A801: 4603 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 29 var ∧ 4603 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 29 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a801 :
    kh_kanun_4603_m3.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4603_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_4603_m3.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none := by decide +kernel

/-- ML-A803: 5464 sayılı Kanun m. 26 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 10 var ∧ 5464 sayılı Kanun m. 26 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 10 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a803 :
    kh_kanun_5464_m26.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5464_m26.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_5464_m26.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none := by decide +kernel

/-- ML-A804: 5684 sayılı Kanun m. 23 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 4/A var ∧ 5684 sayılı Kanun m. 23 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 4/A veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a804 :
    kh_kanun_5684_m23.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 4, 1⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5684_m23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 4, 1⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 4, 1⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_5684_m23.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 4, 1⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none := by decide +kernel

/-- ML-A806: 4603 sayılı Kanun m. 1 metninden çıkarılan atıf listesinde 4389 sayılı Kanun m. 13 var ∧ 4603 sayılı Kanun m. 1 veri gününde yürürlükte ∧ 4389 sayılı Kanun m. 13 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a806 :
    kh_kanun_4603_m1.atifVar ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4603_m1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_4603_m1.yer, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 13, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none := by decide +kernel

/-- ML-A808: 5271 sayılı Kanun m. 100 metninden çıkarılan atıf listesinde 4389 sayılı Kanun m. 22 var ∧ 5271 sayılı Kanun m. 100 veri gününde yürürlükte ∧ 4389 sayılı Kanun m. 22 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a808 :
    kh_kanun_5271_m100.atifVar ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5271_m100.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_5271_m100.yer, ⟨⟨.kanun, 4389, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none := by decide +kernel

/-- ML-A859: 6802 sayılı Kanun m. 29 metninden çıkarılan atıf listesinde 5422 sayılı Kanun m. 8 var ∧ 6802 sayılı Kanun m. 29 veri gününde yürürlükte ∧ 5422 sayılı Kanun m. 8 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5520 geçici m. 1/5) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a859 :
    kh_kanun_6802_m29.atifVar ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6802_m29.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5520 geçici m. 1/5" none ∧
    atifSonucu db ⟨kh_kanun_6802_m29.yer, ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5520 geçici m. 1/5" none := by decide +kernel

/-- ML-A860: 7462 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 5422 sayılı Kanun m. 8 var ∧ 7462 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 5422 sayılı Kanun m. 8 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5520 geçici m. 1/5) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a860 :
    kh_kanun_7462_m8.atifVar ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_7462_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5520 geçici m. 1/5" none ∧
    atifSonucu db ⟨kh_kanun_7462_m8.yer, ⟨⟨.kanun, 5422, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5520 geçici m. 1/5" none := by decide +kernel

/-- ML-A862: 4857 sayılı Kanun m. 92 metninden çıkarılan atıf listesinde 5521 sayılı Kanun m. 8 var ∧ 4857 sayılı Kanun m. 92 veri gününde yürürlükte ∧ 5521 sayılı Kanun m. 8 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7036 m. 10/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a862 :
    kh_kanun_4857_m92.atifVar ⟨⟨.kanun, 5521, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4857_m92.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5521, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5521, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7036 m. 10/2" none ∧
    atifSonucu db ⟨kh_kanun_4857_m92.yer, ⟨⟨.kanun, 5521, none⟩, some ⟨⟨.madde, 8, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7036 m. 10/2" none := by decide +kernel

/-- ML-A868: 1117 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 5680 sayılı Kanun m. 24 var ∧ 1117 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 5680 sayılı Kanun m. 24 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a868 :
    kh_kanun_1117_m8.atifVar ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1117_m8.yer, ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A869: 5846 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 5680 sayılı Kanun m. 3 var ∧ 5846 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 5680 sayılı Kanun m. 3 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a869 :
    kh_kanun_5846_m7.atifVar ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5846_m7.yer, ⟨⟨.kanun, 5680, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A884: 1581 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 42 var ∧ 1581 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 42 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a884 :
    kh_kanun_1581_m21.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1581_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_1581_m21.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A885: 4046 sayılı Kanun m. 37 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 823 var ∧ 4046 sayılı Kanun m. 37 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 823 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a885 :
    kh_kanun_4046_m37.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 823, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4046_m37.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 823, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 823, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_4046_m37.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 823, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A886: 4603 sayılı Kanun m. 1 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 277 var ∧ 4603 sayılı Kanun m. 1 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 277 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a886 :
    kh_kanun_4603_m1.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 277, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4603_m1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 277, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 277, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_4603_m1.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 277, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A889: 5411 sayılı Kanun m. 127 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 341 var ∧ 5411 sayılı Kanun m. 127 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 341 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a889 :
    kh_kanun_5411_m127.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m127.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_5411_m127.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A890: 5411 sayılı Kanun m. 134 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 324 var ∧ 5411 sayılı Kanun m. 134 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 324 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a890 :
    kh_kanun_5411_m134.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 324, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m134.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 324, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 324, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_5411_m134.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 324, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A896: 775 sayılı Kanun m. 40 metninden çıkarılan atıf listesinde 6830 sayılı Kanun m. 23 var ∧ 775 sayılı Kanun m. 40 veri gününde yürürlükte ∧ 6830 sayılı Kanun m. 23 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (2942 m. 41) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a896 :
    kh_kanun_775_m40.atifVar ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_775_m40.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "2942 m. 41" none ∧
    atifSonucu db ⟨kh_kanun_775_m40.yer, ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "2942 m. 41" none := by decide +kernel

/-- ML-A895: 2634 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 6830 sayılı Kanun m. 30 var ∧ 2634 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 6830 sayılı Kanun m. 30 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (2942 m. 41) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a895 :
    kh_kanun_2634_m8.atifVar ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2634_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "2942 m. 41" none ∧
    atifSonucu db ⟨kh_kanun_2634_m8.yer, ⟨⟨.kanun, 6830, none⟩, some ⟨⟨.madde, 30, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "2942 m. 41" none := by decide +kernel

/-- ML-A898: 1581 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 7397 sayılı Kanun m. 9 var ∧ 1581 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 7397 sayılı Kanun m. 9 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5684 m. 37/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a898 :
    kh_kanun_1581_m21.atifVar ⟨⟨.kanun, 7397, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1581_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 7397, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 7397, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5684 m. 37/1" none ∧
    atifSonucu db ⟨kh_kanun_1581_m21.yer, ⟨⟨.kanun, 7397, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5684 m. 37/1" none := by decide +kernel

/-- ML-A55: 5996 sayılı Kanun m. 37 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 16 var ∧ 5996 sayılı Kanun m. 37 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 16 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a55 :
    kh_kanun_5996_m37.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5996_m37.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_5996_m37.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none := by decide +kernel

/-- ML-A56: 5996 sayılı Kanun m. 39 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 16 var ∧ 5996 sayılı Kanun m. 39 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 16 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a56 :
    kh_kanun_5996_m39.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5996_m39.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_5996_m39.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 16, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none := by decide +kernel

/-- ML-A57: 5941 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 710 var ∧ 5941 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 710 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a57 :
    kh_kanun_5941_m8.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 710, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5941_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 710, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 710, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_5941_m8.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 710, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A58: 5464 sayılı Kanun m. 44 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 22 var ∧ 5464 sayılı Kanun m. 44 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 22 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5464 sayılı Kanun m. 44 metninden çıkarılan atıf listesinde 4077 sayılı Kanun m. 23 var ∧ 5464 sayılı Kanun m. 44 veri gününde yürürlükte ∧ 4077 sayılı Kanun m. 23 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6502 m. 86) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a58 :
    kh_kanun_5464_m44.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5464_m44.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_5464_m44.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none ∧
    kh_kanun_5464_m44.atifVar ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5464_m44.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6502 m. 86" none ∧
    atifSonucu db ⟨kh_kanun_5464_m44.yer, ⟨⟨.kanun, 4077, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6502 m. 86" none := by decide +kernel

/-- ML-A59: 5449 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 47 var ∧ 5449 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 47 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a59 :
    kh_kanun_5449_m25.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5449_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_5449_m25.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 47, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A60: 5449 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 48 var ∧ 5449 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 48 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5449 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 49 var ∧ 5449 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 49 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a60 :
    kh_kanun_5449_m25.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5449_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_5449_m25.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 48, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none ∧
    kh_kanun_5449_m25.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5449_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_5449_m25.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A62: 5362 sayılı Kanun m. 63 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 1463 var ∧ 5362 sayılı Kanun m. 63 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 1463 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a62 :
    kh_kanun_5362_m63.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1463, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5362_m63.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1463, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1463, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_5362_m63.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1463, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A63: 5363 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 1319 var ∧ 5363 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 1319 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a63 :
    kh_kanun_5363_m3.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1319, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5363_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1319, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1319, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_5363_m3.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 1319, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A64: 5312 sayılı Kanun m. 19 metninden çıkarılan atıf listesinde 3056 sayılı Kanun m. 11/A var ∧ 5312 sayılı Kanun m. 19 veri gününde yürürlükte ∧ 3056 sayılı Kanun m. 11/A veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a64 :
    kh_kanun_5312_m19.atifVar ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 11, 1⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5312_m19.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 11, 1⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 11, 1⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5312_m19.yer, ⟨⟨.kanun, 3056, none⟩, some ⟨⟨.madde, 11, 1⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A79: 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 414 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 414 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 415 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 415 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 416 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 416 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 421 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 421 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 423 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 423 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 429 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 429 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 430 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 430 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 435 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 435 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5187 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 436 var ∧ 5187 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 436 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a79 :
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 414, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 414, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 414, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 414, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 415, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 415, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 415, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 415, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 416, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 416, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 416, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 416, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 421, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 421, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 421, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 421, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 423, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 423, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 423, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 423, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 429, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 429, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 429, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 429, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 430, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 430, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 430, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 430, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 435, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 435, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 435, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 435, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_5187_m21.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 436, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 436, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 436, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m21.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 436, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A80: 5187 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 146 var ∧ 5187 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 146 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a80 :
    kh_kanun_5187_m25.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 146, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 146, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 146, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m25.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 146, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A81: 5187 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 153 var ∧ 5187 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 153 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a81 :
    kh_kanun_5187_m25.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 153, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 153, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 153, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m25.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 153, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A82: 5187 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 155 var ∧ 5187 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 155 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a82 :
    kh_kanun_5187_m25.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 155, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 155, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 155, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m25.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 155, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A83: 5187 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 765 sayılı Kanun m. 311 var ∧ 5187 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 765 sayılı Kanun m. 311 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a83 :
    kh_kanun_5187_m25.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 311, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5187_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 311, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 311, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_5187_m25.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.madde, 311, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A86: 4959 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 4422 sayılı Kanun m. 7 var ∧ 4959 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 4422 sayılı Kanun m. 7 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a86 :
    kh_kanun_4959_m6.atifVar ⟨⟨.kanun, 4422, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4959_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4422, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4422, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4959_m6.yer, ⟨⟨.kanun, 4422, none⟩, some ⟨⟨.madde, 7, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A88: 3713 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 4926 sayılı Kanun var ∧ 3713 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a88 :
    kh_kanun_3713_m4.atifVar ⟨⟨.kanun, 4926, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_3713_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_3713_m4.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none := by decide +kernel

/-- ML-A90: 2839 sayılı Kanun m. 19 metninden çıkarılan atıf listesinde 1402 sayılı Kanun m. 2 var ∧ 2839 sayılı Kanun m. 19 veri gününde yürürlükte ∧ 1402 sayılı Kanun m. 2 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a90 :
    kh_kanun_2839_m19.atifVar ⟨⟨.kanun, 1402, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2839_m19.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1402, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1402, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2839_m19.yer, ⟨⟨.kanun, 1402, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A92: 2813 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 245 var ∧ 2813 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 245 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a92 :
    kh_kanun_2813_m8.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2813_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_2813_m8.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A93: 2330 sayılı Kanun m. 9 metninden çıkarılan atıf listesinde 644 sayılı Kanun m. 22 var ∧ 2330 sayılı Kanun m. 9 veri gününde yürürlükte ∧ 644 sayılı Kanun m. 22 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a93 :
    kh_kanun_2330_m9.atifVar ⟨⟨.kanun, 644, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2330_m9.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 644, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 644, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2330_m9.yer, ⟨⟨.kanun, 644, none⟩, some ⟨⟨.madde, 22, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A97: 4688 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde 2821 sayılı Kanun m. 14 var ∧ 4688 sayılı Kanun m. 11 veri gününde yürürlükte ∧ 2821 sayılı Kanun m. 14 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6356 m. 81/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a97 :
    kh_kanun_4688_m11.atifVar ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4688_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6356 m. 81/2" none ∧
    atifSonucu db ⟨kh_kanun_4688_m11.yer, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6356 m. 81/2" none := by decide +kernel

/-- ML-A98: 4688 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde 2821 sayılı Kanun m. 52 var ∧ 4688 sayılı Kanun m. 11 veri gününde yürürlükte ∧ 2821 sayılı Kanun m. 52 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6356 m. 81/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a98 :
    kh_kanun_4688_m11.atifVar ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 52, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4688_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 52, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 52, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6356 m. 81/2" none ∧
    atifSonucu db ⟨kh_kanun_4688_m11.yer, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 52, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6356 m. 81/2" none := by decide +kernel

/-- ML-A985: 5015 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde 406 sayılı Kanun m. 11 var ∧ 5015 sayılı Kanun m. 11 veri gününde yürürlükte ∧ 406 sayılı Kanun m. 11 veri gününde mülga ∧ kayıtlı yollama (5809 m. 65) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a985 :
    kh_kanun_5015_m11.atifVar ⟨⟨.kanun, 406, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5015_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 406, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 406, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5809 m. 65" none ∧
    atifSonucu db ⟨kh_kanun_5015_m11.yer, ⟨⟨.kanun, 406, none⟩, some ⟨⟨.madde, 11, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5809 m. 65" none := by decide +kernel

/-- ML-A1072: 991 sayılı Kanun ek m. 2 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 63 var ∧ 991 sayılı Kanun ek m. 2 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 63 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1072 :
    kh_kanun_991_ek2.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_991_ek2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_991_ek2.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 63, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1019: 1136 sayılı Kanun m. 190 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 140 var ∧ 1136 sayılı Kanun m. 190 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 140 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1019 :
    kh_kanun_1136_m190.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1136_m190.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_1136_m190.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1020: 1475 sayılı Kanun m. 14 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 60 var ∧ 1475 sayılı Kanun m. 14 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 60 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1020 :
    kh_kanun_1475_m14.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1475_m14.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_1475_m14.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 60, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1023: 3308 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 23 var ∧ 3308 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 23 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1023 :
    kh_kanun_3308_m25.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3308_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_3308_m25.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 23, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1024: 3308 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 24 var ∧ 3308 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 24 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1024 :
    kh_kanun_3308_m25.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3308_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_3308_m25.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1025: 3308 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 35 var ∧ 3308 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 35 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1025 :
    kh_kanun_3308_m25.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3308_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_3308_m25.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1026: 3308 sayılı Kanun m. 25 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 42 var ∧ 3308 sayılı Kanun m. 25 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 42 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1026 :
    kh_kanun_3308_m25.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3308_m25.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_3308_m25.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 42, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A1029: 4572 sayılı Kanun m. 8 metninden çıkarılan atıf listesinde 506 sayılı Kanun ek m. 24 var ∧ 4572 sayılı Kanun m. 8 veri gününde yürürlükte ∧ 506 sayılı Kanun ek m. 24 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1029 :
    kh_kanun_4572_m8.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4572_m8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_4572_m8.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.ek, 24, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A916: 3308 sayılı Kanun m. 12 metninden çıkarılan atıf listesinde 1475 sayılı Kanun m. 69 var ∧ 3308 sayılı Kanun m. 12 veri gününde yürürlükte ∧ 1475 sayılı Kanun m. 69 veri gününde mülga ∧ kayıtlı yollama (4857 geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a916 :
    kh_kanun_3308_m12.atifVar ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3308_m12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "4857 geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_3308_m12.yer, ⟨⟨.kanun, 1475, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "4857 geçici m. 1" none := by decide +kernel

/-- ML-A1074: 1117 sayılı Kanun ek m. 2 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 426 var ∧ 1117 sayılı Kanun ek m. 2 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 426 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1074 :
    kh_kanun_1117_ek2.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_ek2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1117_ek2.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A1075: 1117 sayılı Kanun ek m. 2 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 426 var ∧ 1117 sayılı Kanun ek m. 2 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 426 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1075 :
    kh_kanun_1117_ek2.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_ek2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1117_ek2.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A1076: 2918 sayılı Kanun m. 83 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 565 var ∧ 2918 sayılı Kanun m. 83 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 565 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1076 :
    kh_kanun_2918_m83.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2918_m83.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_2918_m83.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A1106: 657 sayılı Kanun m. 77 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 31 var ∧ 657 sayılı Kanun m. 77 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 31 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1106 :
    kh_kanun_657_m77.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m77.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_657_m77.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1107: 926 sayılı Kanun ek m. 10 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 31 var ∧ 926 sayılı Kanun ek m. 10 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 31 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1107 :
    kh_kanun_926_ek10.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_926_ek10.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_926_ek10.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1079: 2937 sayılı Kanun m. 31 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 32 var ∧ 2937 sayılı Kanun m. 31 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1079 :
    kh_kanun_2937_m31.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2937_m31.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_2937_m31.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1084: 3160 sayılı Kanun m. 15 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 32 var ∧ 3160 sayılı Kanun m. 15 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1084 :
    kh_kanun_3160_m15.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3160_m15.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_3160_m15.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1085: 3160 sayılı Kanun m. 15 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 36 var ∧ 3160 sayılı Kanun m. 15 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 36 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1085 :
    kh_kanun_3160_m15.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3160_m15.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_3160_m15.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1086: 3269 sayılı Kanun m. 17 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 32 var ∧ 3269 sayılı Kanun m. 17 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1086 :
    kh_kanun_3269_m17.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3269_m17.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_3269_m17.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1087: 3292 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 67 var ∧ 3292 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 67 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1087 :
    kh_kanun_3292_m3.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3292_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_3292_m3.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 67, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1088: 3466 sayılı Kanun m. 26 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 32 var ∧ 3466 sayılı Kanun m. 26 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1088 :
    kh_kanun_3466_m26.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3466_m26.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_3466_m26.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1089: 3671 sayılı Kanun geçici m. 8 metninden çıkarılan atıf listesinde 5434 sayılı Kanun ek m. 68 var ∧ 3671 sayılı Kanun geçici m. 8 veri gününde yürürlükte ∧ 5434 sayılı Kanun ek m. 68 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1089 :
    kh_kanun_3671_gec8.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3671_gec8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_3671_gec8.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1093: 4678 sayılı Kanun m. 18 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 32 var ∧ 4678 sayılı Kanun m. 18 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1093 :
    kh_kanun_4678_m18.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4678_m18.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_4678_m18.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1094: 4678 sayılı Kanun m. 18 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 36 var ∧ 4678 sayılı Kanun m. 18 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 36 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1094 :
    kh_kanun_4678_m18.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4678_m18.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_4678_m18.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1095: 4691 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 5434 sayılı Kanun m. 31 var ∧ 4691 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 5434 sayılı Kanun m. 31 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1095 :
    kh_kanun_4691_m7.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4691_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_4691_m7.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.madde, 31, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1096: 5176 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 5434 sayılı Kanun ek m. 68 var ∧ 5176 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 5434 sayılı Kanun ek m. 68 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1096 :
    kh_kanun_5176_m2.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5176_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5176_m2.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 68, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A1151: 5520 sayılı Kanun m. 12 metninden çıkarılan atıf listesinde 3226 sayılı Kanun var ∧ 5520 sayılı Kanun m. 12 veri gününde yürürlükte ∧ 3226 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (6361 m. 52/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1151 :
    kh_kanun_5520_m12.atifVar ⟨⟨.kanun, 3226, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5520_m12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3226, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3226, none⟩, none⟩ veriGunu = .cozuldu "6361 m. 52/2" none ∧
    atifSonucu db ⟨kh_kanun_5520_m12.yer, ⟨⟨.kanun, 3226, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "6361 m. 52/2" none := by decide +kernel

/-- ML-A1152: 5520 sayılı Kanun m. 12 metninden çıkarılan atıf listesinde 90 sayılı KHK var ∧ 5520 sayılı Kanun m. 12 veri gününde yürürlükte ∧ 90 sayılı KHK veri gününde mülga ∧ kayıtlı yollama (6361 m. 52/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1152 :
    kh_kanun_5520_m12.atifVar ⟨⟨.khk, 90, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5520_m12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.khk, 90, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.khk, 90, none⟩, none⟩ veriGunu = .cozuldu "6361 m. 52/2" none ∧
    atifSonucu db ⟨kh_kanun_5520_m12.yer, ⟨⟨.khk, 90, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "6361 m. 52/2" none := by decide +kernel

/-- ML-A1153: 6802 sayılı Kanun m. 28 metninden çıkarılan atıf listesinde 3226 sayılı Kanun var ∧ 6802 sayılı Kanun m. 28 veri gününde yürürlükte ∧ 3226 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (6361 m. 52/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1153 :
    kh_kanun_6802_m28.atifVar ⟨⟨.kanun, 3226, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_6802_m28.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3226, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3226, none⟩, none⟩ veriGunu = .cozuldu "6361 m. 52/2" none ∧
    atifSonucu db ⟨kh_kanun_6802_m28.yer, ⟨⟨.kanun, 3226, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "6361 m. 52/2" none := by decide +kernel

/-- ML-A1154: 6802 sayılı Kanun m. 28 metninden çıkarılan atıf listesinde 90 sayılı KHK var ∧ 6802 sayılı Kanun m. 28 veri gününde yürürlükte ∧ 90 sayılı KHK veri gününde mülga ∧ kayıtlı yollama (6361 m. 52/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1154 :
    kh_kanun_6802_m28.atifVar ⟨⟨.khk, 90, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_6802_m28.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.khk, 90, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.khk, 90, none⟩, none⟩ veriGunu = .cozuldu "6361 m. 52/2" none ∧
    atifSonucu db ⟨kh_kanun_6802_m28.yer, ⟨⟨.khk, 90, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "6361 m. 52/2" none := by decide +kernel

/-- ML-A1158: 2935 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde Anayasa m. 91 var ∧ 2935 sayılı Kanun m. 4 veri gününde yürürlükte ∧ Anayasa m. 91 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1158 :
    kh_kanun_2935_m4.atifVar ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2935_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2935_m4.yer, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 91, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1157: 2935 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde Anayasa m. 121 var ∧ 2935 sayılı Kanun m. 11 veri gününde yürürlükte ∧ Anayasa m. 121 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1157 :
    kh_kanun_2935_m11.atifVar ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 121, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2935_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 121, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 121, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2935_m11.yer, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 121, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1159: 3346 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde Anayasa m. 162 var ∧ 3346 sayılı Kanun m. 2 veri gününde yürürlükte ∧ Anayasa m. 162 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1159 :
    kh_kanun_3346_m2.atifVar ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 162, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3346_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 162, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 162, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3346_m2.yer, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 162, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1163: 3713 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde Anayasa m. 120 var ∧ 3713 sayılı Kanun m. 4 veri gününde yürürlükte ∧ Anayasa m. 120 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1163 :
    kh_kanun_3713_m4.atifVar ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 120, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3713_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 120, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 120, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3713_m4.yer, ⟨⟨.anayasa, 2709, none⟩, some ⟨⟨.madde, 120, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1180: 4539 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 465 var ∧ 4539 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 465 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 4539 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 468 var ∧ 4539 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 468 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1180 :
    kh_kanun_4539_m3.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4539_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_4539_m3.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 465, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none ∧
    kh_kanun_4539_m3.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 468, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4539_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 468, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 468, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_4539_m3.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 468, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A99: 4688 sayılı Kanun m. 16 metninden çıkarılan atıf listesinde 2821 sayılı Kanun m. 24 var ∧ 4688 sayılı Kanun m. 16 veri gününde yürürlükte ∧ 2821 sayılı Kanun m. 24 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6356 m. 81/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a99 :
    kh_kanun_4688_m16.atifVar ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4688_m16.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6356 m. 81/2" none ∧
    atifSonucu db ⟨kh_kanun_4688_m16.yer, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6356 m. 81/2" none := by decide +kernel

/-- ML-A100: 4688 sayılı Kanun m. 40 metninden çıkarılan atıf listesinde 2821 sayılı Kanun m. 46 var ∧ 4688 sayılı Kanun m. 40 veri gününde yürürlükte ∧ 2821 sayılı Kanun m. 46 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6356 m. 81/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a100 :
    kh_kanun_4688_m40.atifVar ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4688_m40.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6356 m. 81/2" none ∧
    atifSonucu db ⟨kh_kanun_4688_m40.yer, ⟨⟨.kanun, 2821, none⟩, some ⟨⟨.madde, 46, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6356 m. 81/2" none := by decide +kernel

/-- ML-A101: 6458 sayılı Kanun m. 27 metninden çıkarılan atıf listesinde 4817 sayılı Kanun m. 10 var ∧ 6458 sayılı Kanun m. 27 veri gününde yürürlükte ∧ 4817 sayılı Kanun m. 10 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6735 m. 26/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a101 :
    kh_kanun_6458_m27.atifVar ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6458_m27.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6735 m. 26/1" none ∧
    atifSonucu db ⟨kh_kanun_6458_m27.yer, ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 10, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6735 m. 26/1" none := by decide +kernel

/-- ML-A102: 6458 sayılı Kanun m. 60 metninden çıkarılan atıf listesinde 4817 sayılı Kanun m. 21 var ∧ 6458 sayılı Kanun m. 60 veri gününde yürürlükte ∧ 4817 sayılı Kanun m. 21 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6735 m. 26/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a102 :
    kh_kanun_6458_m60.atifVar ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6458_m60.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6735 m. 26/1" none ∧
    atifSonucu db ⟨kh_kanun_6458_m60.yer, ⟨⟨.kanun, 4817, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6735 m. 26/1" none := by decide +kernel

/-- ML-A103: 2797 sayılı Kanun m. 14 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 186 var ∧ 2797 sayılı Kanun m. 14 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 186 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a103 :
    kh_kanun_2797_m14.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 186, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2797_m14.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 186, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 186, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_2797_m14.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 186, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A108: 5627 sayılı Kanun m. 10 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 65 var ∧ 5627 sayılı Kanun m. 10 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 65 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a108 :
    kh_kanun_5627_m10.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5627_m10.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_5627_m10.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A109: 6102 sayılı Kanun m. 332 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 12 var ∧ 6102 sayılı Kanun m. 332 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 12 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a109 :
    kh_kanun_6102_m332.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6102_m332.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_6102_m332.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A112: 3568 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 2499 sayılı Kanun ek m. 1 var ∧ 3568 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 2499 sayılı Kanun ek m. 1 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a112 :
    kh_kanun_3568_m6.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.ek, 1, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3568_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.ek, 1, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.ek, 1, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_3568_m6.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.ek, 1, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A113: 195 sayılı Kanun m. 31 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 37 var ∧ 195 sayılı Kanun m. 31 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 37 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a113 :
    kh_kanun_195_m31.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_195_m31.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_195_m31.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A114: 4646 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 6762 sayılı Kanun m. 275 var ∧ 4646 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 6762 sayılı Kanun m. 275 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6103 m. 7/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a114 :
    kh_kanun_4646_m4.atifVar ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 275, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4646_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 275, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 275, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6103 m. 7/1" none ∧
    atifSonucu db ⟨kh_kanun_4646_m4.yer, ⟨⟨.kanun, 6762, none⟩, some ⟨⟨.madde, 275, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6103 m. 7/1" none := by decide +kernel

/-- ML-A115: 5684 sayılı Kanun m. 22 metninden çıkarılan atıf listesinde 1086 sayılı Kanun m. 245 var ∧ 5684 sayılı Kanun m. 22 veri gününde yürürlükte ∧ 1086 sayılı Kanun m. 245 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a115 :
    kh_kanun_5684_m22.atifVar ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5684_m22.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_5684_m22.yer, ⟨⟨.kanun, 1086, none⟩, some ⟨⟨.madde, 245, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-A117: 6245 sayılı Kanun m. 50 metninden çıkarılan atıf listesinde 1738 sayılı Kanun m. 3 var ∧ 6245 sayılı Kanun m. 50 veri gününde yürürlükte ∧ 1738 sayılı Kanun m. 3 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a117 :
    kh_kanun_6245_m50.atifVar ⟨⟨.kanun, 1738, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6245_m50.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1738, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1738, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6245_m50.yer, ⟨⟨.kanun, 1738, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A118: 657 sayılı Kanun m. 68 metninden çıkarılan atıf listesinde 217 sayılı KHK m. 2 var ∧ 657 sayılı Kanun m. 68 veri gününde yürürlükte ∧ 217 sayılı KHK m. 2 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (375 sayılı KHK geçici m. 30) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a118 :
    kh_kanun_657_m68.atifVar ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m68.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "375 sayılı KHK geçici m. 30" none ∧
    atifSonucu db ⟨kh_kanun_657_m68.yer, ⟨⟨.khk, 217, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "375 sayılı KHK geçici m. 30" none := by decide +kernel

/-- ML-A127: 5809 sayılı Kanun m. 60 metninden çıkarılan atıf listesinde 4703 sayılı Kanun m. 12 var ∧ 5809 sayılı Kanun m. 60 veri gününde yürürlükte ∧ 4703 sayılı Kanun m. 12 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (7223 m. 25/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a127 :
    kh_kanun_5809_m60.atifVar ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5809_m60.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7223 m. 25/2" none ∧
    atifSonucu db ⟨kh_kanun_5809_m60.yer, ⟨⟨.kanun, 4703, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7223 m. 25/2" none := by decide +kernel

/-- ML-A129: 2004 sayılı Kanun m. 45 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 38/A var ∧ 2004 sayılı Kanun m. 45 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 38/A veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a129 :
    kh_kanun_2004_m45.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m45.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_2004_m45.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A130: 2004 sayılı Kanun m. 128 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 38/A var ∧ 2004 sayılı Kanun m. 128 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 38/A veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a130 :
    kh_kanun_2004_m128.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m128.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_2004_m128.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A131: 2004 sayılı Kanun m. 134 metninden çıkarılan atıf listesinde 2499 sayılı Kanun m. 38/A var ∧ 2004 sayılı Kanun m. 134 veri gününde yürürlükte ∧ 2499 sayılı Kanun m. 38/A veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6362 m. 139) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a131 :
    kh_kanun_2004_m134.atifVar ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m134.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩ veriGunu = .cozuldu "6362 m. 139" none ∧
    atifSonucu db ⟨kh_kanun_2004_m134.yer, ⟨⟨.kanun, 2499, none⟩, some ⟨⟨.madde, 38, 1⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6362 m. 139" none := by decide +kernel

/-- ML-A134: 2942 sayılı Kanun m. 33 metninden çıkarılan atıf listesinde 765 sayılı Kanun ek m. 2 var ∧ 2942 sayılı Kanun m. 33 veri gününde yürürlükte ∧ 765 sayılı Kanun ek m. 2 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a134 :
    kh_kanun_2942_m33.atifVar ⟨⟨.kanun, 765, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2942_m33.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_2942_m33.yer, ⟨⟨.kanun, 765, none⟩, some ⟨⟨.ek, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A135: 5510 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 818 sayılı Kanun m. 4 var ∧ 5510 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 818 sayılı Kanun m. 4 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6101 m. 8/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a135 :
    kh_kanun_5510_m3.atifVar ⟨⟨.kanun, 818, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5510_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 818, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 818, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6101 m. 8/1" none ∧
    atifSonucu db ⟨kh_kanun_5510_m3.yer, ⟨⟨.kanun, 818, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6101 m. 8/1" none := by decide +kernel

/-- ML-A139: 1164 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 832 sayılı Kanun m. 40 var ∧ 1164 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 832 sayılı Kanun m. 40 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama (6085 geçici m. 3/5) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a139 :
    kh_kanun_1164_m6.atifVar ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1164_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "6085 geçici m. 3/5" none ∧
    atifSonucu db ⟨kh_kanun_1164_m6.yer, ⟨⟨.kanun, 832, none⟩, some ⟨⟨.madde, 40, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "6085 geçici m. 3/5" none := by decide +kernel

/-- ML-A1194: 1593 sayılı Kanun m. 131 metninden çıkarılan atıf listesinde 1593 sayılı Kanun m. 128 var ∧ 1593 sayılı Kanun m. 131 veri gününde yürürlükte ∧ 1593 sayılı Kanun m. 128 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1194 :
    kh_kanun_1593_m131.atifVar ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 128, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_m131.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 128, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 128, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1593_m131.yer, ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 128, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-A1196: 1593 sayılı Kanun m. 185 metninden çıkarılan atıf listesinde 1593 sayılı Kanun m. 183 var ∧ 1593 sayılı Kanun m. 185 veri gününde yürürlükte ∧ 1593 sayılı Kanun m. 183 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1196 :
    kh_kanun_1593_m185.atifVar ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_m185.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1593_m185.yer, ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1197: 1593 sayılı Kanun m. 186 metninden çıkarılan atıf listesinde 1593 sayılı Kanun m. 183 var ∧ 1593 sayılı Kanun m. 186 veri gününde yürürlükte ∧ 1593 sayılı Kanun m. 183 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1197 :
    kh_kanun_1593_m186.atifVar ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_m186.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1593_m186.yer, ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1198: 1593 sayılı Kanun m. 194 metninden çıkarılan atıf listesinde 1593 sayılı Kanun m. 183 var ∧ 1593 sayılı Kanun m. 194 veri gününde yürürlükte ∧ 1593 sayılı Kanun m. 183 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1198 :
    kh_kanun_1593_m194.atifVar ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_m194.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1593_m194.yer, ⟨⟨.kanun, 1593, none⟩, some ⟨⟨.madde, 183, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1202: 1632 sayılı Kanun m. 92 metninden çıkarılan atıf listesinde 1632 sayılı Kanun m. 83 var ∧ 1632 sayılı Kanun m. 92 veri gününde yürürlükte ∧ 1632 sayılı Kanun m. 83 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1202 :
    kh_kanun_1632_m92.atifVar ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1632_m92.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1632_m92.yer, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1203: 1632 sayılı Kanun m. 92 metninden çıkarılan atıf listesinde 1632 sayılı Kanun m. 86 var ∧ 1632 sayılı Kanun m. 92 veri gününde yürürlükte ∧ 1632 sayılı Kanun m. 86 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1203 :
    kh_kanun_1632_m92.atifVar ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1632_m92.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1632_m92.yer, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1204: 1632 sayılı Kanun m. 92 metninden çıkarılan atıf listesinde 1632 sayılı Kanun m. 116 var ∧ 1632 sayılı Kanun m. 92 veri gününde yürürlükte ∧ 1632 sayılı Kanun m. 116 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1204 :
    kh_kanun_1632_m92.atifVar ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 116, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1632_m92.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 116, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 116, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1632_m92.yer, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 116, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1205: 1861 sayılı Kanun m. 20 metninden çıkarılan atıf listesinde 1632 sayılı Kanun m. 36 var ∧ 1861 sayılı Kanun m. 20 veri gününde yürürlükte ∧ 1632 sayılı Kanun m. 36 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1205 :
    kh_kanun_1861_m20.atifVar ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1861_m20.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1861_m20.yer, ⟨⟨.kanun, 1632, none⟩, some ⟨⟨.madde, 36, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1208: 244 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 244 sayılı Kanun m. 2 var ∧ 244 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 244 sayılı Kanun m. 2 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1208 :
    kh_kanun_244_m5.atifVar ⟨⟨.kanun, 244, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_244_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 244, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 244, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_244_m5.yer, ⟨⟨.kanun, 244, none⟩, some ⟨⟨.madde, 2, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1224: 1593 sayılı Kanun ek m. 3 metninden çıkarılan atıf listesinde 3005 sayılı Kanun m. 1 var ∧ 1593 sayılı Kanun ek m. 3 veri gününde yürürlükte ∧ 3005 sayılı Kanun m. 1 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1224 :
    kh_kanun_1593_ek3.atifVar ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_ek3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1593_ek3.yer, ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 1, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A1225: 1593 sayılı Kanun ek m. 3 metninden çıkarılan atıf listesinde 3005 sayılı Kanun m. 4 var ∧ 1593 sayılı Kanun ek m. 3 veri gününde yürürlükte ∧ 3005 sayılı Kanun m. 4 veri gününde mülga (norm bütünüyle) ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1225 :
    kh_kanun_1593_ek3.atifVar ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_ek3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1593_ek3.yer, ⟨⟨.kanun, 3005, none⟩, some ⟨⟨.madde, 4, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-A1219: 4357 sayılı Kanun m. 14 metninden çıkarılan atıf listesinde 4357 sayılı Kanun m. 12 var ∧ 4357 sayılı Kanun m. 14 veri gününde yürürlükte ∧ 4357 sayılı Kanun m. 12 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1219 :
    kh_kanun_4357_m14.atifVar ⟨⟨.kanun, 4357, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4357_m14.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4357, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4357, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4357_m14.yer, ⟨⟨.kanun, 4357, none⟩, some ⟨⟨.madde, 12, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1220: 4734 sayılı Kanun m. 22 metninden çıkarılan atıf listesinde 4904 sayılı Kanun m. 3 var ∧ 4734 sayılı Kanun m. 22 veri gününde yürürlükte ∧ 4904 sayılı Kanun m. 3 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1220 :
    kh_kanun_4734_m22.atifVar ⟨⟨.kanun, 4904, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4734_m22.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4904, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4904, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4734_m22.yer, ⟨⟨.kanun, 4904, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A1227: 1593 sayılı Kanun ek m. 3 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 402 var ∧ 1593 sayılı Kanun ek m. 3 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 402 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1227 :
    kh_kanun_1593_ek3.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 402, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1593_ek3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 402, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 402, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1593_ek3.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 402, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A1228: 1632 sayılı Kanun m. 146 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 455 var ∧ 1632 sayılı Kanun m. 146 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 455 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1228 :
    kh_kanun_1632_m146.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 455, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1632_m146.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 455, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 455, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1632_m146.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 455, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A1229: 1632 sayılı Kanun m. 146 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 459 var ∧ 1632 sayılı Kanun m. 146 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 459 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a1229 :
    kh_kanun_1632_m146.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 459, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1632_m146.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 459, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 459, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1632_m146.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 459, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A1222: 1053 sayılı Kanun m. 1 metninden çıkarılan atıf listesinde 6200 sayılı Kanun m. 37 var ∧ 1053 sayılı Kanun m. 1 veri gününde yürürlükte ∧ 6200 sayılı Kanun m. 37 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a1222 :
    kh_kanun_1053_m1.atifVar ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1053_m1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1053_m1.yer, ⟨⟨.kanun, 6200, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A149: 5458 sayılı Kanun m. 1 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 85 var ∧ 5458 sayılı Kanun m. 1 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 85 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a149 :
    kh_kanun_5458_m1.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5458_m1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5458_m1.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 85, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A150: 5458 sayılı Kanun m. 1 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 86 var ∧ 5458 sayılı Kanun m. 1 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 86 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a150 :
    kh_kanun_5458_m1.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5458_m1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5458_m1.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 86, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A151: 5458 sayılı Kanun m. 3 metninden çıkarılan atıf listesinde 1479 sayılı Kanun geçici m. 19 var ∧ 5458 sayılı Kanun m. 3 veri gününde yürürlükte ∧ 1479 sayılı Kanun geçici m. 19 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a151 :
    kh_kanun_5458_m3.atifVar ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.gecici, 19, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5458_m3.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.gecici, 19, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.gecici, 19, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5458_m3.yer, ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.gecici, 19, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A153: 5454 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 140 var ∧ 5454 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 140 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a153 :
    kh_kanun_5454_m4.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5454_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104" none ∧
    atifSonucu db ⟨kh_kanun_5454_m4.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 140, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104" none := by decide +kernel

/-- ML-A154: 5454 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 1479 sayılı Kanun m. 80 var ∧ 5454 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 1479 sayılı Kanun m. 80 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a154 :
    kh_kanun_5454_m4.atifVar ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5454_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5454_m4.yer, ⟨⟨.kanun, 1479, none⟩, some ⟨⟨.madde, 80, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A159: 5225 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 72 var ∧ 5225 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 72 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a159 :
    kh_kanun_5225_m5.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5225_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5225_m5.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A160: 5225 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 73 var ∧ 5225 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 73 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a160 :
    kh_kanun_5225_m5.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5225_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5225_m5.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A162: 5084 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 72 var ∧ 5084 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 72 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a162 :
    kh_kanun_5084_m4.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5084_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5084_m4.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A163: 5084 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 73 var ∧ 5084 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 73 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a163 :
    kh_kanun_5084_m4.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5084_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_5084_m4.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A173: 4325 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 72 var ∧ 4325 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 72 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a173 :
    kh_kanun_4325_m6.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4325_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_4325_m6.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A174: 4325 sayılı Kanun m. 6 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 73 var ∧ 4325 sayılı Kanun m. 6 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 73 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a174 :
    kh_kanun_4325_m6.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4325_m6.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_4325_m6.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A181: 2925 sayılı Kanun m. 31 metninden çıkarılan atıf listesinde 506 sayılı Kanun m. 78 var ∧ 2925 sayılı Kanun m. 31 veri gününde yürürlükte ∧ 506 sayılı Kanun m. 78 veri gününde mülga ∧ kayıtlı yollama (5510 m. 104/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a181 :
    kh_kanun_2925_m31.atifVar ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2925_m31.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5510 m. 104/1" none ∧
    atifSonucu db ⟨kh_kanun_2925_m31.yer, ⟨⟨.kanun, 506, none⟩, some ⟨⟨.madde, 78, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5510 m. 104/1" none := by decide +kernel

/-- ML-A183: 2813 sayılı Kanun geçici m. 8 metninden çıkarılan atıf listesinde 4502 sayılı Kanun geçici m. 6 var ∧ 2813 sayılı Kanun geçici m. 8 veri gününde yürürlükte ∧ 4502 sayılı Kanun geçici m. 6 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a183 :
    kh_kanun_2813_gec8.atifVar ⟨⟨.kanun, 4502, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2813_gec8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4502, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4502, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2813_gec8.yer, ⟨⟨.kanun, 4502, none⟩, some ⟨⟨.gecici, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A221: 3083 sayılı Kanun m. 24 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 536 var ∧ 3083 sayılı Kanun m. 24 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 536 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a221 :
    kh_kanun_3083_m24.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3083_m24.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_3083_m24.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A222: 3083 sayılı Kanun m. 24 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 537 var ∧ 3083 sayılı Kanun m. 24 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 537 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a222 :
    kh_kanun_3083_m24.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3083_m24.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_3083_m24.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A223: 2839 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 536 var ∧ 2839 sayılı Kanun m. 11 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 536 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a223 :
    kh_kanun_2839_m11.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2839_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_2839_m11.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 536, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A224: 2839 sayılı Kanun m. 11 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 537 var ∧ 2839 sayılı Kanun m. 11 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 537 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a224 :
    kh_kanun_2839_m11.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2839_m11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_2839_m11.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 537, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A226: 2004 sayılı Kanun m. 311 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 522 var ∧ 2004 sayılı Kanun m. 311 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 522 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a226 :
    kh_kanun_2004_m311.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m311.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_2004_m311.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A241: 1117 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 426 var ∧ 1117 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 426 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a241 :
    kh_kanun_1117_m2.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_1117_m2.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 426, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-A242: 1117 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 427 var ∧ 1117 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 427 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a242 :
    kh_kanun_1117_m2.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 427, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 427, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 427, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_1117_m2.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 427, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A243: 1117 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 428 var ∧ 1117 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 428 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a243 :
    kh_kanun_1117_m2.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1117_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_1117_m2.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-A298: 193 sayılı Kanun geçici m. 73 metninden çıkarılan atıf listesinde 193 sayılı Kanun m. 32 var ∧ 193 sayılı Kanun geçici m. 73 veri gününde yürürlükte ∧ 193 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a298 :
    kh_kanun_193_gec73.atifVar ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_193_gec73.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_193_gec73.yer, ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A300: 193 sayılı Kanun geçici m. 80 metninden çıkarılan atıf listesinde 193 sayılı Kanun m. 32 var ∧ 193 sayılı Kanun geçici m. 80 veri gününde yürürlükte ∧ 193 sayılı Kanun m. 32 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a300 :
    kh_kanun_193_gec80.atifVar ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_193_gec80.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_193_gec80.yer, ⟨⟨.kanun, 193, none⟩, some ⟨⟨.madde, 32, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A310: 3225 sayılı Kanun ek m. 1 metninden çıkarılan atıf listesinde 211 sayılı Kanun m. 69 var ∧ 3225 sayılı Kanun ek m. 1 veri gününde yürürlükte ∧ 211 sayılı Kanun m. 69 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a310 :
    kh_kanun_3225_ek1.atifVar ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_3225_ek1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_3225_ek1.yer, ⟨⟨.kanun, 211, none⟩, some ⟨⟨.madde, 69, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A317: 224 sayılı Kanun m. 19 metninden çıkarılan atıf listesinde 224 sayılı Kanun m. 3 var ∧ 224 sayılı Kanun m. 19 veri gününde yürürlükte ∧ 224 sayılı Kanun m. 3 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a317 :
    kh_kanun_224_m19.atifVar ⟨⟨.kanun, 224, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_224_m19.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 224, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 224, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_224_m19.yer, ⟨⟨.kanun, 224, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A359: 298 sayılı Kanun m. 109 metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 83 var ∧ 298 sayılı Kanun m. 109 veri gününde yürürlükte ∧ 298 sayılı Kanun m. 83 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a359 :
    kh_kanun_298_m109.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_m109.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_298_m109.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A360: 298 sayılı Kanun m. 109 metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 84 var ∧ 298 sayılı Kanun m. 109 veri gününde yürürlükte ∧ 298 sayılı Kanun m. 84 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a360 :
    kh_kanun_298_m109.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_m109.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_298_m109.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A361: 298 sayılı Kanun m. 145 metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 139 var ∧ 298 sayılı Kanun m. 145 veri gününde yürürlükte ∧ 298 sayılı Kanun m. 139 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a361 :
    kh_kanun_298_m145.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 139, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_m145.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 139, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 139, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_298_m145.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 139, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A362: 298 sayılı Kanun m. 85/A metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 83 var ∧ 298 sayılı Kanun m. 85/A veri gününde yürürlükte ∧ 298 sayılı Kanun m. 83 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a362 :
    kh_kanun_298_m85h1.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_m85h1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_298_m85h1.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 83, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A363: 298 sayılı Kanun m. 85/A metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 84 var ∧ 298 sayılı Kanun m. 85/A veri gününde yürürlükte ∧ 298 sayılı Kanun m. 84 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a363 :
    kh_kanun_298_m85h1.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_m85h1.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_298_m85h1.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 84, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A364: 298 sayılı Kanun geçici m. 11 metninden çıkarılan atıf listesinde 298 sayılı Kanun m. 29 var ∧ 298 sayılı Kanun geçici m. 11 veri gününde yürürlükte ∧ 298 sayılı Kanun m. 29 veri gününde mülga ∧ kayıtlı yollama (7062 m. 12/7) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_a364 :
    kh_kanun_298_gec11.atifVar ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_298_gec11.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "7062 m. 12/7" none ∧
    atifSonucu db ⟨kh_kanun_298_gec11.yer, ⟨⟨.kanun, 298, none⟩, some ⟨⟨.madde, 29, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "7062 m. 12/7" none := by decide +kernel

/-- ML-A509: 442 sayılı Kanun m. 20 metninden çıkarılan atıf listesinde 442 sayılı Kanun m. 24 var ∧ 442 sayılı Kanun m. 20 veri gününde yürürlükte ∧ 442 sayılı Kanun m. 24 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a509 :
    kh_kanun_442_m20.atifVar ⟨⟨.kanun, 442, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_442_m20.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 442, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 442, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_442_m20.yer, ⟨⟨.kanun, 442, none⟩, some ⟨⟨.madde, 24, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A598: 657 sayılı Kanun m. 147 metninden çıkarılan atıf listesinde 657 sayılı Kanun m. 123 var ∧ 657 sayılı Kanun m. 147 veri gününde yürürlükte ∧ 657 sayılı Kanun m. 123 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a598 :
    kh_kanun_657_m147.atifVar ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m147.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_657_m147.yer, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A599: 657 sayılı Kanun m. 210 metninden çıkarılan atıf listesinde 657 sayılı Kanun m. 209 var ∧ 657 sayılı Kanun m. 210 veri gününde yürürlükte ∧ 657 sayılı Kanun m. 209 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a599 :
    kh_kanun_657_m210.atifVar ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m210.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_657_m210.yer, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 209, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A611: 775 sayılı Kanun m. 12 metninden çıkarılan atıf listesinde 775 sayılı Kanun m. 15 var ∧ 775 sayılı Kanun m. 12 veri gününde yürürlükte ∧ 775 sayılı Kanun m. 15 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a611 :
    kh_kanun_775_m12.atifVar ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_775_m12.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_775_m12.yer, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 15, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A612: 775 sayılı Kanun m. 34 metninden çıkarılan atıf listesinde 775 sayılı Kanun m. 14 var ∧ 775 sayılı Kanun m. 34 veri gününde yürürlükte ∧ 775 sayılı Kanun m. 14 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a612 :
    kh_kanun_775_m34.atifVar ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_775_m34.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_775_m34.yer, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 14, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A613: 775 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 775 sayılı Kanun m. 3 var ∧ 775 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 775 sayılı Kanun m. 3 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a613 :
    kh_kanun_775_m4.atifVar ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_775_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_775_m4.yer, ⟨⟨.kanun, 775, none⟩, some ⟨⟨.madde, 3, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A618: 926 sayılı Kanun ek m. 23 metninden çıkarılan atıf listesinde 926 sayılı Kanun m. 110 var ∧ 926 sayılı Kanun ek m. 23 veri gününde yürürlükte ∧ 926 sayılı Kanun m. 110 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a618 :
    kh_kanun_926_ek23.atifVar ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_926_ek23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_926_ek23.yer, ⟨⟨.kanun, 926, none⟩, some ⟨⟨.madde, 110, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A248: 1581 sayılı Kanun m. 21 metninden çıkarılan atıf listesinde 1163 sayılı Kanun m. 94 var ∧ 1581 sayılı Kanun m. 21 veri gününde yürürlükte ∧ 1163 sayılı Kanun m. 94 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a248 :
    kh_kanun_1581_m21.atifVar ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 94, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1581_m21.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 94, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 94, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1581_m21.yer, ⟨⟨.kanun, 1163, none⟩, some ⟨⟨.madde, 94, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A253: 1219 sayılı Kanun m. 44 metninden çıkarılan atıf listesinde 1219 sayılı Kanun m. 33 var ∧ 1219 sayılı Kanun m. 44 veri gününde yürürlükte ∧ 1219 sayılı Kanun m. 33 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a253 :
    kh_kanun_1219_m44.atifVar ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1219_m44.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1219_m44.yer, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 33, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A254: 1219 sayılı Kanun m. 44 metninden çıkarılan atıf listesinde 1219 sayılı Kanun m. 37 var ∧ 1219 sayılı Kanun m. 44 veri gününde yürürlükte ∧ 1219 sayılı Kanun m. 37 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a254 :
    kh_kanun_1219_m44.atifVar ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1219_m44.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1219_m44.yer, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 37, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A255: 1219 sayılı Kanun m. 55 metninden çıkarılan atıf listesinde 1219 sayılı Kanun m. 49 var ∧ 1219 sayılı Kanun m. 55 veri gününde yürürlükte ∧ 1219 sayılı Kanun m. 49 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a255 :
    kh_kanun_1219_m55.atifVar ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1219_m55.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1219_m55.yer, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 49, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A256: 1219 sayılı Kanun m. 55 metninden çıkarılan atıf listesinde 1219 sayılı Kanun m. 53 var ∧ 1219 sayılı Kanun m. 55 veri gününde yürürlükte ∧ 1219 sayılı Kanun m. 53 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a256 :
    kh_kanun_1219_m55.atifVar ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1219_m55.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1219_m55.yer, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A257: 1219 sayılı Kanun m. 68 metninden çıkarılan atıf listesinde 1219 sayılı Kanun m. 64 var ∧ 1219 sayılı Kanun m. 68 veri gününde yürürlükte ∧ 1219 sayılı Kanun m. 64 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a257 :
    kh_kanun_1219_m68.atifVar ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1219_m68.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1219_m68.yer, ⟨⟨.kanun, 1219, none⟩, some ⟨⟨.madde, 64, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A272: 1512 sayılı Kanun m. 18 metninden çıkarılan atıf listesinde 1512 sayılı Kanun m. 25 var ∧ 1512 sayılı Kanun m. 18 veri gününde yürürlükte ∧ 1512 sayılı Kanun m. 25 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a272 :
    kh_kanun_1512_m18.atifVar ⟨⟨.kanun, 1512, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_1512_m18.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1512, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 1512, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_1512_m18.yer, ⟨⟨.kanun, 1512, none⟩, some ⟨⟨.madde, 25, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A314: 2219 sayılı Kanun m. 37 metninden çıkarılan atıf listesinde 2219 sayılı Kanun m. 35 var ∧ 2219 sayılı Kanun m. 37 veri gününde yürürlükte ∧ 2219 sayılı Kanun m. 35 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a314 :
    kh_kanun_2219_m37.atifVar ⟨⟨.kanun, 2219, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2219_m37.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2219, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2219, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2219_m37.yer, ⟨⟨.kanun, 2219, none⟩, some ⟨⟨.madde, 35, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A328: 2820 sayılı Kanun m. 48 metninden çıkarılan atıf listesinde 2820 sayılı Kanun m. 38 var ∧ 2820 sayılı Kanun m. 48 veri gününde yürürlükte ∧ 2820 sayılı Kanun m. 38 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a328 :
    kh_kanun_2820_m48.atifVar ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2820_m48.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2820_m48.yer, ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A329: 2820 sayılı Kanun m. 51 metninden çıkarılan atıf listesinde 2820 sayılı Kanun m. 38 var ∧ 2820 sayılı Kanun m. 51 veri gününde yürürlükte ∧ 2820 sayılı Kanun m. 38 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a329 :
    kh_kanun_2820_m51.atifVar ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2820_m51.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2820_m51.yer, ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A336: 2863 sayılı Kanun m. 54 metninden çıkarılan atıf listesinde 2863 sayılı Kanun m. 53 var ∧ 2863 sayılı Kanun m. 54 veri gününde yürürlükte ∧ 2863 sayılı Kanun m. 53 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a336 :
    kh_kanun_2863_m54.atifVar ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2863_m54.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2863_m54.yer, ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A343: 2911 sayılı Kanun m. 23 metninden çıkarılan atıf listesinde 2911 sayılı Kanun m. 21 var ∧ 2911 sayılı Kanun m. 23 veri gününde yürürlükte ∧ 2911 sayılı Kanun m. 21 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a343 :
    kh_kanun_2911_m23.atifVar ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2911_m23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2911_m23.yer, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-A350: 2954 sayılı Kanun m. 62 metninden çıkarılan atıf listesinde 2954 sayılı Kanun m. 6 var ∧ 2954 sayılı Kanun m. 62 veri gününde yürürlükte ∧ 2954 sayılı Kanun m. 6 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_a350 :
    kh_kanun_2954_m62.atifVar ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2954_m62.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2954_m62.yer, ⟨⟨.kanun, 2954, none⟩, some ⟨⟨.madde, 6, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H4: 5271 sayılı Kanun m. 331 metninden çıkarılan atıf listesinde 3005 sayılı Kanun var ∧ 5271 sayılı Kanun m. 331 veri gününde yürürlükte ∧ 3005 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h4 :
    kh_kanun_5271_m331.atifVar ⟨⟨.kanun, 3005, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5271_m331.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 3005, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 3005, none⟩, none⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5271_m331.yer, ⟨⟨.kanun, 3005, none⟩, none⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-H5: 5271 sayılı Kanun m. 100 metninden çıkarılan atıf listesinde 4389 sayılı Kanun var ∧ 5271 sayılı Kanun m. 100 veri gününde yürürlükte ∧ 4389 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 128 veri gününde yürürlükte ∧ 4389 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 133 veri gününde yürürlükte ∧ 4389 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 135 veri gününde yürürlükte ∧ 4389 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 248 veri gününde yürürlükte ∧ 4389 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h5 :
    kh_kanun_5271_m100.atifVar ⟨⟨.kanun, 4389, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5271_m100.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_5271_m100.yer, ⟨⟨.kanun, 4389, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none ∧
    kaynakDurumu db kh_kanun_5271_m128.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_5271_m128.yer, ⟨⟨.kanun, 4389, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none ∧
    kaynakDurumu db kh_kanun_5271_m133.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_5271_m133.yer, ⟨⟨.kanun, 4389, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none ∧
    kaynakDurumu db kh_kanun_5271_m135.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_5271_m135.yer, ⟨⟨.kanun, 4389, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none ∧
    kaynakDurumu db kh_kanun_5271_m248.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_5271_m248.yer, ⟨⟨.kanun, 4389, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none := by decide +kernel

/-- ML-H6: 5271 sayılı Kanun m. 100 metninden çıkarılan atıf listesinde 4926 sayılı Kanun var ∧ 5271 sayılı Kanun m. 100 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 128 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 133 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 135 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 5271 sayılı Kanun m. 248 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 3713 sayılı Kanun m. 4 metninden çıkarılan atıf listesinde 4926 sayılı Kanun var ∧ 3713 sayılı Kanun m. 4 veri gününde yürürlükte ∧ 4926 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 Geçici m. 1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h6 :
    kh_kanun_5271_m100.atifVar ⟨⟨.kanun, 4926, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5271_m100.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_5271_m100.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none ∧
    kaynakDurumu db kh_kanun_5271_m128.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_5271_m128.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none ∧
    kaynakDurumu db kh_kanun_5271_m133.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_5271_m133.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none ∧
    kaynakDurumu db kh_kanun_5271_m135.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_5271_m135.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none ∧
    kaynakDurumu db kh_kanun_5271_m248.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_5271_m248.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none ∧
    kh_kanun_3713_m4.atifVar ⟨⟨.kanun, 4926, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_3713_m4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4926, none⟩, none⟩ veriGunu = .cozuldu "5607 Geçici m. 1" none ∧
    atifSonucu db ⟨kh_kanun_3713_m4.yer, ⟨⟨.kanun, 4926, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 Geçici m. 1" none := by decide +kernel

/-- ML-H7: 3628 sayılı Kanun m. 17 metninden çıkarılan atıf listesinde 4389 sayılı Kanun var ∧ 3628 sayılı Kanun m. 17 veri gününde yürürlükte ∧ 4389 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5411 m. 169) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h7 :
    kh_kanun_3628_m17.atifVar ⟨⟨.kanun, 4389, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_3628_m17.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 4389, none⟩, none⟩ veriGunu = .cozuldu "5411 m. 169" none ∧
    atifSonucu db ⟨kh_kanun_3628_m17.yer, ⟨⟨.kanun, 4389, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5411 m. 169" none := by decide +kernel

/-- ML-H8: 6136 sayılı Kanun m. 16 metninden çıkarılan atıf listesinde 1918 sayılı Kanun var ∧ 6136 sayılı Kanun m. 16 veri gününde yürürlükte ∧ 1918 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5607 geçici m. 1/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h8 :
    kh_kanun_6136_m16.atifVar ⟨⟨.kanun, 1918, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_6136_m16.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1918, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1918, none⟩, none⟩ veriGunu = .cozuldu "5607 geçici m. 1/1" none ∧
    atifSonucu db ⟨kh_kanun_6136_m16.yer, ⟨⟨.kanun, 1918, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5607 geçici m. 1/1" none := by decide +kernel

/-- ML-H9: 4483 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 765 sayılı Kanun var ∧ 4483 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 765 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş ∧ 4483 sayılı Kanun m. 2 metninden çıkarılan atıf listesinde 1412 sayılı Kanun var ∧ 4483 sayılı Kanun m. 2 veri gününde yürürlükte ∧ 1412 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5320 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h9 :
    kh_kanun_4483_m2.atifVar ⟨⟨.kanun, 765, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_4483_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, none⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_4483_m2.yer, ⟨⟨.kanun, 765, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none ∧
    kh_kanun_4483_m2.atifVar ⟨⟨.kanun, 1412, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_4483_m2.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1412, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1412, none⟩, none⟩ veriGunu = .cozuldu "5320 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_4483_m2.yer, ⟨⟨.kanun, 1412, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5320 m. 3/1" none := by decide +kernel

/-- ML-H10: 2559 sayılı Kanun m. 14 veri gününde yürürlükte ∧ 765 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h10 :
    kaynakDurumu db kh_kanun_2559_m14.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 765, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 765, none⟩, none⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_2559_m14.yer, ⟨⟨.kanun, 765, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-H11: 5651 sayılı Kanun m. 5 metninden çıkarılan atıf listesinde 5651 sayılı Kanun m. 9 var ∧ 5651 sayılı Kanun m. 5 veri gününde yürürlükte ∧ 5651 sayılı Kanun m. 9 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 5651 sayılı Kanun ek m. 4 metninden çıkarılan atıf listesinde 5651 sayılı Kanun m. 9 var ∧ 5651 sayılı Kanun ek m. 4 veri gününde yürürlükte ∧ 5651 sayılı Kanun m. 9 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 5395 sayılı Kanun m. 41/G metninden çıkarılan atıf listesinde 5651 sayılı Kanun m. 9 var ∧ 5395 sayılı Kanun m. 41/G veri gününde yürürlükte ∧ 5651 sayılı Kanun m. 9 veri gününde iptal edilmiş ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h11 :
    kh_kanun_5651_m5.atifVar ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5651_m5.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5651_m5.yer, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false ∧
    kh_kanun_5651_ek4.atifVar ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5651_ek4.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5651_ek4.yer, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false ∧
    kh_kanun_5395_m41h8.atifVar ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5395_m41h8.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = (.iptal, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5395_m41h8.yer, ⟨⟨.kanun, 5651, none⟩, some ⟨⟨.madde, 9, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .iptal false false := by decide +kernel

/-- ML-H12: 5549 sayılı Kanun m. 27 metninden çıkarılan atıf listesinde 5549 sayılı Kanun m. 19 var ∧ 5549 sayılı Kanun m. 27 veri gününde yürürlükte ∧ 5549 sayılı Kanun m. 19 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 5549 sayılı Kanun m. 27 metninden çıkarılan atıf listesinde 5549 sayılı Kanun m. 20 var ∧ 5549 sayılı Kanun m. 27 veri gününde yürürlükte ∧ 5549 sayılı Kanun m. 20 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h12 :
    kh_kanun_5549_m27.atifVar ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5549_m27.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5549_m27.yer, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 19, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false ∧
    kh_kanun_5549_m27.atifVar ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5549_m27.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5549_m27.yer, ⟨⟨.kanun, 5549, none⟩, some ⟨⟨.madde, 20, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H13: 5846 sayılı Kanun m. 67 metninden çıkarılan atıf listesinde 5846 sayılı Kanun m. 39 var ∧ 5846 sayılı Kanun m. 67 veri gününde yürürlükte ∧ 5846 sayılı Kanun m. 39 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h13 :
    kh_kanun_5846_m67.atifVar ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m67.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5846_m67.yer, ⟨⟨.kanun, 5846, none⟩, some ⟨⟨.madde, 39, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H14: 2911 sayılı Kanun m. 23 metninden çıkarılan atıf listesinde 2911 sayılı Kanun m. 21 var ∧ 2911 sayılı Kanun m. 23 veri gününde yürürlükte ∧ 2911 sayılı Kanun m. 21 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h14 :
    kh_kanun_2911_m23.atifVar ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2911_m23.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2911_m23.yer, ⟨⟨.kanun, 2911, none⟩, some ⟨⟨.madde, 21, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H15: 5846 sayılı Kanun m. 7 metninden çıkarılan atıf listesinde 5680 sayılı Kanun var ∧ 5846 sayılı Kanun m. 7 veri gününde yürürlükte ∧ 5680 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 5846 sayılı Kanun m. 36 veri gününde yürürlükte ∧ 5680 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 5846 sayılı Kanun m. 83 veri gününde yürürlükte ∧ 5680 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h15 :
    kh_kanun_5846_m7.atifVar ⟨⟨.kanun, 5680, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_5846_m7.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5680, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5680, none⟩, none⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5846_m7.yer, ⟨⟨.kanun, 5680, none⟩, none⟩, veriGunu⟩ = .kopuk .mulga true false ∧
    kaynakDurumu db kh_kanun_5846_m36.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5680, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5680, none⟩, none⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5846_m36.yer, ⟨⟨.kanun, 5680, none⟩, none⟩, veriGunu⟩ = .kopuk .mulga true false ∧
    kaynakDurumu db kh_kanun_5846_m83.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5680, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 5680, none⟩, none⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5846_m83.yer, ⟨⟨.kanun, 5680, none⟩, none⟩, veriGunu⟩ = .kopuk .mulga true false := by decide +kernel

/-- ML-H16: kaynak hüküm külliyatta yok (yönetmelik); atıf ilişkisi önermeye girmedi ∧ 2253 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (5395 m. 48/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h16 :
    hedefTespiti db ⟨⟨.kanun, 2253, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 2253, none⟩, none⟩ veriGunu = .cozuldu "5395 m. 48/2" none ∧
    atifSonucu db ⟨⟨⟨.diger, 0, none⟩, ⟨⟨.madde, 0, 0⟩, none, none⟩⟩, ⟨⟨.kanun, 2253, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "5395 m. 48/2" none := by decide +kernel

/-- ML-H17: 2004 sayılı Kanun m. 311 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 522 var ∧ 2004 sayılı Kanun m. 311 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 522 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h17 :
    kh_kanun_2004_m311.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m311.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3" none ∧
    atifSonucu db ⟨kh_kanun_2004_m311.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 522, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3" none := by decide +kernel

/-- ML-H18: 2918 sayılı Kanun m. 83 metninden çıkarılan atıf listesinde 5237 sayılı Kanun m. 565 var ∧ 2918 sayılı Kanun m. 83 veri gününde yürürlükte ∧ 5237 sayılı Kanun m. 565 veri gününde tam madde dizininde yok ∧ kayıtlı yollama (5252 m. 3/1) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h18 :
    kh_kanun_2918_m83.atifVar ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2918_m83.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩ veriGunu = (.yok, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩ veriGunu = .cozuldu "5252 m. 3/1" none ∧
    atifSonucu db ⟨kh_kanun_2918_m83.yer, ⟨⟨.kanun, 5237, none⟩, some ⟨⟨.madde, 565, 0⟩, none, none⟩⟩, veriGunu⟩ = .yollamaylaCozuldu "5252 m. 3/1" none := by decide +kernel

/-- ML-H19: 2004 sayılı Kanun m. 50 metninden çıkarılan atıf listesinde 1086 sayılı Kanun var ∧ 2004 sayılı Kanun m. 50 veri gününde yürürlükte ∧ 1086 sayılı Kanun veri gününde mülga ∧ kayıtlı yollama (6100 m. 447/2) atıfı çözüyor; yeni karşılık belirtilmemiş. -/
theorem ml_h19 :
    kh_kanun_2004_m50.atifVar ⟨⟨.kanun, 1086, none⟩, none⟩ = true ∧
    kaynakDurumu db kh_kanun_2004_m50.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 1086, none⟩, none⟩ veriGunu = (.mulga, true) ∧
    yollamaCozumu db ⟨⟨.kanun, 1086, none⟩, none⟩ veriGunu = .cozuldu "6100 m. 447/2" none ∧
    atifSonucu db ⟨kh_kanun_2004_m50.yer, ⟨⟨.kanun, 1086, none⟩, none⟩, veriGunu⟩ = .yollamaylaCozuldu "6100 m. 447/2" none := by decide +kernel

/-- ML-H20: 6362 sayılı Kanun m. 30 metninden çıkarılan atıf listesinde 6102 sayılı Kanun m. 428 var ∧ 6362 sayılı Kanun m. 30 veri gününde yürürlükte ∧ 6102 sayılı Kanun m. 428 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h20 :
    kh_kanun_6362_m30.atifVar ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6362_m30.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6362_m30.yer, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 428, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H21: 6362 sayılı Kanun m. 86 metninden çıkarılan atıf listesinde 6102 sayılı Kanun m. 341 var ∧ 6362 sayılı Kanun m. 86 veri gününde yürürlükte ∧ 6102 sayılı Kanun m. 341 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h21 :
    kh_kanun_6362_m86.atifVar ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6362_m86.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6362_m86.yer, ⟨⟨.kanun, 6102, none⟩, some ⟨⟨.madde, 341, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H22: 5411 sayılı Kanun m. 78 metninden çıkarılan atıf listesinde 5411 sayılı Kanun m. 72 var ∧ 5411 sayılı Kanun m. 78 veri gününde yürürlükte ∧ 5411 sayılı Kanun m. 72 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h22 :
    kh_kanun_5411_m78.atifVar ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_5411_m78.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_5411_m78.yer, ⟨⟨.kanun, 5411, none⟩, some ⟨⟨.madde, 72, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H23: 6831 sayılı Kanun m. 106 metninden çıkarılan atıf listesinde 6831 sayılı Kanun m. 73 var ∧ 6831 sayılı Kanun m. 106 veri gününde yürürlükte ∧ 6831 sayılı Kanun m. 73 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h23 :
    kh_kanun_6831_m106.atifVar ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6831_m106.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6831_m106.yer, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 73, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H24: 6831 sayılı Kanun m. 69 metninden çıkarılan atıf listesinde 6831 sayılı Kanun m. 71 var ∧ 6831 sayılı Kanun m. 69 veri gününde yürürlükte ∧ 6831 sayılı Kanun m. 71 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h24 :
    kh_kanun_6831_m69.atifVar ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_6831_m69.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_6831_m69.yer, ⟨⟨.kanun, 6831, none⟩, some ⟨⟨.madde, 71, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H25: 657 sayılı Kanun m. 147 metninden çıkarılan atıf listesinde 657 sayılı Kanun m. 123 var ∧ 657 sayılı Kanun m. 147 veri gününde yürürlükte ∧ 657 sayılı Kanun m. 123 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 657 sayılı Kanun m. 233 metninden çıkarılan atıf listesinde 657 sayılı Kanun m. 136 var ∧ 657 sayılı Kanun m. 233 veri gününde yürürlükte ∧ 657 sayılı Kanun m. 136 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h25 :
    kh_kanun_657_m147.atifVar ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m147.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_657_m147.yer, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 123, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false ∧
    kh_kanun_657_m233.atifVar ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 136, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_657_m233.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 136, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 136, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_657_m233.yer, ⟨⟨.kanun, 657, none⟩, some ⟨⟨.madde, 136, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H26: 4857 sayılı Kanun m. 55 metninden çıkarılan atıf listesinde 4857 sayılı Kanun m. 65 var ∧ 4857 sayılı Kanun m. 55 veri gününde yürürlükte ∧ 4857 sayılı Kanun m. 65 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h26 :
    kh_kanun_4857_m55.atifVar ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4857_m55.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_4857_m55.yer, ⟨⟨.kanun, 4857, none⟩, some ⟨⟨.madde, 65, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H27: 2820 sayılı Kanun m. 48 metninden çıkarılan atıf listesinde 2820 sayılı Kanun m. 38 var ∧ 2820 sayılı Kanun m. 48 veri gününde yürürlükte ∧ 2820 sayılı Kanun m. 38 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil) ∧ 2820 sayılı Kanun m. 51 metninden çıkarılan atıf listesinde 2820 sayılı Kanun m. 38 var ∧ 2820 sayılı Kanun m. 51 veri gününde yürürlükte ∧ 2820 sayılı Kanun m. 38 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h27 :
    kh_kanun_2820_m48.atifVar ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2820_m48.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2820_m48.yer, ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false ∧
    kh_kanun_2820_m51.atifVar ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2820_m51.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2820_m51.yer, ⟨⟨.kanun, 2820, none⟩, some ⟨⟨.madde, 38, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-- ML-H29: 2863 sayılı Kanun m. 54 metninden çıkarılan atıf listesinde 2863 sayılı Kanun m. 53 var ∧ 2863 sayılı Kanun m. 54 veri gününde yürürlükte ∧ 2863 sayılı Kanun m. 53 veri gününde mülga ∧ kayıtlı yollama yok (yollama yokluğu kanıtlanmış değil). -/
theorem ml_h29 :
    kh_kanun_2863_m54.atifVar ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_2863_m54.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = (.mulga, false) ∧
    yollamaCozumu db ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩ veriGunu = .kayitYok ∧
    atifSonucu db ⟨kh_kanun_2863_m54.yer, ⟨⟨.kanun, 2863, none⟩, some ⟨⟨.madde, 53, 0⟩, none, none⟩⟩, veriGunu⟩ = .kopuk .mulga false false := by decide +kernel

/-! ### Çelişki teoremleri
Güncel metinde hedef yürürlükte görünen (ya da durumu bilinmeyen) bulgular. Bunlar bulgu teoremi
değildir; bulgunun güncel metinle desteklenmediğini gösterir ve insan incelemesi gerektirir. -/

/-- ML-A1090: 4046 sayılı Kanun m. 22 metninden çıkarılan atıf listesinde 5434 sayılı Kanun ek m. 73 var ∧ 4046 sayılı Kanun m. 22 veri gününde yürürlükte ∧ 5434 sayılı Kanun ek m. 73 veri gününde yürürlükte. -/
theorem celiski_ml_a1090 :
    kh_kanun_4046_m22.atifVar ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 73, 0⟩, none, none⟩⟩ = true ∧
    kaynakDurumu db kh_kanun_4046_m22.yer veriGunu = .yururlukte ∧
    hedefTespiti db ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 73, 0⟩, none, none⟩⟩ veriGunu = (.yururlukte, false) ∧
    atifSonucu db ⟨kh_kanun_4046_m22.yer, ⟨⟨.kanun, 5434, none⟩, some ⟨⟨.ek, 73, 0⟩, none, none⟩⟩, veriGunu⟩ = .tamam := by decide +kernel

end Mevzuat.Hukuk.Teorem
