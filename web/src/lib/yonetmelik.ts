import { useMemo } from 'react'
import { katla } from './arama'
import { useVeri } from './veri'

export const turler = {
  KKY: 'Kurum ve kuruluş yönetmeliği',
  CB_YONETMELIK: 'Cumhurbaşkanlığı yönetmeliği',
  YONETMELIK: 'Bakanlar Kurulu yönetmeliği',
}
export const durumlar = {
  tamam: 'Dayanak taraması tamamlandı',
  inceleme_gerekli: 'İnceleme gerekli',
  tespit_edilemedi: 'Dayanak tespit edilemedi',
  eksik_metin: 'Metin eksik',
}
export interface Yonetmelik {
  kimlik: string
  ad: string
  tur: keyof typeof turler
  kurum: string | null
  rg_tarih: string | null
  rg_sayi: string | null
  durum: keyof typeof durumlar
  aday: number
  bulgular: string[]
}

export function useDizin(acik = true) {
  const y = useVeri<Yonetmelik[]>(acik ? 'yonetmelik/dizin.json' : null)
  const dizin = useMemo(() => {
    const liste = y.durum === 'mevcut' ? y.veri : []
    const metinler = liste.map(b => katla([b.ad, b.kurum, b.kimlik, b.rg_sayi].join('|')))
    const belgeler = new Map(liste.map(b => [b.kimlik, b]))
    function ara(q: string) {
      const s = katla(q)
      if (!s) return liste
      if (s.startsWith('ML-Y')) return liste.filter(b => b.bulgular.includes(s))
      const kelimeler = q.trim().split(/\s+/).map(katla)
      return liste.filter((_, i) => kelimeler.every(k => metinler[i].includes(k)))
    }
    return { ara, belgeler }
  }, [y])
  return { y, ...dizin }
}
