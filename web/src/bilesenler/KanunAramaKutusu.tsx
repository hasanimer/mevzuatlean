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
  // Üst şeritteki küçük kutu her sayfada durur; kanun listesi ancak kullanılınca indirilir.
  const [kullanildi, setKullanildi] = useState(buyuk)
  const liste = useVeri<KanunOzet[]>(kullanildi ? 'kanunlar.json' : null)
  const konum = useLocation()
  const [q, setQ] = useState<string>(buyuk ? konum.state?.arama ?? ilkDeger : ilkDeger)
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
  const cbk = useVeri<Cbk[]>((cbkSorgusu || (arama.tur === 'metin' && q.trim().length >= 3)) ? 'cbk/dizin.json' : null)
  const kararnameler = cbk.durum === 'mevcut' && arama.tur === 'metin' ? cbkAra(q, cbk.veri).slice(0, cbkSorgusu ? 8 : 2) : []
  const yonetmelikAra = !cbkSorgusu && arama.tur === 'metin' && q.trim().length >= 2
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
      <label htmlFor={`${kimlik}-girdi`} className={buyuk ? 'block text-sm font-semibold text-metin mb-1.5' : 'sr-only'}>
        Kanun, CBK, yönetmelik veya madde ara
      </label>
      <div className="arama-kutusu flex items-stretch border border-cizgi-guclu bg-zemin">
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
          onFocus={() => {
            setKullanildi(true)
            setAcik(true)
          }}
          onBlur={() => setAcik(false)}
          onKeyDown={tus}
          placeholder={buyuk ? 'Ad, numara veya kısaltma (ör. 6098, TBK 344, CBK 1)' : 'Ara: 6098, TBK 344, CBK 1'}
          className={`flex-1 min-w-0 bg-transparent text-lacivert outline-none ${buyuk ? 'px-4 h-14 text-lg' : 'px-3 h-11 text-[1rem]'}`}
        />
        <button type="submit" className={`dugme dugme-dolu border-0 min-h-0 shrink-0 ${buyuk ? 'px-7 text-base' : 'px-4'}`}>
          Ara
        </button>
      </div>
      <div id={`${kimlik}-durum`} role="status" className="text-sm text-soluk">
        {uyari ? (
          <p className="mt-2 mb-0">
            {uyari}{' '}
            {fikra && sonuclar[0] && (
              <button type="button" className="metin-dugme" onClick={() => sec(sonuclar[0])}>
                {ayristirma.oneri} metnini aç
              </button>
            )}
          </p>
        ) : arama.tur === 'kanun' && (
          <p className="mt-2 mb-0">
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
          className="absolute z-30 left-0 right-0 mt-1 bg-zemin border border-lacivert max-h-[min(26rem,60svh)] overflow-auto overscroll-contain"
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
              className={`px-4 py-2.5 cursor-pointer border-t border-cizgi first:border-t-0 leading-snug ${i === secili ? 'bg-yuzey-2' : 'hover:bg-yuzey-2'}`}
            >
              {'yol' in k ? <>
                <strong>CBK {k.no} {maddeEtiketi(k.madde)}</strong>
                <span className="block text-sm text-soluk">{adBicim(k.ad)}</span>
              </> : 'kimlik' in k ? <>
                <span className="text-lacivert">{adBicim(k.ad)}</span>
                <span className="block text-sm text-soluk">Yönetmelik · {k.kimlik} · {k.kurum}</span>
              </> : <>
                <strong className="sayi">{k.no}</strong>{' '}
                <span className="text-lacivert">{k.ad ? adBicim(k.ad) : <span className="text-soluk">(adı bu veride yok)</span>}</span>
                {'madde' in arama && arama.madde && <strong> · {maddeEtiketi(arama.madde)}</strong>}
                <span className="block text-sm text-soluk">
                  {k.tertip ? `${k.tertip}. tertip · ` : ''}
                  <span className={k.durum === 'mulga' ? 'text-bordo' : undefined}>{KANUN_DURUMU[k.durum] ?? k.durum}</span>
                  {k.kisaltma.length > 0 && ` · ${k.kisaltma.join(', ')}`}
                </span>
              </>}
            </li>
          ))}
        </ul>
      )}
      {buyuk && (
        <p className="flex flex-wrap items-center gap-x-4 text-sm text-soluk mt-2 mb-0">
          Örnekler
          {ORNEKLER.map(({ ad, yol }) => <Link key={yol} to={yol} className="py-1.5">{ad}</Link>)}
        </p>
      )}
    </form>
  )
}
