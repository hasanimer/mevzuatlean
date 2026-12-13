import MevzuatLean.Hukuk.Teoremler

/-!
# MevzuatLean.Hukuk: oyuncak örnekler

Gerçek mevzuat değildir; modelin davranışını gösteren uydurma bir norm (`no := 9999`) ve uydurma
bir AYM kararı kullanılır. Teorem sayılmaz (`example`).
-/
namespace Mevzuat.Hukuk.Ornek
open Mevzuat.Hukuk

def kn : NormKimligi := ⟨.kanun, 9999, none⟩
def m5 : MaddeNo := ⟨.madde, 5, 0⟩
def m14C : MaddeNo := ⟨.madde, 14, harfSira 'Ç'⟩
def ek3 : MaddeNo := ⟨.ek, 3, 0⟩
def gec2 : MaddeNo := ⟨.gecici, 2, 0⟩

def karar : AymKarari := ⟨"E.2018/1 (oyuncak)", "K.2019/1 (oyuncak)", some 20190301, some 20190601⟩

/-- m. 5 yürürlükte; 2. fıkrası ertelenmiş iptalle 1/1/2020'de yürürlükten kalkıyor.
m. 14/Ç 1/7/2010'da mülga; ek m. 3 yürürlükte; geçici m. 2 yok (madde dizini tam). -/
def oyuncak : NormVerisi where
  kimlik := kn
  olaylar := [.yururlugeGiris (some 20000101)]
  maddeler :=
    .dugum (.dugum .bos m5.kod ⟨m5, [.yururlugeGiris (some 20000101)],
              [⟨2, none, [.yururlugeGiris (some 20000101), .iptal (some karar) (some 20200101)]⟩], false⟩ .bos)
      m14C.kod ⟨m14C, [.yururlugeGiris (some 20000101), .ilga (some 20100701) "oyuncak kaldırma"], [], false⟩
      (.dugum .bos ek3.kod ⟨ek3, [.yururlugeGiris (some 20050101)], [], false⟩ .bos)
  tamListe := true
  veriGunu := 20261211

def eski : NormVerisi where
  kimlik := ⟨.kanun, 765, none⟩
  olaylar := [.yururlugeGiris (some 19260701), .ilga (some 20050601) "oyuncak kaldırma"]
  maddeler := .bos
  tamListe := false
  veriGunu := 20261211

def db0 : Veritabani := ⟨[oyuncak, eski], false, [], false, []⟩
def db1 : Veritabani :=
  ⟨[oyuncak, eski], false, [⟨.genel, .norm ⟨.kanun, 765, none⟩, none, "oyuncak yollama", some 20050601, 20261211⟩], false, []⟩

def yer : Yer := ⟨⟨.kanun, 1, none⟩, ⟨m5, none, none⟩⟩

example : oyuncak.maddeler.sirali = true := by decide
example : m14C.kod = 14 * 32 + 4 := by decide
-- Ertelenmiş iptal: yayımdan sonra, iptalin hüküm doğurduğu günden önce fıkra yürürlükte.
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨m5, some 2, none⟩⟩, 20191231⟩ = .tamam := by decide
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨m5, some 2, none⟩⟩, 20200101⟩ = .kopuk .iptal false false := by decide
-- Madde yürürlükte, fıkra listesi tam değil: bilinmeyen fıkra için sonuç bilinmiyor.
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨m5, some 7, none⟩⟩, 20261211⟩ = .bilinmiyor := by decide
-- Türkçe harfli ek ve ek madde ifade edilebilir.
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨m14C, none, none⟩⟩, 20100630⟩ = .tamam := by decide
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨m14C, none, none⟩⟩, 20100701⟩ = .kopuk .mulga false false := by decide
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨ek3, none, none⟩⟩, 20261211⟩ = .tamam := by decide
-- Tam madde dizininde olmayan geçici madde: yok.
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨gec2, none, none⟩⟩, 20261211⟩ = .kopuk .yok false false := by decide
-- Yürürlüğe girmeden önce.
example : atifSonucu db0 ⟨yer, ⟨kn, some ⟨ek3, none, none⟩⟩, 20000101⟩ = .henuzYururlukteDegil := by decide
-- Bütünüyle mülga normun herhangi bir maddesi; yollamayla çözülme.
example : atifSonucu db0 ⟨yer, ⟨⟨.kanun, 765, none⟩, some ⟨m5, none, none⟩⟩, 20261211⟩ = .kopuk .mulga true false := by decide
example : atifSonucu db1 ⟨yer, ⟨⟨.kanun, 765, none⟩, none⟩, 20261211⟩ = .yollamaylaCozuldu "oyuncak yollama" none := by decide
example : atifSonucu db1 ⟨yer, ⟨⟨.kanun, 765, none⟩, none⟩, 20050531⟩ = .tamam := by decide
-- Veride olmayan norm: bilinmiyor (kopuk değil).
example : atifSonucu db0 ⟨yer, ⟨⟨.kanun, 1234, none⟩, none⟩, 20261211⟩ = .bilinmiyor := by decide

end Mevzuat.Hukuk.Ornek
