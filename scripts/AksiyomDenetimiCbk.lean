/-
  CBK modülü (`Mevzuat.Hukuk.Cbk.*`) teoremlerinin aksiyom denetimi.

  Çalıştırma (önce `lake build`): lake env lean scripts/AksiyomDenetimiCbk.lean
  Yalnız Lean'in standart aksiyomlarına (propext, Quot.sound, Classical.choice) izin verilir;
  bunların dışında bir aksiyom görülürse `CBK_YASAK` satırı yazılır.
  Çıktı: `CBK_TEOREM <n> STANDART_AKSIYOMLU <k> AKSIYOMSUZ <m> YASAK <y>`
         `CBK_ANA_TEOREM <ana>`
-/
import Lean
import MevzuatLean.Gen.CbkTeoremleri

open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let standart : List Name := [``propext, ``Quot.sound, ``Classical.choice]
  let mut toplam : Nat := 0
  let mut aksiyomlu : Array (Name × Array Name) := #[]
  let mut yasak : Array (Name × Array Name) := #[]
  let mut ana : Nat := 0
  for (n, ci) in env.constants.map₁.toList do
    if `Mevzuat.Hukuk.Cbk |>.isPrefixOf n then
      if let .thmInfo _ := ci then
        toplam := toplam + 1
        if !n.isInternalDetail && (← liftCoreM <| findDeclarationRanges? n).isSome then
          ana := ana + 1
        let ax ← collectAxioms n
        if !ax.isEmpty then aksiyomlu := aksiyomlu.push (n, ax)
        if ax.any (fun a => !standart.contains a) then yasak := yasak.push (n, ax)
  logInfo m!"CBK_TEOREM {toplam} STANDART_AKSIYOMLU {aksiyomlu.size} AKSIYOMSUZ {toplam - aksiyomlu.size} YASAK {yasak.size}"
  logInfo m!"CBK_ANA_TEOREM {ana}"
  for (n, ax) in aksiyomlu do
    logInfo m!"CBK_AKS {n}: {ax}"
  for (n, ax) in yasak do
    logInfo m!"CBK_YASAK {n}: {ax}"
