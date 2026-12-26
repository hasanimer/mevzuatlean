import { Link } from 'react-router-dom'
import { sayiBicim } from '../lib/bicim'

export interface Baglanti {
  tur: string
  id: string
  sayi: number
  ad: string
  yol: string | null
}

const renkler: Record<string, string> = {
  Kanun: 'var(--tur-kanun)', Yönetmelik: 'var(--tur-yonetmelik)', KHK: 'var(--tur-khk)', CBK: 'var(--tur-cbk)',
}

function grupla(liste: Baglanti[]) {
  const turler = new Map<string, number>()
  for (const { tur, sayi } of liste) turler.set(tur, (turler.get(tur) ?? 0) + sayi)
  return [...turler].sort((a, b) => b[1] - a[1])
}

type Gruplar = ReturnType<typeof grupla>
const toplam = (gruplar: Gruplar) => gruplar.reduce((n, [, sayi]) => n + sayi, 0)

function Kanat({ gruplar, gelen, olcek, filtre, sec }: {
  gruplar: Gruplar; gelen: boolean; olcek: number; filtre: string; sec: (tur: string) => void
}) {
  const yon = gelen ? 'Gelen' : 'Giden'
  // Her iki tarafta bir atıf aynı kalınlıktadır. Merkezde ayrı toplamlar kullanılır.
  const yukseklik = Math.max(1, gruplar.length) * 48
  const bas = (yukseklik - toplam(gruplar) * olcek) / 2
  return <div className={'flex items-center ' + (gelen ? '' : 'flex-row-reverse')}>
    <div className="flex-1 min-w-0">
      {!gruplar.length && <p className="text-sm text-soluk text-center">{yon} atıf yok</p>}
      {gruplar.map(([tur, n]) => <button key={tur} type="button" aria-pressed={filtre === tur}
        aria-label={yon + ' · ' + tur + ' · ' + n + ' atıf'}
        className="h-12 w-full flex items-center justify-between gap-1 text-sm px-2 hover:bg-yuzey-2 aria-pressed:bg-yuzey-2"
        style={{ [gelen ? 'borderRight' : 'borderLeft']: '4px solid ' + renkler[tur] }}
        onClick={() => sec(filtre === tur ? '' : tur)}>
        <span>{tur}</span><strong className="sayi">{sayiBicim(n)}</strong>
      </button>)}
    </div>
    {gruplar.length > 0 && <svg aria-hidden="true" className="w-[38%]" height={yukseklik}
      viewBox={`0 0 100 ${yukseklik}`} preserveAspectRatio="none">
      <g transform={gelen ? undefined : 'translate(100 0) scale(-1 1)'}>
        {gruplar.map(([tur, n], i) => {
          const y = i * 48 + 24
          const kalinlik = n * olcek
          const hedef = bas + toplam(gruplar.slice(0, i)) * olcek + kalinlik / 2
          return <path key={tur} d={`M0 ${y} C48 ${y} 52 ${hedef} 100 ${hedef}`}
            stroke={renkler[tur]} strokeWidth={kalinlik} fill="none" opacity={filtre && filtre !== tur ? 0.14 : 0.75} />
        })}
      </g>
    </svg>}
  </div>
}

export function AtifAkisi({ gelen, giden, ad, yol, filtre, sec }: {
  gelen: Baglanti[]; giden: Baglanti[]; ad: string; yol: string; filtre: string; sec: (tur: string) => void
}) {
  const sol = grupla(gelen)
  const sag = grupla(giden)
  const olcek = Math.min(38 / Math.max(1, ...sol.concat(sag).map(([, n]) => n)),
    96 / Math.max(1, toplam(sol), toplam(sag)))
  return <figure className="mx-0 mt-0 mb-8 border-t-2 border-lacivert pt-4">
    <div className="grid items-center gap-y-3 lg:pt-6 lg:grid-cols-[1fr_28%_1fr]">
      <div>
        <div className="text-sm text-soluk font-semibold mb-2 lg:-mt-6 lg:h-4">Gelen · {sayiBicim(toplam(sol))} atıf →</div>
        <Kanat gruplar={sol} gelen olcek={olcek} filtre={filtre} sec={sec} />
      </div>
      <div className="bg-yuzey-2 lg:min-h-24 grid items-center text-center p-4 text-lg font-bold leading-snug">
        <Link to={yol}>{ad}</Link>
      </div>
      <div>
        <div className="text-sm text-soluk font-semibold mb-2 lg:-mt-6 lg:h-4 lg:text-right">Giden · {sayiBicim(toplam(sag))} atıf →</div>
        <Kanat gruplar={sag} gelen={false} olcek={olcek} filtre={filtre} sec={sec} />
      </div>
    </div>
    <figcaption className="text-sm text-soluk border-t border-cizgi mt-4 pt-3">
      Şerit kalınlığı atıf sayısıyla orantılıdır. Aşağıdaki listeyi süzmek için bir mevzuat türü seçin.
      {filtre && <button type="button" className="metin-dugme ml-2 py-0" onClick={() => sec('')}>{filtre} filtresini kaldır</button>}
    </figcaption>
  </figure>
}
