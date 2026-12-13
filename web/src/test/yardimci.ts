import { vi } from 'vitest'

/** fetch'i sahte veriyle değiştirir: yol 'veri/<ad>' ile biten isteklere verilen nesneyi döndürür, gerisine 404. */
export function sahteFetch(dosyalar: Record<string, unknown>, ozel: Record<string, Response> = {}) {
  const f = vi.fn(async (girdi: RequestInfo | URL) => {
    const url = String(girdi)
    const ad = url.replace(/^.*?veri\//, '')
    if (ad in ozel) return ozel[ad]
    if (ad in dosyalar) {
      return new Response(JSON.stringify(dosyalar[ad]), { status: 200, headers: { 'content-type': 'application/json' } })
    }
    return new Response('bulunamadı', { status: 404, headers: { 'content-type': 'text/plain' } })
  })
  vi.stubGlobal('fetch', f)
  return f
}
