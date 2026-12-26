import { NavLink, Outlet, useLocation } from 'react-router-dom'
import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import { useTema } from '../lib/tema'
import { useVeri } from '../lib/veri'
import type { Meta } from '../lib/tipler'
import { maddeEtiketiCumle, zamanBicim } from '../lib/bicim'
import KanunAramaKutusu from './KanunAramaKutusu'

// Önce arama ve okuma sayfaları, sonra araçlar ve belgeler.
const BAGLANTILAR: [string, string][] = [
  ['/', 'Ana sayfa'],
  ['/kanun', 'Kanun kontrolü'],
  ['/cbk', 'CBK'],
  ['/yonetmelik', 'Yönetmelikler'],
  ['/harita', 'Mevzuat haritası'],
  ['/ek', 'Ek katmanlar'],
  ['/indir', 'Veri indirme'],
  ['/yontem', 'Yöntem ve sınırlılıklar'],
]

/** Kendi araması olan sayfalarda üst şeritte ikinci bir arama kutusu gösterilmez. */
const ARAMALI_SAYFALAR = new Set(['/', '/kanun', '/cbk', '/yonetmelik', '/harita'])

const SIMGELER: Record<string, string> = {
  sistem: 'M3 4h18v12H3zM12 16v4m-5 0h10',
  acik: 'M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0ZM12 2v2m0 16v2M2 12h2m16 0h2M5 5l1 1m12 12 1 1M5 19l1-1M18 6l1-1',
  koyu: 'M20 15A9 9 0 0 1 9 4a9 9 0 1 0 11 11Z',
  menu: 'M3 5h18M3 12h18M3 19h18',
  kapat: 'M5 5l14 14M19 5 5 19',
}

function Simge({ ad }: { ad: string }) {
  return <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none"
    stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" className="shrink-0">
    <path d={SIMGELER[ad]} />
  </svg>
}

const SITE = 'MevzuatLean'

const SAYFA_BASLIGI: Record<string, string> = {
  '/': 'Türk Mevzuatı Atıf ve Yürürlük Denetimi',
  '/harita': 'Mevzuat haritası',
  '/cbk': 'Cumhurbaşkanlığı kararnameleri',
  '/yonetmelik': 'Yönetmelikler',
  '/kanun': 'Kanun kontrolü',
  '/ek': 'Ek katmanlar',
  '/indir': 'Veri indirme',
  '/yontem': 'Yöntem ve sınırlılıklar',
}

/**
 * Rotaya göre sekme başlığı. Kanun, CBK ve bulgu sayfaları veri yüklenince başlığı kendileri ayrıntılandırır;
 * buradaki değer, yükleme sürerken önceki sayfanın başlığı kalmasın diye konur.
 */
function cozumle(s: string): string {
  try {
    return decodeURIComponent(s)
  } catch {
    return s
  }
}

export function rotaBasligi(yol: string): string {
  const temiz = yol.length > 1 ? yol.replace(/\/+$/, '') : yol
  const sabit = SAYFA_BASLIGI[temiz]
  if (sabit) return temiz === '/' ? `${SITE} · ${sabit}` : `${sabit} · ${SITE}`
  const kanun = /^\/kanun\/([^/]+)(?:\/m\/([^/]+))?$/.exec(temiz)
  if (kanun) {
    const madde = kanun[2] ? cozumle(kanun[2]) : null
    // Ek/geçici madde etiketi cümle içinde küçük harfle: "657 sayılı Kanun ek m. 3".
    const m = madde ? ` ${maddeEtiketiCumle(madde)}` : ''
    return `${kanun[1]} sayılı Kanun${m} · ${SITE}`
  }
  const cbk = /^\/cbk\/([^/]+)(?:\/m\/([^/]+))?$/.exec(temiz)
  if (cbk) {
    const madde = cbk[2] ? ` ${maddeEtiketiCumle(cozumle(cbk[2]))}` : ''
    return `CBK ${cozumle(cbk[1])}${madde} · ${SITE}`
  }
  const bulgu = /^\/bulgu\/([^/]+)$/.exec(temiz)
  if (bulgu) return `${cozumle(bulgu[1])} · ${SITE}`
  return `Sayfa bulunamadı · ${SITE}`
}

const TEMA_AD = { sistem: 'Sistem', acik: 'Açık', koyu: 'Koyu' } as const

export default function Duzen() {
  const [tema, temaDegistir] = useTema()
  const meta = useVeri<Meta>('meta.json')
  const konum = useLocation()
  const ana = useRef<HTMLElement>(null)
  const menuDugmesi = useRef<HTMLButtonElement>(null)
  const ilk = useRef(true)
  const [menuAcik, setMenuAcik] = useState(false)

  // Sekme başlığı rotayla değişir. Düzen efekti, sayfaların kendi (veriye bağlı) başlık efektlerinden önce
  // çalışsın diye yerleşim efektidir; kanun ve bulgu sayfaları ardından başlığı ayrıntılandırır.
  useLayoutEffect(() => {
    document.title = rotaBasligi(konum.pathname)
  }, [konum.pathname])

  // Sayfa değişince dar ekran menüsü kapanır.
  useEffect(() => {
    setMenuAcik(false)
  }, [konum.pathname])

  const aramali = ARAMALI_SAYFALAR.has(konum.pathname.replace(/(.)\/+$/, '$1'))

  // Madde görüntüleyicinin odağı ve kaydırmayı devralmasından önce çalışır.
  useLayoutEffect(() => {
    if (ilk.current) {
      ilk.current = false
      return
    }
    ana.current?.focus({ preventScroll: true })
    window.scrollTo({ top: 0 })
  }, [konum.pathname])

  return (
    <div className="min-h-screen flex flex-col">
      <a href="#ana-icerik" className="gecis-atla" onClick={(e) => { e.preventDefault(); ana.current?.focus() }}>
        Ana içeriğe geç
      </a>
      <header
        className="border-b border-cizgi"
        onKeyDown={(e) => {
          if (e.key === 'Escape' && menuAcik) {
            setMenuAcik(false)
            menuDugmesi.current?.focus()
          }
        }}
      >
        <div className="kap flex flex-wrap items-center gap-x-6 pt-3 pb-2 lg:pt-4 lg:pb-1">
          <NavLink to="/" className="inline-flex items-center gap-3 no-underline mr-auto">
            <img src={import.meta.env.BASE_URL + 'mevzuatlean.svg'} alt="" width="36" height="36" className="size-9" />
            <span className="leading-tight">
              <span className="block text-xl font-bold tracking-tight text-lacivert">MevzuatLean</span>
              <span className="hidden sm:block text-sm text-metin">Türk Mevzuatı Atıf ve Yürürlük Denetimi</span>
            </span>
          </NavLink>
          {/* Dar ekranda bütün bağlantılar tek satıra sığmaz: "Menü" düğmesi listeyi açar. */}
          <button
            ref={menuDugmesi}
            type="button"
            className="dugme lg:hidden"
            aria-expanded={menuAcik}
            aria-controls="ana-menu"
            onClick={() => setMenuAcik((a) => !a)}
          >
            <Simge ad={menuAcik ? 'kapat' : 'menu'} />
            Menü
          </button>
          {!aramali && (
            <div className="w-full mt-3 mb-1 lg:w-[27rem] lg:my-0">
              <KanunAramaKutusu key={konum.pathname} />
            </div>
          )}
          <nav
            id="ana-menu"
            aria-label="Ana gezinme"
            className={`${menuAcik ? 'flex' : 'hidden'} lg:flex w-full flex-wrap items-center justify-between gap-y-3 pt-3 pb-2 lg:pt-1 lg:pb-0`}
          >
            <ul className="ust-menu w-full grid grid-cols-[auto_auto] justify-between gap-x-6 lg:w-auto lg:flex lg:gap-x-[1.05rem] xl:gap-x-6 text-base lg:text-sm xl:text-base">
              {BAGLANTILAR.map(([yol, ad]) => (
                <li key={yol}>
                  <NavLink to={yol} end={yol === '/'} onClick={() => setMenuAcik(false)}>{ad}</NavLink>
                </li>
              ))}
            </ul>
            <fieldset className="flex items-center lg:-mr-2">
              <legend className="sr-only">Renk teması</legend>
              {(['acik', 'sistem', 'koyu'] as const).map(secenek => (
                <label key={secenek} title={TEMA_AD[secenek]}>
                  <input className="peer sr-only" type="radio" name="tema" value={secenek}
                    aria-label={TEMA_AD[secenek]} checked={tema === secenek}
                    onChange={() => temaDegistir(secenek)} />
                  <span className="flex size-11 lg:size-8 items-center justify-center text-soluk hover:text-metin peer-checked:text-zemin peer-checked:bg-lacivert peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-lacivert">
                    <Simge ad={secenek} />
                  </span>
                </label>
              ))}
            </fieldset>
          </nav>
        </div>
      </header>
      <main id="ana-icerik" ref={ana} tabIndex={-1} className="kap flex-1 py-6 sm:py-8">
        <Outlet context={{ commit: meta.durum === 'mevcut' ? meta.veri.commit : null }} />
      </main>
      <footer className="bg-yuzey-2 text-sm text-soluk mt-14">
        <div className="kap py-7 grid gap-4 md:grid-cols-[minmax(0,1fr)_auto] md:gap-14">
          <p className="m-0 max-w-[36rem]">
            Bu araştırma hukuki görüş sunmaz. Bulguları <a href="https://www.mevzuat.gov.tr/">Mevzuat Bilgi Sistemi</a> ve{' '}
            <a href="https://www.resmigazete.gov.tr/">Resmî Gazete</a> üzerinden doğrulayın.
          </p>
          <p className="m-0 md:text-right">
            Kod MIT · Veri CC BY 4.0
            {meta.durum === 'mevcut' && (
              <>
                <br />
                Veri üretimi: <span className="sayi">{zamanBicim(meta.veri.uretim_zamani)}</span>
                {meta.veri.commit && (
                  <>
                    {' '}· <code className="font-mono">{meta.veri.commit.slice(0, 7)}</code>
                  </>
                )}
                {' '}·{' '}
                <a href={meta.veri.github} rel="noopener noreferrer">
                  GitHub ↗
                </a>
              </>
            )}
          </p>
        </div>
      </footer>
    </div>
  )
}
