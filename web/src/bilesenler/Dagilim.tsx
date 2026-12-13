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
    <figure className="m-0">
      <figcaption className="font-serif text-lg font-semibold mb-2">{baslik}</figcaption>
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
              <tr key={s.ad} className="align-middle">
                <th scope="row" className="text-left font-normal py-1 pr-3 w-[45%]">
                  {s.renk && (
                    <span aria-hidden="true" className="inline-block w-2.5 h-2.5 mr-2 align-middle" style={{ background: s.renk }} />
                  )}
                  {s.ad}
                </th>
                <td className="py-1 pr-2 w-[40%]">
                  <span aria-hidden="true" className="block h-2.5 bg-lacivert/70" style={{ width: `${(100 * s.sayi) / enBuyuk}%`, background: s.renk }} />
                </td>
                <td className="py-1 text-right sayi whitespace-nowrap">
                  {sayiBicim(s.sayi)}{' '}
                  <span className="text-soluk text-xs">(%{toplam ? ((100 * s.sayi) / toplam).toLocaleString('tr-TR', { maximumFractionDigits: 1 }) : 0})</span>
                </td>
              </tr>
            ))}
          </tbody>
          <tfoot>
            <tr className="border-t border-cizgi">
              <th scope="row" className="text-left font-semibold py-1 pr-3">
                Toplam
              </th>
              <td />
              <td className="py-1 text-right sayi font-semibold whitespace-nowrap" data-testid="dagilim-toplam">
                {sayiBicim(toplam)}
              </td>
            </tr>
          </tfoot>
        </table>
      )}
      {fark && (
        <p className="text-xs text-bordo mt-2 mb-0">
          Bu tablonun toplamı ({sayiBicim(toplam)}) ana sayaçtan ({sayiBicim(beklenenToplam)}) farklıdır.
        </p>
      )}
      {aciklama && <p className="text-xs text-soluk mt-2 mb-0">{aciklama}</p>}
    </figure>
  )
}
