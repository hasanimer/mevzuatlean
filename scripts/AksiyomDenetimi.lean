/-
  Depodaki bütün `Mevzuat.*` teoremlerinin hangi aksiyomlara dayandığını listeler.

  Çalıştırma (önce `lake build`): lake env lean scripts/AksiyomDenetimi.lean
  Çıktı: `TEOREM <n> AKSIYONA_DAYANAN <k>` ve aksiyona dayanan her teorem için `AKSIYON <ad>: [<aksiyomlar>]`.
  `scripts/tutarlilik.py` bu çıktıyı okur: `sorryAx` ve `Lean.ofReduceBool` bulunmamalıdır.
  (Bu dosyada yasaklı sözcükler yorumda da yazılmaz: CI ve tutarlilik.py bütün `.lean` dosyalarını yorumlarıyla tarar.)
  Lean'in yapılar için kendiliğinden ürettiği `*.injEq` teoremleri `propext` kullanır; bunlar bu projenin kanıtı değildir.
-/
import Lean
import MevzuatLean
import MevzuatLean.Bulgular
import MevzuatLean.Gen.Hedefler
import MevzuatLean.Gen.Teoremler
import MevzuatLean.Gen.ZamanTeoremleri
import MevzuatLean.Gen.TaramaHedefler
import MevzuatLean.Gen.TaramaTeoremler
import MevzuatLean.Hukuk
import MevzuatLean.Gen.HukukTeoremleri

open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let mut toplam : Nat := 0
  let mut bagimli : Array (Name × Array Name) := #[]
  for (n, ci) in env.constants.map₁.toList do
    if (`Mevzuat).isPrefixOf n && !((`Mevzuat.Hukuk).isPrefixOf n) then
      if let .thmInfo _ := ci then
        toplam := toplam + 1
        let ax ← collectAxioms n
        if !ax.isEmpty then bagimli := bagimli.push (n, ax)
  logInfo m!"TEOREM {toplam} AKSIYONA_DAYANAN {bagimli.size}"
  for (n, ax) in bagimli do
    logInfo m!"AKSIYON {n}: {ax}"

/-
  Mevzuat.Hukuk (genişletilmiş model ve üretilmiş bulgu teoremleri) ayrı sayılır; yukarıdaki özet satırı ve
  tutarlilik.py'nin okuduğu biçim değişmez. Burada Lean'in standart aksiyomlarına (propext, Quot.sound,
  Classical.choice) izin verilir; bunların dışında bir aksiyom (sorryAx, Lean.ofReduceBool, Lean.trustCompiler,
  projeye özgü bir aksiyom) görülürse `HUKUK_YASAK` satırı yazılır.
  Çıktı: `HUKUK_TEOREM <n> STANDART_AKSIYOMLU <k> AKSIYOMSUZ <m> YASAK <y>` ve her aksiyomlu teorem için
  `HUKUK_AKS <ad>: [<aksiyomlar>]`. `HUKUK_TEOREM`, Lean'in kendiliğinden ürettiği yardımcı teoremleri
  (`*.injEq`, `*._proof_*`, `*._simp_*`, denklem lemmaları) de sayar. Kaynakta `theorem` ile yazılmış
  teoremlerin sayısı ayrıca `HUKUK_ANA_TEOREM <n>` satırındadır (bildirim konumu olan, iç ayrıntı olmayan adlar).
-/
#eval show CommandElabM Unit from do
  let env ← getEnv
  let standart : List Name := [``propext, ``Quot.sound, ``Classical.choice]
  let mut toplam : Nat := 0
  let mut aksiyomlu : Array (Name × Array Name) := #[]
  let mut yasak : Array (Name × Array Name) := #[]
  let mut ana : Nat := 0
  for (n, ci) in env.constants.map₁.toList do
    if `Mevzuat.Hukuk |>.isPrefixOf n then
      if let .thmInfo _ := ci then
        toplam := toplam + 1
        if !n.isInternalDetail && (← liftCoreM <| findDeclarationRanges? n).isSome then ana := ana + 1
        let ax ← collectAxioms n
        if !ax.isEmpty then aksiyomlu := aksiyomlu.push (n, ax)
        if ax.any (fun a => !standart.contains a) then yasak := yasak.push (n, ax)
  logInfo m!"HUKUK_TEOREM {toplam} STANDART_AKSIYOMLU {aksiyomlu.size} AKSIYOMSUZ {toplam - aksiyomlu.size} YASAK {yasak.size}"
  logInfo m!"HUKUK_ANA_TEOREM {ana}"
  for (n, ax) in aksiyomlu do
    logInfo m!"HUKUK_AKS {n}: {ax}"
  for (n, ax) in yasak do
    logInfo m!"HUKUK_YASAK {n}: {ax}"
