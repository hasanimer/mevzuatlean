import { useEffect, useState } from 'react'

/** Veri dosyalarının taban yolu. Göreli taban (./) sayesinde GitHub Pages alt dizininde de çalışır. */
export function veriYolu(ad: string): string {
  const taban = import.meta.env.BASE_URL || './'
  return `${taban.endsWith('/') ? taban : taban + '/'}veri/${ad}`
}

export type Yukleme<T> =
  | { durum: 'yukleniyor' }
  | { durum: 'mevcut'; veri: T }
  | { durum: 'yok' }
  | { durum: 'hata'; ileti: string }

const onbellek = new Map<string, Promise<Yukleme<unknown>>>()

/** Bir veri dosyasını getirir. Dosya yoksa (404 ya da JSON olmayan yanıt) 'yok' döner; uydurma veri üretmez. */
export function getir<T>(ad: string): Promise<Yukleme<T>> {
  const var_ = onbellek.get(ad)
  if (var_) return var_ as Promise<Yukleme<T>>
  const p: Promise<Yukleme<T>> = (async () => {
    try {
      const y = await fetch(veriYolu(ad))
      if (y.status === 404) return { durum: 'yok' as const }
      if (!y.ok) return { durum: 'hata' as const, ileti: `HTTP ${y.status}` }
      const tur = y.headers.get('content-type') || ''
      // Geliştirme sunucusu bulunmayan dosya için index.html döndürebilir: JSON değilse "yok" say.
      if (ad.endsWith('.json.gz')) {
        // Bazı statik sunucular Content-Encoding ile dosyayı kendileri açar.
        const bayt = new Uint8Array(await y.arrayBuffer())
        const yanit = new Response(bayt)
        const acik = bayt[0] === 31 && bayt[1] === 139
          ? new Response(yanit.body!.pipeThrough(new DecompressionStream('gzip'))) : yanit
        return { durum: 'mevcut' as const, veri: await acik.json() as T }
      }
      if (tur && !tur.includes('json')) return { durum: 'yok' as const }
      const veri = (await y.json()) as T
      return { durum: 'mevcut' as const, veri }
    } catch (e) {
      if (e instanceof SyntaxError) return { durum: 'yok' as const }
      return { durum: 'hata' as const, ileti: e instanceof Error ? e.message : String(e) }
    }
  })()
  onbellek.set(ad, p as Promise<Yukleme<unknown>>)
  p.then((s) => {
    if (s.durum === 'hata') onbellek.delete(ad)
  })
  return p
}

/** Testler için önbelleği boşaltır. */
export function onbellegiTemizle(): void {
  onbellek.clear()
}

export function useVeri<T>(ad: string | null): Yukleme<T> {
  return useYenilenebilirVeri<T>(ad)[0]
}

/** Yeniden deneme yalnız istenen dosyanın önbelleğini geçersiz kılar. */
export function useYenilenebilirVeri<T>(ad: string | null) {
  const [durum, setDurum] = useState<Yukleme<T>>(ad ? { durum: 'yukleniyor' } : { durum: 'yok' })
  const [deneme, setDeneme] = useState(0)
  function yenidenDene() {
    if (!ad) return
    onbellek.delete(ad)
    setDurum({ durum: 'yukleniyor' })
    setDeneme((n) => n + 1)
  }
  useEffect(() => {
    let iptal = false
    if (!ad) {
      setDurum({ durum: 'yok' })
      return
    }
    setDurum({ durum: 'yukleniyor' })
    getir<T>(ad).then((s) => {
      if (!iptal) setDurum(s)
    })
    return () => {
      iptal = true
    }
  }, [ad, deneme])
  return [durum, yenidenDene] as const
}

/** Dosya adında kullanılabilir kimlik mi (yol geçişini önler). */
export function guvenliKimlik(k: string | undefined | null): string | null {
  if (!k) return null
  return /^[0-9A-Za-z-]{1,24}$/.test(k) ? k : null
}
