import type { AgVerisi } from './tipler'

export type Dugum = AgVerisi['dugumler'][number]
export type Kenar = AgVerisi['kenarlar'][number]

/** Tuval, seçili kanun ve tablolar aynı bağlantılardan hesaplanır. */
export function haritaGorunumu(ag: AgVerisi, gizli: Set<string>, yalnizSorunlu: boolean, secili: string | null) {
  const uygun = new Map(ag.dugumler.filter((d) => !gizli.has(d.alan)).map((d) => [d.id, d]))
  const dugumler = new Map<string, Dugum>()
  const kenarlar: Kenar[] = []
  const kenarAnahtarlari = new Set<string>()

  function ekle(d: Dugum) {
    let gorunen = dugumler.get(d.id)
    if (!gorunen) {
      gorunen = { ...d, giden: 0, gelen: 0, sorunlu: 0 }
      dugumler.set(d.id, gorunen)
    }
    return gorunen
  }

  // Filtreler bütün bağlantılarını elese bile seçili kanunu ve sıfır sayılarını göster.
  const odak = secili ? uygun.get(secili) : undefined
  if (odak) ekle(odak)
  for (const k of ag.kenarlar) {
    const [s, t, atif, sorunlu] = k
    if (yalnizSorunlu && !sorunlu) continue
    if (odak && s !== odak.id && t !== odak.id) continue
    const kaynak = uygun.get(s)
    const hedef = uygun.get(t)
    if (!kaynak || !hedef) continue
    const yapan = ekle(kaynak)
    const alan = ekle(hedef)
    yapan.giden += atif
    alan.gelen += atif
    yapan.sorunlu += sorunlu
    alan.sorunlu += sorunlu
    kenarlar.push(k)
    kenarAnahtarlari.add(`${s}>${t}`)
  }
  kenarlar.sort((a, b) => b[3] - a[3] || b[2] - a[2])
  return { dugumler, kenarlar, kenarAnahtarlari }
}

export type HaritaGorunumu = ReturnType<typeof haritaGorunumu>
