import { useDeferredValue, useEffect, useMemo, useRef, useState, type FormEvent, type ReactNode, type RefObject } from 'react'
import { Link, useLocation, useNavigate, useNavigationType, useParams } from 'react-router-dom'
import { VeriYok, Yukleniyor, Yuklemeli } from '../bilesenler/Durum'
import MaddeListesi, { OkumaCubugu } from '../bilesenler/MaddeListesi'
import TeoremBaglantisi from '../bilesenler/TeoremBaglantisi'
import { katla } from '../lib/arama'
import { adBicim, ISLENEMEYEN, maddeEtiketi, maddeEtiketiCumle, maddeSayisi, sayiBicim, tarihBicim } from '../lib/bicim'
import { cbkAra, cbkBaslikAra, cbkYolu, hedefEtiketi, hedefYolu, maddeGirdisiCoz, type Cbk, type CbkHedef } from '../lib/cbk'
import { baslikTemiz, dipnotIsaretle, maddeAyir, paragrafTuru, type MaddeParcalari, type Mulga, type ParagrafTuru } from '../lib/cbkMetin'
import { useVeri } from '../lib/veri'
import AyniNumaralilar, { MaddeNotu } from '../bilesenler/MaddeEkleri'
import { useDizin } from '../lib/yonetmelik'

interface Teorem extends CbkHedef {
  madde: string
  alinti: string
  teorem: string
  durum: string
  satir?: number
  url?: string | null
}

interface Madde {
  m: string
  b: string | null
  p: string[]
  /** Veri tarafında henüz üretilmiyor; varsa düzenli ifade sonucunun önüne geçer. */
  mulga?: Mulga
  ortak?: string
  /** Aynı numarayı taşıyan sonraki maddeler (her bölümün kendi geçici maddesi vardır). */
  ayni?: { sonra: string | null; yer: string; b: string | null; p: string[] }[]
}

interface IlgiliKayit {
  atif: number
  dayanak: (string | null)[]
  /** Yeni veri paketinde yönetmeliğin adı; eski pakette yoktur (yönetmelik dizininden okunur). */
  ad?: string | null
}

interface Metin {
  teoremler?: Teorem[]
  maddeler: Madde[]
  ilgili: Record<string, IlgiliKayit>
  disarida_sayi?: number
  veri_gunu?: string | number
}

type IlgiliSatir = [string, IlgiliKayit]

const UZUN_DIZIN = 60
const DIS = <span className="sr-only"> (yeni sekmede açılır)</span>

/** Parçaları ' · ' ile birleştirir; boş parçalar yazılmaz. */
function birlestir(parcalar: (string | null | false | undefined)[]) {
  return parcalar.filter(Boolean).join(' · ')
}

/** Bölüm başlığı satırlarını dipnot işaretlerinden ([45]) arındırıp ' · ' ile birleştirir. */
function bolumBasligi(satirlar: string[]) {
  return satirlar.map(x => baslikTemiz(x) ?? x).join(' · ')
}

/** '20261212' ya da '2026-12-12' -> '12.12.2026'. */
function veriGunuBicim(g: string | number | undefined): string | null {
  if (g === undefined || g === null || g === '') return null
  const s = String(g)
  const m = /^(\d{4})(\d{2})(\d{2})$/.exec(s)
  return m ? `${m[3]}.${m[2]}.${m[1]}` : tarihBicim(s)
}

function durumEtiketi(d: string) {
  if (d === 'yururlukte') return 'dizinde yürürlükte'
  if (d === 'mulga') return 'dizinde mülga'
  return 'dizinde ' + d
}

/** Dipnot işaretlerini ([12]) üst simge yapar; düz metin parçaları metin düğümü olarak kalır. */
function dipnotlu(metin: string, anahtar: string): ReactNode[] {
  return dipnotIsaretle(metin).map((x, i) =>
    x.dipnot ? <sup key={anahtar + i} className="text-soluk text-xs">{x.metin}</sup> : x.metin)
}

function odakla(id: string) {
  const o = document.getElementById(id)
  o?.scrollIntoView({ block: 'center' })
  o?.focus()
}

function KonumIzi({ no, madde }: { no: string; madde?: string }) {
  const ayrac = <span aria-hidden="true"> › </span>
  return <nav aria-label="Konum" className="text-sm text-soluk">
    <Link to="/cbk">Cumhurbaşkanlığı kararnameleri</Link>{ayrac}
    {madde ? <><Link to={cbkYolu(no)}>CBK {no}</Link>{ayrac}{maddeEtiketi(madde)}</> : <>CBK {no}</>}
  </nav>
}

function RgSatiri({ belge }: { belge: Cbk }) {
  return <p className="text-sm text-soluk mt-1 mb-0">
    Resmî Gazete {tarihBicim(belge.tarih) || '—'} / {belge.sayi || '—'}
    {belge.url && <> · <a href={belge.url} target="_blank" rel="noopener noreferrer">
      mevzuat.gov.tr'de resmî metni aç<span aria-hidden="true"> ↗</span>{DIS}</a></>}
  </p>
}

function bulunamadiMetni(anahtar: string) {
  return `${maddeEtiketi(anahtar)} bu kararnamenin ayrıştırılmış metninde bulunamadı. Mülga olup metinden çıkarılmış ya da ayrıştırıcı başlığı tanımamış olabilir.`
}

/** KanunSayfasi'ndaki madde numarası formunun CBK karşılığı; gezinme yalnız gönderimde olur. */
function MaddeFormu({ no, maddeler, madde }: { no: string; maddeler: Madde[]; madde?: string }) {
  const git = useNavigate()
  const [girdi, setGirdi] = useState('')
  const [uyari, setUyari] = useState<{ metin: string; onerilen?: string } | null>(null)
  const onerilen = uyari?.onerilen

  function maddeyeGit(anahtar: string) {
    if (!maddeler.some(x => x.m === anahtar)) {
      setUyari({ metin: bulunamadiMetni(anahtar) })
      return
    }
    setUyari(null)
    setGirdi('')
    if (anahtar === madde) odakla('cbk-madde-baslik')
    else git(cbkYolu(no, anahtar))
  }

  function gonder(e: FormEvent) {
    e.preventDefault()
    const c = maddeGirdisiCoz(girdi)
    if (!c) {
      setUyari({ metin: 'Madde numarasını 5, 14/A, ek 3 veya geçici 2 biçiminde girin.' })
      return
    }
    if ('fikra' in c) {
      setUyari({ metin: 'Fıkra seçimi desteklenmiyor. Maddenin tamamını açabilirsiniz.', onerilen: c.fikra })
      return
    }
    maddeyeGit(c.anahtar)
  }

  return <form onSubmit={gonder} className="max-w-[24rem]">
    <label htmlFor="cbk-madde-girdi" className="block text-sm font-semibold mb-1.5">Maddeye git</label>
    <div className="flex">
      <input id="cbk-madde-girdi" value={girdi}
        onChange={e => { setGirdi(e.target.value); setUyari(null) }}
        aria-invalid={Boolean(uyari)} aria-describedby={uyari ? 'cbk-madde-uyari' : undefined}
        placeholder="ör. 5, 14/A, geçici 2" className="alan flex-1" />
      <button type="submit" className="dugme border-l-0">Göster</button>
    </div>
    {uyari && <div id="cbk-madde-uyari" role="alert" className="mt-2 text-sm text-bordo">
      {uyari.metin}{' '}
      {onerilen && <button type="button" className="metin-dugme" onClick={() => maddeyeGit(onerilen)}>
        {maddeEtiketi(onerilen)} metnini aç
      </button>}
    </div>}
    <p className="text-sm text-soluk mt-2 mb-0">{sayiBicim(maddeSayisi(maddeler))} madde ayrıştırıldı.</p>
  </form>
}

/** Yönetmelik adı yeni pakette kayıttadır; eski pakette yalnız gerektiğinde yönetmelik dizini indirilir. */
function useYonetmelikAdlari(satirlar: IlgiliSatir[], acik: boolean) {
  const eksik = acik && satirlar.some(([, x]) => !x.ad)
  const { y, belgeler } = useDizin(eksik)
  return {
    bekliyor: eksik && y.durum === 'yukleniyor',
    ad: (id: string, x: IlgiliKayit) => adBicim(x.ad ?? belgeler.get(id)?.ad) || id,
  }
}

function dayanakSayisi(x: IlgiliKayit) {
  return x.dayanak.filter(m => m !== null).length
}

function ilgiliSirala(satirlar: IlgiliSatir[]): IlgiliSatir[] {
  return [...satirlar].sort(([ia, a], [ib, b]) =>
    dayanakSayisi(b) - dayanakSayisi(a) || b.atif - a.atif || (a.ad ?? ia).localeCompare(b.ad ?? ib, 'tr'))
}

function DahaFazla({ kalan, onClick }: { kalan: number; onClick: () => void }) {
  return <button type="button" className="metin-dugme mt-1" onClick={onClick}>
    Daha fazla göster (kalan {sayiBicim(kalan)})
  </button>
}

/**
 * Sayfalı liste; `sifirla` değişince ilk adede döner. "Daha fazla göster" son sayfayı açınca düğme kalkar;
 * odak body'ye düşmesin diye ilk yeni öğeye (içindeki bağlantıya ya da öğenin kendisine) taşınır.
 */
function useSayfa(ilk: number, sifirla: unknown) {
  const [adet, artir] = useState(ilk)
  const liste = useRef<HTMLOListElement & HTMLUListElement>(null)
  const odak = useRef<number | null>(null)
  useEffect(() => artir(ilk), [ilk, sifirla])
  useEffect(() => {
    const i = odak.current
    if (i === null) return
    odak.current = null
    const oge = liste.current?.children[i] as HTMLElement | undefined
    const hedef = oge?.querySelector<HTMLElement>('a[href]') ?? oge
    if (hedef && !hedef.hasAttribute('tabindex') && hedef.tagName !== 'A') hedef.tabIndex = -1
    hedef?.focus()
  }, [adet])
  const dahaFazla = () => {
    odak.current = adet
    artir(a => a + ilk)
  }
  return [adet, dahaFazla, liste] as const
}

function IlgiliListe({ satirlar, no, ad, sayfa = 15, sifirla, ayrinti = true }: {
  satirlar: IlgiliSatir[]
  no: string
  ad: (id: string, x: IlgiliKayit) => string
  sayfa?: number
  sifirla?: unknown
  ayrinti?: boolean
}) {
  const [adet, artir, liste] = useSayfa(sayfa, sifirla)
  return <>
    <ul ref={liste} className="list-none p-0 m-0">
      {satirlar.slice(0, adet).map(([id, x]) => {
        const maddeler = x.dayanak.filter((m): m is string => m !== null)
        const belgeDuzeyi = x.dayanak.includes(null)
        return <li key={id} className="border-t border-cizgi py-2">
          <Link to={'/yonetmelik/' + id}>{ad(id, x)}</Link>
          {ayrinti && (x.atif > 0 || x.dayanak.length > 0) && <div className="text-sm text-soluk">
            {x.atif > 0 && sayiBicim(x.atif) + ' atıf'}
            {x.dayanak.length > 0 && <>
              {x.atif > 0 && ' · '}Dayanak:{' '}
              {maddeler.map((m, i) => <span key={m}>{i > 0 && ', '}<Link to={cbkYolu(no, m)}>{maddeEtiketi(m)}</Link></span>)}
              {belgeDuzeyi && (maddeler.length ? ', ' : '') + 'kararnamenin tamamı'}
            </>}
          </div>}
        </li>
      })}
    </ul>
    {adet < satirlar.length && <DahaFazla kalan={satirlar.length - adet} onClick={artir} />}
  </>
}

/** Kararname görünümü: kapalı başlayan "İlgili yönetmelikler" bölümü. */
function KararnameYonetmelikleri({ ilgili, no }: { ilgili: Metin['ilgili']; no: string }) {
  const satirlar = useMemo(() => ilgiliSirala(Object.entries(ilgili)), [ilgili])
  const [acik, ac] = useState(false)
  const { bekliyor, ad } = useYonetmelikAdlari(satirlar, acik)
  return <section aria-labelledby="cbk-yonetmelik-baslik" className="bolum">
    <h2 id="cbk-yonetmelik-baslik">
      İlgili yönetmelikler{satirlar.length > 0 && ` (${sayiBicim(satirlar.length)})`}
    </h2>
    {satirlar.length === 0
      ? <p className="text-sm text-soluk">Bu kararnameyi dayanak gösteren ya da ona atıf yapan yönetmelik bulunamadı.</p>
      : <details onToggle={e => ac(e.currentTarget.open)}>
        <summary className="cursor-pointer">Yönetmelikleri göster</summary>
        {acik && (bekliyor ? <Yukleniyor ne="Yönetmelik adları" /> : <IlgiliListe satirlar={satirlar} no={no} ad={ad} />)}
      </details>}
  </section>
}

/** Madde görünümü: maddeyi dayanak gösterenler ve kararnamenin tamamını dayanak gösterenler (açık bölümler). */
function MaddeYonetmelikleri({ ilgili, no, madde }: { ilgili: Metin['ilgili']; no: string; madde: string }) {
  const { dogrudan, belge } = useMemo(() => {
    const hepsi = ilgiliSirala(Object.entries(ilgili))
    return {
      dogrudan: hepsi.filter(([, x]) => x.dayanak.includes(madde)),
      belge: hepsi.filter(([, x]) => x.dayanak.includes(null) && !x.dayanak.includes(madde)),
    }
  }, [ilgili, madde])
  const birlikte = useMemo(() => [...dogrudan, ...belge], [dogrudan, belge])
  const { bekliyor, ad } = useYonetmelikAdlari(birlikte, true)
  return <section aria-labelledby="cbk-madde-dayanak" className="bolum">
    <h2 id="cbk-madde-dayanak">Bu maddeyi dayanak gösteren yönetmelikler ({sayiBicim(dogrudan.length)})</h2>
    {bekliyor ? <Yukleniyor ne="Yönetmelik adları" /> : <>
      {dogrudan.length === 0
        ? <p className="text-sm text-soluk">Bu maddeyi dayanak gösteren yönetmelik bulunamadı.</p>
        : <IlgiliListe satirlar={dogrudan} no={no} ad={ad} sifirla={madde} ayrinti={false} />}
      {belge.length > 0 && <>
        <h3 className="text-sm text-soluk">Kararnamenin tamamını dayanak gösterenler ({sayiBicim(belge.length)})</h3>
        <IlgiliListe satirlar={belge} no={no} ad={ad} sayfa={5} sifirla={madde} ayrinti={false} />
      </>}
    </>}
  </section>
}

function KanitAciklamasi({ veri }: { veri: Metin }) {
  const gun = veriGunuBicim(veri.veri_gunu)
  return <p className="text-sm text-soluk max-w-[46rem]">
    Lean, modeldeki atıf kaydını ve hedef maddenin dizindeki durumunu doğrular. Hukuki geçerlilik ayrıca değerlendirilmelidir.
    Yalnız modele alınabilen atıflar gösterilir; KHK hedefleri sitede metin olmadığı için bağlantısızdır.
    {(veri.disarida_sayi ?? 0) > 0 && ` Bu kararnamede ${sayiBicim(veri.disarida_sayi)} atıf modele alınamadı.`}
    {gun && ` Veri günü: ${gun}.`}
  </p>
}

function KanitKarti({ t, j, no, maddeGorunumu, metinde }: {
  t: Teorem
  j: number
  no: string
  maddeGorunumu: boolean
  metinde: boolean
}) {
  const yol = hedefYolu(t)
  const etiket = hedefEtiketi(t)
  return <li id={'kanit-' + j} tabIndex={-1} className="border-t border-cizgi py-3 text-sm max-w-[46rem]">
    <div>
      {maddeGorunumu
        ? <span className="font-semibold mr-1">K{j + 1}</span>
        : <><Link to={cbkYolu(no, t.madde)}>{maddeEtiketi(t.madde)}</Link> · </>}
      <q className="font-serif text-base">{t.alinti}</q>
    </div>
    <div>
      {etiket && <>Hedef: {yol ? <Link to={yol}>{etiket}</Link> : etiket}</>}
      <span className={t.durum === 'mulga' ? 'text-bordo' : 'text-soluk'}>{etiket && ' · '}<span>{durumEtiketi(t.durum)}</span></span>
    </div>
    <details>
      <summary className="font-normal text-soluk">Lean teoremi</summary>
      <TeoremBaglantisi url={t.url ?? null}><span className="text-sm kirilabilir">{t.teorem}</span></TeoremBaglantisi>
    </details>
    {maddeGorunumu && metinde && <button type="button" className="metin-dugme py-1"
      onClick={() => odakla('atif-' + j)}>Metinde göster</button>}
  </li>
}

/** Kararname görünümünde kapalı, 15'er açılan kanıt listesi. */
function KararnameKanitlari({ veri, no }: { veri: Metin; no: string }) {
  const kanitlar = veri.teoremler ?? []
  const [acik, ac] = useState(false)
  const [adet, artir, liste] = useSayfa(15, no)
  return <section aria-labelledby="cbk-kanit-baslik" className="bolum">
    <h2 id="cbk-kanit-baslik">Lean ile doğrulanan atıflar ({sayiBicim(kanitlar.length)})</h2>
    <KanitAciklamasi veri={veri} />
    {kanitlar.length === 0
      ? <p className="text-sm text-soluk">Bu kararnamede Lean ile doğrulanmış atıf yok.</p>
      : <details onToggle={e => ac(e.currentTarget.open)}>
        <summary className="cursor-pointer">Kanıtları göster</summary>
        {acik && <>
          <ol ref={liste} className="m-0">
            {kanitlar.slice(0, adet).map((t, j) =>
              <KanitKarti key={j} t={t} j={j} no={no} maddeGorunumu={false} metinde={false} />)}
          </ol>
          {adet < kanitlar.length && <DahaFazla kalan={kanitlar.length - adet} onClick={artir} />}
        </>}
      </details>}
  </section>
}

function MaddeKanitlari({ veri, no, kanitlar, metinde }: {
  veri: Metin
  no: string
  kanitlar: Teorem[]
  metinde: Set<number>
}) {
  return <section aria-labelledby="cbk-madde-kanit" className="bolum">
    <h2 id="cbk-madde-kanit">Bu maddedeki doğrulanmış atıflar ({sayiBicim(kanitlar.length)})</h2>
    {kanitlar.length === 0
      ? <p className="text-sm text-soluk">Bu maddede Lean ile doğrulanmış atıf yok.</p>
      : <>
        <KanitAciklamasi veri={veri} />
        <ol className="m-0">
          {kanitlar.map((t, j) => <KanitKarti key={j} t={t} j={j} no={no} maddeGorunumu metinde={metinde.has(j)} />)}
        </ol>
      </>}
  </section>
}

interface Aralik { bas: number; son: number; j: number }

const PARAGRAF_SINIFI: Partial<Record<ParagrafTuru, string>> = {
  bent: 'pl-5',
  altbent: 'pl-10',
  not: 'text-base text-soluk font-sans',
}

/** Paragrafı alıntı vurgularına ve dipnot işaretlerine böler. */
function vurgulu(p: string, araliklar: Aralik[]): ReactNode[] {
  const sonuc: ReactNode[] = []
  let i = 0
  for (const a of araliklar) {
    if (a.bas > i) sonuc.push(...dipnotlu(p.slice(i, a.bas), 'd' + i + '-'))
    sonuc.push(<mark key={'m' + a.j} id={'atif-' + a.j} tabIndex={-1} className="atif-vurgu">
      {dipnotlu(p.slice(a.bas, a.son), 'v' + a.j + '-')}
    </mark>)
    sonuc.push(<button key={'b' + a.j} type="button" className="align-super font-sans text-xs underline ml-0.5 px-1"
      onClick={() => odakla('kanit-' + a.j)}>
      K{a.j + 1}<span className="sr-only"> (Lean ile doğrulanan atıf; kanıta git)</span>
    </button>)
    i = a.son
  }
  if (i < p.length) sonuc.push(...dipnotlu(p.slice(i), 'd' + i + '-'))
  return sonuc
}

function maddeParcala(m: Madde, kanitlar: Teorem[]) {
  const metinde = new Set<number>()
  const parcala = (p: string[]) => parcalaMetin(p, kanitlar, metinde)
  const ilk = parcala(m.p)
  return { ...ilk, mulga: m.mulga ?? ilk.mulga, metinde, ayni: m.ayni?.map(x => ({ ...x, ...parcala(x.p) })) }
}

function parcalaMetin(p: string[], kanitlar: Teorem[], metinde: Set<number>) {
  const ayrim: MaddeParcalari = maddeAyir(p)
  const paragraflar = ayrim.govde.map(p => {
    const araliklar: Aralik[] = []
    kanitlar.forEach((t, j) => {
      if (metinde.has(j) || !t.alinti) return
      const bas = p.indexOf(t.alinti)
      if (bas < 0) return
      const son = bas + t.alinti.length
      if (araliklar.some(a => bas < a.son && a.bas < son)) return
      araliklar.push({ bas, son, j })
      metinde.add(j)
    })
    araliklar.sort((a, b) => a.bas - b.bas)
    return { p, tur: paragrafTuru(p), araliklar }
  })
  return { ...ayrim, paragraflar }
}

function HukumMetni({ paragraflar }: Pick<ReturnType<typeof parcalaMetin>, 'paragraflar'>) {
  return <div className="hukum-metni">
    {paragraflar.length
      ? paragraflar.map((x, j) => <p key={j} className={PARAGRAF_SINIFI[x.tur]}>{vurgulu(x.p, x.araliklar)}</p>)
      : <p className="text-soluk">Metin boş.</p>}
  </div>
}

function SonrakiBolum({ baslik }: { baslik: string[] | null }) {
  return baslik && <div className="text-sm text-soluk border-t border-cizgi mt-5 pt-3">
    <span>Sonraki bölümün başlığı (madde metnine dâhil değildir; ayrıştırıcı maddeye eklemiştir):</span>{' '}
    {bolumBasligi(baslik)}
  </div>
}

function MaddeKarti({ m, parcalar, baslik }: {
  m: Madde
  parcalar: ReturnType<typeof maddeParcala>
  baslik: RefObject<HTMLHeadingElement | null>
}) {
  const [dipnotAcik, dipnotAc] = useState(false)
  const b = baslikTemiz(m.b)
  const { mulga, paragraflar, sonrakiBolum, dipnotlar } = parcalar
  const isaretVar = paragraflar.some(x => /\[\d+\]/.test(x.p))
  return <article aria-labelledby="cbk-madde-baslik">
    <h2 ref={baslik} tabIndex={-1} id="cbk-madde-baslik" className="madde-baslik mt-5 mb-3">
      {maddeEtiketi(m.m)}
      {b && <span className="font-normal"> · {b}</span>}
      {mulga && <> <span className="mulga-rozet">{mulga === 'iptal' ? 'AYM iptali' : 'mülga'}</span></>}
    </h2>
    <MaddeNotu m={m.m} ortak={m.ortak} />
    <HukumMetni paragraflar={paragraflar} />
    <SonrakiBolum baslik={sonrakiBolum} />
    <AyniNumaralilar m={m.m} liste={parcalar.ayni} Baslik="h3" govde={x => <>
      <HukumMetni paragraflar={x.paragraflar} />
      {x.dipnotlar.map((p, j) => <p key={j} className="text-sm text-soluk">{p}</p>)}
      <SonrakiBolum baslik={x.sonrakiBolum} />
    </>} />
    {dipnotlar.length > 0 && <details className="text-sm text-soluk mt-2" onToggle={e => dipnotAc(e.currentTarget.open)}>
      <summary className="cursor-pointer">Kararnamenin dipnotları ({sayiBicim(dipnotlar.length)})</summary>
      {dipnotAcik && <>
        <p>Resmî metin dipnotları kararnamenin sonunda toplar; ayrıştırıcı onları bu maddeye eklemiştir. Köşeli parantezli numaralar bu dipnotlara karşılık gelir.</p>
        {dipnotlar.map((p, j) => <p key={j}>{p}</p>)}
      </>}
    </details>}
    {dipnotlar.length === 0 && isaretVar && <p className="text-sm text-soluk mt-3 mb-0">
      Köşeli parantezli numaralar resmî metnin dipnotlarıdır; dipnot metni için resmî metne bakın.
    </p>}
  </article>
}

function MaddeGezinmesi({ no, maddeler, i }: { no: string; maddeler: Madde[]; i: number }) {
  const onceki = i > 0 ? maddeler[i - 1] : null
  const sonraki = i + 1 < maddeler.length ? maddeler[i + 1] : null
  return <nav aria-label="Madde gezinmesi (alt)" className="grid grid-cols-2 sm:grid-cols-[1fr_auto_1fr] items-center gap-3 mt-8 yazdirma-gizle">
    {onceki
      ? <Link className="dugme justify-self-start" to={cbkYolu(no, onceki.m)} title={baslikTemiz(onceki.b) ?? undefined}><span aria-hidden="true">← </span>{maddeEtiketi(onceki.m)}</Link>
      : <span />}
    <Link className="order-last sm:order-none col-span-2 sm:col-span-1 justify-self-center text-sm py-2" to={cbkYolu(no)} state={{ geldigi: maddeler[i].m }}>CBK {no} madde listesi</Link>
    {sonraki
      ? <Link className="dugme justify-self-end" to={cbkYolu(no, sonraki.m)} title={baslikTemiz(sonraki.b) ?? undefined}>{maddeEtiketi(sonraki.m)}<span aria-hidden="true"> →</span></Link>
      : <span />}
  </nav>
}

/** Kararname görünümündeki madde dizini: başlık süzgeci, iki onay kutusu, bölüm grupları. */
function MaddeDizini({ veri, no }: { veri: Metin; no: string }) {
  const { maddeler } = veri
  // Durum yalnız bağlantıyla (PUSH) gelinince kullanılır; tarayıcının Geri/İleri düğmesi (POP) geçmişteki eski
  // durumu geri getirir ve odak az önce bakılan madde yerine eski maddeye giderdi.
  const durum = (useLocation().state as { geldigi?: string } | null)?.geldigi
  const geldigi = useNavigationType() === 'PUSH' ? durum : undefined
  const uzun = maddeler.length > UZUN_DIZIN
  const [acik, setAcik] = useState(!uzun || Boolean(geldigi))
  const [suz, setSuz] = useState('')
  // Uzun dizinde (CBK 4: 873 madde) yüzlerce bağlantı yeniden çizilir; yazma akıcı kalsın diye süzgeç ertelenir.
  const ertelenmisSuz = useDeferredValue(suz)
  const [yonetmelikli, setYonetmelikli] = useState(false)
  const [kanitli, setKanitli] = useState(false)

  const { yonSayi, kanitSayi, ayrimlar } = useMemo(() => {
    const yonSayi = new Map<string, number>()
    for (const x of Object.values(veri.ilgili)) {
      for (const m of new Set(x.dayanak)) if (m !== null) yonSayi.set(m, (yonSayi.get(m) ?? 0) + 1)
    }
    const kanitSayi = new Map<string, number>()
    for (const t of veri.teoremler ?? []) kanitSayi.set(t.madde, (kanitSayi.get(t.madde) ?? 0) + 1)
    const ayrimlar = new Map(maddeler.map(x => [x.m, maddeAyir(x.p)]))
    // Aynı numaralı geçici madde listede ilkinin altındadır; ardından gelen bölümün başlığı asıl yerinden okunur.
    for (const y of maddeler.flatMap(x => x.ayni ?? [])) {
      const once = ayrimlar.get(y.yer)
      const sonrakiBolum = maddeAyir(y.p).sonrakiBolum
      if (once && sonrakiBolum) ayrimlar.set(y.yer, { ...once, sonrakiBolum })
    }
    return { yonSayi, kanitSayi, ayrimlar }
  }, [veri, maddeler])

  // Madde görünümünden "madde listesi" ile dönülünce gelinen maddenin bağlantısı odağı alır.
  // Duzen'deki yerleşim efektinden (ana içerik odağı) sonra çalışır.
  useEffect(() => {
    if (geldigi) odakla('m-' + geldigi)
  }, [geldigi])

  const { gruplar, gosterilen } = useMemo(() => {
    const kelimeler = ertelenmisSuz.trim().split(/\s+/).filter(Boolean).map(katla)
    const uyar = (x: Madde) => {
      if (yonetmelikli && !yonSayi.get(x.m)) return false
      if (kanitli && !kanitSayi.get(x.m)) return false
      if (!kelimeler.length) return true
      const b = katla(baslikTemiz(x.b) ?? '')
      return kelimeler.every(w => b.includes(w))
    }
    const gruplar: { baslik: string[] | null; maddeler: Madde[] }[] = []
    let grup: (typeof gruplar)[number] = { baslik: null, maddeler: [] }
    let gosterilen = 0
    for (const x of maddeler) {
      if (uyar(x)) {
        grup.maddeler.push(x)
        if (x.m !== ISLENEMEYEN) gosterilen++
      }
      const sonraki = ayrimlar.get(x.m)?.sonrakiBolum
      if (sonraki) {
        if (grup.maddeler.length) gruplar.push(grup)
        grup = { baslik: sonraki, maddeler: [] }
      }
    }
    if (grup.maddeler.length) gruplar.push(grup)
    return { gruplar, gosterilen }
  }, [maddeler, ayrimlar, ertelenmisSuz, yonetmelikli, kanitli, yonSayi, kanitSayi])

  // Durum metni gecikmeli: her tuş vuruşunda değil, yazma durunca duyurulur. Kapalı listede "gösteriliyor" denmez.
  const durumMetni = useGecikmeli(uzun && !acik
    ? `${sayiBicim(gosterilen)} madde (liste kapalı)`
    : `${sayiBicim(gosterilen)} madde gösteriliyor`)

  const liste = useMemo(() => gruplar.map((g, i) => <div key={i}>
    {g.baslik && <h3 className="text-base mt-6 mb-1">{bolumBasligi(g.baslik)}</h3>}
    <ul className="m-0 text-sm grid gap-x-10 sm:grid-cols-2 [&_a]:inline-block [&_a]:py-1.5">
      {g.maddeler.map(x => {
        const mulga = x.mulga ?? ayrimlar.get(x.m)?.mulga
        const b = baslikTemiz(x.b)
        const a = yonSayi.get(x.m) ?? 0
        const k = kanitSayi.get(x.m) ?? 0
        const rozet = birlestir([a > 0 && `${sayiBicim(a)} yönetmelik`, k > 0 && `${sayiBicim(k)} atıf`])
        return <li key={x.m}>
          <Link id={'m-' + x.m} to={cbkYolu(no, x.m)} className={mulga ? 'text-bordo line-through' : ''} title={b ?? undefined}>
            <span className="sayi font-semibold">{maddeEtiketi(x.m)}</span>{b && ' ' + b}
            {mulga && <span className="sr-only"> (mülga)</span>}
          </Link>
          {rozet && <span className="text-soluk"> · {rozet}</span>}
        </li>
      })}
    </ul>
  </div>), [gruplar, ayrimlar, yonSayi, kanitSayi, no])

  return <section aria-labelledby="cbk-maddeler" className="bolum bolum-ana">
    <h2 id="cbk-maddeler">Maddeler ({sayiBicim(maddeSayisi(maddeler))})</h2>
    <div className="flex flex-wrap gap-x-6 gap-y-3 items-end text-sm [&_input[type=checkbox]]:mr-1.5">
      <div>
        <label htmlFor="cbk-baslik-suz" className="block font-semibold mb-1.5">Başlıkta ara</label>
        <input id="cbk-baslik-suz" type="search" value={suz} className="alan"
          onChange={e => { setSuz(e.target.value); if (e.target.value.trim()) setAcik(true) }} />
      </div>
      <label><input type="checkbox" checked={yonetmelikli}
        onChange={e => { setYonetmelikli(e.target.checked); if (e.target.checked) setAcik(true) }} /> Yalnız yönetmelik dayanağı olan maddeler</label>
      <label><input type="checkbox" checked={kanitli}
        onChange={e => { setKanitli(e.target.checked); if (e.target.checked) setAcik(true) }} /> Yalnız doğrulanmış atıf içeren maddeler</label>
      <span role="status">{durumMetni}</span>
    </div>
    {uzun
      ? <details open={acik} onToggle={e => setAcik(e.currentTarget.open)} className="mt-2">
        <summary className="cursor-pointer">Bütün maddeleri göster ({sayiBicim(maddeSayisi(maddeler))})</summary>
        {acik && liste}
      </details>
      : liste}
  </section>
}

function Detay({ belge, madde }: { belge: Cbk; madde?: string }) {
  const no = belge.no
  const veri = useVeri<Metin>('cbk/' + no + '.json.gz')
  const baslik = useRef<HTMLHeadingElement>(null)
  useEffect(() => {
    document.title = `CBK ${no}${madde ? ' ' + maddeEtiketiCumle(madde) : ''} · MevzuatLean`
  }, [no, madde])
  // Duzen'deki yerleşim efekti (ana içerik odağı ve başa kaydırma) önce çalışır; madde başlığı odağı sonra devralır.
  useEffect(() => {
    if (madde && veri.durum === 'mevcut') {
      baslik.current?.focus({ preventScroll: true })
      baslik.current?.scrollIntoView({ block: 'start' })
    }
  }, [madde, veri.durum])

  const kanitlar = useMemo(
    () => (veri.durum === 'mevcut' && madde ? (veri.veri.teoremler ?? []).filter(t => t.madde === madde) : []),
    [veri, madde])
  const m = veri.durum === 'mevcut' && madde ? veri.veri.maddeler.find(x => x.m === madde) : undefined
  // CBK 1 m. 539'da 633 paragraf var: ayrım ve vurgu hesabı yalnız madde değişince yapılır.
  const parcalar = useMemo(() => (m ? maddeParcala(m, kanitlar) : null), [m, kanitlar])
  // Madde sütununda başlık ve mülga işareti; 800 maddelik kararnamede her çizimde yeniden hesaplanmaz.
  const liste = useMemo(
    () => (veri.durum === 'mevcut' && madde ? veri.veri.maddeler.map(x => ({ m: x.m, b: baslikTemiz(x.b), mulga: x.mulga ?? maddeAyir(x.p).mulga })) : []),
    [veri, Boolean(madde)])
  const ad = adBicim(belge.ad)

  return <article>
    <KonumIzi no={no} madde={madde} />
    <div>
      {madde
        ? <><h1 className="text-3xl mt-2 mb-1">CBK {no} {maddeEtiketi(madde)}</h1>
          <p className="text-soluk mt-0 line-clamp-1" title={ad}>{ad}</p></>
        : <><h1 className="text-3xl mt-2 mb-1">CBK {no}</h1>
          <p className="text-soluk mt-0 max-w-prose line-clamp-3" title={ad}>{ad}</p></>}
      <RgSatiri belge={belge} />
    </div>
    <Yuklemeli y={veri} ne="Kararname">{v => {
      const { maddeler, ilgili } = v
      const form = maddeler.length > 0 && <MaddeFormu key={madde ?? ''} no={no} maddeler={maddeler} madde={madde} />
      if (!madde) {
        const k = v.teoremler?.length ?? 0
        const y = Object.keys(ilgili).length
        const ozet = birlestir([
          maddeler.length > 0 && `${sayiBicim(maddeSayisi(maddeler))} madde`,
          k > 0 && `${sayiBicim(k)} doğrulanmış atıf`,
          y > 0 && `${sayiBicim(y)} ilgili yönetmelik`,
        ])
        return <>
          {ozet && <p className="text-sm mt-1">{ozet}</p>}
          {form && <div className="mt-6 mb-10">{form}</div>}
          {maddeler.length > 0
            ? <MaddeDizini veri={v} no={no} />
            : <VeriYok>Yerel madde metni yok. Resmî kaynağa bakın.</VeriYok>}
          <KararnameKanitlari veri={v} no={no} />
          <KararnameYonetmelikleri ilgili={ilgili} no={no} />
        </>
      }
      const i = maddeler.findIndex(x => x.m === madde)
      const yol = (x: string) => cbkYolu(no, x)
      return <>
        <div className="okuyucu mt-7 mb-12">
          {form && <MaddeListesi maddeler={liste} secili={m?.m ?? null} yol={yol} baslik="Maddeler" form={form} />}
          {!m || !parcalar
            ? <div>
              <p role="alert" className="text-bordo m-0">{bulunamadiMetni(madde)}</p>
              <p><Link to={cbkYolu(no)}>CBK {no} madde listesi</Link></p>
            </div>
            : <div className="max-w-[43rem]">
              <OkumaCubugu konum={`CBK ${no} ${maddeEtiketi(m.m)}`} onceki={liste[i - 1] ?? null} sonraki={liste[i + 1] ?? null} yol={yol}
                liste={{ yol: cbkYolu(no), ad: `CBK ${no} madde listesi`, durum: { geldigi: m.m } }} />
              <MaddeKarti key={m.m} m={m} parcalar={parcalar} baslik={baslik} />
              <MaddeGezinmesi no={no} maddeler={maddeler} i={i} />
            </div>}
        </div>
        {m && parcalar && <MaddeKanitlari veri={v} no={no} kanitlar={kanitlar} metinde={parcalar.metinde} />}
        <MaddeYonetmelikleri ilgili={ilgili} no={no} madde={madde} />
      </>
    }}</Yuklemeli>
  </article>
}

type Siralama = 'no' | 'tarih' | 'ilgili' | 'teorem'

const SIRALAMA: [Siralama, string][] = [
  ['no', 'Numara'],
  ['tarih', 'Resmî Gazete tarihi (yeniden eskiye)'],
  ['ilgili', 'İlgili yönetmelik sayısı'],
  ['teorem', 'Doğrulanmış atıf sayısı'],
]

function noFarki(a: Cbk, b: Cbk) {
  return Number(a.no) - Number(b.no) || a.no.localeCompare(b.no)
}

const SIRALAYICI: Record<Siralama, (a: Cbk, b: Cbk) => number> = {
  no: noFarki,
  tarih: (a, b) => (b.tarih ?? '').localeCompare(a.tarih ?? '') || noFarki(a, b),
  ilgili: (a, b) => b.ilgili - a.ilgili || noFarki(a, b),
  teorem: (a, b) => (b.teorem ?? 0) - (a.teorem ?? 0) || noFarki(a, b),
}

/** Ekran okuyucuya her tuş vuruşunda değil, yazma durunca duyurulur. */
function useGecikmeli<T>(deger: T, ms = 300) {
  const [g, setG] = useState(deger)
  useEffect(() => {
    const t = setTimeout(() => setG(deger), ms)
    return () => clearTimeout(t)
  }, [deger, ms])
  return g
}

function Liste({ liste }: { liste: Cbk[] }) {
  const [q, ara] = useState('')
  const [metinli, setMetinli] = useState(false)
  const [ilgili, setIlgili] = useState(false)
  const [kanitli, setKanitli] = useState(false)
  const [siralama, setSiralama] = useState<Siralama>('no')
  const temiz = q.trim()
  // Numara ya da "CBK 1 m. 254" gibi madde yönlendirmesi başlık araması değildir; başlık dosyası (89 KB) indirilmez.
  const baslikAramasi = temiz.length >= 3 && !/^(cbk\b|\d)/i.test(temiz)
  const basliklar = useVeri<[string, string, string][]>(baslikAramasi ? 'cbk/basliklar.json' : null)
  const eslesen = cbkAra(q, liste)
    .filter(x => (!metinli || x.adet > 0) && (!ilgili || x.ilgili > 0) && (!kanitli || (x.teorem ?? 0) > 0))
    .sort(SIRALAYICI[siralama])
  const baslikSonuc = basliklar.durum === 'mevcut' && baslikAramasi ? cbkBaslikAra(temiz, basliklar.veri) : []
  const baslikDuyuru = baslikSonuc.length > 0 ? `, madde başlığında ${sayiBicim(baslikSonuc.length)} sonuç` : ''
  const duyuru = useGecikmeli(eslesen.length === 0 && baslikSonuc.length === 0
    ? 'Eşleşen kararname yok; numara (ör. 1), Resmî Gazete yılı ya da adın bir sözcüğüyle arayın.'
    : temiz ? `“${temiz}” için ${sayiBicim(eslesen.length)} kararname${baslikDuyuru}` : `${sayiBicim(eslesen.length)} kararname`)
  return <div>
    <h1 className="text-3xl">Cumhurbaşkanlığı kararnameleri</h1>
    <p className="max-w-[40em]">
      Dizindeki {sayiBicim(liste.length)} kararnamenin {sayiBicim(liste.filter(x => x.adet).length)} tanesini madde madde
      inceleyebilirsiniz. Bir maddeyi açarak ilgili yönetmeliklere ve varsa Lean kanıtlarına ulaşın.
    </p>
    <label htmlFor="cbk-ara" className="block text-sm font-semibold mt-6 mb-1.5">Kararname ara</label>
    <input id="cbk-ara" type="search" aria-describedby="cbk-ara-ipucu" value={q} onChange={e => ara(e.target.value)}
      className="alan w-full max-w-[52rem] h-14 px-4 text-lg" />
    <p id="cbk-ara-ipucu" className="text-sm text-soluk mt-1">
      Ad, numara, Resmî Gazete yılı ya da sayısı; maddeye gitmek için "CBK 1 m. 254" yazın.
    </p>
    <fieldset className="flex flex-wrap gap-x-5 gap-y-2 text-sm mt-4 items-center [&_input[type=checkbox]]:mr-1.5">
      <legend className="sr-only">Süzgeç ve sıralama</legend>
      <label><input type="checkbox" checked={metinli} onChange={e => setMetinli(e.target.checked)} /> Yalnız madde metni olanlar</label>
      <label><input type="checkbox" checked={ilgili} onChange={e => setIlgili(e.target.checked)} /> Yalnız ilgili yönetmeliği olanlar</label>
      <label><input type="checkbox" checked={kanitli} onChange={e => setKanitli(e.target.checked)} /> Yalnız doğrulanmış atıf içerenler</label>
      <span>
        <label htmlFor="cbk-sirala">Sırala</label>{' '}
        <select id="cbk-sirala" value={siralama} onChange={e => setSiralama(e.target.value as Siralama)}
          className="alan ml-1">
          {SIRALAMA.map(([d, ad]) => <option key={d} value={d}>{ad}</option>)}
        </select>
      </span>
    </fieldset>
    <p role="status" className="mt-6 mb-2 font-semibold text-lacivert">{duyuru}</p>
    <ul className="m-0">
      {eslesen.map(x => {
        const rg = x.tarih || x.sayi ? `RG ${tarihBicim(x.tarih) || '—'} / ${x.sayi || '—'}` : null
        const alt = birlestir([
          rg,
          x.adet > 0 && `${sayiBicim(x.adet)} madde`,
          x.ilgili > 0 && `${sayiBicim(x.ilgili)} ilgili yönetmelik`,
          (x.teorem ?? 0) > 0 && `${sayiBicim(x.teorem)} doğrulanmış atıf`,
        ])
        return <li key={x.no} className="border-t border-cizgi py-3">
          <h2 className="text-base font-semibold">
            <Link to={x.yol}><span className="sayi">CBK {x.no}</span>{x.madde && ' ' + maddeEtiketi(x.madde)} · {adBicim(x.ad)}</Link>
          </h2>
          <div className="text-sm text-soluk mt-1">
            {alt}
            {x.adet === 0 && <>{alt && ' · '}Yalnız resmî metin{x.url && <> · <a href={x.url} target="_blank" rel="noopener noreferrer">
              mevzuat.gov.tr'de aç{DIS}</a></>}</>}
          </div>
        </li>
      })}
    </ul>
    {baslikSonuc.length > 0 && <section aria-labelledby="cbk-baslik-sonuc">
      <h2 id="cbk-baslik-sonuc" className="text-lg mt-8">Madde başlığında ({sayiBicim(baslikSonuc.length)})</h2>
      <ul className="list-none p-0 m-0 space-y-1">
        {baslikSonuc.map(x => <li key={x.no + '/' + x.madde}>
          <Link to={x.yol}><span className="sayi">CBK {x.no}</span> {maddeEtiketi(x.madde)} · {x.baslik}</Link>
        </li>)}
      </ul>
    </section>}
  </div>
}

function KararnameBulunamadi({ no }: { no: string }) {
  // Duzen'in rota başlığı "CBK 999" der; sekme başlığı sayfadaki h1 ile uyuşsun.
  useEffect(() => {
    document.title = 'Kararname bulunamadı · MevzuatLean'
  }, [no])
  return <>
    <h1 className="text-3xl mt-0">Kararname bulunamadı</h1>
    <p>CBK {no} dizinde yok. <Link to="/cbk" className="underline">Kararname listesine dönün.</Link></p>
  </>
}

export default function CbkSayfasi() {
  const { no, madde } = useParams()
  const dizin = useVeri<Cbk[]>('cbk/dizin.json')
  return <Yuklemeli y={dizin} ne="CBK dizini">{liste => {
    if (!no) return <Liste liste={liste} />
    const b = liste.find(x => x.no === no)
    if (!b) return <KararnameBulunamadi no={no} />
    return <Detay key={no} belge={b} madde={madde} />
  }}</Yuklemeli>
}
