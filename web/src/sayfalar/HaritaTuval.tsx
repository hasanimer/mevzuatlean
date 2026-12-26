import { useEffect, useMemo, useRef, useState } from 'react'
import Graph from 'graphology'
import forceAtlas2 from 'graphology-layout-forceatlas2'
import Sigma from 'sigma'
import { extremityArrow, layerPlain, pathLine } from 'sigma/rendering'
import type { AgVerisi } from '../lib/tipler'
import type { HaritaGorunumu } from '../lib/harita'
import { alanRengi } from '../lib/alanlar'
import { etkinKoyuMu } from '../lib/tema'

const ALAN_SIRASI = ['anayasa', 'usul', 'ceza', 'vergi', 'is_sosyal', 'ticaret', 'temel_haklar', 'medeni', 'guvenlik', 'egitim_saglik', 'altyapi', 'idare', 'uluslararasi', 'diger']

function ozet(s: string): number {
  let h = 2166136261
  for (let i = 0; i < s.length; i++) {
    h ^= s.charCodeAt(i)
    h = Math.imul(h, 16777619)
  }
  return (h >>> 0) / 4294967295
}

function renkler() {
  const koyu = etkinKoyuMu()
  return {
    koyu,
    kenar: koyu ? 'rgba(160,170,185,0.22)' : 'rgba(70,78,90,0.18)',
    sorunlu: koyu ? '#f0a0a8' : '#7d1f2c',
    giden: koyu ? '#9fb4df' : '#1f3b66',
    gelen: koyu ? '#e2b260' : '#9a5b00',
    etiket: koyu ? '#e7e4dd' : '#23262b',
  }
}

/** Ağı kurar ve yerleşimi bir kez hesaplar (deterministik başlangıç: alan kümeleri çember üzerinde). */
export function agKur(ag: AgVerisi): Graph {
  const g = new Graph({ type: 'directed', multi: false, allowSelfLoops: false })
  const n = ALAN_SIRASI.length
  for (const d of ag.dugumler) {
    const i = Math.max(0, ALAN_SIRASI.indexOf(d.alan))
    const aci = (2 * Math.PI * i) / n
    const r = 0.35 + 0.65 * ozet(d.id)
    const a2 = 2 * Math.PI * ozet(d.id + '#')
    const toplam = d.gelen + d.giden
    g.addNode(d.id, {
      x: Math.cos(aci) * 100 + Math.cos(a2) * 30 * r,
      y: Math.sin(aci) * 100 + Math.sin(a2) * 30 * r,
      size: Math.min(16, 1.6 + Math.sqrt(toplam) * 0.55),
      color: alanRengi(d.alan),
      label: d.ad ? `${d.no} ${d.ad.length > 42 ? d.ad.slice(0, 40) + '…' : d.ad}` : d.no,
      alan: d.alan,
      sorunlu: d.sorunlu,
    })
  }
  for (const [s, t, sayi, sorunlu] of ag.kenarlar) {
    if (!g.hasNode(s) || !g.hasNode(t) || g.hasEdge(s, t)) continue
    g.addEdgeWithKey(`${s}>${t}`, s, t, { n: sayi, p: sorunlu, size: sorunlu > 0 ? 1.2 + Math.log2(1 + sorunlu) : 0.35 + Math.log10(1 + sayi) * 0.5 })
  }
  forceAtlas2.assign(g, {
    iterations: 160,
    getEdgeWeight: (_k, a) => Math.log2(1 + (a.n as number)),
    settings: { ...forceAtlas2.inferSettings(g), barnesHutOptimize: g.order > 400, gravity: 1.2, scalingRatio: 6, slowDown: 4 },
  })
  return g
}

export default function HaritaTuval({
  ag,
  secili,
  setSecili,
  gorunum,
}: {
  ag: AgVerisi
  secili: string | null
  setSecili: (id: string | null) => void
  gorunum: HaritaGorunumu
}) {
  const kap = useRef<HTMLDivElement>(null)
  const sigma = useRef<Sigma | null>(null)
  const durum = useRef({ secili, gorunum, renk: renkler() })
  const [hata, setHata] = useState<string | null>(null)
  const graf = useMemo(() => agKur(ag), [ag])
  const azHareket = typeof window !== 'undefined' && window.matchMedia?.('(prefers-reduced-motion: reduce)').matches
  const sure = azHareket ? 0 : 300

  durum.current = { secili, gorunum, renk: durum.current.renk }

  useEffect(() => {
    if (!kap.current) return
    let s: Sigma
    try {
      s = new Sigma(graf, kap.current, {
        primitives: {
          edges: { paths: [pathLine()], extremities: [extremityArrow({ lengthRatio: 4, widthRatio: 3 })], layers: [layerPlain()] },
        },
        styles: {
          edges: { head: 'arrow' },
        },
        settings: {
          // Son bağlantı da elendiğinde tuval, filtreler değişene kadar gizlenir.
          allowInvalidContainer: true,
          renderEdgeLabels: false,
          enableNodeDrag: true,
          labelRenderedSizeThreshold: 7,
          hideEdgesOnMove: graf.size > 4000,
          zoomDuration: sure,
          inertiaDuration: azHareket ? 0 : undefined,
          minCameraRatio: 0.03,
          maxCameraRatio: 4,
        },
        nodeReducer: (key) => {
          const d = durum.current
          const dugum = d.gorunum.dugumler.get(key)
          if (!dugum) return { visibility: 'hidden' }
          const size = Math.min(16, 1.6 + Math.sqrt(dugum.gelen + dugum.giden) * 0.55)
          const out: Record<string, unknown> = { labelColor: d.renk.etiket, size }
          if (key === d.secili) return { ...out, zIndex: 3, labelVisibility: 'visible', size: Math.max(6, size * 1.4) }
          if (d.secili) {
            const azBaglanti = d.gorunum.dugumler.size <= 9
            return { ...out, zIndex: 2, label: dugum.no, labelVisibility: azBaglanti ? 'visible' : 'auto', size: Math.max(4, size) }
          }
          return out
        },
        edgeReducer: (key, _data, attrs) => {
          const d = durum.current
          if (!d.gorunum.kenarAnahtarlari.has(key)) return { visibility: 'hidden' }
          const sorunlu = (attrs.p as number) > 0
          if (d.secili) {
            const yonRengi = graf.source(key) === d.secili ? d.renk.giden : d.renk.gelen
            return { color: sorunlu ? d.renk.sorunlu : yonRengi, zIndex: sorunlu ? 3 : 2, size: Math.max(1, attrs.size as number) }
          }
          return sorunlu ? { color: d.renk.sorunlu, zIndex: 1 } : { color: d.renk.kenar, zIndex: 0 }
        },
      })
    } catch (e) {
      setHata(e instanceof Error ? e.message : String(e))
      return
    }
    sigma.current = s
    s.on('clickNode', ({ node }: { node: string }) => setSecili(node))
    s.on('clickStage', () => setSecili(null))
    const temaYenile = () => {
      durum.current.renk = renkler()
      s.refresh()
    }
    window.addEventListener('tema-degisti', temaYenile)
    const mq = window.matchMedia?.('(prefers-color-scheme: dark)')
    mq?.addEventListener?.('change', temaYenile)
    return () => {
      window.removeEventListener('tema-degisti', temaYenile)
      mq?.removeEventListener?.('change', temaYenile)
      s.kill()
      sigma.current = null
    }
  }, [graf, setSecili, sure, azHareket])

  useEffect(() => {
    sigma.current?.refresh()
  }, [secili, gorunum])

  useEffect(() => {
    const s = sigma.current
    if (!s) return
    if (!secili) {
      s.getCamera().reset({ duration: sure })
      return
    }
    const odak = s.getNodeDisplayData(secili)
    if (!odak) return
    let uzaklik = 0
    for (const id of gorunum.dugumler.keys()) {
      const d = s.getNodeDisplayData(id)
      if (d) uzaklik = Math.max(uzaklik, Math.abs(d.x - odak.x), Math.abs(d.y - odak.y))
    }
    // Seçimi merkezde tutarken en uzak komşuyu da görünümde bırak.
    s.getCamera().animate({ x: odak.x, y: odak.y, ratio: Math.max(0.2, uzaklik * 2.3) }, { duration: sure })
  }, [secili, gorunum, sure])

  if (hata) {
    return (
      <div role="alert" className="border border-bordo p-4 text-sm">
        Harita çizilemedi. Aşağıdaki tablolarda aynı bağlantıları inceleyebilirsiniz.
        <details className="text-xs mt-2">
          <summary className="cursor-pointer">WebGL hata ayrıntısı</summary>
          {hata}
        </details>
      </div>
    )
  }
  return (
    <div className="relative">
      <div
        ref={kap}
        className="w-full h-[48svh] min-h-[300px] lg:h-[62vh] lg:min-h-[420px] border border-cizgi-guclu bg-yuzey"
        role="img"
        aria-label={`Kanunlar arası atıf ağı: ${gorunum.dugumler.size} kanun, ${gorunum.kenarlar.length} bağlantı. Ayrıntılar için haritanın altındaki tabloları kullanın.`}
      />
      <div className="absolute top-2 right-2 flex flex-col gap-1" role="group" aria-label="Yakınlaştırma">
        <button type="button" className="size-11 border border-cizgi-guclu bg-yuzey text-lg" aria-label="Yakınlaştır" onClick={() => sigma.current?.getCamera().zoomIn({ duration: sure })}>
          +
        </button>
        <button type="button" className="size-11 border border-cizgi-guclu bg-yuzey text-lg" aria-label="Uzaklaştır" onClick={() => sigma.current?.getCamera().zoomOut({ duration: sure })}>
          −
        </button>
        <button type="button" className="size-11 border border-cizgi-guclu bg-yuzey text-xs" aria-label="Görünümü sıfırla" onClick={() => sigma.current?.getCamera().reset({ duration: sure })}>
          ⟲
        </button>
      </div>
    </div>
  )
}
