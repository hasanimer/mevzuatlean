import { useEffect, useState } from 'react'

export type Tema = 'sistem' | 'acik' | 'koyu'
const ANAHTAR = 'mevzuatlean-tema'

function oku(): Tema {
  try {
    const t = localStorage.getItem(ANAHTAR)
    if (t === 'acik' || t === 'koyu') return t
  } catch {
    /* depolama kapalı olabilir */
  }
  return 'sistem'
}

export function etkinKoyuMu(): boolean {
  const t = document.documentElement.dataset.tema
  if (t === 'koyu') return true
  if (t === 'acik') return false
  return typeof window.matchMedia === 'function' && window.matchMedia('(prefers-color-scheme: dark)').matches
}

export function useTema(): [Tema, (tema: Tema) => void] {
  const [tema, setTema] = useState<Tema>(() => (typeof document === 'undefined' ? 'sistem' : oku()))
  useEffect(() => {
    document.documentElement.dataset.tema = tema
    try {
      if (tema === 'sistem') localStorage.removeItem(ANAHTAR)
      else localStorage.setItem(ANAHTAR, tema)
    } catch {
      /* yok say */
    }
    window.dispatchEvent(new CustomEvent('tema-degisti'))
  }, [tema])
  return [tema, setTema]
}
