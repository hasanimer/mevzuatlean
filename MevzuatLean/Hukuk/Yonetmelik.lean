import MevzuatLean.Hukuk.Kimlik
import MevzuatLean.Hukuk.Agac
import MevzuatLean.Hukuk.Yururluk
import MevzuatLean.Hukuk.Atif

/-!
# MevzuatLean.Hukuk.Yonetmelik: yönetmelik atıf doğrulaması yardımcıları

Bu modül, mevcut `Mevzuat.Hukuk` tiplerini (`NormTuru`, `NormKimligi`, `HukumYolu`, `Hedef`,
`Yer`, `KaynakHukum`, `Veritabani`, `YollamaCozumu`, `AtifSonucu`) yeniden kullanarak
yönetmelik kaynaklı (Cumhurbaşkanlığı yönetmeliği, Bakanlar Kurulu yönetmeliği ve
kurum/kuruluş yönetmeliği) atıfların biçimsel değerlendirmesi için yardımcı tanımlar sunar.

## Kanıt sınırları

Bu modül ve `MevzuatLean.Gen.YonetmelikTeoremleri` dosyasındaki teoremler **yalnızca**
ayrıştırılmış ve veritabanına işlenmiş yapısal veri üzerinde hesaplanan biçimsel sonuçları
kanıtlar:

1. Kaynak normun yönetmelik türünde olduğu (`yonetmelikTuruMu`),
2. Kaynak maddenin metninden düzenli ifadelerle çıkarılan atıf listesinde hedefin yer aldığı,
3. Veri gününde kaynak maddenin güncel metin notlarına göre yürürlükte olduğu,
4. Hedef normun/maddenin veri günündeki durumu (mülga, iptal, tam dizinde yok) ve kayıtlı
   yollama varsa bunun hedefi kapsadığı.

**Kanıt dışı olanlar:**
- Kaynak metnin resmi yayım metniyle birebir uygunluğu ve ayrıştırıcı eksiksizliği,
- Atıf cümlesinin hukuken tam olarak bu hedefi kastettiği (anlam kayması, isim benzerliği),
- Kayıtlı yollama bulunmamasının hukuken yollama olmadığı anlamına gelmesi (`yollamaListesiTam = false`),
- Yönetmelik hükmünün hukuki geçersizliği, uygulanabilirliği veya idari yargı sonucu,
- Fıkra ve bent düzeyindeki kısmi yürürlük/ilga ayrımları.
-/
namespace Mevzuat.Hukuk.Yonetmelik

open Mevzuat.Hukuk

/-- Norm türünün yönetmelik sınıflarından biri olup olmadığı. -/
def yonetmelikTuruMu : NormTuru → Bool
  | .cbYonetmelik => true
  | .bkYonetmelik => true
  | .kurumYonetmeligi => true
  | _ => false

/-- Yönetmelik için norm kimliği kurucusu (varsayılan tertip: 5). -/
def yonetmelikKimligi (tur : NormTuru) (no : Nat) (tertip : Option Nat := some 5) : NormKimligi :=
  ⟨tur, no, tertip⟩

/-- Madde düzeyinde hüküm yolu kısaltması. -/
def hukumYolu (tur : MaddeTuru) (no : Nat) (harf : Nat := 0) : HukumYolu :=
  ⟨⟨tur, no, harf⟩, none, none⟩

/-- Yönetmelik içindeki kaynak hüküm yeri. -/
def yonetmelikYeri (tur : NormTuru) (no : Nat) (m : MaddeNo)
    (tertip : Option Nat := some 5) : Yer :=
  ⟨yonetmelikKimligi tur no tertip, ⟨m, none, none⟩⟩

/-- Normun bütününe yönelik hedef kısaltması. -/
def hedefNorm (tur : NormTuru) (no : Nat) : Hedef :=
  ⟨⟨tur, no, none⟩, none⟩

/-- Belirli bir maddeye yönelik hedef kısaltması. -/
def hedefHukum (tur : NormTuru) (no : Nat) (m : MaddeNo) : Hedef :=
  ⟨⟨tur, no, none⟩, some ⟨m, none, none⟩⟩

/-- Bir yönetmelik hükmünden belirli bir hedefe yapılan atfın biçimsel değerlendirme özeti. -/
structure AtifDegerlendirmesi where
  /-- Kaynak norm yönetmelik türünde mi? -/
  kaynakYonetmelik : Bool
  /-- Hedef, kaynak hükmün çıkarılmış atıf listesinde bulunuyor mu? -/
  atifListesindeVar : Bool
  /-- Kaynak hükmün veri günündeki yürürlük durumu. -/
  kaynakDurum : Durum
  /-- Hedefin veri günündeki durumu. -/
  hedefDurum : Durum
  /-- Hedef durumunun normun bütünü düzeyinde mi belirlendiği. -/
  normDuzeyinde : Bool
  /-- Kayıtlı yollama çözümü (`kayitYok`, yollama yokluğu kanıtı değildir). -/
  yollama : YollamaCozumu
  /-- `Mevzuat.Hukuk.atifSonucu` ile hesaplanan nihai biçimsel sonuç. -/
  sonuc : AtifSonucu
deriving DecidableEq, Repr

/-- Veritabanında bir yönetmelik kaynak hükmünün belirli bir hedefe yaptığı atfı değerlendirir. -/
def degerlendir (db : Veritabani) (kh : KaynakHukum) (h : Hedef) (g : Gun) :
    AtifDegerlendirmesi :=
  let (hd, nd) := hedefTespiti db h g
  { kaynakYonetmelik := yonetmelikTuruMu kh.yer.norm.tur
    atifListesindeVar := kh.atifVar h
    kaynakDurum := kaynakDurumu db kh.yer g
    hedefDurum := hd
    normDuzeyinde := nd
    yollama := yollamaCozumu db h g
    sonuc := atifSonucu db ⟨kh.yer, h, g⟩ }

end Mevzuat.Hukuk.Yonetmelik
