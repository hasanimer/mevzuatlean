import MevzuatLean.Hukuk.Kimlik
import MevzuatLean.Hukuk.Agac
import MevzuatLean.Hukuk.Yururluk

/-!
# MevzuatLean.Hukuk: norm verisi, yollama, geçiş hükmü ve atıf sonucu

* `NormVerisi`: bir normun yürürlük olayları ve maddeleri (sıralı arama ağacında).
  `tamListe = true` ise madde dizini tamdır; **yokluk iddiası yalnız bu durumda yapılır**.
  Liste tam değilse bulunamayan madde için sonuç `bilinmiyor`dur.
* `Yollama`: "… yapılan atıflar … yapılmış sayılır" türü hüküm (genel ya da özel); yeni karşılık
  bilinmiyorsa `yeni = none`.
* `GecisHukmu`: eski hükmün belirli bir güne kadar uygulanmaya devam etmesi.
* `Veritabani.yollamaListesiTam = false` iken kayıtlı yollamanın bulunmaması "yollama yok"
  anlamına gelmez; sonuç `kopuk … false` olur (yollama yokluğu kanıtlı değil).
* `atifSonucu`: bir atıfın belirli bir gündeki sonucu.
-/
namespace Mevzuat.Hukuk

/-- Bir maddenin fıkra ya da bent düzeyindeki kaydı. -/
structure AltKayit where
  fikra : Nat
  bent : Option Nat := none
  olaylar : List Olay
deriving Repr

/-- Bir maddenin kaydı. `altlarTam = true` ise fıkra/bent listesi tamdır. -/
structure MaddeKaydi where
  no : MaddeNo
  olaylar : List Olay
  altlar : List AltKayit := []
  altlarTam : Bool := false
deriving Repr

/-- Bir normun verisi. Ağacın anahtarı `MaddeNo.kod`'dur. -/
structure NormVerisi where
  kimlik : NormKimligi
  olaylar : List Olay
  maddeler : Agac MaddeKaydi
  /-- `true` ise madde dizini tamdır (yokluk iddiası yalnız bu durumda). -/
  tamListe : Bool
  /-- Kaynak metnin alındığı gün; günü bilinmeyen olaylar bu günden önce gerçekleşmiştir. -/
  veriGunu : Gun
deriving Repr

inductive YollamaTuru where
  /-- Bir normun ya da hükümlerin bütününe yapılan atıfları yönlendirir. -/
  | genel
  /-- Belirli bir hükme yapılan atıfı belirli bir hükme yönlendirir. -/
  | ozel
  | belirtilmedi
deriving DecidableEq, Repr

/-- Yollamanın ya da geçiş hükmünün hangi eski hedefe yapılan atıfları kapsadığı. -/
inductive Kapsam where
  | norm (k : NormKimligi)
  | hukum (k : NormKimligi) (y : HukumYolu)
deriving DecidableEq, Repr

def Kapsam.kapsar : Kapsam → Hedef → Bool
  | .norm k, h => h.norm.eslesir k
  | .hukum k y, h => h.norm.eslesir k && h.yol == some y

structure Yollama where
  tur : YollamaTuru
  kapsam : Kapsam
  /-- Yeni karşılık; metinden belirlenemiyorsa `none`. -/
  yeni : Option Hedef
  /-- Yollamayı getiren hüküm, ör. "6495 m. 102/2". -/
  dayanak : String
  /-- Yollama hükmünün yürürlük günü (`none`: bilinmiyor, veri gününden önce). -/
  gun : Option Gun
  veriGunu : Gun
deriving Repr

/-- Eski hükmün, `bitis` gününe kadar (hariç) uygulanmaya devam etmesi. -/
structure GecisHukmu where
  kapsam : Kapsam
  dayanak : String
  bitis : Option Gun := none
deriving Repr

def GecisHukmu.uygulanir (gh : GecisHukmu) (g : Gun) : Bool :=
  match gh.bitis with
  | none => true
  | some b => decide (g < b)

structure Veritabani where
  normlar : List NormVerisi
  /-- `true` ise norm listesi tamdır; listede olmayan norm `yok` sayılır. -/
  normListesiTam : Bool
  yollamalar : List Yollama
  /-- `true` ise yollama listesi tamdır; kayıt bulunmaması yollama yokluğunu gösterir. -/
  yollamaListesiTam : Bool
  gecisHukumleri : List GecisHukmu := []

def Veritabani.normBul (db : Veritabani) (k : NormKimligi) : Option NormVerisi :=
  db.normlar.find? (fun n => n.kimlik.eslesir k)

/-- Norm yürürlükteyken bir hüküm yolunun durumu. Üst düzey (madde) yürürlükte değilse alt düzey
(fıkra, bent) de değildir. -/
def NormVerisi.hukumDurumu (n : NormVerisi) (y : HukumYolu) (g : Gun) : Durum :=
  match n.maddeler.bul y.madde.kod with
  | none => if n.tamListe then .yok else .bilinmiyor
  | some m =>
    if m.no ≠ y.madde then .bilinmiyor else
    match y.fikra with
    | none => durumAl m.olaylar n.veriGunu g
    | some f =>
      match durumAl m.olaylar n.veriGunu g with
      | .yururlukte =>
        match m.altlar.find? (fun a => a.fikra == f && a.bent == y.bent) with
        | some a => durumAl a.olaylar n.veriGunu g
        | none => if m.altlarTam then .yok else .bilinmiyor
      | s => s

/-- Hedefin durumu ve durumun norm düzeyinde mi (`true`) yoksa hüküm düzeyinde mi belirlendiği. -/
def hedefTespiti (db : Veritabani) (h : Hedef) (g : Gun) : Durum × Bool :=
  match db.normBul h.norm with
  | none => (if db.normListesiTam then .yok else .bilinmiyor, true)
  | some n =>
    match durumAl n.olaylar n.veriGunu g with
    | .yururlukte =>
      match h.yol with
      | none => (.yururlukte, true)
      | some y => (n.hukumDurumu y g, false)
    | s => (s, true)

inductive YollamaCozumu where
  | cozuldu (dayanak : String) (yeni : Option Hedef)
  /-- Kapsayan yollama var ama o günde yürürlükte olup olmadığı bilinmiyor. -/
  | bilinmiyor (dayanak : String)
  /-- Kayıtlı yollama yok; yollama listesi tam olmadığından bu, yollama yokluğunu göstermez. -/
  | kayitYok
  /-- Tam yollama listesinde kapsayan yollama yok. -/
  | yok
deriving DecidableEq, Repr

def yollamaCozumu (db : Veritabani) (h : Hedef) (g : Gun) : YollamaCozumu :=
  let ilgili := db.yollamalar.filter (fun r => r.kapsam.kapsar h)
  match ilgili.find? (fun r => oldu r.gun r.veriGunu g == .evet) with
  | some r => .cozuldu r.dayanak r.yeni
  | none =>
    match ilgili.find? (fun r => oldu r.gun r.veriGunu g == .bilinmiyor) with
    | some r => .bilinmiyor r.dayanak
    | none => if db.yollamaListesiTam then .yok else .kayitYok

/-- Bir atıf: atıfı yapan yer, hedef ve değerlendirme günü. -/
structure Atif where
  kaynak : Yer
  hedef : Hedef
  gun : Gun
deriving DecidableEq, Repr

inductive AtifSonucu where
  | tamam
  /-- Hedef yürürlükte değil (`durum`), kayıtlı geçiş hükmü ve yollama yok. `normDuzeyinde`: durum
  normun bütünü için mi. `yollamaYokluguKanitli`: yollama listesi tam mı. -/
  | kopuk (durum : Durum) (normDuzeyinde : Bool) (yollamaYokluguKanitli : Bool)
  | yollamaylaCozuldu (dayanak : String) (yeni : Option Hedef)
  | gecisHukmuyleUygulanir (dayanak : String)
  | henuzYururlukteDegil
  | bilinmiyor
deriving DecidableEq, Repr

def atifSonucu (db : Veritabani) (a : Atif) : AtifSonucu :=
  match hedefTespiti db a.hedef a.gun with
  | (.yururlukte, _) => .tamam
  | (.bilinmiyor, _) => .bilinmiyor
  | (.henuzYururlukteDegil, _) => .henuzYururlukteDegil
  | (d, nd) =>
    match db.gecisHukumleri.find? (fun gh => gh.kapsam.kapsar a.hedef && gh.uygulanir a.gun) with
    | some gh => .gecisHukmuyleUygulanir gh.dayanak
    | none =>
      match yollamaCozumu db a.hedef a.gun with
      | .cozuldu dy yeni => .yollamaylaCozuldu dy yeni
      | .bilinmiyor _ => .bilinmiyor
      | .kayitYok => .kopuk d nd false
      | .yok => .kopuk d nd true

def AtifSonucu.kopukMu : AtifSonucu → Bool
  | .kopuk _ _ _ => true
  | _ => false

/-- Atıfın gerçekten (yollamasız) kopuk olup olmadığı, üç değerli: yollama listesi tam değilse
"bilinmiyor". -/
def AtifSonucu.etkinKopukluk : AtifSonucu → Uc
  | .kopuk _ _ true => .evet
  | .kopuk _ _ false => .bilinmiyor
  | .bilinmiyor => .bilinmiyor
  | _ => .hayir

/-- Kaynak hükmün metninden çıkarılmış atıf listesi (Python çıkarımı; Lean'e veri olarak girer). -/
structure KaynakHukum where
  yer : Yer
  atiflar : List Hedef
deriving Repr

def KaynakHukum.atifVar (k : KaynakHukum) (h : Hedef) : Bool := k.atiflar.contains h

/-- Kaynak hükmün kendi durumu (hüküm de bir hedef gibi sorgulanır). -/
def kaynakDurumu (db : Veritabani) (y : Yer) (g : Gun) : Durum :=
  (hedefTespiti db ⟨y.norm, some y.yol⟩ g).1

end Mevzuat.Hukuk
