import { Ilgili } from './YonetmelikAgi'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { useEffect, useMemo, useRef, useState, type FormEvent, type ReactNode } from 'react'
import { guvenliKimlik, useVeri, useYenilenebilirVeri } from '../lib/veri'
import type { KanunAyrinti, KanunMetni, KanunOzet, KayitOzet, KenarSatiri } from '../lib/tipler'
import { VeriYok, Yukleniyor, Yuklemeli } from '../bilesenler/Durum'
import SayfaDipnotlari from '../bilesenler/SayfaDipnotlari'
import AyniNumaralilar, { MaddeNotu } from '../bilesenler/MaddeEkleri'
import TeoremBaglantisi from '../bilesenler/TeoremBaglantisi'
import MaddeListesi, { OkumaCubugu } from '../bilesenler/MaddeListesi'
import KayitTablosu, { AtifSayimiNotu, KANUN_DURUMU, KANUN_DURUMU_ACIKLAMA, yollamaYazi } from '../bilesenler/KayitTablosu'
import { adBicim, ISLENEMEYEN, maddeEtiketi, maddeEtiketiCumle, maddeSayisi, sayiBicim, tarihBicim } from '../lib/bicim'
import { alanAdi } from '../lib/alanlar'
import { atifVurgula } from '../lib/vurgu'
import { maddeGirdisiCoz } from '../lib/cbk'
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
            <th scope="col" className="py-2 pr-4">{yon === 'giden' ? 'Atıf yapılan kanun' : 'Atıf yapan kanun'}</th>
            <th scope="col" className="py-2 pr-4 text-right">Atıf</th>
            <th scope="col" className="py-2 text-right">Sorunlu kayıt</th>
          </tr>
        </thead>
        <tbody>
          {gorunen.map(([id, n, p]) => {
            const k = kanunlar.get(id)
            return (
              <tr key={id} className="border-b border-cizgi align-top">
                <th scope="row" className="py-2 pr-4 font-normal text-left">
                  <Link to={`/kanun/${id}`}>
                    <span className="sayi">{k?.no ?? id}</span> sayılı{' '}
                    {k?.ad ? adBicim(k.ad).slice(0, 80) : <span className="text-soluk">(adı bu veride yok)</span>}
                  </Link>
                  {k && k.durum !== 'yururlukte' && <span className="text-xs text-soluk"> · {(KANUN_DURUMU[k.durum] ?? k.durum).toLocaleLowerCase('tr')}</span>}
                </th>
                <td className="py-2 pr-4 text-right sayi">{sayiBicim(n)}</td>
                <td className={`py-2 text-right sayi ${p > 0 ? 'text-bordo font-semibold' : 'text-soluk'}`}>{sayiBicim(p)}</td>
              </tr>
            )
          })}
        </tbody>
      </table>
      {satirlar.length > 12 && (
        <button type="button" className="metin-dugme mt-1" onClick={() => setHepsi((h) => !h)} aria-expanded={hepsi}>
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
function vurguluParagraf(p: string, kayitlar: KayitOzet[], kanunNo: string): ReactNode {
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
  const out: ReactNode[] = []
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
    <li className="py-2">
      <Link to={`/bulgu/${r.kimlik}`}>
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
        Sorun: {r.tur_ad} · Yollama hükmü: {yollamaYazi(r.yollama_var, r.insan)} · İnsan incelemesi: {r.insan}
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
      className={`mt-8 border-t-2 pt-3 text-sm ${bos ? 'border-cizgi' : 'border-bordo'}`}
    >
      <h4 id="madde-atif-baslik" className="text-base">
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
              <p className="mt-2 mb-0 font-semibold text-lacivert">Bu maddenin metnindeki atıflar ({sayiBicim(kendi.length)})</p>
              <ul className="list-none p-0 m-0">
                {kendi.map((r) => (
                  <KayitSatiri key={r.kimlik} r={r} yon="kendi" />
                ))}
              </ul>
            </>
          )}
          {gelen.length > 0 && (
            <>
              <p className="mt-2 mb-0 font-semibold text-lacivert">Başka hükümlerin bu maddeye yaptığı atıflar ({sayiBicim(gelen.length)})</p>
              <ul className="list-none p-0 m-0">
                {gelen.map((r) => (
                  <KayitSatiri key={r.kimlik} r={r} yon="gelen" />
                ))}
              </ul>
            </>
          )}
          <p className="mt-2 mb-0 text-soluk">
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
  kunye,
}: {
  kanun: KanunDosyasi
  madde: string | null
  kaynakKayit: KayitOzet[]
  hedefKayit: KayitOzet[]
  kayitDurumu: 'yukleniyor' | 'hata' | 'mevcut'
  /** Künye madde metninin altında durur: metin ilk ekranda görünsün. */
  kunye: ReactNode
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
      <div className="space-y-8 max-w-[42rem]">
        <p className="m-0">
          Bu kanunun madde metni web paketine alınmadı (metin yalnız kayıtlarda geçen ve kısaltma sözlüğündeki kanunlar için
          üretilir).{kanun.url && ' Resmî metin için mevzuat.gov.tr bağlantısını kullanın.'}
          {kanun.id === '1111' && <> <a href="https://www.lexpera.com.tr/mevzuat/kanunlar/askerlik-kanunu-1111">LEXPERA’da mülga Askerlik Kanunu’nu inceleyin.</a></>}
        </p>
        {kunye}
      </div>
    )
  }
  if (metin.durum === 'yukleniyor') return <Yukleniyor ne="Madde metni" />
  if (metin.durum !== 'mevcut') return <div className="space-y-8"><VeriYok>Madde metni dosyası bulunamadı.</VeriYok>{kunye}</div>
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
    const c = maddeGirdisiCoz(girdi)
    if (!c) {
      setUyari({ metin: 'Madde numarasını 210, 14/A, ek 3, geçici 2 veya mükerrer 298 biçiminde girin.' })
      return
    }
    if ('fikra' in c) {
      setUyari({ metin: 'Fıkra seçimi desteklenmiyor. Maddenin tamamını açabilirsiniz.', onerilen: c.fikra })
      return
    }
    maddeyeGit(c.anahtar)
  }

  const yol = (m: string) => `/kanun/${kanun.id}/m/${encodeURIComponent(m)}`
  const onceki = i > 0 ? maddeler[i - 1] : null
  const sonraki = i >= 0 && i < maddeler.length - 1 ? maddeler[i + 1] : null

  const form = (
      <form onSubmit={gonder}>
        <label htmlFor="madde-girdi" className="block text-sm font-semibold mb-1.5">
          Maddeye git
        </label>
        <div className="flex">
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
            className="alan flex-1"
          />
          <button type="submit" className="dugme border-l-0">
            Göster
          </button>
        </div>
        {uyari && (
          <div id="madde-uyari" role="alert" className="mt-2 text-sm text-bordo">
            {uyari.metin}{' '}
            {onerilen && (
              <button type="button" className="metin-dugme" onClick={() => maddeyeGit(onerilen)}>
                {maddeEtiketi(onerilen)} metnini aç
              </button>
            )}
          </div>
        )}
      </form>
  )
  const kapsamNotu = (
    <p className="text-sm text-soluk mt-2 mb-0">
      {metin.veri.kismi
        ? `Web paketinde ${sayiBicim(maddeSayisi(maddeler))} madde var (${sayiBicim(metin.veri.toplam_madde) ?? '?'} başlıktan yalnız kayıtlarda geçenler).`
        : `${sayiBicim(maddeSayisi(maddeler))} madde ayrıştırıldı.`}
      {maddeler.some((m) => m.mulga) && ' Mülga maddeler üstü çizili gösterilir.'}
    </p>
  )

  return (
    <div className="okuyucu">
      <MaddeListesi
        maddeler={maddeler}
        secili={secili?.m ?? null}
        yol={yol}
        baslik={metin.veri.kismi ? 'Paketteki maddeler' : 'Bütün maddeler'}
        form={form}
        not={kapsamNotu}
      />
      <div>
      {madde && !secili && (
        <p role="alert" className="text-bordo mt-0 mb-6 max-w-[42rem]">
          {metin.veri.kismi
            ? `${maddeEtiketi(madde)} bu kanunun web paketindeki maddeler arasında yok (paket yalnız kayıtlarda geçen maddeleri içerir). Tam metin için resmî kaynağa bakın.`
            : `${maddeEtiketi(madde)} bu kanunun ayrıştırılmış metninde bulunamadı. Madde mülga olup metinden çıkarılmış ya da ayrıştırıcı başlığı tanımamış olabilir.`}
        </p>
      )}
      {secili && (
        <article id={`madde-${secili.m}`} aria-labelledby="secili-madde-baslik" className="mb-10 max-w-[43rem]">
          <OkumaCubugu konum={`${kanun.no} ${maddeEtiketi(secili.m)}`} ad={adBicim(kanun.ad)} onceki={onceki} sonraki={sonraki} yol={yol} />
          <h3 ref={baslik} tabIndex={-1} id="secili-madde-baslik" className="madde-baslik mt-5 mb-3">
            {maddeEtiketi(secili.m)}
            {secili.b && <span className="font-normal"> · {secili.b}</span>}
            {secili.mulga && <> <span className="mulga-rozet">mülga</span></>}
          </h3>
          <MaddeNotu m={secili.m} ortak={secili.ortak} />
          <div className="hukum-metni">
            {govde.length ? govde.map((p, j) => <p key={j}>{vurguluParagraf(p, kendi, kanun.no)}</p>) : <p className="text-soluk">Metin boş.</p>}
          </div>
          <SayfaDipnotlari notlar={secili.d} belirsiz={secili.d_belirsiz} />
          {sonrakiBaslik.length > 0 && (
            <div className="text-sm text-soluk border-t border-cizgi mt-5 pt-3">
              <span>Sonraki bölümün başlığı (madde metnine dâhil değildir; ayrıştırıcı maddeye eklemiştir):</span>{' '}
              {sonrakiBaslik.join(' · ')}
            </div>
          )}
          <AyniNumaralilar m={secili.m} liste={secili.ayni} govde={(x) => (
            <>
              <div className="hukum-metni">{x.p.map((p, j) => <p key={j}>{vurguluParagraf(p, kendi, kanun.no)}</p>)}</div>
              <SayfaDipnotlari notlar={x.d} belirsiz={x.d_belirsiz} />
            </>
          )} />
          {secili.m === ISLENEMEYEN ? null : kayitDurumu === 'mevcut' ? (
            <MaddeAtiflari madde={secili.m} kendi={kendi} gelen={gelen} />
          ) : (
            <p className="mt-4 mb-0 text-sm text-soluk">
              {kayitDurumu === 'yukleniyor' ? 'Maddeye ait atıflar yükleniyor…' : 'Bu maddenin atıfları kontrol edilemedi.'}
            </p>
          )}
          <nav aria-label="Madde gezinmesi (alt)" className="flex flex-wrap justify-between gap-3 mt-8 yazdirma-gizle">
            {onceki ? <Link className="dugme" to={yol(onceki.m)}>← {maddeEtiketi(onceki.m)}</Link> : <span />}
            {sonraki ? <Link className="dugme" to={yol(sonraki.m)}>{maddeEtiketi(sonraki.m)} →</Link> : <span />}
          </nav>
        </article>
      )}
      {metin.veri.kismi && (
        <p className="text-sm text-soluk mt-0 mb-8 max-w-[42rem]">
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
      {kunye}
      </div>
    </div>
  )
}

function Kunye({ k }: { k: KanunDosyasi }) {
  return (
    <section aria-labelledby="b-kunye" className="border-t-2 border-lacivert pt-3 max-w-[43rem]">
      <h2 id="b-kunye" className="text-lg mb-3">Künye</h2>
      <dl className="kunye-listesi">
        <dt>Durum</dt>
        <dd>
          {KANUN_DURUMU[k.durum] ?? k.durum}
          {KANUN_DURUMU_ACIKLAMA[k.durum] && <span className="text-soluk"> · {KANUN_DURUMU_ACIKLAMA[k.durum]}</span>}
          {k.durum_kaynagi && <span className="text-soluk"> (dayanak: {k.durum_kaynagi})</span>}
        </dd>
        <dt>Tertip</dt>
        <dd>{k.tertip ?? 'bilinmiyor'}</dd>
        <dt>Kabul tarihi</dt>
        <dd className="sayi">{tarihBicim(k.kunye.kabul_tarihi) ?? 'veri yok'}</dd>
        <dt>Resmî Gazete</dt>
        <dd className="sayi">
          {k.kunye.rg_tarihi ? `${tarihBicim(k.kunye.rg_tarihi)}${k.kunye.rg_bitis ? " – " + tarihBicim(k.kunye.rg_bitis) : ""}, sayı ${k.kunye.rg_sayi}` : 'veri yok'}
        </dd>
        {k.kunye.dustur && <><dt>Düstur</dt><dd>{k.kunye.dustur}</dd></>}
        <dt>Hukuk alanı</dt>
        <dd>
          {alanAdi(k.alan)} <span className="text-soluk">(otomatik)</span>
        </dd>
        <dt>Madde</dt>
        <dd className="sayi">
          {k.madde_sayisi !== null ? `${sayiBicim(k.madde_sayisi)} başlık, ${sayiBicim(k.mulga_madde_sayisi) ?? '?'} mülga` : 'veri yok'}
        </dd>
        <dt>Resmî metin</dt>
        <dd>
          {k.url ? (
            <a href={k.url} rel="noopener noreferrer" target="_blank">
              mevzuat.gov.tr’de açın
            </a>
          ) : (
            'bağlantı yok (külliyat dışı ya da mülga)'
          )}
        </dd>
      </dl>
    </section>
  )
}

function Bolum({ id, baslik, dikey, children }: { id: string; baslik: string; dikey?: boolean; children: ReactNode }) {
  return (
    <section aria-labelledby={id} className={dikey ? 'bolum dikey' : 'bolum'}>
      <h2 id={id}>{baslik}</h2>
      <div>{children}</div>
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
      ? `${k.no} sayılı Kanun ${maddeEtiketiCumle(madde)} · MevzuatLean`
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
          <article>
            <header className="mb-7">
              <p className="text-sm text-soluk m-0 mb-1">
                <Link to="/kanun" className="inline-block py-1">Kanun kontrolü</Link> / {k.no}
                {madde && <> / {maddeEtiketi(madde)}</>}
              </p>
              <h1 className={`${madde ? 'text-2xl' : 'text-3xl'} m-0 max-w-[26em]`}>
                <span className="sayi">{k.no}</span> sayılı {k.ad ? adBicim(k.ad) : 'düzenleme (adı bilinmiyor)'}
              </h1>
              <p className="text-sm text-soluk mt-1 mb-0">
                <strong className={k.durum === 'mulga' ? 'text-bordo' : undefined}>{KANUN_DURUMU[k.durum] ?? k.durum}</strong>
                {k.kunye.rg_tarihi && <span className="sayi"> · RG {tarihBicim(k.kunye.rg_tarihi)}</span>}
                {k.url && <> · <a href={k.url} rel="noopener noreferrer" target="_blank" className="inline-block py-1">Resmî metin</a></>}
              </p>
              {ayniNo.length > 0 && (
                <p className="mt-3 mb-0 text-sm max-w-[46rem]">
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

            <section aria-labelledby="b-madde" className="mb-12">
              <h2 id="b-madde" className="sr-only">Madde metni</h2>
              <MaddeGoruntuleyici
                kanun={k}
                madde={madde}
                kaynakKayit={kaynakKayit}
                hedefKayit={hedefKayit}
                kayitDurumu={kayitDurumu}
                kunye={<Kunye k={k} />}
              />
            </section>

            <Bolum id="b-sorunlu" baslik="Sorunlu atıflar">
              {kayitDurumu === 'yukleniyor' ? (
                <Yukleniyor ne="Atıf kayıtları" />
              ) : kayitDurumu === 'hata' ? (
                <div role="alert" className="text-sm">
                  <strong>Atıf kayıtları yüklenemedi.</strong> Sorunlu atıf olup olmadığı şu anda gösterilemiyor.{' '}
                  <button type="button" className="metin-dugme" onClick={yenidenDene}>
                    Yeniden dene
                  </button>
                </div>
              ) : (
                <div className="space-y-8">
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

            <div className="grid gap-x-12 md:grid-cols-2">
              <Bolum dikey id="b-giden" baslik="Kanunun yaptığı atıflar">
                <KenarTablosu satirlar={k.giden_kenarlar} yon="giden" kanunlar={kanunMap} />
                <p className="text-xs text-soluk">
                  Kanunun kendi maddelerine yaptığı atıf: {sayiBicim(k.ic_atif)} (tabloya girmez).
                </p>
                <AtifSayimiNotu />
              </Bolum>
              <Bolum dikey id="b-gelen" baslik="Kanuna yapılan atıflar">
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
                    Mülgalık, madde metnindeki “(Mülga …)” ve “(İptal …)” notlarından otomatik olarak çıkarılır; yalnız bütünüyle
                    kaldırılan ya da iptal edilen maddeler listelenir, mülga fıkra ve bentler gösterilmez.
                    {k.durum === 'mulga' && ' Kanunun kendisi de mülgadır; liste, kanun kaldırılmadan önce çıkarılan maddeleri gösterir.'}
                  </p>
                  <details className="text-xs text-soluk">
                    <summary className="cursor-pointer">Teknik ayrıntı</summary>
                    <p className="m-0 mt-1">
                      İşareti <code>web_veri_uret.py</code> içindeki <code>mulga_madde_mi</code> işlevi maddenin kendi metninden okur.
                      Bulgular ve atıf taraması ayrı bir işlev (<code>scan.isrep</code>) kullanır.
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
                      <Link to={`/bulgu/${y.kimlik}`}>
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
                        {e.id} ({e.rol === 'kaynak' ? 'bu kanunun atfı' : 'bu kanuna atıf'})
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
                      <Link to={`/bulgu/${a.kimlik}`}>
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
                      <Link to={`/bulgu/${t.kimlik}`}>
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
