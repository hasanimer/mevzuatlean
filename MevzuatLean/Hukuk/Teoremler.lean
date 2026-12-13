import MevzuatLean.Hukuk.Atif

/-!
# MevzuatLean.Hukuk: genel teoremler

Bu teoremler her veri için geçerlidir (somut bir kanuna bağlı değildir):

1. `eksik_norm_bilinmiyor`: hedef norm veride yoksa ve norm listesi tam değilse sonuç `bilinmiyor`dur.
2. `eksik_listede_bulunamayan_madde_bilinmiyor`: madde dizini tam değilse bulunamayan madde
   `kopuk` sonucu doğurmaz.
3. `yokluk_yalniz_tam_listede`: "yok" durumu yalnız tam norm listesinde, tam madde dizininde ya da
   tam fıkra/bent listesinde ortaya çıkar.
4. `kopuk_ise_yollama_kaydi_yok`, `yollamayla_cozulen_kopuk_degil`: kayıtlı ve o gün yürürlükte bir
   yollamayla çözülen atıf `kopuk` sayılmaz.
5. `ilgadan_once_atif_tamam`, `ilgadan_sonra_atif_kopuk`: mülga tarihinden önceki günde sonuç
   `tamam`, sonrasında (kayıtlı yollama yoksa) `kopuk`tur.
6. `gecis_hukmu_varsa_kopuk_degil`: hedefi kapsayan ve o gün uygulanan bir geçiş hükmü kayıtlıysa
   atıf `kopuk` sayılmaz.
-/
namespace Mevzuat.Hukuk

theorem uygula_yok_degil {e : Olay} {s : Durum} (h : s ≠ .yok) : uygula e s ≠ .yok := by
  cases e <;> cases s <;> simp_all [uygula]

theorem adim_yok_degil {v g : Gun} {e : Olay} {s : Durum} (h : s ≠ .yok) : adim v g s e ≠ .yok := by
  unfold adim
  split
  · exact uygula_yok_degil h
  · exact h
  · split
    · exact h
    · simp

theorem foldl_yok_degil {v g : Gun} (l : List Olay) (s : Durum) (h : s ≠ .yok) :
    l.foldl (adim v g) s ≠ .yok := by
  induction l generalizing s with
  | nil => simpa using h
  | cons e t ih => exact ih _ (adim_yok_degil h)

/-- Olaylardan hiçbir zaman "yok" çıkmaz: "yok" yalnız tam listedeki yokluktan doğar. -/
theorem durumAl_yok_degil (l : List Olay) (v g : Gun) : durumAl l v g ≠ .yok :=
  foldl_yok_degil l _ (by decide)

/-- (1) Hedef norm veride yok ve norm listesi tam değilse atıf sonucu `bilinmiyor`dur. -/
theorem eksik_norm_bilinmiyor {db : Veritabani} {a : Atif}
    (hn : db.normBul a.hedef.norm = none) (ht : db.normListesiTam = false) :
    atifSonucu db a = .bilinmiyor := by
  simp [atifSonucu, hedefTespiti, hn, ht]

/-- (1') Eksik veri hiçbir zaman `kopuk` sonucu vermez (norm düzeyi). -/
theorem eksik_norm_kopuk_degil {db : Veritabani} {a : Atif}
    (hn : db.normBul a.hedef.norm = none) (ht : db.normListesiTam = false) :
    (atifSonucu db a).kopukMu = false := by
  rw [eksik_norm_bilinmiyor hn ht]; rfl

/-- (2) Madde dizini tam değilse, dizinde bulunamayan madde `kopuk` sonucu doğurmaz. -/
theorem eksik_listede_bulunamayan_madde_bilinmiyor {db : Veritabani} {a : Atif} {n : NormVerisi}
    {y : HukumYolu} (hn : db.normBul a.hedef.norm = some n)
    (hnd : durumAl n.olaylar n.veriGunu a.gun = .yururlukte) (hy : a.hedef.yol = some y)
    (hb : n.maddeler.bul y.madde.kod = none) (ht : n.tamListe = false) :
    atifSonucu db a = .bilinmiyor := by
  simp [atifSonucu, hedefTespiti, hn, hnd, hy, NormVerisi.hukumDurumu, hb, ht]

/-- (3) "Yok" yalnız tam listeden doğar: norm listesi, madde dizini ya da fıkra/bent listesi tam
olmadıkça hiçbir hedef `yok` sayılmaz. -/
theorem yokluk_yalniz_tam_listede {db : Veritabani} {h : Hedef} {g : Gun}
    (hy : (hedefTespiti db h g).1 = .yok) :
    db.normListesiTam = true ∨
      ∃ n, db.normBul h.norm = some n ∧
        (n.tamListe = true ∨
          ∃ y m, h.yol = some y ∧ n.maddeler.bul y.madde.kod = some m ∧ m.altlarTam = true) := by
  unfold hedefTespiti at hy
  split at hy
  · cases ht : db.normListesiTam
    · simp [ht] at hy
    · exact Or.inl rfl
  · rename_i n hn
    right
    refine ⟨n, hn, ?_⟩
    split at hy
    · split at hy
      · simp at hy
      · rename_i y hyol
        simp only at hy
        unfold NormVerisi.hukumDurumu at hy
        split at hy
        · cases ht : n.tamListe
          · simp [ht] at hy
          · exact Or.inl rfl
        · rename_i m hm
          split at hy
          · simp at hy
          · split at hy
            · exact absurd hy (durumAl_yok_degil _ _ _)
            · split at hy
              · split at hy
                · exact absurd hy (durumAl_yok_degil _ _ _)
                · cases hat : m.altlarTam
                  · simp [hat] at hy
                  · exact Or.inr ⟨y, m, hyol, hm, hat⟩
              · exact absurd hy (durumAl_yok_degil _ _ _)
    · exact absurd hy (durumAl_yok_degil _ _ _)

/-- (4) `kopuk` sonucu yalnız kayıtlı yollama bulunmadığında verilir; bayrak, yollama listesinin
tam olup olmadığını gösterir. -/
theorem kopuk_ise_yollama_kaydi_yok {db : Veritabani} {a : Atif} {d : Durum} {nd b : Bool}
    (h : atifSonucu db a = .kopuk d nd b) :
    yollamaCozumu db a.hedef a.gun = (if b then .yok else .kayitYok) := by
  unfold atifSonucu at h
  split at h <;> try simp at h
  split at h
  · simp at h
  · split at h <;> simp_all

/-- (4') Kayıtlı ve o gün yürürlükte bir yollamayla çözülen atıf `kopuk` sayılmaz. -/
theorem yollamayla_cozulen_kopuk_degil {db : Veritabani} {a : Atif} {dy : String} {yeni : Option Hedef}
    (h : yollamaCozumu db a.hedef a.gun = .cozuldu dy yeni) : (atifSonucu db a).kopukMu = false := by
  cases hs : atifSonucu db a with
  | kopuk d nd b =>
    have := kopuk_ise_yollama_kaydi_yok hs
    rw [h] at this
    cases b <;> simp at this
  | _ => rfl

/-- (4'') Yollama listesi tam değilse `etkinKopukluk` hiçbir zaman `evet` olmaz: kayıt yokluğu
yollama yokluğu sayılmaz. -/
theorem eksik_yollama_listesi_kopukluk_kanitlamaz {db : Veritabani} {a : Atif}
    (ht : db.yollamaListesiTam = false) : (atifSonucu db a).etkinKopukluk ≠ .evet := by
  intro hk
  cases hs : atifSonucu db a with
  | kopuk d nd b =>
    rw [hs] at hk
    cases b with
    | false => simp [AtifSonucu.etkinKopukluk] at hk
    | true =>
      have := kopuk_ise_yollama_kaydi_yok hs
      simp only [ite_true] at this
      unfold yollamaCozumu at this
      simp only [ht] at this
      split at this <;> (try split at this) <;> simp_all
  | _ => rw [hs] at hk; simp [AtifSonucu.etkinKopukluk] at hk

/-- (5) Mülga tarihinden önceki günde (madde yürürlüğe girmişken) atıf `tamam`dır. -/
theorem ilgadan_once_atif_tamam {db : Veritabani} {a : Atif} {n : NormVerisi} {y : HukumYolu}
    {m : MaddeKaydi} {b d : Gun} {k : String}
    (hn : db.normBul a.hedef.norm = some n) (hnd : durumAl n.olaylar n.veriGunu a.gun = .yururlukte)
    (hy : a.hedef.yol = some y) (hf : y.fikra = none) (hm : n.maddeler.bul y.madde.kod = some m)
    (hno : m.no = y.madde) (ho : m.olaylar = [.yururlugeGiris (some b), .ilga (some d) k])
    (hb : b ≤ a.gun) (hd : a.gun < d) : atifSonucu db a = .tamam := by
  have hdur := ilgadan_once_yururlukte (v := n.veriGunu) (k := k) hb hd
  simp [atifSonucu, hedefTespiti, hn, hnd, hy, NormVerisi.hukumDurumu, hm, hno, hf, ho, hdur]

/-- (5') İlga gününde ve sonrasında, geçiş hükmü ve kayıtlı yollama yoksa atıf `kopuk`tur
(hüküm düzeyinde, yollama yokluğu kanıtlı değil). -/
theorem ilgadan_sonra_atif_kopuk {db : Veritabani} {a : Atif} {n : NormVerisi} {y : HukumYolu}
    {m : MaddeKaydi} {b d : Gun} {k : String}
    (hn : db.normBul a.hedef.norm = some n) (hnd : durumAl n.olaylar n.veriGunu a.gun = .yururlukte)
    (hy : a.hedef.yol = some y) (hf : y.fikra = none) (hm : n.maddeler.bul y.madde.kod = some m)
    (hno : m.no = y.madde) (ho : m.olaylar = [.yururlugeGiris (some b), .ilga (some d) k])
    (hb : b ≤ a.gun) (hd : d ≤ a.gun) (hg : db.gecisHukumleri = [])
    (hyc : yollamaCozumu db a.hedef a.gun = .kayitYok) :
    atifSonucu db a = .kopuk .mulga false false := by
  have hdur := ilgadan_sonra_mulga (v := n.veriGunu) (k := k) hb hd
  simp [atifSonucu, hedefTespiti, hn, hnd, hy, NormVerisi.hukumDurumu, hm, hno, hf, ho, hdur, hg, hyc]

/-- Norm bütünüyle mülga ise (o günde) normun her hükmüne yapılan atıf, hüküm verisinden bağımsız
olarak norm düzeyinde mülga sayılır. -/
theorem mulga_norm_her_hukmu_kapsar {db : Veritabani} {h : Hedef} {n : NormVerisi} {g : Gun}
    (hn : db.normBul h.norm = some n) (hm : durumAl n.olaylar n.veriGunu g = .mulga) :
    hedefTespiti db h g = (.mulga, true) := by
  simp [hedefTespiti, hn, hm]

/-- (6) Hedefi kapsayan ve o gün uygulanan bir geçiş hükmü kayıtlıysa atıf `kopuk` sayılmaz. -/
theorem gecis_hukmu_varsa_kopuk_degil {db : Veritabani} {a : Atif} {gh : GecisHukmu}
    (h : db.gecisHukumleri.find? (fun gh => gh.kapsam.kapsar a.hedef && gh.uygulanir a.gun) = some gh) :
    (atifSonucu db a).kopukMu = false := by
  unfold atifSonucu
  split <;> simp [h, AtifSonucu.kopukMu]

end Mevzuat.Hukuk
