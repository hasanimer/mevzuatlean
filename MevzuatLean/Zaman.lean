-- Yapısı DVNS Law'un `Storico.lean` dosyasından uyarlanmıştır (MIT, Copyright (c) 2026 Dove Vanno I Nostri Soldi);
-- lisans metni: third_party/dvns-law/LICENSE. Ayrıntı: THIRD_PARTY_NOTICES.md.
import MevzuatLean.Model

/-!
# MevzuatLean: zaman modeli

`Model.lean` yalnızca bugünkü metne bakar. Burada her mülga oluşuna tarihi eklenir; böylece bir
atıfın *belirli bir günde* geçerli olup olmadığı sorulabilir: atıfı yapan hükmün doğduğu gün,
hedefin mülga edilmesinden önceki gün, bugün.

Tarihler `aaaammgg` biçiminde `Nat`'tır (ör. `20180709`). `0` = hiç mülga olmamış.
Mülga tarihi, mülga edici hükmün yürürlüğe girdiği ilk gündür: o gün dahil hedef artık yürürlükte
değildir (`mulgaEntro`).

Mevcut `Model.lean` değişmez; bu dosya ayrı bir ad alanındadır (`Mevzuat.Zaman`).
-/
namespace Mevzuat.Zaman

/-- Gün, `aaaammgg` biçiminde bir sayı. -/
abbrev Gun := Nat

/-- Hedef kanunun bir maddesi ve (varsa) mülga edildiği gün. -/
structure MaddeT where
  num : Desig
  mulgaTarihi : Gun
deriving Repr

/-- Zamanlı hedef kanun. `mulgaTarihi = 0`: kanun bütünüyle mülga edilmemiş. -/
structure KanunT where
  mulgaTarihi : Gun
  maddeler : List MaddeT
deriving Repr

/-- Belirli bir günde değerlendirilen atıf (`madde = 0`: kanunun bütününe atıf). -/
structure AtifT where
  id : Nat
  madde : Desig
  gun : Gun
deriving Repr

/-- Bir atıfın o gündeki denetim sonucu. -/
inductive SonucT where
  | tamam
  | kanunMulga
  | maddeMulga
  /-- Madde, elimizdeki zamanlı listede yok; hata sayılmaz. -/
  | dogrulanamaz
deriving Repr, DecidableEq

/-- `d` gününde (veya öncesinde) mülga edilmiş mi? `d = 0` hiç mülga edilmemiş demektir. -/
def mulgaEntro (d g : Gun) : Bool := d != 0 && decide (d ≤ g)

def maddeBul : List MaddeT → Desig → Option MaddeT
  | [], _ => none
  | m :: t, x => if m.num == x then some m else maddeBul t x

/-- Kural, atıfın günü için: o gün atıf yürürlükteki bir hükme gitmelidir. -/
def sonucAl (k : KanunT) (a : AtifT) : SonucT :=
  if mulgaEntro k.mulgaTarihi a.gun then .kanunMulga else
  if a.madde == 0 then .tamam else
  match maddeBul k.maddeler a.madde with
  | none => .dogrulanamaz
  | some m => if mulgaEntro m.mulgaTarihi a.gun then .maddeMulga else .tamam

/-- Sonuç atıfın kopuk olduğunu gösteriyor mu? -/
def kopukMu (s : SonucT) : Bool := s == .kanunMulga || s == .maddeMulga

/-- İki mülga tarihinden sıfır olmayan en erkeni; ikisi de sıfırsa `0`. -/
def erkenTarih (a b : Gun) : Gun :=
  if a == 0 then b else if b == 0 then a else if a ≤ b then a else b

/-- Maddenin mülga tarihi; madde `0` (kanunun bütünü) veya listede yoksa `0`. -/
def maddeTarihi (k : KanunT) (x : Desig) : Gun :=
  if x == 0 then 0 else
  match maddeBul k.maddeler x with
  | none => 0
  | some m => m.mulgaTarihi

/-- Atıf, hedef bakımından hangi günden beri kopuk (`0` = kopuk değil / bilinmiyor).
Kanun bütünüyle ya da atıf yapılan madde, hangisi önce mülga olduysa o gün. -/
def kopukGunu (k : KanunT) (a : AtifT) : Gun :=
  erkenTarih k.mulgaTarihi (maddeTarihi k a.madde)

/-- Atıfı yapan hükmün doğduğu günde (`dogum`) atıf zaten kopuk muydu? (nasıl doğdu: kopuk) -/
def dogduguGundeKopuk (k : KanunT) (a : AtifT) (dogum : Gun) : Bool :=
  kopukMu (sonucAl k { a with gun := dogum })

/-- Doğduğu gün sağlam, `bugun`de kopuk: atıfın ömrü boyunca kopmuş olması. -/
def omruBoyuncaKopuk (k : KanunT) (a : AtifT) (dogum bugun : Gun) : Bool :=
  !dogduguGundeKopuk k a dogum && kopukMu (sonucAl k { a with gun := bugun })

/-! ### Küçük örnekler (oyuncak kanun) -/

/-- Oyuncak: 19. madde 9 Temmuz 2018'de mülga; kanun mülga değil. -/
def ornekKanun : KanunT := ⟨0, [⟨1900, 20180709⟩, ⟨2000, 0⟩]⟩

example : sonucAl ornekKanun ⟨1, 1900, 20180708⟩ = .tamam := by decide +kernel
example : sonucAl ornekKanun ⟨1, 1900, 20180709⟩ = .maddeMulga := by decide +kernel
example : sonucAl ornekKanun ⟨1, 2000, 20261210⟩ = .tamam := by decide +kernel
example : sonucAl ornekKanun ⟨1, 2100, 20261210⟩ = .dogrulanamaz := by decide +kernel
example : kopukGunu ornekKanun ⟨1, 1900, 20261210⟩ = 20180709 := by decide +kernel
example : omruBoyuncaKopuk ornekKanun ⟨1, 1900, 0⟩ 20100101 20261210 = true := by decide +kernel
example : dogduguGundeKopuk ornekKanun ⟨1, 1900, 0⟩ 20200101 = true := by decide +kernel

/-- Oyuncak: kanun bütünüyle 1 Haziran 2005'te mülga. -/
def ornekMulgaKanun : KanunT := ⟨20050601, []⟩

example : sonucAl ornekMulgaKanun ⟨1, 0, 20050531⟩ = .tamam := by decide +kernel
example : sonucAl ornekMulgaKanun ⟨1, 0, 20050601⟩ = .kanunMulga := by decide +kernel
example : kopukGunu ornekMulgaKanun ⟨1, 0, 20261210⟩ = 20050601 := by decide +kernel

end Mevzuat.Zaman
