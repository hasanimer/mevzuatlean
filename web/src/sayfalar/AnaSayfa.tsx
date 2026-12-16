import { Link } from 'react-router-dom'
import KanunAramaKutusu from '../bilesenler/KanunAramaKutusu'
import Sayac from '../bilesenler/Sayac'
import Dagilim from '../bilesenler/Dagilim'
import { HenuzUretilmedi, Yuklemeli } from '../bilesenler/Durum'
import { useVeri } from '../lib/veri'
import type { Meta } from '../lib/tipler'
import { alanRengi } from '../lib/alanlar'
import { adBicim, maddeEtiketi, sayiBicim, zamanBicim } from '../lib/bicim'

/** meta.json'un bu sayfada kullanılan, ortak tiplerde henüz bulunmayan alanları (hepsi isteğe bağlı). */
interface SayacVeri {
  deger: number | null | undefined
  tanim?: string
  kaynak?: string
  payda?: number | null
}
interface OrnekBulgu {
  kimlik: string
  secim_kurali: string
  kaynak_no: string | null
  kaynak_ad: string | null
  kaynak_madde: string | null
  kaynak_baslik: string | null
  hedef_no: string | null
  hedef_ad: string | null
  ayni_kanun: boolean
  hedef_madde: string | null
  hedef_baslik: string | null
  tur_ad: string | null
  mulga_eden: string | null
  oncelik: string | null
  insan: string
}
type MetaEk = Omit<Meta, 'sayaclar'> & {
  sayaclar: Record<string, SayacVeri | undefined>
  dagilim_kumesi?: { toplam: number; aciklama: string; disarida: { kimlik: string; neden: string }[] }
  ornek_bulgu?: OrnekBulgu | null
}

// Dil modeli kararlarının düz Türkçe adları; bilinmeyen kod olduğu gibi yazılır.
const KARAR_SIRASI: [string, string][] = [
  ['gercek_yollamali', 'yollamayla karşılanan'],
  ['gercek_yollamasiz', 'karşılığı bulunamayan'],
  ['sahte', 'gerçek sorun değil (elenen)'],
  ['belirsiz', 'belirsiz'],
]

function kararSatiri(d: Record<string, number>): string {
  const bilinen = new Set(KARAR_SIRASI.map(([k]) => k))
  const parcalar = KARAR_SIRASI.filter(([k]) => d[k] !== undefined).map(([k, ad]) => `${ad} ${sayiBicim(d[k])}`)
  for (const [k, n] of Object.entries(d)) if (!bilinen.has(k)) parcalar.push(`${k} ${sayiBicim(n)}`)
  return parcalar.join(' · ')
}

/** "6111/117" -> "6111 sayılı düzenleme m. 117"; tanınmayan biçim olduğu gibi kalır. */
function kaldiranBicim(s: string): string {
  const m = /^(\d+)\/(.+)$/.exec(s.trim())
  return m ? `${m[1]} sayılı düzenleme, ${maddeEtiketi(m[2])}` : s
}

function KanunListesi({ baslik, liste }: { baslik: string; liste: { no: string; ad?: string }[] | null | undefined }) {
  if (!liste || !liste.length) return null
  return (
    <li>
      {baslik}:{' '}
      {liste.slice(0, 15).map((k, i) => (
        <span key={`${k.no}-${i}`}>
          <Link to={`/kanun/${k.no}`}>{k.no}</Link>
          {k.ad ? ` ${adBicim(k.ad).slice(0, 60)}` : ''}
          {i < Math.min(liste.length, 15) - 1 ? '; ' : ''}
        </span>
      ))}
      {liste.length > 15 && ` ve ${sayiBicim(liste.length - 15)} kanun daha`}
    </li>
  )
}

function SonDegisiklikler({ meta }: { meta: Meta }) {
  const d = meta.son_degisiklikler
  if (!d) {
    return (
      <>
        <HenuzUretilmedi ne="Değişiklik kaydı" dosya={meta.kaynak_durumu.degisiklik?.aciklama ?? 'results/degisiklik/son.json'} />
      </>
    )
  }
  const k = d.karsilastirma
  const s = k.sayilar ?? {}
  return (
    <>
      <p className="text-xs m-0">
        Kanun listesi denetimi: <span className="sayi">{zamanBicim(d.bitis ?? d.baslangic) ?? 'tarih yok'}</span>. Güncel
        listede <span className="sayi">{sayiBicim(s.guncel_liste) ?? 'veri yok'}</span>, külliyat listesinde{' '}
        <span className="sayi">{sayiBicim(s.kulliyat_listesi) ?? 'veri yok'}</span> kanun (bu sayıların taranan kanun
        sayısıyla ilişkisi <Link to="/yontem#y-kapsam">Yöntem</Link> sayfasındadır). Yeni: <span className="sayi">{sayiBicim(s.yeni) ?? '—'}</span>,
        listeden çıkan: <span className="sayi">{sayiBicim(s.cikan) ?? '—'}</span>, adı değişen:{' '}
        <span className="sayi">{sayiBicim(s.ad_degisen) ?? '—'}</span>.
      </p>
      <ul className="text-xs pl-5">
        <KanunListesi baslik="Yeni kanunlar" liste={k.yeni_kanunlar} />
        <KanunListesi baslik="Listeden çıkanlar" liste={k.listeden_cikanlar} />
        <KanunListesi baslik="Adı değişenler" liste={k.ad_degisenler} />
      </ul>
      {k.guncelleme_karsilastirmasi && <p className="text-xs text-soluk m-0">Güncelleme tarihi karşılaştırması: {k.guncelleme_karsilastirmasi}.</p>}
      {d.not_ && <p className="text-xs text-soluk mt-1 mb-0">{d.not_}</p>}
    </>
  )
}

function EkKatmanNotu({ meta }: { meta: Meta }) {
  const e = meta.ek_katman
  if (!e) return null
  const ek = e.ek_okuma
  return (
    <section aria-labelledby="baslik-ek" className="kart-yuzey p-5 border-l-4 border-l-cizgi-guclu">
      <div className="flex flex-wrap items-baseline justify-between gap-2 mb-2.5">
        <h2 id="baslik-ek" className="text-xl m-0">
          Ana taramadan ayrı tutulan kayıtlar
        </h2>
        <Link to="/ek" className="font-mono text-xs uppercase tracking-wider font-medium">
          Ek katmanları görün →
        </Link>
      </div>
      <ul className="text-sm pl-5 m-0 space-y-1.5 text-soluk">
        <li>
          Ek taramada{' '}
          {ek.durum === 'mevcut' && ek.ozet ? (
            <>
              <strong className="sayi text-metin">{sayiBicim(ek.ozet.okunan)}</strong> aday okundu,{' '}
              <strong className="sayi text-metin">{sayiBicim(ek.ozet.kabul)}</strong> kayıt otomatik denetimden geçti. İnsan incelemesi ayrıca kaydedilir.
            </>
          ) : (
            <span className="text-bordo">kabul dosyası henüz üretilmedi</span>
          )}
        </li>
        <li>
          Kanun dışı normlarda (KHK, CBK, yönetmelik, tüzük) doğrulanmamış aday:{' '}
          {e.genis.durum === 'mevcut' ? (
            <>
              <strong className="sayi text-metin">{sayiBicim(e.genis.aday) ?? 'veri yok'}</strong> (eleme politikasından geçen{' '}
              <strong className="sayi text-metin">{sayiBicim(e.genis.politika_sonrasi_kalan) ?? 'veri yok'}</strong>).
            </>
          ) : (
            <span className="text-bordo">henüz üretilmedi</span>
          )}
        </li>
      </ul>
    </section>
  )
}

function OrnekBulguKarti({ o }: { o: OrnekBulgu }) {
  const kaynak = `${o.kaynak_no} sayılı ${adBicim(o.kaynak_ad) || 'kanun'} ${maddeEtiketi(o.kaynak_madde)}`
  const hedef = o.ayni_kanun ? `aynı Kanunun ${maddeEtiketi(o.hedef_madde)}` : `${o.hedef_no} sayılı ${adBicim(o.hedef_ad) || 'düzenleme'} ${maddeEtiketi(o.hedef_madde)}`
  return (
    <section aria-labelledby="baslik-ornek" className="kart-yuzey overflow-hidden border-t-2 border-t-bordo">
      <div className="px-5 py-3 bg-yuzey-2/55 border-b border-cizgi flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2.5">
          <span className="inline-block size-2 rounded-full bg-bordo" aria-hidden="true" />
          <h2 id="baslik-ornek" className="font-mono text-xs uppercase tracking-[0.11em] font-semibold m-0 text-metin">
            Örnek bulgu
          </h2>
          <span className="font-mono text-xs px-2 py-0.5 rounded bg-bordo-zemin text-bordo font-semibold">
            {o.kimlik}
          </span>
        </div>
        <div className="flex flex-wrap items-center gap-1.5 font-mono text-[0.72rem] text-soluk">
          <span className="px-2 py-0.5 rounded-full bg-yuzey border border-cizgi">
            Sorun türü: {o.tur_ad ?? 'bilinmiyor'}
          </span>
          <span className="px-2 py-0.5 rounded-full bg-yuzey border border-cizgi">
            İnceleme önceliği: {o.oncelik ?? 'bilinmiyor'}
          </span>
          <span className="px-2 py-0.5 rounded-full bg-yuzey border border-cizgi">
            İnsan incelemesi: {o.insan === 'incelenmedi' ? 'yapılmadı' : o.insan}
          </span>
        </div>
      </div>

      <div className="p-5 sm:p-6 space-y-4">
        {/* Görsel Kaynak → Hedef Köprüsü */}
        <div className="grid sm:grid-cols-[1fr_auto_1fr] items-center gap-3 p-3.5 rounded-xl bg-zemin/75 border border-cizgi" aria-hidden="true">
          <div className="rounded-lg bg-yuzey border border-cizgi px-3.5 py-2.5">
            <span className="block font-mono text-[0.68rem] uppercase tracking-wider text-soluk">Atfı yapan hüküm</span>
            <span className="block font-serif text-base font-medium text-lacivert mt-0.5">
              {o.kaynak_no} SK · {maddeEtiketi(o.kaynak_madde)}
            </span>
          </div>
          <div className="flex items-center justify-center text-bordo font-mono text-xs font-semibold gap-1">
            <span className="hidden sm:inline">atıf</span>
            <span className="text-base leading-none">→</span>
          </div>
          <div className="rounded-lg bg-bordo-zemin/45 border border-bordo/35 px-3.5 py-2.5">
            <span className="flex items-center justify-between gap-2 font-mono text-[0.68rem] uppercase tracking-wider text-bordo">
              <span>Hedef hüküm</span>
              <span className="px-1.5 py-0.5 rounded bg-bordo text-zemin text-[0.62rem] font-semibold">MÜLGA</span>
            </span>
            <span className="block font-serif text-base font-medium text-metin mt-0.5">
              {o.ayni_kanun ? o.kaynak_no : o.hedef_no} SK · {maddeEtiketi(o.hedef_madde)}
            </span>
          </div>
        </div>

        <p className="mt-0 mb-0 text-[0.98rem] leading-relaxed text-metin max-w-prose">
          {kaynak}
          {o.kaynak_baslik ? ` (${o.kaynak_baslik})` : ''}, {hedef}
          {o.hedef_baslik ? ` (${o.hedef_baslik})` : ''} hükmüne atıf yapıyor. Taranan metinde hedef madde mülga görünüyor
          {o.mulga_eden ? ` (kaldıran: ${kaldiranBicim(o.mulga_eden)})` : ''}. Taramada bu atfı yeni bir hükme yönlendiren bir yollama bulunamadı. İncelenen metinlerin dışında böyle bir hüküm bulunabilir.
        </p>

        <div className="flex flex-wrap items-center gap-3 pt-1">
          <Link
            to={`/bulgu/${o.kimlik}`}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-lacivert text-zemin text-sm font-semibold no-underline hover:bg-lacivert-acik hover:text-zemin transition-colors"
          >
            Kaydın ayrıntısını görün ({o.kimlik}) →
          </Link>
          <Link
            to={`/kanun/${o.kaynak_no}`}
            className="inline-flex items-center px-3 py-2 rounded-lg border border-cizgi bg-yuzey text-sm font-medium no-underline hover:border-lacivert-acik transition-colors"
          >
            {o.kaynak_no} sayılı Kanundaki bütün kayıtlar
          </Link>
          <Link to="/indir" className="text-sm">
            Bütün kayıtları indirin
          </Link>
        </div>

        <p className="text-xs text-soluk mt-0 mb-0 pt-3 border-t border-cizgi/70">
          Nasıl seçildi? {o.secim_kurali}
        </p>
      </div>
    </section>
  )
}

function OranCubugu({ a, b, etiketA, etiketB }: { a: number; b: number; etiketA: string; etiketB: string }) {
  const toplam = a + b
  if (toplam <= 0) return null
  const pA = (a / toplam) * 100
  const pB = (b / toplam) * 100
  return (
    <div className="mt-3" aria-hidden="true">
      <div className="h-2 w-full rounded-full bg-yuzey-2 overflow-hidden flex gap-0.5">
        <div className="h-full bg-lacivert-acik rounded-l-full" style={{ width: `${pA}%` }} title={etiketA} />
        <div className="h-full bg-bordo rounded-r-full" style={{ width: `${pB}%` }} title={etiketB} />
      </div>
    </div>
  )
}

export default function AnaSayfa() {
  const ozet = useVeri<{ mevcut: boolean; listede: number; metin_erisim: number; eksik: number; ayristirilan: number; aday: number; bulgu: number; teorem: number; insan: number; ayrilik: number }>('yonetmelik/ozet.json')
  const y = ozet.durum === 'mevcut' && ozet.veri.mevcut ? ozet.veri : null
  const meta = useVeri<Meta>('meta.json')
  const m0 = meta.durum === 'mevcut' ? (meta.veri as unknown as MetaEk) : null
  const taranan = sayiBicim(m0?.sayaclar.taranan_duzenleme?.deger)
  const insan = m0?.sayaclar.insan_incelemesi?.deger
  const elenen = sayiBicim(m0?.karar_dagilimi?.sahte)
  return (
    <div className="space-y-11 giris-anim">
      {/* Editoryal Üst Şerit */}
      <div
        className="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-cizgi font-mono text-[0.7rem] uppercase tracking-[0.11em] text-soluk"
        aria-hidden="true"
      >
        <span className="inline-flex items-center gap-2">
          <span className="inline-block size-2 bg-bordo" />
          <span>Biçimsel Doğrulama · Lean 4</span>
        </span>
        <span className="hidden sm:inline">Türk Mevzuatı Külliyatı · Açık Veri Arşivi</span>
      </div>

      {/* Kahraman (Hero) Alanı */}
      <section aria-labelledby="baslik-giris" className="grid gap-7 lg:gap-10 lg:grid-cols-[minmax(0,1.45fr)_minmax(280px,0.95fr)] items-start">
        <div>
          <h1 id="baslik-giris" className="text-3xl sm:text-[2.75rem] leading-[1.08] tracking-[-0.025em] m-0 mb-3 text-metin">
            Mevzuatta <em className="italic font-normal text-lacivert-acik">atıf</em> ve yürürlük denetimi
          </h1>
          <p className="mt-0 mb-5 text-base sm:text-[1.06rem] leading-relaxed text-soluk max-w-[54ch]">
            Bir madde yürürlükten kalkınca ona yapılan atıflar ne olur?{' '}
            {taranan ? `Taranan ${taranan} kanunda` : 'Kanun metinlerinde'} atfın kaynağını, hedefini ve varsa yeni hükme yönlendiren yollamayı inceleyin.
          </p>
          <KanunAramaKutusu buyuk />
        </div>

        {/* Editoryal Okuma Notu (Kolofon Kartı) */}
        <aside
          className="kart-yuzey border-t-2 border-t-bordo p-5 text-sm text-soluk"
          aria-label="Okuma notu"
        >
          <p className="font-mono text-[0.68rem] uppercase tracking-[0.12em] text-bordo font-semibold mt-0 mb-2">
            Okuma ve doğrulama notu
          </p>
          <p className="mt-0 mb-2.5 leading-relaxed">
            <strong className="text-metin block mb-1 font-semibold">
              {insan === 0
                ? 'Kayıtları henüz bir hukukçu incelemedi.'
                : insan
                  ? `${sayiBicim(insan)} kayıt insan incelemesinden geçti.`
                  : 'İnsan incelemesi durumunu kayıt sayfasından kontrol edin.'}
            </strong>
            Bulgular araştırma amaçlıdır. Alıntı yapmadan önce ilgili maddeyi resmî metinden doğrulayın.
          </p>
          <details className="border-t border-cizgi/80 pt-2.5">
            <summary className="cursor-pointer text-lacivert-acik font-medium py-0.5 hover:text-bordo">
              Sonuçlar nasıl değerlendirilmeli?
            </summary>
            <p className="my-2 text-xs leading-relaxed">
              Doğru bulgu oranı henüz ölçülmedi ve elenen{elenen ? ` ${elenen}` : ''} aday da insan tarafından denetlenmedi.
            </p>
            <p className="my-2 text-xs leading-relaxed">
              Lean, kanıtları bilgisayarın adım adım denetlediği bir biçimsel doğrulama aracıdır. Bu projede hedef
              hükmün ayrıştırılan metinde mülga göründüğünü veya bulunamadığını ve kayıtlarda atfa uyan bir yollama
              olup olmadığını denetler.
            </p>
            <p className="my-2 text-xs leading-relaxed">
              Lean metnin doğru ayrıştırıldığını, atfın hukuki etkisini, yollama hükmünün gerçekten bulunmadığını
              veya Anayasa Mahkemesi kararlarının etkisini kanıtlamaz.
            </p>
          </details>
          <div className="mt-3 pt-2.5 border-t border-cizgi/80 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs font-mono">
            <Link to="/yontem">Yöntem ve sınırlılıklar</Link>
            <span aria-hidden="true">·</span>
            <Link to="/indir">Veriyi indirin</Link>
          </div>
        </aside>
      </section>

      {/* İki Sütunlu Keşif ve Yönetmelik Bento Şeridi */}
      <div className={`grid gap-6 ${y ? 'lg:grid-cols-2' : ''}`}>
        <section aria-labelledby="baslik-izle" className="renkli-bolum [--aksan:var(--inceleme)] flex flex-col justify-between gap-4">
          <div>
            <span className="font-mono text-[0.68rem] uppercase tracking-[0.12em] text-[var(--inceleme)] font-semibold">
              Etkileşimli örnek
            </span>
            <h2 id="baslik-izle" className="text-xl sm:text-2xl mt-1 mb-2.5">Bir atfı izleyin</h2>
            <p className="mt-0 mb-2 text-sm sm:text-[0.95rem] leading-relaxed">
              298 sayılı Kanun’un <Link to="/kanun/298/m/109">109. maddesindeki</Link> atfı bulun.
              Ardından <Link to="/kanun/298/m/84">84. maddedeki</Link> yürürlükten kaldırma notunu okuyun.
            </p>
            <p className="text-sm text-soluk mb-0 leading-relaxed">
              Kararnamelerdeki atıflar için <Link to="/cbk/1/m/10">1 sayılı CBK’nın 10. maddesini</Link> açın.
              Lean kanıtı, atıf kaydını ve hedef maddenin dizindeki durumunu denetler.
            </p>
          </div>

          {/* Görsel Atıf Akışı Şeması */}
          <svg className="w-full h-auto mt-1" viewBox="0 0 460 88" fill="none" aria-hidden="true">
            <line x1="126" y1="44" x2="176" y2="44" stroke="var(--cizgi-guclu)" strokeWidth="1.5" strokeDasharray="3 3" />
            <line x1="304" y1="44" x2="344" y2="44" stroke="var(--inceleme)" strokeWidth="1.5" />

            <rect x="2" y="14" width="124" height="60" rx="8" fill="var(--yuzey)" stroke="var(--cizgi-guclu)" strokeWidth="1.2" />
            <text x="14" y="36" fill="var(--soluk)" fontFamily="var(--font-mono)" fontSize="9.5" letterSpacing="0.05em">298 SK · M. 109</text>
            <text x="14" y="56" fill="var(--metin)" fontFamily="var(--font-sans)" fontSize="12" fontWeight="600">Yürürlükte atıf</text>

            <rect x="176" y="14" width="128" height="60" rx="8" fill="var(--bordo-zemin)" stroke="var(--bordo)" strokeWidth="1.2" />
            <text x="188" y="36" fill="var(--bordo)" fontFamily="var(--font-mono)" fontSize="9.5" letterSpacing="0.05em">298 SK · M. 84</text>
            <text x="188" y="56" fill="var(--metin)" fontFamily="var(--font-sans)" fontSize="12" fontWeight="600">Hedef mülga</text>

            <rect x="344" y="14" width="114" height="60" rx="8" fill="var(--yuzey)" stroke="var(--inceleme)" strokeWidth="1.3" />
            <text x="356" y="36" fill="var(--inceleme)" fontFamily="var(--font-mono)" fontSize="9.5" letterSpacing="0.05em">LEAN 4 KANIT</text>
            <text x="356" y="56" fill="var(--metin)" fontFamily="var(--font-sans)" fontSize="12" fontWeight="600">Denetlendi ✓</text>

            <circle cx="126" cy="44" r="3.5" fill="var(--lacivert)" />
            <circle cx="176" cy="44" r="3.5" fill="var(--bordo)" />
            <circle cx="344" cy="44" r="3.5" fill="var(--inceleme)" />
          </svg>
        </section>

        {y && (
          <section className="renkli-bolum [--aksan:var(--giden)] flex flex-col justify-between gap-4">
            <div>
              <span className="font-mono text-[0.68rem] uppercase tracking-[0.12em] text-[var(--giden)] font-semibold">
                İkincil mevzuat katmanı
              </span>
              <h2 className="text-xl sm:text-2xl mt-1 mb-2.5">
                <Link to="/yonetmelik" className="no-underline hover:underline">Yönetmelikler →</Link>
              </h2>
              <p className="mt-0 mb-2 text-sm sm:text-[0.95rem] leading-relaxed">
                <strong className="sayi">{sayiBicim(y.listede)}</strong> yönetmeliğin{' '}
                <strong className="sayi">{sayiBicim(y.metin_erisim)}</strong> tanesine erişildi.{' '}
                <strong className="sayi">{sayiBicim(y.ayristirilan)}</strong> metin ayrıştırıldı.{' '}
                <strong className="text-bordo">{y.eksik} metin eksik.</strong>
              </p>
              <p className="text-sm text-soluk mb-0 leading-relaxed">
                Kanun bulgularından ayrı izlenir. <span className="sayi">{sayiBicim(y.aday)}</span> doğrulanmamış aday,{' '}
                <span className="sayi">{y.bulgu}</span> dil modeli bulgusu ({y.ayrilik} görüş ayrılığı),{' '}
                <strong className="text-[var(--inceleme)]">{y.teorem} Lean teoremi</strong> ve {y.insan} insan incelemesi.
              </p>
            </div>

            {y.listede > 0 && (
              <div className="pt-2 border-t border-cizgi/70 space-y-2" aria-hidden="true">
                <div className="flex justify-between font-mono text-[0.7rem] text-soluk">
                  <span>Metin erişimi ve ayrıştırma</span>
                  <span className="sayi text-metin font-semibold">
                    %{((y.ayristirilan / y.listede) * 100).toLocaleString('tr-TR', { maximumFractionDigits: 1 })}
                  </span>
                </div>
                <div className="h-2 rounded-full bg-yuzey-2 overflow-hidden flex">
                  <div
                    className="h-full bg-[var(--giden)] rounded-l-full"
                    style={{ width: `${Math.min(100, (y.ayristirilan / y.listede) * 100)}%` }}
                  />
                  {y.eksik > 0 && (
                    <div
                      className="h-full bg-bordo/70"
                      style={{ width: `${Math.min(100, (y.eksik / y.listede) * 100)}%` }}
                    />
                  )}
                </div>
              </div>
            )}
          </section>
        )}
      </div>

      <Yuklemeli y={meta} ne="Özet veri" yok={<HenuzUretilmedi ne="Özet veri" dosya="web/public/veri/meta.json" />}>
        {(m) => {
          const e = m as unknown as MetaEk
          const s = e.sayaclar
          const yollamali = s.yollamali?.deger
          const yollamasiz = s.yollamasiz?.deger
          const sorunlu = s.sorunlu_aday?.deger
          const taramaToplam = typeof yollamali === 'number' && typeof yollamasiz === 'number' ? yollamali + yollamasiz : null
          const elle = typeof sorunlu === 'number' && taramaToplam !== null ? sorunlu - taramaToplam : null
          const disarida = e.dagilim_kumesi?.disarida ?? []
          const kumeNotu = [
            sayiBicim(e.dagilim_kumesi?.toplam ?? sorunlu) ? `Toplam ${sayiBicim(e.dagilim_kumesi?.toplam ?? sorunlu)} kayıt; oranlar bu toplam üzerindendir.` : '',
            e.dagilim_kumesi?.aciklama ?? '',
            disarida.length
              ? `Belirsiz sayılan ${disarida.map((d) => d.kimlik).join(', ')} ${disarida.length > 1 ? 'kayıtları' : 'kaydı'} bu toplama girmez.`
              : '',
          ]
            .filter(Boolean)
            .join(' ')
          const kaynaklar = Object.entries(s).filter(([, v]) => v?.kaynak || v?.tanim)
          return (
            <>
              <section aria-labelledby="baslik-sayac">
                <div className="bolum-cizgi-baslik">
                  <h2 id="baslik-sayac">Kanun taramasının sonuçları</h2>
                  <span className="font-mono text-xs text-soluk hidden sm:inline">
                    Külliyat tarihi: {m.kulliyat_tarihi ?? 'bilinmiyor'}
                  </span>
                </div>

                <div className="grid gap-6 lg:grid-cols-2 lg:gap-8">
                  <section aria-labelledby="baslik-adaylar" className="kart-yuzey p-5 flex flex-col justify-between">
                    <div>
                      <h3 id="baslik-adaylar" className="text-lg mt-0 mb-3.5 text-metin">Adayların kaynağı</h3>
                      <dl className="grid grid-cols-2 gap-3.5 m-0">
                        <Sayac baslik="İncelenen atıf" deger={s.incelenen_atif?.deger} />
                        <Sayac baslik="Sorunlu atıf adayı" deger={sorunlu} />
                      </dl>
                    </div>
                    {elle !== null && (elle < 0 ? (
                      <p className="text-sm text-bordo mt-3.5 mb-0">Tarama kayıtlarının sayısı toplam aday sayısını aşıyor.</p>
                    ) : (
                      <div className="mt-4 pt-3.5 border-t border-cizgi/80">
                        {taramaToplam !== null && (
                          <OranCubugu a={taramaToplam} b={elle} etiketA="Otomatik tarama" etiketB="Elle derlenen" />
                        )}
                        <p className="text-sm text-soluk mt-2.5 mb-0 leading-relaxed">
                          <strong className="font-mono text-xs sayi text-metin inline-block px-2 py-0.5 rounded bg-yuzey-2 mr-2">
                            {sayiBicim(sorunlu)} = {sayiBicim(taramaToplam)} + {sayiBicim(elle)}
                          </strong>
                          Otomatik taramada {sayiBicim(taramaToplam)} aday bulundu. Tarama öncesinde {sayiBicim(elle)} kayıt elle derlendi.
                        </p>
                      </div>
                    ))}
                  </section>

                  <section aria-labelledby="baslik-yollama" className="kart-yuzey p-5 flex flex-col justify-between">
                    <div>
                      <h3 id="baslik-yollama" className="text-lg mt-0 mb-3.5 text-metin">Otomatik taramada yollama</h3>
                      <dl className="grid grid-cols-2 gap-3.5 m-0">
                        <Sayac baslik="Yollama hükmü tespit edilen" deger={yollamali} />
                        <Sayac baslik="Yollama hükmü tespit edilemeyen" deger={yollamasiz} vurgu />
                      </dl>
                    </div>
                    {taramaToplam !== null && (
                      <div className="mt-4 pt-3.5 border-t border-cizgi/80">
                        {typeof yollamali === 'number' && typeof yollamasiz === 'number' && (
                          <OranCubugu a={yollamali} b={yollamasiz} etiketA="Yollamalı" etiketB="Yollamasız" />
                        )}
                        <p className="text-sm text-soluk mt-2.5 mb-0 leading-relaxed">
                          <strong className="font-mono text-xs sayi text-metin inline-block px-2 py-0.5 rounded bg-yuzey-2 mr-2">
                            {sayiBicim(taramaToplam)} = {sayiBicim(yollamali)} + {sayiBicim(yollamasiz)}
                          </strong>
                          {sayiBicim(yollamali)} adayda yollama hükmü bulundu, {sayiBicim(yollamasiz)} adayda tespit edilemedi.
                          {elle !== null && elle > 0 && ' Elle derlenen kayıtlar bu ayrıma girmez.'}
                        </p>
                      </div>
                    )}
                  </section>
                </div>

                <div className="mt-5 px-4 py-3 rounded-xl bg-yuzey-2/55 border border-cizgi text-sm">
                  <p className="mt-0 mb-1.5 text-metin">
                    Bir yollama hükmünün bulunması, incelenen atfı kapsadığını göstermez. Tespit edilememesi de
                    böyle bir hükmün bulunmadığını kanıtlamaz.
                  </p>
                  <details className="text-sm text-soluk">
                    <summary className="cursor-pointer text-lacivert-acik font-medium py-0.5 hover:text-bordo">
                      Yollama nedir ve adaylar nasıl belirlendi?
                    </summary>
                    <p className="max-w-prose my-2">
                      Yollama, eski bir kanunu kaldıran yeni kanunun, eski kanuna yapılan atıfları kendi maddelerine
                      yönlendiren genel hükmüdür (ör. 5510 sayılı Kanun m. 104). Elle derlenen kayıtların yollama
                      bilgilerini kayıt sayfalarında bulabilirsiniz.
                    </p>
                    <p className="max-w-prose my-2">
                      Kodla bulunan ham aday sayısı <span className="sayi">{sayiBicim(m.ham_aday) ?? 'veri yok'}</span>.
                      Dil modelinin okuduğu aday sayısı <span className="sayi">{sayiBicim(m.okunan_aday) ?? 'veri yok'}</span>.
                    </p>
                    <p className="max-w-prose my-2">{Object.keys(m.karar_dagilimi ?? {}).length ? kararSatiri(m.karar_dagilimi) : 'veri yok'}</p>
                  </details>
                </div>

                <dl className="grid gap-4 sm:grid-cols-3 m-0 mt-6">
                  <Sayac baslik="Taranan kanun" deger={s.taranan_duzenleme?.deger} />
                  <Sayac baslik="Lean önermesi bağlanan kayıt" deger={s.lean_kayit?.deger} payda={s.lean_kayit?.payda} />
                  <Sayac baslik="İnsan tarafından incelenen kayıt" deger={s.insan_incelemesi?.deger} />
                </dl>
                <p className="font-mono text-xs text-soluk mt-4 mb-0">
                  Son veri üretimi: {zamanBicim(m.uretim_zamani) ?? 'bilinmiyor'} · Kanun metinlerinin indirildiği tarih:{' '}
                  {m.kulliyat_tarihi ?? 'bilinmiyor'}
                </p>
              </section>

              {e.ornek_bulgu && <OrnekBulguKarti o={e.ornek_bulgu} />}

              <EkKatmanNotu meta={m} />

              <section aria-labelledby="baslik-dagilim">
                <div className="bolum-cizgi-baslik">
                  <h2 id="baslik-dagilim">Dağılımlar</h2>
                  <span className="font-mono text-xs text-soluk">Hukuk alanı ve sorun türü</span>
                </div>
                <div className="grid gap-6 md:grid-cols-2">
                  <Dagilim
                    baslik="Hukuk alanlarına göre (atfı yapan kanun)"
                    satirlar={m.dagilim.alan.map((d) => ({ ad: d.ad, sayi: d.sayi, renk: alanRengi(d.anahtar) }))}
                    beklenenToplam={sorunlu}
                    aciklama={`${kumeNotu} Alan ataması kanun adına bakılarak otomatik yapılır; hukuki bir sınıflandırma değildir (yöntemi Yöntem sayfasında).`}
                  />
                  <Dagilim
                    baslik="Sorun türlerine göre"
                    satirlar={m.dagilim.sorun_turu.map((d) => ({ ad: d.ad, sayi: d.sayi }))}
                    beklenenToplam={sorunlu}
                    aciklama={kumeNotu}
                  />
                </div>
              </section>

              <details className="kart-yuzey px-5 py-3.5">
                <summary className="cursor-pointer font-mono text-xs uppercase tracking-[0.1em] font-semibold text-metin">
                  Teknik ayrıntılar
                </summary>
                <div className="mt-4 pt-3 border-t border-cizgi space-y-5 text-sm">
                  <section aria-labelledby="baslik-surum">
                    <h3 id="baslik-surum" className="text-base mt-0 mb-1">
                      Veri sürümü
                    </h3>
                    <p className="text-xs m-0">
                      Üretim zamanı: <span className="sayi">{zamanBicim(m.uretim_zamani) ?? 'veri yok'}</span>
                      {m.commit && (
                        <>
                          {' '}· commit <code className="font-mono">{m.commit.slice(0, 7)}</code>
                        </>
                      )}
                      {m.dal && <> · dal <code className="font-mono">{m.dal}</code></>}
                    </p>
                  </section>
                  <section aria-labelledby="baslik-sayac-kaynak">
                    <h3 id="baslik-sayac-kaynak" className="text-base mt-0 mb-1">
                      Sayaçların tanımları ve kaynak dosyaları
                    </h3>
                    <ul className="text-xs pl-5 m-0">
                      {kaynaklar.map(([k, v]) => (
                        <li key={k}>
                          <code className="font-mono">{k}</code>
                          {v?.kaynak && <> · <code className="font-mono">{v.kaynak}</code></>}
                          {v?.tanim && <p className="mt-1 mb-2 max-w-prose">{v.tanim}</p>}
                        </li>
                      ))}
                    </ul>
                  </section>
                  <section aria-labelledby="baslik-degisiklik">
                    <h3 id="baslik-degisiklik" className="text-base mt-0 mb-1">
                      Son değişiklikler
                    </h3>
                    <SonDegisiklikler meta={m} />
                  </section>
                  <section aria-labelledby="baslik-kaynak">
                    <h3 id="baslik-kaynak" className="text-base mt-0 mb-1">
                      Veri bileşenlerinin durumu
                    </h3>
                    <ul className="text-xs grid sm:grid-cols-2 gap-x-6 pl-5 m-0">
                      {Object.entries(m.kaynak_durumu).map(([k, v]) => (
                        <li key={k}>
                          <code className="font-mono text-xs">{v.aciklama ?? k}</code>:{' '}
                          {v.durum === 'mevcut' ? 'mevcut' : <span className="text-bordo">henüz üretilmedi</span>}
                        </li>
                      ))}
                    </ul>
                  </section>
                </div>
              </details>
            </>
          )
        }}
      </Yuklemeli>
    </div>
  )
}
