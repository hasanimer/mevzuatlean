import { NavLink, Outlet, useLocation } from 'react-router-dom'
import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import { useTema } from '../lib/tema'
import { useVeri } from '../lib/veri'
import type { Meta } from '../lib/tipler'
import { maddeEtiketiCumle, zamanBicim } from '../lib/bicim'

const BAGLANTILAR: [string, string][] = [
  ['/', 'Ana sayfa'],
  ['/harita', 'Mevzuat haritası'],
  ['/cbk', 'CBK'],
  ['/yonetmelik', 'Yönetmelikler'],
  ['/kanun', 'Kanun kontrolü'],
  ['/ek', 'Ek katmanlar'],
  ['/indir', 'Veri indirme'],
  ['/yontem', 'Yöntem ve sınırlılıklar'],
]

const SIMGELER: Record<string, string> = {
  '/': 'M3 11l9-8 9 8M5 10v11h5v-7h4v7h5V10',
  '/harita': 'M3 5l6-2 6 2 6-2v16l-6 2-6-2-6 2zM9 3v16m6-14v16',
  '/cbk': 'M6 3h8l5 5v13H6zM14 3v6h5M9 13h7m-7 4h5',
  '/yonetmelik': 'M4 6h2m4 0h10M4 12h2m4 0h10M4 18h2m4 0h10',
  '/kanun': 'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0ZM15 15l6 6M7 10l2 2 4-4',
  '/ek': 'M2 8l10-5 10 5-10 5zM2 12l10 5 10-5M2 16l10 5 10-5',
  '/indir': 'M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5',
  '/yontem': 'M3 4q5-1 9 2 4-3 9-2v15q-5-1-9 2-4-3-9-2zM12 6v15',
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

function MenuBaglantisi({ yol, ad, kapat }: { yol: string; ad: string; kapat?: () => void }) {
  return <NavLink to={yol} end={yol === '/'} onClick={kapat} className="menu-baglantisi">
    <Simge ad={yol} />{ad}
  </NavLink>
}

const yardimci = (yol: string) => yol === '/indir' || yol === '/yontem'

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

  const etkin = BAGLANTILAR.find(([yol]) => (yol === '/' ? konum.pathname === '/' : konum.pathname.startsWith(yol)))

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
      <header className="border-b border-cizgi bg-yuzey">
        <div className="mx-auto max-w-6xl px-4 py-3 lg:py-4 flex items-center justify-between gap-2">
          <NavLink to="/" className="inline-flex items-center gap-2 sm:gap-3 no-underline text-metin hover:text-metin">
            <img src={import.meta.env.BASE_URL + 'mevzuatlean.svg'} alt="" width="48" height="48" className="size-8 min-[360px]:size-9 sm:size-12" />
            <span>
              <span className="block font-serif text-xl min-[360px]:text-2xl sm:text-[1.8rem] leading-tight font-bold tracking-tight text-lacivert">
                Mevzuat<span className="text-bordo">Lean</span>
              </span>
              <span className="hidden sm:block text-sm text-soluk">Türk Mevzuatı Atıf ve Yürürlük Denetimi</span>
            </span>
          </NavLink>
          <div className="flex items-center gap-1 text-sm">
            <div className="hidden lg:flex items-center border-r border-cizgi pr-3 mr-3">
              {BAGLANTILAR.filter(([yol]) => yardimci(yol)).map(([yol, ad]) =>
                <MenuBaglantisi key={yol} yol={yol} ad={ad} />)}
            </div>
            <fieldset className="flex rounded-full border border-cizgi bg-zemin p-1">
              <legend className="sr-only">Renk teması</legend>
              {(['acik', 'sistem', 'koyu'] as const).map(secenek => (
                <label key={secenek} className="cursor-pointer" title={TEMA_AD[secenek]}>
                  <input className="peer sr-only" type="radio" name="tema" value={secenek}
                    aria-label={TEMA_AD[secenek]} checked={tema === secenek}
                    onChange={() => temaDegistir(secenek)} />
                  <span className="flex size-8 min-[360px]:size-9 sm:size-10 items-center justify-center rounded-full text-soluk hover:text-metin hover:bg-yuzey-2 peer-checked:bg-lacivert peer-checked:text-yuzey peer-checked:shadow-sm peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-odak motion-safe:transition-colors">
                    <Simge ad={secenek} />
                  </span>
                </label>
              ))}
            </fieldset>
          </div>
        </div>
        <nav
          aria-label="Ana gezinme"
          className="mx-auto max-w-6xl px-4 pb-2"
          onKeyDown={(e) => {
            if (e.key === 'Escape' && menuAcik) {
              setMenuAcik(false)
              menuDugmesi.current?.focus()
            }
          }}
        >
          {/* Dar ekranda bütün sekmeler tek satıra sığmaz: "Menü" düğmesi dikey listeyi açar. */}
          <button
            ref={menuDugmesi}
            type="button"
            className="lg:hidden w-full flex items-center gap-2 text-sm min-h-11 px-3 rounded-lg bg-yuzey-2"
            aria-expanded={menuAcik}
            aria-controls="ana-menu"
            onClick={() => setMenuAcik((a) => !a)}
          >
            <Simge ad={menuAcik ? 'kapat' : 'menu'} />
            <span className="font-semibold">Menü</span>
            {etkin && <span className="ml-auto text-soluk">{etkin[1]}</span>}
          </button>
          <ul
            id="ana-menu"
            className={`${menuAcik ? 'grid' : 'hidden'} sm:grid-cols-2 lg:flex lg:justify-between gap-1 text-sm list-none p-0 m-0 pt-2 lg:pt-0`}
          >
            {BAGLANTILAR.filter(([yol]) => menuAcik || !yardimci(yol)).map(([yol, ad]) => (
              <li key={yol} className={yardimci(yol) ? 'lg:hidden' : undefined}>
                <MenuBaglantisi yol={yol} ad={ad} kapat={() => setMenuAcik(false)} />
              </li>
            ))}
          </ul>
        </nav>
      </header>
      <main id="ana-icerik" ref={ana} tabIndex={-1} className="flex-1 mx-auto w-full max-w-6xl px-4 py-6 outline-none">
        <Outlet context={{ commit: meta.durum === 'mevcut' ? meta.veri.commit : null }} />
      </main>
      <footer className="border-t border-cizgi bg-yuzey text-sm text-soluk">
        <div className="mx-auto max-w-6xl px-4 py-5 grid gap-2 md:grid-cols-2">
          <p className="m-0">
            Bu araştırma hukuki görüş sunmaz. Bulguları <a href="https://www.mevzuat.gov.tr/">Mevzuat Bilgi Sistemi</a> ve{' '}
            <a href="https://www.resmigazete.gov.tr/">Resmî Gazete</a> üzerinden doğrulayın.
          </p>
          <p className="m-0 md:text-right">
            Kod MIT, veri CC BY 4.0.{' '}
            {meta.durum === 'mevcut' && (
              <>
                Veri üretimi: <span className="sayi">{zamanBicim(meta.veri.uretim_zamani)}</span>
                {meta.veri.commit && (
                  <>
                    {' '}· commit <code className="font-mono">{meta.veri.commit.slice(0, 7)}</code>
                  </>
                )}
                {' '}·{' '}
                <a href={meta.veri.github} rel="noopener noreferrer">
                  GitHub
                </a>
              </>
            )}
          </p>
        </div>
      </footer>
    </div>
  )
}
