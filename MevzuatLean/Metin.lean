-- Yapısı DVNS Law'un `Testo.lean` dosyasından uyarlanmıştır (MIT, Copyright (c) 2026 Dove Vanno I Nostri Soldi);
-- lisans metni: third_party/dvns-law/LICENSE. Ayrıntı: THIRD_PARTY_NOTICES.md.
/-!
# MevzuatLean: metin denetimleri

Çekirdeğin bütün yayımlanmış örneklerde doğrulayabileceği iki basit kural:

* atıf yapılan tarih takvimde bulunmalıdır ("31 Haziran" veya "29 Şubat 1993" olmaz);
* art arda yinelenen sözcük ("ve ve") yazım hatasıdır.
-/
namespace Mevzuat.Metin

def artikYil (y : Nat) : Bool := (y % 4 == 0 && y % 100 != 0) || y % 400 == 0

def ayGunu (ay yil : Nat) : Nat :=
  match ay with
  | 2 => if artikYil yil then 29 else 28
  | 4 | 6 | 9 | 11 => 30
  | _ => 31

/-- `true` ise `yil` yılının `ay` ayının `gun`. günü vardır. -/
def tarihGecerli (gun ay yil : Nat) : Bool := 1 ≤ ay && ay ≤ 12 && 1 ≤ gun && gun ≤ ayGunu ay yil

/-- `i` sözcüğünün `i+1` sözcüğüne eşit olduğu yerler. -/
def tekrarlar (ws : List String) : List Nat :=
  let rec go : List String → Nat → List Nat
    | a :: b :: t, i => if a == b then i :: go (b :: t) (i + 1) else go (b :: t) (i + 1)
    | _, _ => []
  go ws 0

example : tarihGecerli 29 2 2024 = true := by decide
example : tarihGecerli 29 2 1993 = false := by decide
example : tarihGecerli 31 6 1912 = false := by decide
example : tekrarlar ["madde", "ve", "ve", "fıkra"] = [1] := by decide

end Mevzuat.Metin
