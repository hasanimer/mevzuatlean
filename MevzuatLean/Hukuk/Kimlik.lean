/-!
# MevzuatLean.Hukuk: norm kimliği ve hüküm yolu

Bu modül mevcut `Model.lean` ve `Zaman.lean` dosyalarına dokunmaz; ayrı bir ad alanındadır
(`Mevzuat.Hukuk`).

* Norm kimliği: tür, numara, (biliniyorsa) tertip.
* Madde numarası: madde türü (madde, ek, geçici, ek geçici, mükerrer), numara ve harf eki.
  Harf eki Türk alfabesindeki sırasıyla tutulur (`A` = 1, `Ç` = 4, `Z` = 29; ek yoksa 0).
* Hüküm yolu: madde, isteğe bağlı fıkra ve bent. Bent de harf sırasıyla tutulur.
* Hedef: norm ve isteğe bağlı hüküm yolu (`none` = normun bütünü).
-/
namespace Mevzuat.Hukuk

/-- Gün, `aaaammgg` biçiminde bir sayı (ör. `20261211`). -/
abbrev Gun := Nat

/-- Normun türü. -/
inductive NormTuru where
  | anayasa
  | kanun
  /-- Kanun hükmünde kararname. -/
  | khk
  /-- Cumhurbaşkanlığı kararnamesi. -/
  | cbk
  /-- Cumhurbaşkanlığı yönetmeliği. -/
  | cbYonetmelik
  /-- Bakanlar Kurulu yönetmeliği. -/
  | bkYonetmelik
  | tuzuk
  | kurumYonetmeligi
  | diger
deriving DecidableEq, Repr

/-- Norm kimliği. `tertip = none`: tertip bilinmiyor ya da atıfta belirtilmemiş. -/
structure NormKimligi where
  tur : NormTuru
  no : Nat
  tertip : Option Nat := none
deriving DecidableEq, Repr

/-- İki kimlik aynı normu gösterebilir mi? Tür ve numara aynı olmalı; tertip ikisinde de
biliniyorsa aynı olmalıdır. -/
def NormKimligi.eslesir (a b : NormKimligi) : Bool :=
  a.tur == b.tur && a.no == b.no &&
  match a.tertip, b.tertip with
  | some x, some y => x == y
  | _, _ => true

/-- Madde türü. -/
inductive MaddeTuru where
  | madde
  | ek
  | gecici
  /-- Ek geçici madde. -/
  | ekGecici
  | mukerrer
deriving DecidableEq, Repr

/-- Arama anahtarındaki sıra (madde türleri birbirine karışmasın diye). -/
def MaddeTuru.sira : MaddeTuru → Nat
  | .madde => 0
  | .ek => 1
  | .gecici => 2
  | .ekGecici => 3
  | .mukerrer => 4

/-- Türk alfabesi (29 harf), sırasıyla. -/
def turkAlfabesi : List Char :=
  ['A', 'B', 'C', 'Ç', 'D', 'E', 'F', 'G', 'Ğ', 'H', 'I', 'İ', 'J', 'K', 'L', 'M', 'N', 'O', 'Ö',
   'P', 'R', 'S', 'Ş', 'T', 'U', 'Ü', 'V', 'Y', 'Z']

private def siraBul : List Char → Char → Nat → Nat
  | [], _, _ => 0
  | x :: xs, c, i => if x == c then i else siraBul xs c (i + 1)

/-- Harfin Türk alfabesindeki sırası (`A` = 1); alfabede yoksa 0. -/
def harfSira (c : Char) : Nat := siraBul turkAlfabesi c 1

/-- Madde numarası: tür, numara ve harf eki (`0` = ek yok; `14/Ç` için `harf = 4`). -/
structure MaddeNo where
  tur : MaddeTuru
  no : Nat
  harf : Nat := 0
deriving DecidableEq, Repr

/-- Arama ağacında kullanılan sayısal anahtar. Sıra: önce tür, sonra numara, sonra harf. -/
def MaddeNo.kod (m : MaddeNo) : Nat := (m.tur.sira * 10000 + m.no) * 32 + m.harf

/-- Anahtarın birebir olduğu sınırlar: numara 10000'den, harf sırası 32'den küçük. -/
def MaddeNo.gecerli (m : MaddeNo) : Bool := decide (m.no < 10000) && decide (m.harf < 32)

/-- Hüküm yolu: madde, isteğe bağlı fıkra ve bent (bent harf sırasıyla, `a` = 1). -/
structure HukumYolu where
  madde : MaddeNo
  fikra : Option Nat := none
  bent : Option Nat := none
deriving DecidableEq, Repr

/-- Atıfın hedefi: norm ve isteğe bağlı hüküm yolu (`none` = normun bütünü). -/
structure Hedef where
  norm : NormKimligi
  yol : Option HukumYolu
deriving DecidableEq, Repr

/-- Atıfı yapan yer: norm ve hüküm yolu. -/
structure Yer where
  norm : NormKimligi
  yol : HukumYolu
deriving DecidableEq, Repr

/-! ### Kimlik teoremleri -/

theorem MaddeTuru.sira_birebir {a b : MaddeTuru} (h : a.sira = b.sira) : a = b := by
  cases a <;> cases b <;> simp_all [MaddeTuru.sira]

/-- Sınırlar içinde madde anahtarı birebirdir: iki farklı madde aynı anahtarı alamaz. -/
theorem MaddeNo.kod_birebir {a b : MaddeNo} (ha : a.gecerli = true) (hb : b.gecerli = true)
    (h : a.kod = b.kod) : a = b := by
  obtain ⟨t1, n1, h1⟩ := a
  obtain ⟨t2, n2, h2⟩ := b
  simp only [MaddeNo.gecerli, MaddeNo.kod, Bool.and_eq_true, decide_eq_true_eq] at ha hb h
  have hh : h1 = h2 := by omega
  have hn : n1 = n2 := by omega
  have ht : t1.sira = t2.sira := by omega
  have := MaddeTuru.sira_birebir ht
  subst hh; subst hn; subst this; rfl

/-- Türk alfabesi sırası: `C` < `Ç` < `D`, `G` < `Ğ` < `H`, `I` < `İ` < `J`, `S` < `Ş` < `T`. -/
theorem harfSira_turkce :
    harfSira 'C' = 3 ∧ harfSira 'Ç' = 4 ∧ harfSira 'D' = 5 ∧ harfSira 'Ğ' = 9 ∧
    harfSira 'I' = 11 ∧ harfSira 'İ' = 12 ∧ harfSira 'Ş' = 23 ∧ harfSira 'Z' = 29 ∧
    harfSira 'Q' = 0 := by decide

end Mevzuat.Hukuk
