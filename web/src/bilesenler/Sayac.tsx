import { sayiBicim } from '../lib/bicim'

/**
 * Tek bir sayaç. Değer yoksa (null/undefined) "veri yok" yazar; sıfır sıfır olarak gösterilir.
 * `payda` verilirse "274 / 287" biçiminde yazılır. `vurgu` en çok dikkat isteyen sayacı ölçülü bordo çizgiyle ayırır.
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
    <div className={`flex flex-col border-t-2 pt-2 ${vurgu ? 'border-bordo' : 'border-lacivert'}`} data-testid="sayac">
      <dt className={`text-sm text-soluk ${!tanim && !kaynak ? 'order-last' : ''}`}>{baslik}</dt>
      <dd className="m-0">
        {yazi === null ? (
          <span className="font-serif text-2xl text-soluk italic">veri yok</span>
        ) : (
          <span className={`font-serif text-3xl sayi ${vurgu ? 'text-bordo' : 'text-lacivert-acik'}`}>
            {yazi}
            {paydaYazi !== null && <span className="text-xl text-soluk"> / {paydaYazi}</span>}
          </span>
        )}
        {tanim && <span className="block text-xs text-soluk mt-1 leading-snug">{tanim}</span>}
        {kaynak && (
          <span className="block text-xs text-soluk mt-0.5">
            Kaynak: <code className="font-mono">{kaynak}</code>
          </span>
        )}
      </dd>
    </div>
  )
}
