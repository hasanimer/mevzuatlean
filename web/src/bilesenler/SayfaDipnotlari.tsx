/**
 * Basılı külliyatta sayfanın altında duran dipnotlar. Hangi maddeye ait olduklarını kaynak belirtmez; aynı sayfadaki
 * başka bir maddeyle ilgili olabilirler. Bu yüzden madde metninden ayrı ve bu uyarıyla gösterilir.
 */
export default function SayfaDipnotlari({ notlar }: { notlar?: string[] }) {
  if (!notlar?.length) return null
  return (
    <div role="group" aria-label="Sayfa altı dipnotları" className="text-sm font-sans text-soluk border-t border-cizgi mt-5 mb-4 pt-3 grid gap-2">
      <p className="m-0">
        <strong className="text-lacivert">Sayfa altı dipnotları.</strong> Basılı metinde sayfanın altında yer alır; aynı sayfadaki başka
        bir maddeyle ilgili olabilir.
      </p>
      {notlar.map((n, i) => <p key={i} className="m-0">{n}</p>)}
    </div>
  )
}
