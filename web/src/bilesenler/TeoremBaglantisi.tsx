import type { ReactNode } from 'react'
import { useOutletContext } from 'react-router-dom'

/** Eski veri paketlerinde main bağlantısını paketin üretildiği sürüme sabitle. */
export default function TeoremBaglantisi({ url, children }: { url: string | null; children: ReactNode }) {
  const surum = useOutletContext<{ commit: string | null } | null>()?.commit
  const adres = url?.includes('/blob/main/') && surum && /^[a-f0-9]{40}$/.test(surum)
    ? url.replace('/blob/main/', `/blob/${surum}/`)
    : url
  if (!adres || !/^https:\/\/github\.com\/hasanimer\/mevzuatlean\/blob\/[a-f0-9]{40}\//.test(adres)) {
    return <code className="font-mono">{children}</code>
  }
  return (
    <a href={adres} rel="noopener noreferrer" target="_blank" className="font-mono">
      {children}
    </a>
  )
}
