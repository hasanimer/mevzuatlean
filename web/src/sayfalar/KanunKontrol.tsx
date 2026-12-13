import { Link, useSearchParams } from 'react-router-dom'
import { useMemo } from 'react'
import KanunAramaKutusu from '../bilesenler/KanunAramaKutusu'
import { Yuklemeli } from '../bilesenler/Durum'
import { useVeri } from '../lib/veri'
import type { KanunOzet } from '../lib/tipler'
import { KISALTMALAR } from '../lib/kisaltmalar'
import { adBicim, sayiBicim } from '../lib/bicim'
import { alanAdi } from '../lib/alanlar'

export default function KanunKontrol() {
  const liste = useVeri<KanunOzet[]>('kanunlar.json')
  // Paylaşılabilir arama bağlantısı: #/kanun?q=657%20m.%20210 kutuyu doldurur.
  const [params] = useSearchParams()
  const ilk = params.get('q') ?? ''
  const sik = useMemo(() => {
    const goruldu = new Set<string>()
    return Object.entries(KISALTMALAR).filter(([, no]) => (goruldu.has(no) ? false : (goruldu.add(no), true)))
  }, [])
  return (
    <div className="space-y-8">
      <header>
        <h1 className="text-3xl mt-0 mb-2">Kanun kontrolü</h1>
        <p className="text-soluk mt-0 max-w-prose">
          Bir kanunun yaptığı ve aldığı atıfları, sorunlu atıf kayıtlarını, mülga hükümlerini ve ilgili Lean
          teoremlerini görün. Madde düzeyinde arama için “657 m. 210” ya da “TBK 344” yazın.
        </p>
      </header>
      <KanunAramaKutusu key={ilk} buyuk ilkDeger={ilk} />
      <section aria-labelledby="baslik-kisaltma">
        <h2 id="baslik-kisaltma" className="text-xl">
          Kısaltmalar
        </h2>
        <ul className="flex flex-wrap gap-x-4 gap-y-1 text-sm list-none p-0">
          {sik.map(([k, no]) => (
            <li key={k}>
              <Link to={`/kanun/${no}`}>
                {k} <span className="text-soluk sayi">({no})</span>
              </Link>
            </li>
          ))}
        </ul>
      </section>
      <section aria-labelledby="baslik-en-cok">
        <h2 id="baslik-en-cok" className="text-xl">
          En çok sorunlu atıf kaydı olan kanunlar
        </h2>
        <Yuklemeli y={liste} ne="Kanun listesi">
          {(l) => {
            const ilk = [...l]
              .filter((k) => k.ks_kayit + k.kh_kayit > 0)
              .sort((a, b) => b.ks_kayit + b.kh_kayit - (a.ks_kayit + a.kh_kayit))
              .slice(0, 25)
            return (
              <div className="overflow-x-auto">
                <table className="w-full min-w-[36rem] text-sm border-collapse">
                  <thead>
                    <tr className="border-b border-cizgi-guclu text-left">
                      <th scope="col" className="py-1.5 pr-3">Kanun</th>
                      <th scope="col" className="py-1.5 pr-3">Alan</th>
                      <th scope="col" className="py-1.5 pr-3 text-right">Metninde</th>
                      <th scope="col" className="py-1.5 pr-3 text-right">Kendisine</th>
                      <th scope="col" className="py-1.5 text-right">Atıf (giden / gelen)</th>
                    </tr>
                  </thead>
                  <tbody>
                    {ilk.map((k) => (
                      <tr key={k.id} className="border-b border-cizgi">
                        <th scope="row" className="py-1.5 pr-3 font-normal text-left">
                          <Link to={`/kanun/${k.id}`}>
                            <span className="sayi">{k.no}</span> {k.ad ? adBicim(k.ad) : <span className="text-soluk">(adı bu veride yok)</span>}
                          </Link>
                          {k.id !== k.no && <span className="text-xs text-soluk"> ({k.tertip}. tertip)</span>}
                        </th>
                        <td className="py-1.5 pr-3 text-soluk">{alanAdi(k.alan)}</td>
                        <td className="py-1.5 pr-3 text-right sayi">{sayiBicim(k.ks_kayit)}</td>
                        <td className="py-1.5 pr-3 text-right sayi">{sayiBicim(k.kh_kayit)}</td>
                        <td className="py-1.5 text-right sayi">
                          {sayiBicim(k.giden)} / {sayiBicim(k.gelen)}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
                <p className="text-xs text-soluk">
                  “Metninde”: kanunun kendi hükümlerindeki sorunlu atıf kaydı; “Kendisine”: başka kanunların bu kanuna
                  yaptığı sorunlu atıf kaydı. Atıf sayıları külliyattan çıkarılan kanunlar arası atıflardır.
                </p>
              </div>
            )
          }}
        </Yuklemeli>
      </section>
    </div>
  )
}
