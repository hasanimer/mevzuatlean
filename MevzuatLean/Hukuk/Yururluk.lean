import MevzuatLean.Hukuk.Kimlik

/-!
# MevzuatLean.Hukuk: yürürlük, değişiklik, ilga, iptal

Bir hükmün (ya da bütün normun) yürürlük geçmişi, sıralı bir olay listesidir:

* `yururlugeGiris`: hüküm o gün yürürlüğe girer.
* `degisiklik`: metni değiştirir; yürürlük durumunu değiştirmez.
* `ilga`: kaldırma; o gün (dahil) hüküm mülgadır.
* `iptal`: Anayasa Mahkemesi kararıyla iptal. `yururlukGunu`, iptalin hüküm doğurduğu gündür.
  Ertelenmiş iptalde (AY m. 153/3) karar yayımlanmış olsa da hüküm bu güne kadar yürürlüktedir.
* `kaldirmaninIptali`: hükmü kaldıran düzenlemenin iptali. **Modelin varsayımı:** iptalin hüküm
  doğurduğu günden itibaren kaldırılan hüküm yeniden yürürlüğe girer. Bu, hukuken tartışmalı bir
  sonuçtur; model yalnız bu varsayım altında hesap yapar.

Her olayın günü `Option Gun`'dür. `none`: gün bilinmiyor, ama olayın veri gününden (`veriGunu`,
kaynak metnin indirildiği gün) önce gerçekleştiği biliniyor. Böylece güncel metinden okunan
"(Mülga: …)" notu, tarihi çıkarılmadan da kullanılabilir: veri gününde ve sonrasında hüküm
mülgadır; daha önceki bir günde durum **bilinmiyor**dur.

Liste kronolojik sıradadır (modelin varsayımı); Lean bu sırayı denetlemez.
-/
namespace Mevzuat.Hukuk

/-- Üç değerli doğruluk. -/
inductive Uc where
  | evet
  | hayir
  | bilinmiyor
deriving DecidableEq, Repr

/-- Yarı açık yürürlük aralığı `[bas, bit)`; `bit = none` hâlâ yürürlükte. -/
structure Aralik where
  bas : Gun
  bit : Option Gun := none
deriving DecidableEq, Repr

def Aralik.icerir (a : Aralik) (g : Gun) : Bool :=
  decide (a.bas ≤ g) && match a.bit with
    | none => true
    | some b => decide (g < b)

/-- Anayasa Mahkemesi kararı (kayıt; Lean kararın içeriğini kanıtlamaz). -/
structure AymKarari where
  esas : String
  karar : String
  kararGunu : Option Gun := none
  yayimGunu : Option Gun := none
deriving DecidableEq, Repr

inductive Olay where
  | yururlugeGiris (gun : Option Gun)
  | degisiklik (gun : Option Gun) (getiren : String)
  | ilga (gun : Option Gun) (kaldiran : String)
  | iptal (karar : Option AymKarari) (yururlukGunu : Option Gun)
  | kaldirmaninIptali (karar : Option AymKarari) (gun : Option Gun)
deriving DecidableEq, Repr

def Olay.gun : Olay → Option Gun
  | .yururlugeGiris g => g
  | .degisiklik g _ => g
  | .ilga g _ => g
  | .iptal _ g => g
  | .kaldirmaninIptali _ g => g

/-- Bir günde hükmün durumu. -/
inductive Durum where
  | yururlukte
  | mulga
  | iptal
  | henuzYururlukteDegil
  /-- Tam listede bulunmayan hüküm ya da norm. -/
  | yok
  /-- Eldeki veriyle belirlenemez. -/
  | bilinmiyor
deriving DecidableEq, Repr

/-- Olay `g` gününde (dahil) gerçekleşmiş mi? Günü bilinmeyen olay veri gününde gerçekleşmiş sayılır,
öncesi için bilinmiyor. -/
def oldu (gun : Option Gun) (veriGunu g : Gun) : Uc :=
  match gun with
  | some d => if d ≤ g then .evet else .hayir
  | none => if veriGunu ≤ g then .evet else .bilinmiyor

/-- Olayın duruma etkisi. -/
def uygula : Olay → Durum → Durum
  | .yururlugeGiris _, .henuzYururlukteDegil => .yururlukte
  | .yururlugeGiris _, s => s
  | .degisiklik _ _, s => s
  | .ilga _ _, _ => .mulga
  | .iptal _ _, _ => .iptal
  | .kaldirmaninIptali _ _, .mulga => .yururlukte
  | .kaldirmaninIptali _ _, s => s

/-- Bir adım: olay olduysa uygula, olmadıysa geç; olup olmadığı bilinmiyorsa ve olay durumu
değiştirecekse durum bilinmiyor olur. -/
def adim (veriGunu g : Gun) (s : Durum) (e : Olay) : Durum :=
  match oldu e.gun veriGunu g with
  | .evet => uygula e s
  | .hayir => s
  | .bilinmiyor => if uygula e s = s then s else .bilinmiyor

/-- Olay listesine göre `g` günündeki durum. Hiç olay yoksa hüküm henüz yürürlükte değildir. -/
def durumAl (olaylar : List Olay) (veriGunu g : Gun) : Durum :=
  olaylar.foldl (adim veriGunu g) .henuzYururlukteDegil

/-! ### Genel teoremler -/

/-- Mülga tarihinden önceki günlerde (yürürlüğe girişten sonra) hüküm yürürlüktedir. -/
theorem ilgadan_once_yururlukte {b d g v : Gun} {k : String} (hb : b ≤ g) (hd : g < d) :
    durumAl [.yururlugeGiris (some b), .ilga (some d) k] v g = .yururlukte := by
  have : ¬ d ≤ g := Nat.not_le.mpr hd
  simp [durumAl, adim, oldu, Olay.gun, uygula, hb, this]

/-- İlga gününde ve sonrasında hüküm mülgadır. -/
theorem ilgadan_sonra_mulga {b d g v : Gun} {k : String} (hb : b ≤ g) (hd : d ≤ g) :
    durumAl [.yururlugeGiris (some b), .ilga (some d) k] v g = .mulga := by
  simp [durumAl, adim, oldu, Olay.gun, uygula, hb, hd]

/-- Ertelenmiş iptal: karar yayımlanmış olsa da iptalin hüküm doğurduğu günden önce hüküm yürürlüktedir. -/
theorem ertelenmis_iptal_oncesi {b d g v : Gun} {k : AymKarari} (hb : b ≤ g) (hd : g < d) :
    durumAl [.yururlugeGiris (some b), .iptal (some k) (some d)] v g = .yururlukte := by
  have : ¬ d ≤ g := Nat.not_le.mpr hd
  simp [durumAl, adim, oldu, Olay.gun, uygula, hb, this]

/-- Ertelenmiş iptal: iptalin hüküm doğurduğu gün ve sonrasında hüküm iptal edilmiştir. -/
theorem ertelenmis_iptal_sonrasi {b d g v : Gun} {k : AymKarari} (hb : b ≤ g) (hd : d ≤ g) :
    durumAl [.yururlugeGiris (some b), .iptal (some k) (some d)] v g = .iptal := by
  simp [durumAl, adim, oldu, Olay.gun, uygula, hb, hd]

/-- Kaldırmanın iptali (modelin varsayımıyla): kaldıran hükmün iptali hüküm doğurduktan sonra
kaldırılan hüküm yeniden yürürlüktedir. -/
theorem kaldirmanin_iptali_sonrasi {b d e g v : Gun} {k : String} {c : AymKarari}
    (hb : b ≤ g) (hd : d ≤ g) (he : e ≤ g) :
    durumAl [.yururlugeGiris (some b), .ilga (some d) k, .kaldirmaninIptali (some c) (some e)] v g =
      .yururlukte := by
  simp [durumAl, adim, oldu, Olay.gun, uygula, hb, hd, he]

/-- Günü bilinmeyen kaldırma, veri gününden önceki bir gün için "bilinmiyor" verir: model
tarihsiz bir mülga notundan geçmişe dönük sonuç çıkarmaz. -/
theorem tarihsiz_ilga_gecmiste_bilinmiyor {g v : Gun} {k : String} (h : g < v) :
    durumAl [.yururlugeGiris none, .ilga none k] v g = .bilinmiyor := by
  have : ¬ v ≤ g := Nat.not_le.mpr h
  simp [durumAl, adim, oldu, Olay.gun, uygula, this]

/-- Günü bilinmeyen kaldırma, veri gününde ve sonrasında "mülga" verir. -/
theorem tarihsiz_ilga_veri_gununde_mulga {g v : Gun} {k : String} (h : v ≤ g) :
    durumAl [.yururlugeGiris none, .ilga none k] v g = .mulga := by
  simp [durumAl, adim, oldu, Olay.gun, uygula, h]

private theorem uygula_belirli {e : Olay} {s : Durum} (h : s ≠ .bilinmiyor) :
    uygula e s ≠ .bilinmiyor := by
  cases e <;> cases s <;> simp_all [uygula]

private theorem adim_belirli {v g : Gun} {e : Olay} {s : Durum} (hs : s ≠ .bilinmiyor)
    (he : e.gun.isSome = true) : adim v g s e ≠ .bilinmiyor := by
  unfold adim oldu
  cases hg : e.gun with
  | none => simp [hg] at he
  | some d =>
    by_cases hdg : d ≤ g
    · simp [hdg]; exact uygula_belirli hs
    · simp [hdg]; exact hs

private theorem foldl_belirli {v g : Gun} (l : List Olay) (s : Durum) (hs : s ≠ .bilinmiyor)
    (hl : ∀ e ∈ l, e.gun.isSome = true) : l.foldl (adim v g) s ≠ .bilinmiyor := by
  induction l generalizing s with
  | nil => simpa using hs
  | cons e t ih =>
    simp only [List.foldl]
    apply ih
    · exact adim_belirli hs (hl e (by simp))
    · intro x hx; exact hl x (by simp [hx])

/-- Bütün olayların günü biliniyorsa durum hiçbir günde "bilinmiyor" olmaz. -/
theorem tarihli_olaylar_belirli {v g : Gun} (l : List Olay) (hl : ∀ e ∈ l, e.gun.isSome = true) :
    durumAl l v g ≠ .bilinmiyor :=
  foldl_belirli l .henuzYururlukteDegil (by decide) hl

/-- Değişiklik olayı yürürlük durumunu değiştirmez (yalnız metni değiştirir). -/
theorem degisiklik_durumu_korur (l : List Olay) (v g : Gun) (d : Option Gun) (k : String) :
    durumAl (l ++ [.degisiklik d k]) v g = durumAl l v g := by
  unfold durumAl
  rw [List.foldl_append]
  simp only [List.foldl]
  unfold adim
  split <;> simp [uygula]

/-- Yürürlük aralığı ile olay listesi uyumludur: tarihli giriş ve ilgada hüküm, tam olarak
`[giriş, ilga)` yarı açık aralığındaki günlerde yürürlüktedir. -/
theorem aralik_ile_uyumlu {b d g v : Gun} {k : String} :
    durumAl [.yururlugeGiris (some b), .ilga (some d) k] v g = .yururlukte ↔
      (Aralik.mk b (some d)).icerir g = true := by
  by_cases hb : b ≤ g <;> by_cases hd : d ≤ g <;>
    simp [durumAl, adim, oldu, Olay.gun, uygula, Aralik.icerir, hb, hd]
  all_goals exact Nat.lt_of_not_le hd

end Mevzuat.Hukuk
