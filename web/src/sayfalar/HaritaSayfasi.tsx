import { YonetmelikHaritasi } from './YonetmelikAgi'
import { lazy, Suspense, useCallback, useEffect, useMemo, useRef, useState, type FormEvent } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { useVeri } from '../lib/veri'
import type { AgVerisi } from '../lib/tipler'
import { Yukleniyor, Yuklemeli } from '../bilesenler/Durum'
import { alanAdi, alanRengi } from '../lib/alanlar'
import { AtifSayimiNotu, KANUN_DURUMU } from '../bilesenler/KayitTablosu'
import { adBicim, sayiBicim } from '../lib/bicim'
import { aramaAyristir, katla } from '../lib/arama'
import { haritaGorunumu, type Dugum, type HaritaGorunumu } from '../lib/harita'

const IncelemeGrafi = lazy(() => import('./IncelemeGrafi'))
const HaritaTuval = lazy(() => import('./HaritaTuval'))

function SeciliPanel({ gorunum, d, kapat }: { gorunum: HaritaGorunumu; d: Dugum; kapat: () => void }) {
  const panel = useRef<HTMLElement>(null)
  useEffect(() => {
    panel.current?.scrollIntoView({ block: 'nearest' })
  }, [d.id])
  const liste = (yon: 0 | 1) => {
    const satirlar = gorunum.kenarlar.filter((k) => k[yon] === d.id)
    const enCok = satirlar.reduce((en, k) => Math.max(en, k[2]), 1)
    const baslik = yon === 0 ? 'Yaptığı atıflar' : 'Aldığı atıflar'
    const sayi = yon === 0 ? d.giden : d.gelen
    if (!satirlar.length) return <p className="text-sm text-soluk m-0">{baslik} (0 kanun)</p>
    return (
      <details className="text-sm">
        <summary className="cursor-pointer font-semibold py-1">
          {baslik} ({sayiBicim(satirlar.length)} kanun, {sayiBicim(sayi)} atıf)
        </summary>
        <ul className="list-none p-0 m-0 space-y-1 max-h-60 overflow-y-auto">
          {satirlar.map((k) => {
            const kd = gorunum.dugumler.get(k[yon === 0 ? 1 : 0])!
            return (
              <li key={kd.id} className={`py-1 px-2 border-l-2 ${k[3] > 0 ? 'border-bordo' : 'border-cizgi'}`}>
                <Link to={`/kanun/${kd.id}`}>{kd.no} {adBicim(kd.ad)}</Link>
                <span className="block text-soluk sayi">
                  {sayiBicim(k[2])} atıf
                  {k[3] > 0 && <span className="text-bordo"> · {sayiBicim(k[3])} sorunlu kayıt</span>}
                </span>
                <span aria-hidden className="block bg-yuzey-2 h-1 mt-1">
                  <span className="block bg-lacivert-acik h-full" style={{ width: (100 * k[2] / enCok) + '%' }} />
                </span>
              </li>
            )
          })}
        </ul>
      </details>
    )
  }
  return (
    <section ref={panel} aria-labelledby="secili-baslik" className="border border-lacivert bg-yuzey p-3 space-y-2">
      <div className="flex justify-between items-start gap-2">
        <h2 id="secili-baslik" className="text-lg m-0">
          <span className="block font-sans text-xs text-soluk font-normal mb-1">Seçili kanun</span>{' '}
          {d.no} {adBicim(d.ad)}
        </h2>
        <button type="button" onClick={kapat} className="text-sm underline shrink-0 py-1" aria-label="Seçimi kaldır">
          Kapat
        </button>
      </div>
      <p className="text-sm m-0 text-soluk">
        {alanAdi(d.alan)} · {KANUN_DURUMU[d.durum] ?? d.durum}
      </p>
      <div>
        {liste(0)}
        {liste(1)}
      </div>
      <Link to={`/kanun/${d.id}`} className="inline-block text-sm underline py-1">Kanun sayfasını açın</Link>
    </section>
  )
}

const SAYFA_BOYUTU = 25

function Baglantilar({ gorunum }: { gorunum: HaritaGorunumu }) {
  const [sayfa, setSayfa] = useState(0)
  const { dugumler, kenarlar } = gorunum
  const bas = sayfa * SAYFA_BOYUTU
  const son = Math.min(bas + SAYFA_BOYUTU, kenarlar.length)
  const hucre = (id: string) => {
    const d = dugumler.get(id)!
    return (
      <td className="py-2 pr-2 align-top">
        <Link to={`/kanun/${id}`} className="underline">{d.no}</Link> {adBicim(d.ad)}
      </td>
    )
  }
  return (
    <div className="space-y-2">
      {kenarlar.length > SAYFA_BOYUTU && (
        <div className="flex flex-wrap items-center gap-3 text-sm">
          <button type="button" className="border border-cizgi-guclu rounded-sm px-3 py-2 disabled:opacity-50" disabled={!sayfa} onClick={() => setSayfa(sayfa - 1)}>
            Önceki
          </button>
          <span className="sayi" role="status">{sayiBicim(bas + 1)}–{sayiBicim(son)} / {sayiBicim(kenarlar.length)}</span>
          <button type="button" className="border border-cizgi-guclu rounded-sm px-3 py-2 disabled:opacity-50" disabled={son === kenarlar.length} onClick={() => setSayfa(sayfa + 1)}>
            Sonraki
          </button>
        </div>
      )}
      <div className="overflow-x-auto">
        <table className="w-full text-sm border-collapse" aria-label="Görünen bağlantılar">
          <thead>
            <tr className="border-b border-cizgi-guclu text-left">
              <th scope="col" className="py-1 pr-2">Atıf yapan</th>
              <th scope="col" className="py-1 pr-2">Atıf yapılan</th>
              <th scope="col" className="py-1 pr-2 text-right">Atıf</th>
              <th scope="col" className="py-1 text-right">Sorunlu kayıt</th>
            </tr>
          </thead>
          <tbody>
            {kenarlar.slice(bas, son).map(([s, t, n, p]) => (
              <tr key={`${s}>${t}`} className="border-b border-cizgi">
                {hucre(s)}
                {hucre(t)}
                <td className="py-1 pr-2 text-right sayi">{sayiBicim(n)}</td>
                <td className={`py-1 text-right sayi ${p ? 'text-bordo' : 'text-soluk'}`}>{sayiBicim(p)}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <AtifSayimiNotu />
    </div>
  )
}

function Harita({ veri }: { veri: AgVerisi }) {
  const [ayrintili, ayrintiSec] = useState(false)
  const [secili, setSeciliHam] = useState<string | null>(null)
  const [gizli, setGizli] = useState<Set<string>>(new Set())
  const [yalnizSorunlu, setYalnizSorunlu] = useState(false)
  const [ileti, setIleti] = useState('')
  const arama = useRef<HTMLInputElement>(null)
  const setSecili = useCallback((id: string | null) => {
    setSeciliHam(id)
    setIleti('')
  }, [])
  const gorunum = useMemo(() => haritaGorunumu(veri, gizli, yalnizSorunlu, secili), [veri, gizli, yalnizSorunlu, secili])
  const { dugumler, kenarlar } = gorunum
  const kanun = secili ? dugumler.get(secili) : undefined
  const filtreli = yalnizSorunlu || gizli.size > 0
  const alanSayi = new Map<string, number>()
  for (const d of veri.dugumler) alanSayi.set(d.alan, (alanSayi.get(d.alan) ?? 0) + 1)
  const durumSayi = new Map<string, number>()
  for (const d of dugumler.values()) durumSayi.set(d.durum, (durumSayi.get(d.durum) ?? 0) + 1)
  const enBagli = [...dugumler.values()].sort((a, b) => b.gelen + b.giden - (a.gelen + a.giden)).slice(0, 30)

  function ara(e: FormEvent) {
    e.preventDefault()
    const a = aramaAyristir(arama.current?.value ?? '')
    let bulunan: Dugum | undefined
    if (a.tur === 'kanun') bulunan = veri.dugumler.find((d) => d.id === a.kanunNo) ?? veri.dugumler.find((d) => d.no === a.kanunNo)
    else if (a.tur === 'metin') {
      const q = katla(a.metin)
      if (q) bulunan = veri.dugumler.find((d) => d.ad && katla(d.ad).includes(q))
    }
    if (!bulunan) {
      setSecili(null)
      setIleti('Bu aramaya uyan kanun bulunamadı. Haritada yalnızca başka bir kanunla atıf bağı olan kanunlar yer alır.')
    } else if (gizli.has(bulunan.alan)) {
      setSecili(null)
      setIleti(`${bulunan.no} sayılı kanunun alanı gizli. “${alanAdi(bulunan.alan)}” alanını açın veya filtreleri temizleyin.`)
    } else setSecili(bulunan.id)
  }

  function alanDegistir(alan: string, acik: boolean) {
    const yeni = new Set(gizli)
    if (acik) yeni.delete(alan)
    else yeni.add(alan)
    setGizli(yeni)
    setIleti('')
    if (!acik && kanun?.alan === alan) {
      setSecili(null)
      setIleti(`${kanun.no} sayılı kanunun alanı gizlendiği için seçim kaldırıldı.`)
    }
  }

  function filtreleriTemizle() {
    setGizli(new Set())
    setYalnizSorunlu(false)
    setIleti('')
  }

  return (
    <>
      <div className="grid gap-4 lg:grid-cols-[1fr_20rem]">
        <aside className="space-y-3 lg:col-start-2 lg:row-start-1" aria-label="Harita denetimleri">
          <form onSubmit={ara}>
            <label htmlFor="harita-ara" className="block text-sm font-semibold mb-1">
              Haritada bul
            </label>
            <div className="flex gap-2">
              <input ref={arama} id="harita-ara" type="search" required onChange={() => setIleti('')} placeholder="Ör. 657, TCK, Vergi Usul" className="flex-1 min-w-0 border border-cizgi-guclu bg-yuzey px-3 py-2 rounded-sm" />
              <button type="submit" className="px-4 py-2 bg-lacivert text-zemin rounded-sm font-semibold">
                Bul
              </button>
            </div>
            {ileti && <p role="status" className="text-sm text-bordo m-0 mt-1">{ileti}</p>}
          </form>
          {kanun && (
            <SeciliPanel key={kanun.id} gorunum={gorunum} d={kanun} kapat={() => {
              setSecili(null)
              arama.current?.focus()
            }} />
          )}
          <label className="flex items-center gap-2 text-sm py-1">
            <input className="size-4" type="checkbox" checked={yalnizSorunlu} onChange={(e) => setYalnizSorunlu(e.target.checked)} />
            Yalnız sorunlu bağlantıları göster
          </label>
          <details className="border border-cizgi rounded-sm bg-yuzey p-2 text-sm">
            <summary className="cursor-pointer font-semibold py-1">
              Hukuk alanları ({alanSayi.size - gizli.size}/{alanSayi.size})
            </summary>
            <p className="text-xs text-soluk my-1">Alanlar otomatik belirlenir. Sayılar tüm ağdaki kanun sayısını gösterir.</p>
            <ul className="list-none p-0 m-0">
              {[...alanSayi.entries()].sort((a, b) => b[1] - a[1]).map(([a, n]) => (
                <li key={a}>
                  <label className="flex items-center gap-2 py-1.5">
                    <input type="checkbox" className="size-4" checked={!gizli.has(a)} onChange={(e) => alanDegistir(a, e.target.checked)} />
                    <span aria-hidden="true" className="inline-block w-2.5 h-2.5" style={{ background: alanRengi(a) }} />
                    <span className="flex-1">{alanAdi(a)}</span>
                    <span className="sayi text-soluk">{sayiBicim(n)}</span>
                  </label>
                </li>
              ))}
            </ul>
          </details>
          {filtreli && <button type="button" className="text-sm underline py-1" onClick={filtreleriTemizle}>Filtreleri temizle</button>}
        </aside>

        <div className="min-w-0 space-y-2 lg:col-start-1 lg:row-start-1">
          <p role="status" className="text-sm m-0 sayi">
            {kanun && <strong>{kanun.no} sayılı kanunun bağlantıları · </strong>}
            {sayiBicim(dugumler.size)} kanun · {sayiBicim(kenarlar.length)} bağlantı · {sayiBicim(kenarlar.filter((k) => k[3] > 0).length)} sorunlu bağlantı
          </p>
          {!kenarlar.length && (
            <p className="bg-uyari-zemin p-3 text-sm m-0">
              {kanun ? 'Seçili kanunun bu filtrelere uyan bağlantısı yok.' : 'Bu filtrelere uyan bağlantı yok.'} Filtreleri değiştirin veya temizleyin.
            </p>
          )}
          <button type="button" className="border border-cizgi-guclu bg-yuzey px-3 py-2 text-sm rounded-sm"
            onClick={() => ayrintiSec(!ayrintili)}>{ayrintili ? 'Sade görünüme dön' : 'Ayrıntılı ağı ve tabloyu aç'}</button>
          {!ayrintili && kenarlar.length > 0 && <div className="border border-cizgi bg-yuzey p-4">
            <h2 className="text-xl mt-0">{kanun ? kanun.no + ' · ' + adBicim(kanun.ad) : 'Bir kanun seçin'}</h2>
            {!kanun ? <>
              <p className="text-sm text-soluk">Aşağıda toplam atıf sayısı en yüksek altı kanun var. Başka bir kanunu adıyla veya numarasıyla arayabilirsiniz.</p>
              {enBagli.slice(0, 6).map(d => <button key={d.id} type="button" onClick={() => setSecili(d.id)}
                className="block w-full text-left border-t border-cizgi py-3 px-2 hover:bg-yuzey-2">
                <strong className="text-lacivert">{d.no} · {adBicim(d.ad)}</strong>
                <span className="flex flex-wrap gap-2 mt-1 text-sm">
                  <span className="atif-yonu [--aksan:var(--gelen)]">↙ {sayiBicim(d.gelen)} atıf alıyor</span>
                  <span className="atif-yonu [--aksan:var(--giden)]">↗ {sayiBicim(d.giden)} atıf yapıyor</span>
                </span>
              </button>)}
            </> : <>
              <p className="text-sm text-soluk">Her yönde en çok beş bağlantı gösterilir. Başka bir kanuna geçmek için adını seçin.</p>
              <div className="grid sm:grid-cols-2 gap-4">
                {([1, 0] as const).map(yon => {
                  const liste = kenarlar.filter(k => k[yon] === kanun.id).sort((a,b) => b[2] - a[2])
                  return <div key={yon} className={yon ? 'atif-sutunu [--aksan:var(--gelen)]' : 'atif-sutunu [--aksan:var(--giden)]'}>
                    <h3 className="text-base text-lacivert">{yon ? 'Bu kanuna atıf yapanlar' : 'Bu kanunun atıf yaptıkları'} ({liste.length})</h3>
                    {liste.slice(0, 5).map(k => {
                      const d = dugumler.get(k[yon ? 0 : 1])!
                      return <button key={d.id} type="button" onClick={() => setSecili(d.id)}
                        className="block w-full text-left text-sm border-t border-cizgi p-2 hover:bg-yuzey-2">
                        {d.no} · {adBicim(d.ad)}
                        <strong className="block mt-1">{sayiBicim(k[2])} atıf
                          {k[3] > 0 && <span className="text-bordo"> · {k[3]} sorunlu kayıt</span>}
                        </strong>
                      </button>
                    })}
                  </div>
                })}
              </div>
              <button type="button" className="underline mt-3 text-sm" onClick={() => setSecili(null)}>Kanun listesine dön</button>
            </>}
          </div>}
          {ayrintili && <>
          <div hidden={!dugumler.size}>
            <Suspense fallback={<Yukleniyor ne="Harita" />}>
              <HaritaTuval ag={veri} secili={secili} setSecili={setSecili} gorunum={gorunum} />
            </Suspense>
          </div>
          <p className="text-sm m-0 text-soluk">
            <span className="text-bordo font-semibold">Bordo oklar</span> sorunlu kayıt içeren bağlantıları gösterir.
            {kanun ? ' Diğer oklarda lacivert giden, koyu sarı gelen atıfları gösterir.' : ' Bağlantılarını görmek için bir kanun seçin.'}
          </p>
          <details className="text-sm text-soluk">
            <summary className="cursor-pointer py-1">Harita nasıl okunur?</summary>
            <p>
              Her nokta bir kanunu, rengi hukuk alanını, oklar kanunlar arasındaki atıfları gösterir.
              Haritayı sürükleyerek gezinebilir, iki parmakla, fare tekerleğiyle veya sağ üstteki düğmelerle yakınlaştırabilirsiniz.
            </p>
            <p>
              Görünen kanunların {sayiBicim(durumSayi.get('yururlukte') ?? 0)} tanesi yürürlükte, {sayiBicim(durumSayi.get('mulga') ?? 0)} tanesi mülga,
              {' '}{sayiBicim(durumSayi.get('bilinmiyor') ?? 0)} tanesinin durumu bilinmiyor. Mülga ve durumu bilinmeyen kanunlar, başka
              kanunlarla atıf bağları olduğu için çizilir. Başka bir kanunla atıf bağı olmayan{' '}
              {sayiBicim(veri.bagsiz_kanun_sayisi)} kanun çizilmedi
              {veri.bagsiz_durum
                ? ` (${[
                    veri.bagsiz_durum.yururlukte ? `${sayiBicim(veri.bagsiz_durum.yururlukte)} tanesi yürürlükteki kanun listesinde` : null,
                    veri.bagsiz_durum.mulga ? `${sayiBicim(veri.bagsiz_durum.mulga)} tanesi mülga` : null,
                    veri.bagsiz_durum.bilinmiyor ? `${sayiBicim(veri.bagsiz_durum.bilinmiyor)} tanesinin durumu bilinmiyor` : null,
                  ].filter(Boolean).join(', ')})`
                : ''}
              . Bir kanunun kendi maddelerine yaptığı atıflar bağlantı sayılmaz. Atıflar kanun numarasından çıkarılır.
              Kanun adıyla ya da numarasız yapılan atıfların çoğu haritaya yansımaz.
            </p>
            <details className="text-xs">
              <summary className="cursor-pointer">Teknik ayrıntı (veri dosyasının açıklaması)</summary>
              <p className="m-0 mt-1 font-mono">{veri.aciklama}</p>
            </details>
          </details>
          </>}
        </div>
      </div>

      {ayrintili && kenarlar.length > 0 && (
        <section aria-labelledby="harita-metin" className="space-y-4">
          <h2 id="harita-metin" className="text-xl">Haritanın tablo görünümü</h2>
          <details>
            <summary className="cursor-pointer font-semibold">En çok atıf yapan ve alan {enBagli.length} kanun</summary>
            <table className="w-full text-sm border-collapse mt-2" aria-label="Kanunlara göre atıf sayıları">
              <thead>
                <tr className="border-b border-cizgi-guclu text-left">
                  <th scope="col" className="py-1 pr-2">Kanun</th>
                  <th scope="col" className="py-1 pr-2">Alan</th>
                  <th scope="col" className="py-1 pr-2 text-right">Giden</th>
                  <th scope="col" className="py-1 pr-2 text-right">Gelen</th>
                  <th scope="col" className="py-1 text-right">Sorunlu</th>
                </tr>
              </thead>
              <tbody>
                {enBagli.map((d) => (
                  <tr key={d.id} className="border-b border-cizgi">
                    <td className="py-1 pr-2">
                      <Link to={`/kanun/${d.id}`} className="underline">{d.no}</Link> {adBicim(d.ad)}
                    </td>
                    <td className="py-1 pr-2 text-soluk">{alanAdi(d.alan)}</td>
                    <td className="py-1 pr-2 text-right sayi">{sayiBicim(d.giden)}</td>
                    <td className="py-1 pr-2 text-right sayi">{sayiBicim(d.gelen)}</td>
                    <td className="py-1 text-right sayi">{sayiBicim(d.sorunlu)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </details>
          <details open>
            <summary className="cursor-pointer font-semibold mb-2">Görünen bağlantılar ({sayiBicim(kenarlar.length)})</summary>
            <Baglantilar key={`${secili}-${yalnizSorunlu}-${[...gizli].join(',')}`} gorunum={gorunum} />
          </details>
        </section>
      )}
    </>
  )
}

export default function HaritaSayfasi() {
  const [params] = useSearchParams()
  const id = params.get('yonetmelik')
  const inceleme = params.get('inceleme')
  const kanun = id === null && inceleme === null
  const ag = useVeri<AgVerisi>(kanun ? 'ag.json' : null)
  return (
    <div className="space-y-4">
      <header>
        <h1 className="text-3xl mt-0 mb-2">Mevzuat haritası</h1>
        <nav aria-label="Harita görünümü" className="flex flex-wrap gap-x-4 gap-y-2 mb-3 [&_a[aria-current]]:font-bold [&_a[aria-current]]:underline">
          <Link className="[--aksan:var(--gelen)]" aria-current={kanun ? 'page' : undefined} to="/harita">Kanun ağı</Link>
          <Link className="[--aksan:var(--giden)]" aria-current={id !== null && inceleme === null ? 'page' : undefined} to="/harita?yonetmelik=">Yönetmelik ağı</Link>
          <Link className="[--aksan:var(--inceleme)]" aria-current={inceleme !== null ? 'page' : undefined} to="/harita?inceleme=">İnceleme grafı</Link>
        </nav>
        <p className="text-soluk m-0">{inceleme !== null ? 'Bir bulgu seçin. Metinleri ve inceleme kayıtlarını görmek için düğümleri açın.'
          : id !== null ? 'Bir yönetmelik seçin. Bağlantılardan başka bir yönetmeliğe geçebilir veya kanun sayfasını açabilirsiniz.'
          : 'Bir kanunun hangi kanunlara atıf yaptığını ve hangilerinden atıf aldığını inceleyin.'}</p>
      </header>
      {inceleme !== null ? <Suspense fallback={<Yukleniyor />}><IncelemeGrafi kimlik={inceleme} /></Suspense>
        : id !== null ? <YonetmelikHaritasi id={id} /> : <Yuklemeli y={ag} ne="Atıf ağı">
        {(veri) => <Harita veri={veri} />}
      </Yuklemeli>}
    </div>
  )
}
