import { Link } from 'react-router-dom'
import KanunAramaKutusu from '../bilesenler/KanunAramaKutusu'
import Sayac from '../bilesenler/Sayac'
import Dagilim from '../bilesenler/Dagilim'
import { HenuzUretilmedi, Yuklemeli } from '../bilesenler/Durum'
import { useVeri } from '../lib/veri'
import type { Meta } from '../lib/tipler'
import { KISALTMALAR } from '../lib/kisaltmalar'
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
      <p className="text-sm m-0">
        Kanun listesi denetimi: <span className="sayi">{zamanBicim(d.bitis ?? d.baslangic) ?? 'tarih yok'}</span>. Güncel
        listede <span className="sayi">{sayiBicim(s.guncel_liste) ?? 'veri yok'}</span>, külliyat listesinde{' '}
        <span className="sayi">{sayiBicim(s.kulliyat_listesi) ?? 'veri yok'}</span> kanun (bu sayıların taranan kanun
        sayısıyla ilişkisi <Link to="/yontem#y-kapsam">Yöntem</Link> sayfasındadır). Yeni: <span className="sayi">{sayiBicim(s.yeni) ?? '—'}</span>,
        listeden çıkan: <span className="sayi">{sayiBicim(s.cikan) ?? '—'}</span>, adı değişen:{' '}
        <span className="sayi">{sayiBicim(s.ad_degisen) ?? '—'}</span>.
      </p>
      <ul className="text-sm pl-5">
        <KanunListesi baslik="Yeni kanunlar" liste={k.yeni_kanunlar} />
        <KanunListesi baslik="Listeden çıkanlar" liste={k.listeden_cikanlar} />
        <KanunListesi baslik="Adı değişenler" liste={k.ad_degisenler} />
      </ul>
      {k.guncelleme_karsilastirmasi && <p className="text-sm text-soluk m-0">Güncelleme tarihi karşılaştırması: {k.guncelleme_karsilastirmasi}.</p>}
      {d.not_ && <p className="text-sm text-soluk mt-1 mb-0">{d.not_}</p>}
    </>
  )
}

function EkKatmanNotu({ meta }: { meta: Meta }) {
  const e = meta.ek_katman
  if (!e) return null
  const ek = e.ek_okuma
  return (
    <section aria-labelledby="baslik-ek">
      <h2 id="baslik-ek" className="text-lg">Ana taramadan ayrı tutulan kayıtlar</h2>
      <ul className="pl-5 text-sm space-y-1.5 max-w-[46rem]">
        <li>
          Ek taramada{' '}
          {ek.durum === 'mevcut' && ek.ozet ? (
            <>
              <strong className="sayi">{sayiBicim(ek.ozet.okunan)}</strong> aday okundu,{' '}
              <strong className="sayi">{sayiBicim(ek.ozet.kabul)}</strong> kayıt otomatik denetimden geçti. İnsan incelemesi ayrıca kaydedilir.
            </>
          ) : (
            <span className="text-bordo">kabul dosyası henüz üretilmedi</span>
          )}
        </li>
        <li>
          Kanun dışı normlarda (KHK, CBK, yönetmelik, tüzük) doğrulanmamış aday:{' '}
          {e.genis.durum === 'mevcut' ? (
            <>
              <strong className="sayi">{sayiBicim(e.genis.aday) ?? 'veri yok'}</strong> (eleme politikasından geçen{' '}
              <strong className="sayi">{sayiBicim(e.genis.politika_sonrasi_kalan) ?? 'veri yok'}</strong>).
            </>
          ) : (
            <span className="text-bordo">henüz üretilmedi</span>
          )}
        </li>
      </ul>
      <p className="text-sm"><Link to="/ek">Ek katmanları görün</Link></p>
    </section>
  )
}

function OrnekBulguKarti({ o }: { o: OrnekBulgu }) {
  const kaynak = `${o.kaynak_no} sayılı ${adBicim(o.kaynak_ad) || 'kanun'} ${maddeEtiketi(o.kaynak_madde)}`
  const hedef = o.ayni_kanun ? `aynı Kanunun ${maddeEtiketi(o.hedef_madde)}` : `${o.hedef_no} sayılı ${adBicim(o.hedef_ad) || 'düzenleme'} ${maddeEtiketi(o.hedef_madde)}`
  return (
    <section aria-labelledby="baslik-ornek" className="bolum-ana">
      <h2 id="baslik-ornek" className="text-2xl">Örnek bulgu</h2>
      <div className="grid gap-x-16 gap-y-6 lg:grid-cols-[minmax(0,1fr)_19rem] items-start">
      <div>
      <div className="grid sm:grid-cols-[auto_auto_1fr] gap-x-8 gap-y-3 items-end mt-4" aria-hidden="true">
        <p className="m-0 leading-tight">
          <span className="block text-sm text-soluk mb-1">Atfı yapan hüküm</span>
          <span className="text-2xl font-bold text-lacivert sayi">{o.kaynak_no} SK {maddeEtiketi(o.kaynak_madde)}</span>
        </p>
        <span className="text-2xl text-soluk leading-tight hidden sm:block">→</span>
        <p className="m-0 leading-tight">
          <span className="block text-sm text-soluk mb-1">Hedef hüküm</span>
          <span className="text-2xl font-bold text-lacivert sayi">{o.ayni_kanun ? o.kaynak_no : o.hedef_no} SK {maddeEtiketi(o.hedef_madde)}</span>{' '}
          <span className="mulga-rozet ml-1">mülga</span>
        </p>
      </div>
      <p className="mt-4 mb-0 font-serif text-lg max-w-[40em]">
        {kaynak}
        {o.kaynak_baslik ? ` (${o.kaynak_baslik})` : ''}, {hedef}
        {o.hedef_baslik ? ` (${o.hedef_baslik})` : ''} hükmüne atıf yapıyor. Taranan metinde hedef madde mülga görünüyor
        {o.mulga_eden ? ` (kaldıran: ${kaldiranBicim(o.mulga_eden)})` : ''}. Taramada bu atfı yeni bir hükme yönlendiren bir yollama bulunamadı. İncelenen metinlerin dışında böyle bir hüküm bulunabilir.
      </p>
      <p className="flex flex-wrap items-center gap-x-6 gap-y-1">
        <Link to={`/bulgu/${o.kimlik}`} className="dugme">Kaydın ayrıntısını görün ({o.kimlik})</Link>
        <Link to={`/kanun/${o.kaynak_no}`} className="py-2">{o.kaynak_no} sayılı Kanundaki bütün kayıtlar</Link>
        <Link to="/indir" className="py-2">Bütün kayıtları indirin</Link>
      </p>
      </div>
      <dl className="kunye-listesi border-t border-cizgi pt-3 mt-0 lg:mt-4">
        <dt>Sorun türü</dt><dd>{o.tur_ad ?? 'bilinmiyor'}</dd>
        <dt>İnceleme önceliği</dt><dd>{o.oncelik ?? 'bilinmiyor'}</dd>
        <dt>İnsan incelemesi</dt><dd>{o.insan === 'incelenmedi' ? 'yapılmadı' : o.insan}</dd>
      </dl>
      </div>
      <p className="text-sm text-soluk max-w-[52rem]">Nasıl seçildi? {o.secim_kurali}</p>
    </section>
  )
}

/** İki parçalı oran çubuğu; parçaların adı ve sayısı çubuğun altında yazılır, metin ayrıca açıklar. */
function OranCubugu({ a, b, etiketA, etiketB, renkB }: { a: number; b: number; etiketA: string; etiketB: string; renkB: string }) {
  const toplam = a + b
  if (toplam <= 0) return null
  return (
    <div className="mt-4 text-sm" aria-hidden="true">
      <div className="h-5 flex gap-0.5">
        <div className="bg-[var(--notr-dolgu)]" style={{ width: `${(a / toplam) * 100}%` }} />
        <div style={{ width: `${(b / toplam) * 100}%`, background: renkB }} />
      </div>
      <div className="flex justify-between gap-4 mt-1">
        <span>{etiketA} <strong className="sayi">{sayiBicim(a)}</strong></span>
        <span className="text-right">{etiketB} <strong className="sayi">{sayiBicim(b)}</strong></span>
      </div>
    </div>
  )
}

// Aramanın altındaki kısa yol satırı; sıra temel kanunlardan usul ve iş hukukuna gider.
const SIK_KANUNLAR = ['AY', 'TMK', 'TBK', 'TTK', 'HMK', 'İİK', 'TCK', 'CMK', 'İYUK', 'İŞ K.', 'DMK', 'KVKK']

export default function AnaSayfa() {
  const ozet = useVeri<{ mevcut: boolean; listede: number; metin_erisim: number; eksik: number; ayristirilan: number; aday: number; bulgu: number; teorem: number; insan: number; ayrilik: number }>('yonetmelik/ozet.json')
  const y = ozet.durum === 'mevcut' && ozet.veri.mevcut ? ozet.veri : null
  const meta = useVeri<Meta>('meta.json')
  const m0 = meta.durum === 'mevcut' ? (meta.veri as unknown as MetaEk) : null
  const taranan = sayiBicim(m0?.sayaclar.taranan_duzenleme?.deger)
  const insan = m0?.sayaclar.insan_incelemesi?.deger
  const elenen = sayiBicim(m0?.karar_dagilimi?.sahte)
  const izle = (
    <div className={`grid gap-y-10 ${y ? 'lg:grid-cols-2' : ''}`}>
      <section aria-labelledby="baslik-izle" className={y ? 'lg:pr-12 lg:border-r border-cizgi' : undefined}>
        <h2 id="baslik-izle" className="text-xl">Bir atfı izleyin</h2>
        <p>
          298 sayılı Kanun’un <Link to="/kanun/298/m/109">109. maddesindeki</Link> atfı bulun.
          Ardından <Link to="/kanun/298/m/84">84. maddedeki</Link> yürürlükten kaldırma notunu okuyun.
        </p>
        <p className="text-sm text-soluk">
          Kararnamelerdeki atıflar için <Link to="/cbk/1/m/10">1 sayılı CBK’nın 10. maddesini</Link> açın.
          Lean kanıtı, atıf kaydını ve hedef maddenin dizindeki durumunu denetler.
        </p>
      </section>
      {y && (
        <section aria-labelledby="baslik-yonetmelik" className="lg:pl-12">
          <h2 id="baslik-yonetmelik" className="text-xl"><Link to="/yonetmelik">Yönetmelikler</Link></h2>
          <p>
            <strong className="sayi">{sayiBicim(y.listede)}</strong> yönetmeliğin{' '}
            <strong className="sayi">{sayiBicim(y.metin_erisim)}</strong> tanesine erişildi.{' '}
            <strong className="sayi">{sayiBicim(y.ayristirilan)}</strong> metin ayrıştırıldı.{' '}
            {y.eksik} metin eksik.
          </p>
          <p className="text-sm text-soluk">
            Kanun bulgularından ayrı izlenir. <span className="sayi">{sayiBicim(y.aday)}</span> doğrulanmamış aday,{' '}
            <span className="sayi">{y.bulgu}</span> dil modeli bulgusu ({y.ayrilik} görüş ayrılığı),{' '}
            {y.teorem} Lean teoremi ve {y.insan} insan incelemesi.
          </p>
        </section>
      )}
    </div>
  )
  return (
    <div className="space-y-14">
      <section aria-labelledby="baslik-giris" className="grid gap-x-16 gap-y-8 lg:grid-cols-[minmax(0,1fr)_19rem] items-start lg:pt-4">
        <div>
          <h1 id="baslik-giris" className="text-[clamp(1.9rem,4vw,3rem)] leading-[1.06] m-0">
            Mevzuatta atıf ve yürürlük denetimi
          </h1>
          <p className="mt-3 mb-6 font-serif text-lg leading-normal max-w-[34em]">
            Bir madde yürürlükten kalkınca ona yapılan atıflar ne olur?{' '}
            {taranan ? `Taranan ${taranan} kanunda` : 'Kanun metinlerinde'} atfın kaynağını, hedefini ve varsa yeni hükme yönlendiren yollamayı inceleyin.
          </p>
          <KanunAramaKutusu buyuk />
          <p className="flex flex-wrap items-center gap-x-4 text-sm text-soluk mt-1 mb-0">
            Kanunlar
            {SIK_KANUNLAR.map((k) => <Link key={k} to={`/kanun/${KISALTMALAR[k]}`} className="py-1.5">{k}</Link>)}
          </p>
        </div>

        <aside className="border-t-2 border-lacivert pt-3 text-sm" aria-label="Okuma notu">
          <p className="m-0">
            <strong className="block mb-1 text-base">
              {insan === 0
                ? 'Kayıtları henüz bir hukukçu incelemedi.'
                : insan
                  ? `${sayiBicim(insan)} kayıt insan incelemesinden geçti.`
                  : 'İnsan incelemesi durumunu kayıt sayfasından kontrol edin.'}
            </strong>
            Bulgular araştırma amaçlıdır. Alıntı yapmadan önce ilgili maddeyi resmî metinden doğrulayın.
          </p>
          <details>
            <summary>Sonuçlar nasıl değerlendirilmeli?</summary>
            <p>
              Doğru bulgu oranı henüz ölçülmedi ve elenen{elenen ? ` ${elenen}` : ''} aday da insan tarafından denetlenmedi.
            </p>
            <p>
              Lean, kanıtları bilgisayarın adım adım denetlediği bir biçimsel doğrulama aracıdır. Bu projede hedef
              hükmün ayrıştırılan metinde mülga göründüğünü veya bulunamadığını ve kayıtlarda atfa uyan bir yollama
              olup olmadığını denetler.
            </p>
            <p>
              Lean metnin doğru ayrıştırıldığını, atfın hukuki etkisini, yollama hükmünün gerçekten bulunmadığını
              veya Anayasa Mahkemesi kararlarının etkisini kanıtlamaz.
            </p>
          </details>
          <p className="flex flex-wrap gap-x-5">
            <Link to="/yontem" className="py-1">Yöntem ve sınırlılıklar</Link>
            <Link to="/indir" className="py-1">Veriyi indirin</Link>
          </p>
        </aside>
      </section>

      {(meta.durum === 'yok' || meta.durum === 'hata') && izle}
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
            <div className="space-y-14">
              {e.ornek_bulgu && <OrnekBulguKarti o={e.ornek_bulgu} />}

              <section aria-labelledby="baslik-sayac" className="bolum-ana">
                <h2 id="baslik-sayac" className="text-2xl">Kanun taramasının sonuçları</h2>
                <p className="text-sm text-soluk mt-1">
                  Kanun metinlerinin indirildiği tarih: {m.kulliyat_tarihi ?? 'bilinmiyor'} · Son veri üretimi: {zamanBicim(m.uretim_zamani) ?? 'bilinmiyor'}
                </p>

                <div className="grid gap-x-16 gap-y-10 lg:grid-cols-2 mt-6">
                  <section aria-labelledby="baslik-adaylar">
                    <h3 id="baslik-adaylar" className="text-lg">Adayların kaynağı</h3>
                    <dl className="grid grid-cols-2 gap-4 mt-3">
                      <Sayac baslik="İncelenen atıf" deger={s.incelenen_atif?.deger} />
                      <Sayac baslik="Sorunlu atıf adayı" deger={sorunlu} />
                    </dl>
                    {elle !== null && (elle < 0 ? (
                      <p className="text-sm text-bordo">Tarama kayıtlarının sayısı toplam aday sayısını aşıyor.</p>
                    ) : (
                      <>
                        {taramaToplam !== null && (
                          <OranCubugu a={taramaToplam} b={elle} etiketA="Otomatik tarama" etiketB="Elle derlenen" renkB="var(--murekkep)" />
                        )}
                        <p className="text-sm text-soluk">
                          <strong className="sayi">
                            {sayiBicim(sorunlu)} = {sayiBicim(taramaToplam)} + {sayiBicim(elle)}
                          </strong>{' '}
                          Otomatik taramada {sayiBicim(taramaToplam)} aday bulundu. Tarama öncesinde {sayiBicim(elle)} kayıt elle derlendi.
                        </p>
                      </>
                    ))}
                  </section>

                  <section aria-labelledby="baslik-yollama">
                    <h3 id="baslik-yollama" className="text-lg">Otomatik taramada yollama</h3>
                    <dl className="grid grid-cols-2 gap-4 mt-3">
                      <Sayac baslik="Yollama hükmü tespit edilen" deger={yollamali} />
                      <Sayac baslik="Yollama hükmü tespit edilemeyen" deger={yollamasiz} vurgu />
                    </dl>
                    {taramaToplam !== null && (
                      <>
                        {typeof yollamali === 'number' && typeof yollamasiz === 'number' && (
                          <OranCubugu a={yollamali} b={yollamasiz} etiketA="Tespit edilen" etiketB="Tespit edilemeyen" renkB="var(--bordo-dolgu)" />
                        )}
                        <p className="text-sm text-soluk">
                          <strong className="sayi">
                            {sayiBicim(taramaToplam)} = {sayiBicim(yollamali)} + {sayiBicim(yollamasiz)}
                          </strong>{' '}
                          {sayiBicim(yollamali)} adayda yollama hükmü bulundu, {sayiBicim(yollamasiz)} adayda tespit edilemedi.
                          {elle !== null && elle > 0 && ' Elle derlenen kayıtlar bu ayrıma girmez.'}
                        </p>
                      </>
                    )}
                  </section>
                </div>

                <div className="mt-8 max-w-[46rem]">
                  <p className="m-0">
                    Bir yollama hükmünün bulunması, incelenen atfı kapsadığını göstermez. Tespit edilememesi de
                    böyle bir hükmün bulunmadığını kanıtlamaz.
                  </p>
                  <details className="text-sm">
                    <summary>
                      Yollama nedir ve adaylar nasıl belirlendi?
                    </summary>
                    <p>
                      Yollama, eski bir kanunu kaldıran yeni kanunun, eski kanuna yapılan atıfları kendi maddelerine
                      yönlendiren genel hükmüdür (ör. 5510 sayılı Kanun m. 104). Elle derlenen kayıtların yollama
                      bilgilerini kayıt sayfalarında bulabilirsiniz.
                    </p>
                    <p>
                      Kodla bulunan ham aday sayısı <span className="sayi">{sayiBicim(m.ham_aday) ?? 'veri yok'}</span>.
                      Dil modelinin okuduğu aday sayısı <span className="sayi">{sayiBicim(m.okunan_aday) ?? 'veri yok'}</span>.
                    </p>
                    <p>{Object.keys(m.karar_dagilimi ?? {}).length ? kararSatiri(m.karar_dagilimi) : 'veri yok'}</p>
                  </details>
                </div>

                <dl className="grid gap-x-16 gap-y-5 sm:grid-cols-3 mt-8 border-t border-cizgi pt-5">
                  <Sayac baslik="Taranan kanun" deger={s.taranan_duzenleme?.deger} />
                  <Sayac baslik="Lean önermesi bağlanan kayıt" deger={s.lean_kayit?.deger} payda={s.lean_kayit?.payda} />
                  <Sayac baslik="İnsan tarafından incelenen kayıt" deger={s.insan_incelemesi?.deger} />
                </dl>
              </section>

              <section aria-labelledby="baslik-dagilim" className="bolum-ana">
                <h2 id="baslik-dagilim" className="text-2xl">Dağılımlar</h2>
                <div className="grid gap-x-16 gap-y-10 lg:grid-cols-2 mt-5">
                  <Dagilim
                    baslik="Hukuk alanlarına göre (atfı yapan kanun)"
                    satirlar={m.dagilim.alan.map((d) => ({ ad: d.ad, sayi: d.sayi }))}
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

              {izle}

              <EkKatmanNotu meta={m} />

              <details className="border-t border-cizgi pt-3">
                <summary className="text-lg">Teknik ayrıntılar</summary>
                <div className="mt-3 space-y-6 text-sm">
                  <section aria-labelledby="baslik-surum">
                    <h3 id="baslik-surum" className="text-base">
                      Veri sürümü
                    </h3>
                    <p className="text-sm m-0">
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
                    <h3 id="baslik-sayac-kaynak" className="text-base">
                      Sayaçların tanımları ve kaynak dosyaları
                    </h3>
                    <ul className="text-sm pl-5 m-0">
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
                    <h3 id="baslik-degisiklik" className="text-base">
                      Son değişiklikler
                    </h3>
                    <SonDegisiklikler meta={m} />
                  </section>
                  <section aria-labelledby="baslik-kaynak">
                    <h3 id="baslik-kaynak" className="text-base">
                      Veri bileşenlerinin durumu
                    </h3>
                    <ul className="text-sm grid sm:grid-cols-2 gap-x-6 pl-5 m-0">
                      {Object.entries(m.kaynak_durumu).map(([k, v]) => (
                        <li key={k}>
                          <code className="font-mono text-sm">{v.aciklama ?? k}</code>:{' '}
                          {v.durum === 'mevcut' ? 'mevcut' : <span className="text-bordo">henüz üretilmedi</span>}
                        </li>
                      ))}
                    </ul>
                  </section>
                </div>
              </details>
            </div>
          )
        }}
      </Yuklemeli>
    </div>
  )
}
