import { sayiBicim } from '../lib/bicim'

/**
 * Tek bir sayaç. Değer yoksa (null/undefined) "veri yok" yazar; sıfır sıfır olarak gösterilir.
 * `payda` verilirse "274 / 287" biçiminde yazılır. `vurgu` sorunlu kayıt sayısını bordoyla yazar.
 */
export default function Sayac({
  baslik,
  deger,
  tanim,
  kaynak,
  payda,
  vurgu = false,
}: {
  baslik: string
  deger: number | null | undefined
  tanim?: string
  kaynak?: string
  payda?: number | null
  vurgu?: boolean
}) {
  const yazi = sayiBicim(deger)
  const paydaYazi = sayiBicim(payda)

  return (
    <div className="flex flex-col" data-testid="sayac">
      <dt className="order-last text-sm leading-snug mt-1.5">{baslik}</dt>
      <dd className="m-0">
        {yazi === null ? (
          <span className="text-2xl text-soluk">veri yok</span>
        ) : (
          <span className={`text-[2.375rem] leading-none font-bold tracking-tight sayi ${vurgu ? 'text-bordo' : 'text-lacivert'}`}>
            {yazi}
            {paydaYazi !== null && <span className="text-xl text-soluk font-normal tracking-normal"> / {paydaYazi}</span>}
          </span>
        )}
        {tanim && <span className="block text-sm text-soluk mt-1.5">{tanim}</span>}
        {kaynak && (
          <span className="block text-sm text-soluk mt-1">
            Kaynak: <code>{kaynak}</code>
          </span>
        )}
      </dd>
    </div>
  )
}
