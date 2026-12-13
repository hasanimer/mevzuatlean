-- Yapısı DVNS Law'un `Model.lean` dosyasından uyarlanmıştır (MIT, Copyright (c) 2026 Dove Vanno I Nostri Soldi);
-- lisans metni: third_party/dvns-law/LICENSE. Ayrıntı: THIRD_PARTY_NOTICES.md.
/-!
# MevzuatLean: model

Bir kanunun maddeleri Lean'de bir değer olur; "bir atıf, var olan ve yürürlükteki bir hükme
gitmelidir" kuralı da bir fonksiyondur.

* Madde numarası (`Desig`) bir `Nat`'tır: `numara * 100 + ek`. Ek harf yoktur: 0, `A` için 1,
  `B` için 2 ve böyle gider. `m. 14/A` bu yüzden `1401`'dir ve karşılaştırma aritmetiktir.
* Maddeler, baştan sıralı üretilmiş bir ikili arama ağacında tutulur. Lean çekirdeği binlerce
  maddelik bir kanunda bile maddeyi birkaç adımda bulur (veya yokluğunu gösterir).
* Atıf yapılan madde `0` ise atıf kanunun bütününedir.
-/
namespace Mevzuat

/-- Kodlanmış madde numarası: `numara * 100 + ek harf sırası`. -/
abbrev Desig := Nat

/-- Bir kanun maddesi, güncel metne göre. -/
structure Madde where
  num : Desig
  /-- `true` ise güncel metin maddeyi mülga veya iptal edilmiş gösteriyor. -/
  mulga : Bool
deriving Repr

/-- Maddelerin madde numarasına göre sıralı ikili arama ağacı. -/
inductive MTree where
  | leaf
  | node (l : MTree) (m : Madde) (r : MTree)
deriving Repr

def MTree.bul : MTree → Desig → Option Madde
  | .leaf, _ => none
  | .node l m r, x => if x < m.num then l.bul x else if m.num < x then r.bul x else some m

/-- Atıf yapılan kanun. -/
structure Kanun where
  /-- `true` ise kanun bütünüyle yürürlükten kalkmıştır. -/
  mulga : Bool
  maddeler : MTree
  /-- `false` ise kanunun maddeleri okunamadı; yokluk iddiası yapılmaz. -/
  okunabilir : Bool
deriving Repr

/-- Bir atıf: numarası ve atıf yapılan madde (0 = kanunun bütünü). -/
structure Atif where
  id : Nat
  madde : Desig
deriving Repr

/-- Bir atıfın denetim sonucu. -/
inductive Sonuc where
  | tamam
  | kanunMulga
  | maddeMulga
  | maddeYok
  /-- Hedef eldeki verilerle denetlenemez; hata sayılmaz. -/
  | dogrulanamaz
deriving Repr, DecidableEq

/-- Kural: bir atıf, var olan ve yürürlükteki bir hükme gitmelidir. -/
def sonuc (k : Kanun) (a : Atif) : Sonuc :=
  if k.mulga then .kanunMulga else
  if a.madde == 0 then .tamam else
  if !k.okunabilir then .dogrulanamaz else
  match k.maddeler.bul a.madde with
  | none => .maddeYok
  | some m => if m.mulga then .maddeMulga else .tamam

/-- Sonuçları `tamam` olmayan atıflar. Boş liste = hepsi geçerli. -/
def hatalar (k : Kanun) (as : List Atif) : List (Nat × Sonuc) :=
  as.filterMap fun a => match sonuc k a with
    | .tamam => none
    | s => some (a.id, s)

end Mevzuat
