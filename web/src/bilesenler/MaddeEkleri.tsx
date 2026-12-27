import type { ReactNode } from 'react'
import type { AyniNumarali } from '../lib/tipler'
import { ISLENEMEYEN, maddeEtiketi, sayiBicim } from '../lib/bicim'

/** Metnin üstündeki açıklama: ortak başlık ya da işlenemeyen hükümler bölümü. */
export function MaddeNotu({ m, ortak }: { m: string; ortak?: string }) {
  if (m === ISLENEMEYEN) {
    return (
      <p className="text-sm text-soluk mt-0 mb-4">
        Bu bölümdeki hükümler, burada değişiklik yapan başka düzenlemelere aittir. Buradaki madde numaraları o düzenlemelerin
        numaralarıdır.
      </p>
    )
  }
  return ortak ? <p className="text-sm text-soluk mt-0 mb-4">Resmî metinde bu maddeler tek başlık altındadır: Madde {ortak}.</p> : null
}

/** Resmî metinde aynı numarayla birden çok madde varsa ötekiler, ilkinin altında sırayla. */
export default function AyniNumaralilar<T extends Pick<AyniNumarali, 'sonra' | 'b' | 'mulga'>>({ m, liste, govde, Baslik = 'h4' }: {
  m: string
  liste?: T[]
  govde: (x: T) => ReactNode
  /** Sayfadaki madde başlığının bir altı. */
  Baslik?: 'h3' | 'h4'
}) {
  if (!liste?.length) return null
  return (
    <>
      <p className="text-sm text-soluk border-t border-cizgi mt-8 pt-3 mb-0">
        Resmî metinde bu numarayı taşıyan {liste.length === 1 ? 'bir' : sayiBicim(liste.length)} madde daha var.
      </p>
      {liste.map((x, i) => (
        <section key={i} aria-labelledby={`ayni-${i}`} className="mt-6">
          <Baslik id={`ayni-${i}`} className="text-base mb-1">
            {maddeEtiketi(m)}
            {x.b && <span className="font-normal"> · {x.b}</span>}
            {Boolean(x.mulga) && <> <span className="mulga-rozet">mülga</span></>}
          </Baslik>
          {x.sonra && x.sonra !== m && <p className="text-sm text-soluk mt-0 mb-3">Metinde şu maddenin ardından gelir: {maddeEtiketi(x.sonra)}</p>}
          {govde(x)}
        </section>
      ))}
    </>
  )
}
