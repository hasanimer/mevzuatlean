import { useEffect, useRef, useState, type ReactNode } from 'react'
import { Link } from 'react-router-dom'
import { maddeEtiketi, maddeSayisi, sayiBicim } from '../lib/bicim'

export interface ListeMaddesi {
  m: string
  b: string | null
  mulga?: unknown
  /** Aynı numaralı öbür maddeler; biri yürürlükteyse numara üstü çizili gösterilmez. */
  ayni?: { mulga?: unknown }[]
}

const mulgaMi = (x: ListeMaddesi) => Boolean(x.mulga) && (x.ayni ?? []).every((y) => y.mulga)

/**
 * Okuma sayfasının madde sütunu: numara formu ve başlıklı madde listesi. Geniş ekranda metnin yanında durur;
 * dar ekranda madde açıkken kapalı gelir, düğmeyle açılır.
 */
export default function MaddeListesi({ maddeler, secili, yol, baslik, form, not }: {
  maddeler: ListeMaddesi[]
  secili: string | null
  yol: (madde: string) => string
  baslik: string
  form: ReactNode
  not?: ReactNode
}) {
  const [acik, setAcik] = useState(!secili)
  const liste = useRef<HTMLOListElement>(null)
  // Seçim değişince dar ekranda liste kapanır, metin öne gelir.
  useEffect(() => setAcik(!secili), [secili])
  // Seçili madde liste içinde görünür kılınır; sayfanın kendisi kaydırılmaz.
  useEffect(() => {
    const l = liste.current
    const oge = l?.querySelector<HTMLElement>('[aria-current]')
    if (l && oge) l.scrollTop = oge.offsetTop - l.clientHeight / 3
  }, [secili, acik])
  return (
    <div className="madde-sutunu">
      {form}
      <button
        type="button"
        className="dugme w-full justify-between mt-3 lg-gizle"
        aria-expanded={acik}
        aria-controls="madde-listesi"
        onClick={() => setAcik((a) => !a)}
      >
        {baslik} ({sayiBicim(maddeSayisi(maddeler))})
        <span aria-hidden="true">{acik ? '−' : '+'}</span>
      </button>
      <h2 id="madde-listesi-baslik" className="text-base mt-4 mb-2 dar-gizle">
        {baslik} ({sayiBicim(maddeSayisi(maddeler))})
      </h2>
      <nav id="madde-listesi" aria-label={baslik} className={acik ? 'contents' : 'liste-kapali'}>
        <ol ref={liste} className="madde-listesi">
          {maddeler.map((x) => (
            <li key={x.m}>
              <Link to={yol(x.m)} className={mulgaMi(x) ? 'mulga' : undefined} aria-current={x.m === secili ? 'true' : undefined}>
                <span>{maddeEtiketi(x.m)}</span>
                <span>{x.b}{mulgaMi(x) ? <span className="sr-only"> (mülga)</span> : null}</span>
              </Link>
            </li>
          ))}
        </ol>
      </nav>
      {not}
    </div>
  )
}

/** Okurken üstte kalan ince çubuk: hangi maddede olunduğu ve komşu maddeler. */
export function OkumaCubugu({ konum, ad, onceki, sonraki, yol, liste }: {
  konum: string
  ad?: string
  onceki: ListeMaddesi | null
  sonraki: ListeMaddesi | null
  yol: (madde: string) => string
  liste?: { yol: string; ad: string; durum?: unknown }
}) {
  return (
    <nav aria-label="Madde gezinmesi (üst)" className="okuma-cubugu">
      <strong className={`truncate ${liste ? 'hidden sm:block mr-3' : 'mr-auto'}`} aria-hidden="true">
        {konum}{ad && <span className="font-normal text-soluk"> · {ad}</span>}
      </strong>
      {liste && <Link to={liste.yol} state={liste.durum} className="mr-auto -ml-2.5">{liste.ad}</Link>}
      {onceki && <Link to={yol(onceki.m)} title={onceki.b ?? undefined}><span aria-hidden="true">‹&nbsp;</span>{maddeEtiketi(onceki.m)}</Link>}
      {sonraki && <Link to={yol(sonraki.m)} className="-mr-2.5" title={sonraki.b ?? undefined}>{maddeEtiketi(sonraki.m)}<span aria-hidden="true">&nbsp;›</span></Link>}
    </nav>
  )
}
