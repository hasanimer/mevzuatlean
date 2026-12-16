import { useEffect, useId, useMemo, useRef, useState, type FormEvent, type KeyboardEvent } from 'react'
import { Link, useLocation, useNavigate } from 'react-router-dom'
import { aramaAyristir, aramaHedefi, kanunAra } from '../lib/arama'
import { useDizin, type Yonetmelik } from '../lib/yonetmelik'
import { cbkAra, type Cbk } from '../lib/cbk'
import { useVeri } from '../lib/veri'
import type { KanunOzet } from '../lib/tipler'
import { adBicim, maddeEtiketi } from '../lib/bicim'
import { KANUN_DURUMU } from './KayitTablosu'

const ORNEKLER = [
  { ad: '657 m. 93', yol: '/kanun/657/m/93' },
  { ad: 'TBK 344', yol: '/kanun/6098/m/344' },
]

export default function KanunAramaKutusu({ buyuk = false, ilkDeger = '' }: { buyuk?: boolean; ilkDeger?: string }) {
  const liste = useVeri<KanunOzet[]>('kanunlar.json')
  const konum = useLocation()
  const [q, setQ] = useState<string>(konum.state?.arama ?? ilkDeger)
  const [acik, setAcik] = useState(false)
  const [secili, setSecili] = useState(0)
  const [gonderildi, setGonderildi] = useState(false)
  const seciliSatir = useRef<HTMLLIElement>(null)
  const git = useNavigate()
  const kimlik = useId()
  const ayristirma = useMemo(() => aramaAyristir(q), [q])
  const fikra = ayristirma.tur === 'fikra'
  const arama = fikra ? aramaAyristir(ayristirma.oneri) : ayristirma
  const cbkSorgusu = /^cbk(?:\b|\d)/i.test(q.trim())
  const cbk = useVeri<Cbk[]>(buyuk && (cbkSorgusu || (arama.tur === 'metin' && q.trim().length >= 3)) ? 'cbk/dizin.json' : null)
  const kararnameler = cbk.durum === 'mevcut' && arama.tur === 'metin' ? cbkAra(q, cbk.veri).slice(0, cbkSorgusu ? 8 : 2) : []
  const yonetmelikAra = !cbkSorgusu && buyuk && arama.tur === 'metin' && q.trim().length >= 2
  const dizin = useDizin(yonetmelikAra)
  const yonetmelikler = useMemo(() => yonetmelikAra ? dizin.ara(q).slice(0, 4) : [], [yonetmelikAra, dizin.ara, q])
  const kanunlar = useMemo(() => liste.durum === 'mevcut' ? kanunAra(arama, liste.veri, 8) : [], [arama, liste])
  const sonuclar = cbkSorgusu ? kararnameler : [
    ...kanunlar.slice(0, 8 - yonetmelikler.length - kararnameler.length), ...kararnameler, ...yonetmelikler,
  ]
  const listeAcik = acik && !fikra && sonuclar.length > 0
  useEffect(() => {
    if (listeAcik) seciliSatir.current?.scrollIntoView({ block: 'nearest' })
  }, [listeAcik, secili, q])

  function sec(k?: KanunOzet | Yonetmelik | typeof kararnameler[number]) {
    const hedef = k && 'yol' in k ? k.yol : k && 'kimlik' in k ? '/yonetmelik/' + k.kimlik : aramaHedefi(arama, k ? [k] : [])
    if (!hedef) return
    setAcik(false)
    // Geri tuşuyla aynı aramaya dönülsün. Sorguyu URL'ye veya kalıcı depoya yazma.
    git({ pathname: konum.pathname, search: konum.search }, { replace: true, state: { ...konum.state, arama: q } })
    git(hedef)
  }

  function gonder(e: FormEvent) {
    e.preventDefault()
    setGonderildi(true)
    if (fikra) return
    if (arama.tur === 'kimlik' || sonuclar[secili]) sec(sonuclar[secili])
  }

  function tus(e: KeyboardEvent<HTMLInputElement>) {
    if (e.key === 'ArrowDown' && sonuclar.length) {
      e.preventDefault()
      setAcik(true)
      setSecili((s) => listeAcik ? Math.min(s + 1, sonuclar.length - 1) : 0)
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      setSecili((s) => Math.max(0, s - 1))
    } else if (e.key === 'Escape') {
      setAcik(false)
    }
  }

  let uyari = ''
  if (cbkSorgusu) {
    if (cbk.durum === 'yukleniyor') uyari = 'Kararnameler aranıyor…'
    else if (!kararnameler.length) uyari = 'Eşleşen kararname bulunamadı.'
  } else if (arama.tur === 'bos') {
    if (gonderildi) uyari = 'Kanun adı, numarası veya kısaltması yazın.'
  } else if (arama.tur !== 'kimlik') {
    if (liste.durum === 'hata' || liste.durum === 'yok') uyari = 'Kanun listesi yüklenemedi. Sayfayı yenileyip tekrar deneyin.'
    else if (liste.durum === 'yukleniyor' && gonderildi) uyari = 'Kanun listesi yükleniyor…'
    else if (liste.durum === 'mevcut' && !sonuclar.length) {
      uyari = dizin.y.durum === 'yukleniyor' ? 'Yönetmelikler aranıyor…' : 'Eşleşen kayıt bulunamadı.'
    } else if (fikra) uyari = 'Fıkra düzeyinde arama yapılamıyor.'
  }
  return (
    <form role="search" onSubmit={gonder} className="relative">
      <label
        htmlFor={`${kimlik}-girdi`}
        className={
          buyuk
            ? 'block font-mono text-xs uppercase tracking-[0.09em] text-soluk mb-2'
            : 'block text-sm font-medium text-soluk mb-1.5'
        }
      >
        {buyuk ? 'Kanun, CBK, yönetmelik veya madde ara' : 'Kanun veya madde ara'}
      </label>
      <div
        className={`flex items-stretch rounded-xl border border-cizgi-guclu bg-yuzey shadow-xs focus-within:border-lacivert-acik focus-within:ring-2 focus-within:ring-lacivert-acik/20 transition-all ${
          buyuk ? 'p-1.5 gap-2' : 'p-1 gap-1.5'
        }`}
      >
        <div className="relative flex-1 flex items-center min-w-0">
          <svg
            aria-hidden="true"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="1.9"
            strokeLinecap="round"
            strokeLinejoin="round"
            className={`pointer-events-none shrink-0 text-soluk ${buyuk ? 'ml-3 size-5' : 'ml-2.5 size-4'}`}
          >
            <circle cx="11" cy="11" r="7" />
            <path d="m20 20-3.8-3.8" />
          </svg>
          <input
            id={`${kimlik}-girdi`}
            type="search"
            role="combobox"
            aria-expanded={listeAcik}
            aria-controls={listeAcik ? `${kimlik}-liste` : undefined}
            aria-describedby={`${kimlik}-durum`}
            aria-autocomplete="list"
            aria-activedescendant={listeAcik ? `${kimlik}-s${secili}` : undefined}
            autoComplete="off"
            spellCheck={false}
            value={q}
            onChange={(e) => {
              setQ(e.target.value)
              setAcik(true)
              setSecili(0)
              setGonderildi(false)
            }}
            onFocus={() => setAcik(true)}
            onBlur={() => setAcik(false)}
            onKeyDown={tus}
            placeholder="Ad, numara veya kısaltma (ör. 6098, TBK 344, CBK 1)"
            className={`flex-1 min-w-0 border-0 bg-transparent text-metin placeholder:text-soluk/70 focus:outline-none ${
              buyuk ? 'px-3 py-2.5 text-base sm:text-lg' : 'px-2.5 py-1.5 text-sm'
            }`}
          />
        </div>
        <button
          type="submit"
          className={`shrink-0 bg-lacivert text-zemin rounded-lg font-semibold hover:bg-lacivert-acik transition-colors cursor-pointer ${
            buyuk ? 'px-5 py-2.5 text-sm sm:text-base' : 'px-4 py-1.5 text-sm'
          }`}
        >
          Ara
        </button>
      </div>
      <div id={`${kimlik}-durum`} role="status" className="text-sm text-soluk">
        {uyari ? (
          <p className="mt-2 mb-0">
            {uyari}{' '}
            {fikra && sonuclar[0] && (
              <button type="button" className="underline text-lacivert-acik hover:text-bordo py-2" onClick={() => sec(sonuclar[0])}>
                {ayristirma.oneri} metnini aç
              </button>
            )}
          </p>
        ) : arama.tur === 'kanun' && (
          <p className="mt-2 mb-0 inline-flex items-center gap-1.5 text-xs font-mono bg-lacivert-zemin text-lacivert px-2.5 py-1 rounded-md">
            Anlaşılan: {arama.kisaltma ? `${arama.kisaltma} = ` : ''}
            {arama.kanunNo} sayılı kanun{arama.madde ? `, ${maddeEtiketi(arama.madde)}` : ''}
          </p>
        )}
      </div>
      {listeAcik && (
        <ul
          id={`${kimlik}-liste`}
          role="listbox"
          aria-label="Arama sonuçları"
          className="absolute z-30 left-0 right-0 mt-2 bg-yuzey border border-cizgi-guclu rounded-xl shadow-lg max-h-80 overflow-auto list-none p-1.5 m-0"
        >
          {sonuclar.map((k, i) => (
            <li
              key={'yol' in k ? k.yol : 'kimlik' in k ? k.kimlik : k.id}
              ref={i === secili ? seciliSatir : null}
              id={`${kimlik}-s${i}`}
              role="option"
              aria-selected={i === secili}
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => sec(k)}
              className={`px-3 py-2.5 cursor-pointer rounded-lg transition-colors ${
                i === secili ? 'bg-yuzey-2 shadow-[inset_3px_0_0_var(--lacivert)]' : 'hover:bg-yuzey-2/60'
              }`}
            >
              {'yol' in k ? <>
                <div className="flex items-center gap-2">
                  <span className="font-mono text-[0.68rem] uppercase tracking-wider px-1.5 py-0.5 rounded bg-lacivert-zemin text-lacivert font-semibold">CBK</span>
                  <strong>CBK {k.no} {maddeEtiketi(k.madde)}</strong>
                </div>
                <span className="block text-xs text-soluk mt-0.5">{adBicim(k.ad)}</span>
              </> : 'kimlik' in k ? <>
                <div className="flex items-center gap-2">
                  <span className="font-mono text-[0.68rem] uppercase tracking-wider px-1.5 py-0.5 rounded bg-yuzey-2 text-soluk font-semibold">Yönetmelik</span>
                  <span className="font-medium">{adBicim(k.ad)}</span>
                </div>
                <span className="block text-xs text-soluk mt-0.5">Yönetmelik · {k.kimlik} · {k.kurum}</span>
              </> : <>
                <div className="flex items-baseline gap-1.5 flex-wrap">
                  <span className="font-mono sayi font-semibold text-lacivert">{k.no}</span>
                  <span className="font-medium">{k.ad ? adBicim(k.ad) : <span className="text-soluk">(adı bu veride yok)</span>}</span>
                  {'madde' in arama && arama.madde && <strong className="text-bordo"> · {maddeEtiketi(arama.madde)}</strong>}
                </div>
                <span className="block text-xs text-soluk mt-0.5">
                  {k.tertip ? `${k.tertip}. tertip · ` : ''}
                  {KANUN_DURUMU[k.durum] ?? k.durum}
                  {k.kisaltma.length > 0 && ` · ${k.kisaltma.join(', ')}`}
                </span>
              </>}
            </li>
          ))}
        </ul>
      )}
      {buyuk && (
        <p className="flex flex-wrap items-center gap-2 text-xs text-soluk mt-3 mb-0">
          <span className="font-mono uppercase tracking-wider text-[0.7rem]">Örnekler</span>
          {ORNEKLER.map(({ ad, yol }) => (
            <Link
              key={yol}
              to={yol}
              className="inline-flex min-h-8 items-center px-2.5 py-1 rounded-full border border-cizgi bg-yuzey hover:border-lacivert-acik hover:bg-lacivert-zemin/50 font-mono text-xs text-lacivert no-underline transition-colors"
            >
              {ad}
            </Link>
          ))}
        </p>
      )}
    </form>
  )
}
