<!-- Generated from docs/README.en.sablon.md by scripts/grafik_uret.py; do not edit by hand. Numbers come from the files in results/. -->
<div align="center">

# MevzuatLean

**Tracking citations to repealed articles in Turkish statutes, with results checked in Lean 4.**

[![Lean CI](https://github.com/hasanimer/mevzuatlean/actions/workflows/lean.yml/badge.svg)](https://github.com/hasanimer/mevzuatlean/actions/workflows/lean.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Lean 4](https://img.shields.io/badge/Lean_4-v4.36.0-8250df.svg)](lean-toolchain)
[![Live site](https://img.shields.io/badge/live-mevzuat.hasanimer.com-2ea44f.svg)](https://mevzuat.hasanimer.com/)

**[Live explorer ↗](https://mevzuat.hasanimer.com/)**　·　[Türkçe README](README.md)　·　[Data download](https://mevzuat.hasanimer.com/#/indir)　·　[Reproduce](REPRODUCE.md)

</div>

## When an article is repealed, what happens to the provisions that still cite it?

MevzuatLean scans Turkish statutes for article citations whose target is repealed or missing, records each case with verbatim evidence, and checks the result in Lean 4.

| Statutes read | Article citations extracted | Accepted findings | Lean-checked scan theorems |
| ---: | ---: | ---: | ---: |
| **887** | **15,618** | **277** | **260** |

Of the accepted findings, 112 have no redirect clause found, and for 165 a general redirect clause in the repealing law addresses the old citation in practice. These counts are not typed by hand: `scripts/grafik_uret.py` reads them from the files in [`results/`](results) each time this README is generated. Main scan: 10-11 Dec 2026. Accepted findings are a lower bound, not a complete list; a finding is a candidate record, not a legal conclusion about a concrete case.

## How it works

1. **Download.** Statute texts are downloaded from [mevzuat.gov.tr](https://www.mevzuat.gov.tr/), the official consolidated legislation database.
2. **Extract.** Python parses articles and extracts article citations. Citations whose target is marked repealed, or cannot be found, become candidates.
3. **Classify.** A language model reads the source and target text of each candidate and classifies it.
4. **Accept by code.** A candidate is accepted only if code finds the citation sentence and the repeal note verbatim in the source text (and the redirect clause, if one is claimed).
5. **Check in Lean.** For each finding the scan model can express (260 of 277), Lean 4 evaluates the result function on the modeled data with `decide +kernel`. A false claim does not compile. The other 17 findings are listed without a scan theorem.

## A 30-second example: ML-A257

This finding was verified by one human reviewer on 13 Dec 2026. There was no independent second review.

**Source.** Law No. 1219 (Tababet ve Şuabatı San'atlarının Tarzı İcrasına Dair Kanun), Article 68. Article 68 was amended in 2008 by Law No. 5728, Article 37. It still refers to Article 64:

> 64 üncü maddede gösterilen icrayı sanat hududunu tecavüz eden veya 65 inci madde hükmüne riayet etmeyen hastabakıcılara yüz Türk Lirası idarî para cezası verilir.

*Unofficial translation:* "Patient attendants who exceed the limits of practice set out in Article 64, or who do not comply with Article 65, are given an administrative fine of one hundred Turkish lira."

**Target.** The official consolidated text of Article 64 reads, in full:

> Madde 64 – (Mülga: 25/2/1954 – 6283/13 md.)

Article 64 was repealed by Law No. 6283, Article 13.

**Redirect clause.** The scan read Law No. 6283 and found no redirect clause for this citation. This is a recorded search result, not a proof that no such clause exists.

**Reviewer note (13 Dec 2026).** The first part of Article 68 is inapplicable; the part that relies on Article 65 still operates.

**Lean.** Two theorems cover this finding:

- [`Mevzuat.Hukuk.Teorem.ml_a257`](https://github.com/hasanimer/mevzuatlean/blob/main/MevzuatLean/Gen/HukukTeoremleri.lean#L2219): in the modeled data, Article 68 cites Article 64, Article 68 is in force, Article 64 is repealed, and no redirect is recorded.
- [`Mevzuat.Tarama.Teoremler.a257_1219_1219_64`](https://github.com/hasanimer/mevzuatlean/blob/main/MevzuatLean/Gen/TaramaTeoremler.lean#L763):

```lean
theorem a257_1219_1219_64 : sonuc t_1219 ⟨257, 6400⟩ = .maddeMulga := by decide +kernel
```

Links: [finding page](https://mevzuat.hasanimer.com/#/bulgu/ML-A257) · [official text of Law No. 1219](https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=1219&MevzuatTur=1&MevzuatTertip=3)

## What Lean proves, and what it does not

> [!IMPORTANT]
> Lean checks the modeled data and the result computed from it. It does not prove that the statute was read correctly, that a citation means the article it names, or which rule applies to a concrete case. The absence of a redirect clause is a search result, not a proof. Accepted findings are research records. Before relying on one, verify it against the [Resmî Gazete](https://www.resmigazete.gov.tr/) and [mevzuat.gov.tr](https://www.mevzuat.gov.tr/).

Other limits: classification was done by a language model; only whole-article repeals are detected; most findings have not been reviewed by a human.

## Documentation

These documents are in Turkish.

| Topic | Document |
| :--- | :--- |
| Scope of the Lean proofs | [WHAT_LEAN_PROVES.md](WHAT_LEAN_PROVES.md) |
| Limitations | [LIMITATIONS.md](LIMITATIONS.md) |
| Method and human review | [METHODOLOGY.md](METHODOLOGY.md) |
| Audit report | [AUDIT.md](AUDIT.md) |
| Data fields | [DATA_DICTIONARY.md](DATA_DICTIONARY.md) |
| Architecture | [ARCHITECTURE.md](ARCHITECTURE.md) |
| Reproducing the results | [REPRODUCE.md](REPRODUCE.md) |
| How to cite | [CITATION.cff](CITATION.cff) |

## License

Code is [MIT](LICENSE). Data and documents are [CC BY 4.0](LICENSE-DATA.md). Quoted statute text is official text; the license claims no rights over it.
