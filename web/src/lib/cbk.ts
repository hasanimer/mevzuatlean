import { katla, maddeAnahtari } from './arama'

export interface Cbk {
  no: string
  ad: string
  tarih: string | null
  sayi: string | null
  url: string
  adet: number
  ilgili: number
}

export function cbkYolu(no: string, madde?: string | null) {
  return '/cbk/' + no + (madde ? '/m/' + encodeURIComponent(madde) : '')
}

export function cbkAra(q: string, liste: Cbk[]) {
  const s = q.trim().replace(/^cbk\s*[-:]?\s*/i, '')
  const m = /^(\d+)(?:\s+(?:(?:m|madde)\.?\s*)?(?:(ek|geçici|gecici)\s*)?(\d+(?:\/[a-zçğıöşü])?))?$/i.exec(s)
  const madde = m?.[3] ? maddeAnahtari(m[2], m[3]) : null
  const kelimeler = s.split(/\s+/).map(katla)
  return liste.filter(x => m ? x.no === m[1] : kelimeler.every(k => katla(x.ad).includes(k)))
    .map(x => ({ ...x, madde, yol: cbkYolu(x.no, madde) }))
}
