import type { ReactNode } from 'react'
import type { Yukleme } from '../lib/veri'

export function Yukleniyor({ ne = 'Veri' }: { ne?: string }) {
  return (
    <p role="status" aria-live="polite" className="text-soluk">
      {ne} yükleniyor…
    </p>
  )
}

export function HenuzUretilmedi({ ne, dosya }: { ne: string; dosya?: string | null }) {
  return (
    <div className="border border-dashed border-cizgi-guclu bg-uyari-zemin px-4 py-3 text-sm" role="note">
      <strong>{ne}: henüz üretilmedi.</strong>{' '}
      {dosya ? (
        <>
          Kaynak dosya (<code className="font-mono">{dosya}</code>) bu veri sürümünde yok. Dosya üretilip{' '}
          <code className="font-mono">scripts/web_veri_uret.py</code> yeniden çalıştırılınca bu bölüm dolar.
        </>
      ) : (
        'Bu bölümün verisi henüz yok.'
      )}
    </div>
  )
}

export function VeriYok({ children }: { children?: ReactNode }) {
  return <p className="text-soluk italic m-0">{children ?? 'Veri yok.'}</p>
}

export function Hata({ ileti }: { ileti: string }) {
  return (
    <p role="alert" className="text-bordo">
      Veri alınamadı: {ileti}
    </p>
  )
}

/** Bir yüklemenin durumuna göre içerik gösterir. */
export function Yuklemeli<T>({
  y,
  ne,
  yok,
  children,
}: {
  y: Yukleme<T>
  ne?: string
  yok?: ReactNode
  children: (veri: T) => ReactNode
}) {
  if (y.durum === 'yukleniyor') return <Yukleniyor ne={ne} />
  if (y.durum === 'hata') return <Hata ileti={y.ileti} />
  if (y.durum === 'yok') return <>{yok ?? <VeriYok>{ne ? `${ne}: veri yok.` : undefined}</VeriYok>}</>
  return <>{children(y.veri)}</>
}
