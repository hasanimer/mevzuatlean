function Notlar({ ad, aciklama, notlar }: { ad: string; aciklama?: string; notlar?: string[] }) {
  if (!notlar?.length) return null
  return (
    <div role="group" aria-label={ad} className="text-sm font-sans text-soluk border-t border-cizgi mt-5 mb-4 pt-3 grid gap-2">
      <p className="m-0">
        <strong className="text-lacivert">{ad}.</strong> {aciklama}
      </p>
      {notlar.map((n, i) => <p key={i} className="m-0">{n}</p>)}
    </div>
  )
}

/**
 * Basılı külliyatta sayfanın altında duran dipnotlar. İşareti maddede geçenler ile hangi maddeye ait olduğu
 * belirlenemeyenler ayrı gösterilir; ikincisi aynı sayfadaki başka bir maddeyle ilgili olabilir.
 */
export default function SayfaDipnotlari({ notlar, belirsiz }: { notlar?: string[]; belirsiz?: string[] }) {
  return (
    <>
      <Notlar ad="Dipnotlar" notlar={notlar} />
      <Notlar
        ad="Sayfa altı dipnotları"
        aciklama="Basılı metinde sayfanın altında yer alır; aynı sayfadaki başka bir maddeyle ya da kanunun bütünüyle ilgili olabilir."
        notlar={belirsiz}
      />
    </>
  )
}
