import { sayiBicim } from '../lib/bicim'

export interface Satir {
  ad: string
  sayi: number
  renk?: string
}

/**
 * Yatay çubuk dağılımı; çubuklar dekoratif, sayılar metin olarak da yazılır (tablo anlamıyla).
 * Toplam her zaman tablonun altında yazılır; oranlar bu toplam üzerindendir. `beklenenToplam` verilir ve
 * satırların toplamı ondan farklıysa fark gizlenmez, açıkça yazılır.
 */
export default function Dagilim({
  baslik,
  satirlar,
  aciklama,
  beklenenToplam,
}: {
  baslik: string
  satirlar: Satir[]
  aciklama?: string
  beklenenToplam?: number | null
}) {
  const toplam = satirlar.reduce((a, s) => a + s.sayi, 0)
  const enBuyuk = Math.max(1, ...satirlar.map((s) => s.sayi))
  const fark = beklenenToplam !== undefined && beklenenToplam !== null && satirlar.length > 0 && beklenenToplam !== toplam
  return (
    <figure className="m-0 kart-yuzey p-5 flex flex-col">
      <figcaption className="font-serif text-lg sm:text-xl font-medium mb-3.5 text-metin">{baslik}</figcaption>
      {satirlar.length === 0 ? (
        <p className="text-soluk italic">Veri yok.</p>
      ) : (
        <table className="w-full text-sm border-collapse">
          <thead className="sr-only">
            <tr>
              <th scope="col">Kategori</th>
              <th scope="col">Sayı</th>
              <th scope="col">Oran</th>
            </tr>
          </thead>
          <tbody>
            {satirlar.map((s) => (
              <tr key={s.ad} className="align-middle hover:bg-yuzey-2/45 transition-colors">
                <th scope="row" className="text-left font-normal py-1.5 pr-3 w-[44%] rounded-l-md">
                  {s.renk && (
                    <span
                      aria-hidden="true"
                      className="inline-block size-2.5 rounded-full mr-2 align-middle"
                      style={{ background: s.renk }}
                    />
                  )}
                  <span className="text-metin">{s.ad}</span>
                </th>
                <td className="py-1.5 pr-3 w-[36%]">
                  <span aria-hidden="true" className="block h-2.5 rounded-full bg-yuzey-2 overflow-hidden">
                    <span
                      className="block h-full rounded-full bg-lacivert-acik/80"
                      style={{ width: `${(100 * s.sayi) / enBuyuk}%`, background: s.renk }}
                    />
                  </span>
                </td>
                <td className="py-1.5 text-right sayi whitespace-nowrap rounded-r-md font-medium">
                  {sayiBicim(s.sayi)}{' '}
                  <span className="text-soluk text-xs font-normal">
                    (%{toplam ? ((100 * s.sayi) / toplam).toLocaleString('tr-TR', { maximumFractionDigits: 1 }) : 0})
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
          <tfoot>
            <tr className="border-t border-cizgi-guclu">
              <th scope="row" className="text-left font-semibold pt-2.5 pb-1 pr-3 text-metin">
                Toplam
              </th>
              <td />
              <td className="pt-2.5 pb-1 text-right sayi font-semibold whitespace-nowrap text-lacivert" data-testid="dagilim-toplam">
                {sayiBicim(toplam)}
              </td>
            </tr>
          </tfoot>
        </table>
      )}
      {fark && (
        <p className="text-xs text-bordo mt-2.5 mb-0">
          Bu tablonun toplamı ({sayiBicim(toplam)}) ana sayaçtan ({sayiBicim(beklenenToplam)}) farklıdır.
        </p>
      )}
      {aciklama && <p className="text-xs text-soluk mt-3 mb-0 leading-relaxed">{aciklama}</p>}
    </figure>
  )
}
