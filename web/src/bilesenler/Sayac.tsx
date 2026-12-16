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
  const oran =
    typeof deger === 'number' && typeof payda === 'number' && payda > 0
      ? Math.max(0, Math.min(100, (deger / payda) * 100))
      : null

  return (
    <div
      className={`flex flex-col justify-between rounded-xl border border-t-2 p-4 shadow-2xs transition-colors ${
        vurgu
          ? 'border-bordo/35 border-t-bordo bg-bordo-zemin/35'
          : 'border-cizgi border-t-lacivert bg-yuzey'
      }`}
      data-testid="sayac"
    >
      <dt className={`text-xs sm:text-[0.82rem] font-medium leading-snug text-soluk ${!tanim && !kaynak ? 'order-last mt-2' : 'mb-1.5'}`}>
        {baslik}
      </dt>
      <dd className="m-0">
        {yazi === null ? (
          <span className="font-serif text-2xl text-soluk italic">veri yok</span>
        ) : (
          <span className={`font-serif text-3xl sm:text-[2.15rem] leading-none tracking-tight sayi ${vurgu ? 'text-bordo' : 'text-lacivert'}`}>
            {yazi}
            {paydaYazi !== null && <span className="text-lg sm:text-xl text-soluk font-normal"> / {paydaYazi}</span>}
          </span>
        )}
        {oran !== null && (
          <div className="mt-2.5 flex items-center gap-2" aria-hidden="true">
            <div className="h-1.5 flex-1 rounded-full bg-yuzey-2 overflow-hidden">
              <div
                className={`h-full rounded-full ${vurgu ? 'bg-bordo' : 'bg-lacivert-acik'}`}
                style={{ width: `${oran}%` }}
              />
            </div>
            <span className="font-mono text-[0.68rem] text-soluk sayi">
              %{oran.toLocaleString('tr-TR', { maximumFractionDigits: 1 })}
            </span>
          </div>
        )}
        {tanim && <span className="block text-xs text-soluk mt-1.5 leading-snug">{tanim}</span>}
        {kaynak && (
          <span className="block text-xs text-soluk mt-1">
            Kaynak: <code className="font-mono">{kaynak}</code>
          </span>
        )}
      </dd>
    </div>
  )
}
