/-!
# MevzuatLean.Hukuk: sıralı arama ağacı

`Model.lean`deki `MTree` gibi bir ikili arama ağacı; farkı, sıralılık değişmezinin burada
tanımlanması ve arama doğruluğunun kanıtlanmasıdır:

* `bul_eleman`: arama bir değer döndürürse o değer ağaçtadır (sıralılık gerekmez).
* `bul_tam`: ağaç sıralıysa ağaçtaki her eleman aramayla bulunur.
* `bul_none`: ağaç sıralıysa aramanın `none` döndürmesi, anahtarın ağaçta olmadığını gösterir.

Sıralılık bir `Bool` denetimidir (`sirali`); üretilmiş veride `decide` ile kanıtlanır.
-/
namespace Mevzuat.Hukuk

inductive Agac (α : Type) where
  | bos
  | dugum (sol : Agac α) (anahtar : Nat) (deger : α) (sag : Agac α)
deriving Repr

namespace Agac

variable {α : Type}

def bul : Agac α → Nat → Option α
  | bos, _ => none
  | dugum l k v r, x => if x < k then l.bul x else if k < x then r.bul x else some v

def elemanlar : Agac α → List (Nat × α)
  | bos => []
  | dugum l k v r => l.elemanlar ++ (k, v) :: r.elemanlar

def altUygun : Option Nat → Nat → Bool
  | none, _ => true
  | some a, k => decide (a < k)

def ustUygun : Option Nat → Nat → Bool
  | none, _ => true
  | some b, k => decide (k < b)

/-- Bütün anahtarlar `lo` ile `hi` arasında (ikisi de hariç) ve ağaç sıralı. -/
def siraliArasi : Option Nat → Option Nat → Agac α → Bool
  | _, _, bos => true
  | lo, hi, dugum l k _ r =>
    altUygun lo k && ustUygun hi k && siraliArasi lo (some k) l && siraliArasi (some k) hi r

/-- Sıralılık değişmezi. -/
def sirali (t : Agac α) : Bool := siraliArasi none none t

theorem bul_eleman {t : Agac α} {k : Nat} {v : α} (h : t.bul k = some v) :
    (k, v) ∈ t.elemanlar := by
  induction t with
  | bos => simp [bul] at h
  | dugum l k0 v0 r ihl ihr =>
    simp only [bul] at h
    simp only [elemanlar, List.mem_append, List.mem_cons]
    by_cases h1 : k < k0
    · simp [h1] at h; exact Or.inl (ihl h)
    · by_cases h2 : k0 < k
      · simp [h1, h2] at h; exact Or.inr (Or.inr (ihr h))
      · simp [h1, h2] at h
        have : k = k0 := by omega
        subst this; subst h; exact Or.inr (Or.inl rfl)

theorem siraliArasi_sinir {t : Agac α} {lo hi : Option Nat} {k : Nat} {v : α}
    (hs : siraliArasi lo hi t = true) (hm : (k, v) ∈ t.elemanlar) :
    altUygun lo k = true ∧ ustUygun hi k = true := by
  induction t generalizing lo hi with
  | bos => simp [elemanlar] at hm
  | dugum l k0 v0 r ihl ihr =>
    simp only [siraliArasi, Bool.and_eq_true] at hs
    obtain ⟨⟨⟨hlo, hhi⟩, hl⟩, hr⟩ := hs
    simp only [elemanlar, List.mem_append, List.mem_cons, Prod.mk.injEq] at hm
    rcases hm with hm | ⟨rfl, rfl⟩ | hm
    · obtain ⟨a1, a2⟩ := ihl hl hm
      refine ⟨a1, ?_⟩
      cases hi with
      | none => rfl
      | some b => simp_all [ustUygun]; omega
    · exact ⟨hlo, hhi⟩
    · obtain ⟨a1, a2⟩ := ihr hr hm
      refine ⟨?_, a2⟩
      cases lo with
      | none => rfl
      | some a => simp_all [altUygun]; omega

theorem bul_tam_arasi {t : Agac α} {lo hi : Option Nat} {k : Nat} {v : α}
    (hs : siraliArasi lo hi t = true) (hm : (k, v) ∈ t.elemanlar) : t.bul k = some v := by
  induction t generalizing lo hi with
  | bos => simp [elemanlar] at hm
  | dugum l k0 v0 r ihl ihr =>
    have hs' := hs
    simp only [siraliArasi, Bool.and_eq_true] at hs'
    obtain ⟨⟨⟨_, _⟩, hl⟩, hr⟩ := hs'
    simp only [elemanlar, List.mem_append, List.mem_cons, Prod.mk.injEq] at hm
    rcases hm with hm | ⟨rfl, rfl⟩ | hm
    · have hk : k < k0 := by
        have := (siraliArasi_sinir hl hm).2
        simpa [ustUygun] using this
      simp only [bul, hk, ite_true]
      exact ihl hl hm
    · simp [bul]
    · have hk : k0 < k := by
        have := (siraliArasi_sinir hr hm).1
        simpa [altUygun] using this
      have hk' : ¬ k < k0 := by omega
      simp only [bul, hk, hk', ite_true, ite_false]
      exact ihr hr hm

/-- Arama tamlığı: sıralı ağaçtaki her eleman aramayla bulunur. -/
theorem bul_tam {t : Agac α} {k : Nat} {v : α} (hs : t.sirali = true)
    (hm : (k, v) ∈ t.elemanlar) : t.bul k = some v :=
  bul_tam_arasi hs hm

/-- Yokluk: sıralı ağaçta arama `none` döndürürse anahtar ağaçta yoktur. -/
theorem bul_none {t : Agac α} {k : Nat} (hs : t.sirali = true) (h : t.bul k = none) :
    ∀ v, (k, v) ∉ t.elemanlar := by
  intro v hm
  have := bul_tam hs hm
  rw [h] at this
  cases this

end Agac
end Mevzuat.Hukuk
