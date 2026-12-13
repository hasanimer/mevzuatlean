import { Ilgili } from './YonetmelikAgi'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { useEffect, useMemo, useRef, useState, type FormEvent } from 'react'
import { guvenliKimlik, useVeri, useYenilenebilirVeri } from '../lib/veri'
import type { KanunAyrinti, KanunMetni, KanunOzet, KayitOzet, KenarSatiri } from '../lib/tipler'
import { VeriYok, Yukleniyor, Yuklemeli } from '../bilesenler/Durum'
import TeoremBaglantisi from '../bilesenler/TeoremBaglantisi'
import KayitTablosu, { AtifSayimiNotu, KANUN_DURUMU, KANUN_DURUMU_ACIKLAMA, yollamaYazi } from '../bilesenler/KayitTablosu'
import { adBicim, maddeEtiketi, sayiBicim, tarihBicim } from '../lib/bicim'
import { alanAdi, alanRengi } from '../lib/alanlar'
import { atifVurgula } from '../lib/vurgu'
import { maddeAnahtari } from '../lib/arama'
import { AYM_KARAR, etiket } from '../lib/etiketler'

interface KanunTeorem {
  kimlik: string
  ad: string
  tur: string | null
  onerme: string | null
  url: string | null
  dosya: string | null
  satir: number | null
}
interface KanunYollama {
  kimlik: string
  hukum: string | null
  alinti: string | null
  rol: string
}
type KanunDosyasi = KanunAyrinti & { teoremler?: KanunTeorem[]; yollamalar?: KanunYollama[] }

function KenarTablosu({
  satirlar,
  yon,
  kanunlar,
}: {
  satirlar: KenarSatiri[]
  yon: 'giden' | 'gelen'
  kanunlar: Map<string, KanunOzet>
}) {
  const [hepsi, setHepsi] = useState(false)
  if (!satirlar.length) return <VeriYok>Külliyattan çıkarılmış {yon === 'giden' ? 'giden' : 'gelen'} kanunlar arası atıf yok.</VeriYok>
  const gorunen = hepsi ? satirlar : satirlar.slice(0, 12)
  return (
    <>
      <table className="w-full text-sm border-collapse">
        <thead>
          <tr className="border-b border-cizgi-guclu text-left">
            <th scope="col" className="py-1 pr-2">{yon === 'giden' ? 'Atıf yapılan kanun' : 'Atıf yapan kanun'}</th>
            <th scope="col" className="py-1 pr-2 text-right">Atıf</th>
            <th scope="col" className="py-1 text-right">Sorunlu kayıt</th>
          </tr>
        </thead>
        <tbody>
          {gorunen.map(([id, n, p]) => {
            const k = kanunlar.get(id)
            return (
              <tr key={id} className={`border-b border-cizgi ${p > 0 ? 'border-l-2 border-l-bordo' : ''}`}>
                <th scope="row" className="py-1 pr-2 font-normal text-left">
                  <Link to={`/kanun/${id}`}>
                    <span className="sayi">{k?.no ?? id}</span> sayılı{' '}
                    {k?.ad ? adBicim(k.ad).slice(0, 80) : <span className="text-soluk">(adı bu veride yok)</span>}
                  </Link>
                  {k && k.durum !== 'yururlukte' && <span className="text-xs text-soluk"> · {(KANUN_DURUMU[k.durum] ?? k.durum).toLocaleLowerCase('tr')}</span>}
                </th>
                <td className="py-1 pr-2 text-right sayi">{sayiBicim(n)}</td>
                <td className={`py-1 text-right sayi ${p > 0 ? 'text-bordo font-semibold' : 'text-soluk'}`}>{sayiBicim(p)}</td>
              </tr>
            )
          })}
        </tbody>
      </table>
      {satirlar.length > 12 && (
        <button type="button" className="mt-2 text-sm underline text-lacivert-acik" onClick={() => setHepsi((h) => !h)} aria-expanded={hepsi}>
          {hepsi ? 'Daha az göster' : `Bütün ${sayiBicim(satirlar.length)} kanunu göster`}
        </button>
      )}
    </>
  )
}

/** Madde anahtarlarını karşılaştırmak için tek biçim: "Ek 12" = "EK 12", "55 / a" = "55/A". */
function maddeKarsilastir(m: string): string {
  return m.replace(/\s*\/\s*/g, '/').replace(/\s+/g, ' ').trim().toLocaleUpperCase('tr')
}

function kayitHedefi(r: KayitOzet): string {
  const madde = r.hedef.maddeler.length ? r.hedef.maddeler.map((x) => maddeEtiketi(x)).join(', ') : null
  const kanun = r.hedef.no && r.hedef.no === r.kaynak.no ? 'aynı Kanunun' : r.hedef.no ? `${r.hedef.no} sayılı Kanunun` : 'numarası bilinmeyen bir kanunun'
  return `${kanun}${madde ? ` ${madde}` : ''}`
}

/** Paragrafta, verilen kayıtların atıf ifadelerini vurgular (birden çok kaydın vurgusu birleştirilir). */
function vurguluParagraf(p: string, kayitlar: KayitOzet[], kanunNo: string): React.ReactNode {
  if (!kayitlar.length) return p
  const isaret = new Array<boolean>(p.length).fill(false)
  for (const r of kayitlar) {
    let i = 0
    for (const parca of atifVurgula(p, r.hedef.no && r.hedef.no !== kanunNo ? r.hedef.no : null, r.hedef.maddeler)) {
      if (parca.vurgu) isaret.fill(true, i, i + parca.metin.length)
      i += parca.metin.length
    }
  }
  if (!isaret.some(Boolean)) return p
  const out: React.ReactNode[] = []
  let bas = 0
  for (let i = 1; i <= p.length; i++) {
    if (i === p.length || isaret[i] !== isaret[bas]) {
      const metin = p.slice(bas, i)
      out.push(isaret[bas] ? <mark key={bas} className="atif-vurgu">{metin}</mark> : metin)
      bas = i
    }
  }
  return out
}

function KayitSatiri({ r, yon }: { r: KayitOzet; yon: 'kendi' | 'gelen' }) {
  return (
    <li className="py-1">
      <Link to={`/bulgu/${r.kimlik}`} className="font-mono">
        {r.kimlik}
      </Link>
      {': '}
      {yon === 'kendi' ? (
        <>
          bu madde, <strong>{kayitHedefi(r)}</strong> hükmüne atıf yapıyor.
        </>
      ) : (
        <>
          <strong>
            {r.kaynak.no ? `${r.kaynak.no} sayılı Kanun` : adBicim(r.kaynak.ad) || 'Başka bir düzenleme'}
            {r.kaynak.madde ? ` ${maddeEtiketi(r.kaynak.madde)}` : ''}
          </strong>{' '}
          bu maddeye atıf yapıyor.
        </>
      )}{' '}
      <span className="block text-soluk">
        Sorun: {r.tur_ad} · Yollama hükmü: {yollamaYazi(r.yollama_var)} · İnsan incelemesi: {r.insan}
      </span>
    </li>
  )
}

/** Seçili maddenin kendi sorunlu atıfları ve bu maddeye yapılan sorunlu atıflar (madde metninin hemen altında). */
function MaddeAtiflari({
  madde,
  kendi,
  gelen,
}: {
  madde: string
  kendi: KayitOzet[]
  gelen: KayitOzet[]
}) {
  const bos = !kendi.length && !gelen.length
  return (
    <section
      aria-labelledby="madde-atif-baslik"
      className={`mt-4 border-l-4 pl-3 py-2 text-sm ${bos ? 'border-cizgi-guclu' : 'border-bordo bg-uyari-zemin'}`}
    >
      <h4 id="madde-atif-baslik" className="m-0 mb-1 font-sans text-sm font-semibold">
        {bos ? `${maddeEtiketi(madde)} için sorunlu atıf kaydı yok` : `${maddeEtiketi(madde)} ile ilgili sorunlu atıflar`}
      </h4>
      {bos ? (
        <p className="m-0 text-soluk">
          Bu çalışmanın taramasında bu maddeye ait ya da bu maddeye yapılmış sorunlu atıf kaydı bulunmadı. Bu, maddede
          sorun olmadığı anlamına gelmez: tarama, kanun adıyla ya da numarasız yapılan atıfların çoğunu yakalayamaz.
        </p>
      ) : (
        <>
          {kendi.length > 0 && (
            <>
              <p className="m-0 mt-1 font-semibold">Bu maddenin metnindeki atıflar ({sayiBicim(kendi.length)})</p>
              <ul className="list-none p-0 m-0">
                {kendi.map((r) => (
                  <KayitSatiri key={r.kimlik} r={r} yon="kendi" />
                ))}
              </ul>
            </>
          )}
          {gelen.length > 0 && (
            <>
              <p className="m-0 mt-1 font-semibold">Başka hükümlerin bu maddeye yaptığı atıflar ({sayiBicim(gelen.length)})</p>
              <ul className="list-none p-0 m-0">
                {gelen.map((r) => (
                  <KayitSatiri key={r.kimlik} r={r} yon="gelen" />
                ))}
              </ul>
            </>
          )}
          <p className="m-0 mt-1 text-xs text-soluk">
            Kayıtlar otomatik tarama ve yapay zekâ (dil modeli) okumasıyla üretilmiştir; bir hukukçu tarafından incelenmemiştir.
            {kendi.length > 0 && ' Madde metnindeki vurgu, atıf ifadesinin kodla bulunduğu yeri gösterir.'}
          </p>
        </>
      )}
    </section>
  )
}

function MaddeGoruntuleyici({
  kanun,
  madde,
  kaynakKayit,
  hedefKayit,
  kayitDurumu,
}: {
  kanun: KanunDosyasi
  madde: string | null
  kaynakKayit: KayitOzet[]
  hedefKayit: KayitOzet[]
  kayitDurumu: 'yukleniyor' | 'hata' | 'mevcut'
}) {
  const metin = useVeri<KanunMetni>(kanun.metin ? `metin/${kanun.id}.json` : null)
  const git = useNavigate()
  const [girdi, setGirdi] = useState('')
  const [uyari, setUyari] = useState<{ metin: string; onerilen?: string } | null>(null)
  const onerilen = uyari?.onerilen
  const baslik = useRef<HTMLHeadingElement>(null)
  function maddeyeOdaklan() {
    baslik.current?.focus({ preventScroll: true })
    baslik.current?.scrollIntoView({ block: 'start' })
  }
  useEffect(() => {
    setGirdi('')
    setUyari(null)
    if (madde && metin.durum === 'mevcut') maddeyeOdaklan()
  }, [madde, metin.durum])

  if (!kanun.metin) {
    return (
      <VeriYok>
        Bu kanunun madde metni web paketine alınmadı (metin yalnız kayıtlarda geçen ve kısaltma sözlüğündeki kanunlar için
        üretilir).{kanun.url && ' Resmî metin için mevzuat.gov.tr bağlantısını kullanın.'}
        {kanun.id === '1111' && <> <a href="https://www.lexpera.com.tr/mevzuat/kanunlar/askerlik-kanunu-1111">LEXPERA’da mülga Askerlik Kanunu’nu inceleyin.</a></>}
      </VeriYok>
    )
  }
  if (metin.durum === 'yukleniyor') return <Yukleniyor ne="Madde metni" />
  if (metin.durum !== 'mevcut') return <VeriYok>Madde metni dosyası bulunamadı.</VeriYok>
  const maddeler = metin.veri.maddeler
  const i = madde ? maddeler.findIndex((m) => m.m === madde) : -1
  const secili = i >= 0 ? maddeler[i] : null
  // Ayrıştırıcı, maddenin sonuna sonraki kısım/bölüm başlığını (ör. "BÖLÜM: 4", "Memurluğun Sona Ermesi") ekleyebilir.
  const baslikYeri = secili ? secili.p.findIndex((p, j) => j >= secili.p.length - 2 && /^(KISIM|BÖLÜM|KİTAP|AYIRIM)\s*:/.test(p)) : -1
  const govde = secili ? (baslikYeri > 0 ? secili.p.slice(0, baslikYeri) : secili.p) : []
  const sonrakiBaslik = secili && baslikYeri > 0 ? secili.p.slice(baslikYeri) : []
  const seciliAnahtar = secili ? maddeKarsilastir(secili.m) : null
  const kendi = seciliAnahtar ? kaynakKayit.filter((r) => r.kaynak.madde && maddeKarsilastir(r.kaynak.madde) === seciliAnahtar) : []
  const gelen = seciliAnahtar ? hedefKayit.filter((r) => r.hedef.maddeler.some((x) => maddeKarsilastir(x) === seciliAnahtar)) : []

  function maddeyeGit(anahtar: string) {
    setUyari(null)
    setGirdi('')
    if (madde === anahtar) maddeyeOdaklan()
    else git(`/kanun/${kanun.id}/m/${encodeURIComponent(anahtar)}`)
  }

  function gonder(e: FormEvent) {
    e.preventDefault()
    const m = /^\s*(?:m\.?\s*|madde\s+)?((?:ek|geçici|gecici)\s+)?(\d{1,4}(?:\s*\/\s*[a-zçğıöşü])?)(\s*\/\s*\d+)?\s*$/i.exec(girdi)
    if (!m) {
      setUyari({ metin: 'Madde numarasını 210, 14/A, ek 3 veya geçici 2 biçiminde girin.' })
      return
    }
    const anahtar = maddeAnahtari(m[1], m[2])
    if (m[3]) {
      setUyari({ metin: 'Fıkra seçimi desteklenmiyor. Maddenin tamamını açabilirsiniz.', onerilen: anahtar })
      return
    }
    maddeyeGit(anahtar)
  }

  return (
    <div className="space-y-3">
      <form onSubmit={gonder} className="flex flex-wrap items-end gap-2">
        <div>
          <label htmlFor="madde-girdi" className="block text-sm text-soluk">
            Maddeye git
          </label>
          <input
            id="madde-girdi"
            value={girdi}
            onChange={(e) => {
              setGirdi(e.target.value)
              setUyari(null)
            }}
            aria-invalid={Boolean(uyari)}
            aria-describedby={uyari ? 'madde-uyari' : undefined}
            placeholder="ör. 210, ek 3, geçici 2"
            className="border border-cizgi-guclu bg-yuzey px-2 py-1 rounded-sm w-48"
          />
        </div>
        <button type="submit" className="px-3 py-1 border border-cizgi-guclu rounded-sm bg-yuzey-2">
          Göster
        </button>
        {uyari && (
          <div id="madde-uyari" role="alert" className="w-full text-sm text-bordo">
            {uyari.metin}{' '}
            {onerilen && (
              <button type="button" className="py-2 underline text-lacivert-acik" onClick={() => maddeyeGit(onerilen)}>
                {maddeEtiketi(onerilen)} metnini aç
              </button>
            )}
          </div>
        )}
        <span className="text-xs text-soluk">
          {metin.veri.kismi
            ? `Web paketinde ${sayiBicim(maddeler.length)} madde var (${sayiBicim(metin.veri.toplam_madde) ?? '?'} başlıktan yalnız kayıtlarda geçenler).`
            : `${sayiBicim(maddeler.length)} madde başlığı ayrıştırıldı.`}
        </span>
      </form>
      {metin.veri.kismi && (
        <p className="text-sm border-l-2 border-cizgi-guclu pl-3 m-0">
          Bu kanunun web paketinde yalnız sorunlu atıf kayıtlarında geçen maddeleri var. Tam metin için
          {kanun.url ? (
            <>
              {' '}
              <a href={kanun.url} rel="noopener noreferrer" target="_blank">
                mevzuat.gov.tr
              </a>
            </>
          ) : (
            ' resmî kaynağa'
          )}{' '}
          bakın.
        </p>
      )}
      {madde && !secili && (
        <p role="alert" className="text-bordo">
          {metin.veri.kismi
            ? `${maddeEtiketi(madde)} bu kanunun web paketindeki maddeler arasında yok (paket yalnız kayıtlarda geçen maddeleri içerir). Tam metin için resmî kaynağa bakın.`
            : `${maddeEtiketi(madde)} bu kanunun ayrıştırılmış metninde bulunamadı. Madde mülga olup metinden çıkarılmış ya da ayrıştırıcı başlığı tanımamış olabilir (mükerrer ve aralıklı başlıklar ayrıştırılmaz).`}
        </p>
      )}
      {secili && (
        <article id={`madde-${secili.m}`} className="madde-hedef p-4" aria-labelledby="secili-madde-baslik">
          <h3 ref={baslik} tabIndex={-1} id="secili-madde-baslik" className="mt-0 mb-1 text-lg scroll-mt-8">
            {maddeEtiketi(secili.m)}
            {secili.b && <span className="font-normal text-soluk"> · {secili.b}</span>}
            {secili.mulga && <span className="ml-2 text-xs font-sans uppercase tracking-wide text-bordo border border-bordo px-1">mülga</span>}
          </h3>
          <div className="hukum-metni font-serif text-[1.05rem] leading-relaxed">
            {govde.length ? govde.map((p, j) => <p key={j}>{vurguluParagraf(p, kendi, kanun.no)}</p>) : <p className="text-soluk">Metin boş.</p>}
          </div>
          {sonrakiBaslik.length > 0 && (
            <div className="text-sm text-soluk border-t border-dashed border-cizgi-guclu mt-2 pt-1">
              <span className="text-xs">Sonraki bölümün başlığı (madde metnine dâhil değildir; ayrıştırıcı maddeye eklemiştir):</span>{' '}
              {sonrakiBaslik.join(' · ')}
            </div>
          )}
          {kayitDurumu === 'mevcut' ? (
            <MaddeAtiflari madde={secili.m} kendi={kendi} gelen={gelen} />
          ) : (
            <p className="mt-4 mb-0 text-sm text-soluk">
              {kayitDurumu === 'yukleniyor' ? 'Maddeye ait atıflar yükleniyor…' : 'Bu maddenin atıfları kontrol edilemedi.'}
            </p>
          )}
          <nav aria-label="Madde gezinmesi" className="flex justify-between text-sm mt-3">
            {i > 0 ? <Link to={`/kanun/${kanun.id}/m/${encodeURIComponent(maddeler[i - 1].m)}`}>← {maddeEtiketi(maddeler[i - 1].m)}</Link> : <span />}
            {i < maddeler.length - 1 ? <Link to={`/kanun/${kanun.id}/m/${encodeURIComponent(maddeler[i + 1].m)}`}>{maddeEtiketi(maddeler[i + 1].m)} →</Link> : <span />}
          </nav>
        </article>
      )}
      <details>
        <summary className="cursor-pointer text-sm">{metin.veri.kismi ? 'Paketteki maddeler' : 'Bütün maddeler'} (mülga olanlar işaretli)</summary>
        <ul className="flex flex-wrap gap-x-3 gap-y-1 list-none p-0 mt-2 text-sm">
          {maddeler.map((m) => (
            <li key={m.m}>
              <Link to={`/kanun/${kanun.id}/m/${encodeURIComponent(m.m)}`} className={m.mulga ? 'text-bordo line-through' : ''}>
                {m.m}
              </Link>
            </li>
          ))}
        </ul>
      </details>
    </div>
  )
}

function Bolum({ id, baslik, children }: { id: string; baslik: string; children: React.ReactNode }) {
  return (
    <section aria-labelledby={id} className="border-t border-cizgi pt-4">
      <h2 id={id} className="text-xl mt-0">
        {baslik}
      </h2>
      {children}
    </section>
  )
}

export default function KanunSayfasi() {
  const { id: hamId, madde: hamMadde } = useParams()
  const id = guvenliKimlik(hamId)
  const madde = hamMadde ? decodeURIComponent(hamMadde) : null
  const kanun = useVeri<KanunDosyasi>(id ? `kanun/${id}.json` : null)
  const liste = useVeri<KanunOzet[]>('kanunlar.json')
  const [kayitlar, yenidenDene] = useYenilenebilirVeri<KayitOzet[]>('kayitlar.json')
  const kanunMap = useMemo(() => new Map((liste.durum === 'mevcut' ? liste.veri : []).map((k) => [k.id, k])), [liste])
  const ayniNo = useMemo(
    () => (liste.durum === 'mevcut' && kanun.durum === 'mevcut' ? liste.veri.filter((k) => k.no === kanun.veri.no && k.id !== kanun.veri.id) : []),
    [liste, kanun],
  )
  // Sekme başlığı: "657 sayılı Kanun m. 93 · MevzuatLean"; madde yoksa kanunun adıyla.
  useEffect(() => {
    if (kanun.durum !== 'mevcut') return
    const k = kanun.veri
    document.title = madde
      ? `${k.no} sayılı Kanun ${maddeEtiketi(madde).replace(/^(Ek|Geçici) /, (x) => x.toLocaleLowerCase('tr'))} · MevzuatLean`
      : `${k.no} sayılı ${k.ad ? adBicim(k.ad) : 'düzenleme'} · MevzuatLean`
  }, [kanun, madde])

  return (
    <Yuklemeli
      y={kanun}
      ne="Kanun"
      yok={
        <div>
          <h1 className="text-2xl">Kanun bulunamadı</h1>
          <p>
            “{hamId}” kimliğiyle külliyatta bir kayıt yok. <Link to="/kanun">Kanun kontrolüne dönün</Link> ve numara ya da adla arayın.
          </p>
        </div>
      }
    >
      {(k) => {
        const listeHazir = kayitlar.durum === 'mevcut' && Array.isArray(kayitlar.veri)
        const kmap = new Map(
          (listeHazir ? kayitlar.veri : [])
            .filter((x) => x?.kaynak && Array.isArray(x.hedef?.maddeler))
            .map((x) => [x.kimlik, x]),
        )
        const kaynakKayit = k.kayitlar_kaynak.map((x) => kmap.get(x)).filter((x): x is KayitOzet => Boolean(x))
        const hedefKayit = k.kayitlar_hedef.map((x) => kmap.get(x)).filter((x): x is KayitOzet => Boolean(x))
        const eksik = kaynakKayit.length !== k.kayitlar_kaynak.length || hedefKayit.length !== k.kayitlar_hedef.length
        const kayitDurumu = kayitlar.durum === 'yukleniyor' ? 'yukleniyor' : !listeHazir || eksik ? 'hata' : 'mevcut'
        // Kanunun kendi maddelerine yaptığı atıflar iki listede de yer alır; ikinci tabloda tekrar edilmez.
        const disaridanKayit = hedefKayit.filter((x) => x.kaynak.id !== k.id)
        const kanunIci = hedefKayit.length - disaridanKayit.length
        const mAnahtar = madde ? maddeKarsilastir(madde) : null
        const vurguKaynak = mAnahtar ? kaynakKayit.filter((r) => r.kaynak.madde && maddeKarsilastir(r.kaynak.madde) === mAnahtar).map((r) => r.kimlik) : []
        const vurguHedef = mAnahtar ? disaridanKayit.filter((r) => r.hedef.maddeler.some((x) => maddeKarsilastir(x) === mAnahtar)).map((r) => r.kimlik) : []
        return (
          <article className="space-y-6">
            <header>
              <p className="text-sm text-soluk m-0">
                <Link to="/kanun">Kanun kontrolü</Link> / {k.no}
                {madde && <> / {maddeEtiketi(madde)}</>}
              </p>
              <h1 className="text-3xl mt-1 mb-2">
                <span className="sayi">{k.no}</span> sayılı {k.ad ? adBicim(k.ad) : 'düzenleme (adı bilinmiyor)'}
              </h1>
              <dl className="grid grid-cols-1 sm:grid-cols-[auto_1fr] gap-x-4 gap-y-1 text-sm m-0">
                <dt className="text-soluk">Durum</dt>
                <dd className="m-0">
                  {KANUN_DURUMU[k.durum] ?? k.durum}
                  {KANUN_DURUMU_ACIKLAMA[k.durum] && <span className="text-soluk"> · {KANUN_DURUMU_ACIKLAMA[k.durum]}</span>}
                  {k.durum_kaynagi && <span className="text-soluk"> (dayanak: {k.durum_kaynagi})</span>}
                </dd>
                <dt className="text-soluk">Tertip</dt>
                <dd className="m-0">{k.tertip ?? 'bilinmiyor'}</dd>
                <dt className="text-soluk">Kabul tarihi</dt>
                <dd className="m-0 sayi">{tarihBicim(k.kunye.kabul_tarihi) ?? 'veri yok'}</dd>
                <dt className="text-soluk">Resmî Gazete</dt>
                <dd className="m-0 sayi">
                  {k.kunye.rg_tarihi ? `${tarihBicim(k.kunye.rg_tarihi)}${k.kunye.rg_bitis ? " – " + tarihBicim(k.kunye.rg_bitis) : ""}, sayı ${k.kunye.rg_sayi}` : 'veri yok'}
                </dd>
                {k.kunye.dustur && <><dt className="text-soluk">Düstur</dt><dd className="m-0">{k.kunye.dustur}</dd></>}
                <dt className="text-soluk">Hukuk alanı</dt>
                <dd className="m-0">
                  <span aria-hidden="true" className="inline-block w-2.5 h-2.5 mr-1.5" style={{ background: alanRengi(k.alan) }} />
                  {alanAdi(k.alan)} <span className="text-soluk">(otomatik)</span>
                </dd>
                <dt className="text-soluk">Madde</dt>
                <dd className="m-0 sayi">
                  {k.madde_sayisi !== null ? `${sayiBicim(k.madde_sayisi)} başlık, ${sayiBicim(k.mulga_madde_sayisi) ?? '?'} mülga` : 'veri yok'}
                </dd>
                <dt className="text-soluk">Resmî metin</dt>
                <dd className="m-0">
                  {k.url ? (
                    <a href={k.url} rel="noopener noreferrer" target="_blank">
                      mevzuat.gov.tr’de açın
                    </a>
                  ) : (
                    'bağlantı yok (külliyat dışı ya da mülga)'
                  )}
                </dd>
              </dl>
              {ayniNo.length > 0 && (
                <p className="mt-3 text-sm border-l-2 border-bordo pl-3">
                  Aynı numaralı başka düzenleme var:{' '}
                  {ayniNo.map((x, i) => (
                    <span key={x.id}>
                      <Link to={`/kanun/${x.id}`}>
                        {x.no} ({x.tertip ? `${x.tertip}. tertip` : 'tertip bilinmiyor'}) {adBicim(x.ad).slice(0, 60)}
                      </Link>
                      {i < ayniNo.length - 1 ? '; ' : ''}
                    </span>
                  ))}
                  . Sayıyla yapılan atıflar proje tarafından yeni seriye çözülür.
                </p>
              )}
            </header>

            <Bolum id="b-madde" baslik="Madde metni">
              <MaddeGoruntuleyici
                kanun={k}
                madde={madde}
                kaynakKayit={kaynakKayit}
                hedefKayit={hedefKayit}
                kayitDurumu={kayitDurumu}
              />
            </Bolum>

            <Bolum id="b-sorunlu" baslik="Sorunlu atıflar">
              {kayitDurumu === 'yukleniyor' ? (
                <Yukleniyor ne="Atıf kayıtları" />
              ) : kayitDurumu === 'hata' ? (
                <div role="alert" className="border-l-4 border-bordo bg-uyari-zemin mt-2 px-3 py-2 text-sm">
                  <strong>Atıf kayıtları yüklenemedi.</strong> Sorunlu atıf olup olmadığı şu anda gösterilemiyor.{' '}
                  <button type="button" className="underline font-semibold text-lacivert-acik py-2" onClick={yenidenDene}>
                    Yeniden dene
                  </button>
                </div>
              ) : (
                <div className="space-y-5">
                  <KayitTablosu
                    kayitlar={kaynakKayit}
                    baslik="Bu kanunun metnindeki sorunlu atıflar"
                    bos="Bu kanunun metninde sorunlu atıf kaydı yok."
                    vurgulu={vurguKaynak}
                    vurguEtiketi={madde ? `${maddeEtiketi(madde)} metninde` : undefined}
                  />
                  <div>
                    <KayitTablosu
                      kayitlar={disaridanKayit}
                      baslik="Başka kanunların bu kanuna yaptığı sorunlu atıflar"
                      bos={kanunIci ? 'Başka kanunlardan bu kanuna yapılmış sorunlu atıf kaydı yok.' : 'Bu kanuna yapılmış sorunlu atıf kaydı yok.'}
                      vurgulu={vurguHedef}
                      vurguEtiketi={madde ? `${maddeEtiketi(madde)} hükmüne` : undefined}
                    />
                    {kanunIci > 0 && (
                      <p className="text-xs text-soluk mt-1 mb-0">
                        Kanunun kendi maddelerine yaptığı {sayiBicim(kanunIci)} sorunlu atıf yalnız üstteki tabloda gösterilir.
                      </p>
                    )}
                  </div>
                </div>
              )}
            </Bolum>

            <div className="grid gap-6 md:grid-cols-2">
              <Bolum id="b-giden" baslik="Kanunun yaptığı atıflar">
                <KenarTablosu satirlar={k.giden_kenarlar} yon="giden" kanunlar={kanunMap} />
                <p className="text-xs text-soluk">
                  Kanunun kendi maddelerine yaptığı atıf: {sayiBicim(k.ic_atif)} (tabloya girmez).
                </p>
                <AtifSayimiNotu />
              </Bolum>
              <Bolum id="b-gelen" baslik="Kanuna yapılan atıflar">
                <KenarTablosu satirlar={k.gelen_kenarlar} yon="gelen" kanunlar={kanunMap} />
                <AtifSayimiNotu />
              </Bolum>
            </div>

            <Ilgili key={k.no} no={k.no} />
            <Bolum id="b-mulga" baslik="Mülga hükümler">
              {k.mulga_maddeler === null ? (
                <VeriYok>Bu düzenlemenin metni külliyatta ayrıştırılmadı.</VeriYok>
              ) : k.mulga_maddeler.length === 0 ? (
                <VeriYok>Ayrıştırılmış metinde bütünüyle mülga madde bulunmadı.</VeriYok>
              ) : (
                <>
                  <ul className="flex flex-wrap gap-x-3 gap-y-1 list-none p-0 text-sm">
                    {k.mulga_maddeler.map((m) => (
                      <li key={m}>
                        <Link to={`/kanun/${k.id}/m/${encodeURIComponent(m)}`}>{maddeEtiketi(m)}</Link>
                      </li>
                    ))}
                  </ul>
                  <p className="text-xs text-soluk">
                    Mülgalık, madde metnindeki “(Mülga …)” notlarından otomatik olarak çıkarılır; yalnız bütünüyle mülga maddeler
                    listelenir, mülga fıkra ve bentler gösterilmez.
                  </p>
                  <details className="text-xs text-soluk">
                    <summary className="cursor-pointer">Teknik ayrıntı</summary>
                    <p className="m-0 mt-1">
                      Mülga işareti, ayrıştırıcının <code>scan.isrep</code> işlevinin madde notlarından yaptığı çıkarımdır.
                    </p>
                  </details>
                </>
              )}
            </Bolum>

            <Bolum id="b-yollama" baslik="Yollama hükümleri">
              {k.yollamalar && k.yollamalar.length ? (
                <ul className="text-sm pl-5 space-y-2">
                  {k.yollamalar.map((y, i) => (
                    <li key={i}>
                      <Link to={`/bulgu/${y.kimlik}`} className="font-mono">
                        {y.kimlik}
                      </Link>{' '}
                      ({y.rol === 'kaynak' ? 'bu kanunun atfı' : 'bu kanuna atıf'}): <strong>{y.hukum ?? 'hüküm belirtilmemiş'}</strong>
                      {y.alinti && <span className="block text-soluk">“{y.alinti.slice(0, 300)}{y.alinti.length > 300 ? '…' : ''}”</span>}
                    </li>
                  ))}
                </ul>
              ) : (
                <VeriYok>Bu kanunla ilgili kayıtlarda yollama hükmü kaydı yok.</VeriYok>
              )}
            </Bolum>

            <Bolum id="b-ek" baslik="Ek okuma turundaki kayıtlar">
              {k.ek_okuma && k.ek_okuma.length ? (
                <>
                  <ul className="flex flex-wrap gap-x-4 gap-y-1 list-none p-0 text-sm m-0">
                    {k.ek_okuma.map((e) => (
                      <li key={`${e.id}-${e.rol}`}>
                        <span className="font-mono">{e.id}</span> ({e.rol === 'kaynak' ? 'bu kanunun atfı' : 'bu kanuna atıf'})
                      </li>
                    ))}
                  </ul>
                  <p className="text-xs text-soluk">
                    Yapay zekâ okuması, ek tur; alıntıları kodla denetlendi, insan incelemesi değildir ve ana bulgu sayılarına eklenmez.{' '}
                    <Link to="/ek">Ek katmanlar</Link>
                  </p>
                </>
              ) : (
                <VeriYok>Ek okuma turunda bu kanunla ilgili kabul edilmiş kayıt yok ya da ek okuma kabulü henüz üretilmedi.</VeriYok>
              )}
            </Bolum>

            <Bolum id="b-degisiklik" baslik="Değişiklik geçmişi">
              <VeriYok>Veri yok: değişiklik geçmişi bu veri sürümünde üretilmiyor. Madde notlarındaki (Değişik/Ek/Mülga) şerhler madde metninde görünür.</VeriYok>
            </Bolum>

            <Bolum id="b-aym" baslik="Anayasa Mahkemesi kararları">
              {k.aym.length ? (
                <ul className="text-sm pl-5">
                  {k.aym.map((a, i) => (
                    <li key={i}>
                      <Link to={`/bulgu/${a.kimlik}`} className="font-mono">
                        {a.kimlik}
                      </Link>
                      : {a.hedef} · okuma sonucu: <strong>{etiket(AYM_KARAR, a.karar)}</strong>
                      {a.aciklama && <span className="block text-soluk">{a.aciklama}</span>}
                    </li>
                  ))}
                </ul>
              ) : (
                <VeriYok>Veri yok: bu kanuna ilişkin AYM iptal okuması kaydı yok. Karar metinleri okunmadı; yalnız dipnot sinyali denetlendi.</VeriYok>
              )}
            </Bolum>

            <Bolum id="b-lean" baslik="İlgili Lean teoremleri">
              {k.teoremler && k.teoremler.length ? (
                <ul className="text-sm pl-5 space-y-1">
                  {k.teoremler.slice(0, 60).map((t, i) => (
                    <li key={i}>
                      <Link to={`/bulgu/${t.kimlik}`} className="font-mono">
                        {t.kimlik}
                      </Link>{' '}
                      <TeoremBaglantisi url={t.url}>{t.ad}</TeoremBaglantisi>
                    </li>
                  ))}
                  {k.teoremler.length > 60 && <li className="text-soluk">ve {sayiBicim(k.teoremler.length - 60)} teorem daha (kayıt sayfalarında).</li>}
                </ul>
              ) : (
                <VeriYok>Bu kanunla ilgili kayıtlara bağlı Lean teoremi yok.</VeriYok>
              )}
            </Bolum>
          </article>
        )
      }}
    </Yuklemeli>
  )
}
