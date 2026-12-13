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
    <section aria-labelledby="baslik-ek" className="border-l-2 border-cizgi-guclu pl-4">
      <h2 id="baslik-ek" className="text-xl mt-0">
        Ana taramadan ayrı tutulan kayıtlar
      </h2>
      <ul className="text-sm pl-5 m-0 space-y-1">
        <li>
          Ek taramada{' '}
          {ek.durum === 'mevcut' && ek.ozet ? (
            <>
              <span className="sayi">{sayiBicim(ek.ozet.okunan)}</span> aday okundu,{' '}
              <span className="sayi">{sayiBicim(ek.ozet.kabul)}</span> kayıt otomatik denetimden geçti. İnsan incelemesi ayrıca kaydedilir.
            </>
          ) : (
            <span className="text-bordo">kabul dosyası henüz üretilmedi</span>
          )}
        </li>
        <li>
          Kanun dışı normlarda (KHK, CBK, yönetmelik, tüzük) doğrulanmamış aday:{' '}
          {e.genis.durum === 'mevcut' ? (
            <>
              <span className="sayi">{sayiBicim(e.genis.aday) ?? 'veri yok'}</span> (eleme politikasından geçen{' '}
              <span className="sayi">{sayiBicim(e.genis.politika_sonrasi_kalan) ?? 'veri yok'}</span>).
            </>
          ) : (
            <span className="text-bordo">henüz üretilmedi</span>
          )}
        </li>
      </ul>
      <p className="text-sm mb-0">
        <Link to="/ek">Ek katmanları görün</Link>
      </p>
    </section>
  )
}

function OrnekBulguKarti({ o }: { o: OrnekBulgu }) {
  const kaynak = `${o.kaynak_no} sayılı ${adBicim(o.kaynak_ad) || 'kanun'} ${maddeEtiketi(o.kaynak_madde)}`
  const hedef = o.ayni_kanun ? `aynı Kanunun ${maddeEtiketi(o.hedef_madde)}` : `${o.hedef_no} sayılı ${adBicim(o.hedef_ad) || 'düzenleme'} ${maddeEtiketi(o.hedef_madde)}`
  return (
    <section aria-labelledby="baslik-ornek" className="border border-cizgi bg-yuzey p-4 max-w-3xl">
      <h2 id="baslik-ornek" className="text-xl mt-0 mb-2">
        Örnek bulgu
      </h2>
      <p className="mt-0">
        {kaynak}
        {o.kaynak_baslik ? ` (${o.kaynak_baslik})` : ''}, {hedef}
        {o.hedef_baslik ? ` (${o.hedef_baslik})` : ''} hükmüne atıf yapıyor. Taranan metinde hedef madde mülga görünüyor
        {o.mulga_eden ? ` (kaldıran: ${kaldiranBicim(o.mulga_eden)})` : ''}. Taramada bu atfı yeni bir hükme yönlendiren bir yollama bulunamadı. İncelenen metinlerin dışında böyle bir hüküm bulunabilir.
      </p>
      <p className="text-sm text-soluk">
        Sorun türü: {o.tur_ad ?? 'bilinmiyor'} · İnceleme önceliği: {o.oncelik ?? 'bilinmiyor'} · İnsan incelemesi:{' '}
        {o.insan === 'incelenmedi' ? 'yapılmadı' : o.insan}
      </p>
      <p className="mb-0">
        <Link to={`/bulgu/${o.kimlik}`}>Kaydın ayrıntısını görün ({o.kimlik})</Link> ·{' '}
        <Link to={`/kanun/${o.kaynak_no}`}>{o.kaynak_no} sayılı Kanundaki bütün kayıtlar</Link> ·{' '}
        <Link to="/indir">Bütün kayıtları indirin</Link>
      </p>
      <p className="text-xs text-soluk mt-2 mb-0">Nasıl seçildi? {o.secim_kurali}</p>
    </section>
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
    <div className="space-y-10">
      <section aria-labelledby="baslik-giris" className="renkli-bolum [--aksan:var(--gelen)] grid gap-5 md:gap-8 md:grid-cols-[3fr_2fr] items-start">
        <div>
          <h1 id="baslik-giris" className="text-2xl sm:text-3xl m-0 mb-2">
            Mevzuatta atıf ve yürürlük denetimi
          </h1>
          <p className="mt-0 mb-4 max-w-prose">
            Bir madde yürürlükten kalkınca ona yapılan atıflar ne olur?{' '}
            {taranan ? `Taranan ${taranan} kanunda` : 'Kanun metinlerinde'} atfın kaynağını, hedefini ve varsa yeni hükme yönlendiren yollamayı inceleyin.
          </p>
          <KanunAramaKutusu buyuk />
        </div>
        <aside className="border-l-2 border-bordo pl-4 text-sm text-soluk" aria-label="Okuma notu">
          <p className="mt-0 mb-2">
            <strong className="text-metin block mb-1">
              {insan === 0
                ? 'Kayıtları henüz bir hukukçu incelemedi.'
                : insan
                  ? `${sayiBicim(insan)} kayıt insan incelemesinden geçti.`
                  : 'İnsan incelemesi durumunu kayıt sayfasından kontrol edin.'}
            </strong>
            Bulgular araştırma amaçlıdır. Alıntı yapmadan önce ilgili maddeyi resmî metinden doğrulayın.
          </p>
          <details>
            <summary className="cursor-pointer text-lacivert-acik py-1">Sonuçlar nasıl değerlendirilmeli?</summary>
            <p className="my-2">
              Doğru bulgu oranı henüz ölçülmedi ve elenen{elenen ? ` ${elenen}` : ''} aday da insan tarafından denetlenmedi.
            </p>
            <p className="my-2">
              Lean, kanıtları bilgisayarın adım adım denetlediği bir biçimsel doğrulama aracıdır. Bu projede hedef
              hükmün ayrıştırılan metinde mülga göründüğünü veya bulunamadığını ve kayıtlarda atfa uyan bir yollama
              olup olmadığını denetler.
            </p>
            <p className="my-2">
              Lean metnin doğru ayrıştırıldığını, atfın hukuki etkisini, yollama hükmünün gerçekten bulunmadığını
              veya Anayasa Mahkemesi kararlarının etkisini kanıtlamaz.
            </p>
          </details>
          <p className="mt-2 mb-0">
            <Link to="/yontem">Yöntem ve sınırlılıklar</Link> · <Link to="/indir">Veriyi indirin</Link>
          </p>
        </aside>
      </section>
      <section aria-labelledby="baslik-izle" className="renkli-bolum [--aksan:var(--inceleme)]">
        <h2 id="baslik-izle" className="text-xl mt-0">Bir atfı izleyin</h2>
        <p>298 sayılı Kanun’un <Link to="/kanun/298/m/109">109. maddesindeki</Link> atfı bulun.
          Ardından <Link to="/kanun/298/m/84">84. maddedeki</Link> yürürlükten kaldırma notunu okuyun.</p>
        <p className="text-sm mb-0">Kararnamelerdeki atıflar için <Link to="/cbk/1/m/10">1 sayılı CBK’nın 10. maddesini</Link> açın.
          Lean kanıtı, atıf kaydını ve hedef maddenin dizindeki durumunu denetler.</p>
      </section>
      {y && <section className="renkli-bolum [--aksan:var(--giden)]">
        <h2 className="text-xl mt-0"><Link to="/yonetmelik">Yönetmelikler →</Link></h2>
        <p>{sayiBicim(y.listede)} yönetmeliğin {sayiBicim(y.metin_erisim)} tanesine erişildi.
          {' '}{sayiBicim(y.ayristirilan)} metin ayrıştırıldı. <strong className="text-bordo">{y.eksik} metin eksik.</strong></p>
        <p className="text-sm text-soluk mb-0">Kanun bulgularından ayrı izlenir. {sayiBicim(y.aday)} doğrulanmamış aday,
          {' '}{y.bulgu} dil modeli bulgusu ({y.ayrilik} görüş ayrılığı), <strong className="text-[var(--inceleme)]">{y.teorem} Lean teoremi</strong> ve {y.insan} insan incelemesi.</p>
      </section>}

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
                <h2 id="baslik-sayac" className="text-xl mt-0 mb-4">
                  Kanun taramasının sonuçları
                </h2>
                <div className="grid gap-6 lg:grid-cols-2 lg:gap-10">
                  <section aria-labelledby="baslik-adaylar" className="lg:grid lg:row-span-3 lg:grid-rows-subgrid lg:gap-y-0">
                    <h3 id="baslik-adaylar" className="text-lg mt-0 mb-2">Adayların kaynağı</h3>
                    <dl className="grid grid-cols-2 gap-4 m-0">
                      <Sayac baslik="İncelenen atıf" deger={s.incelenen_atif?.deger} />
                      <Sayac baslik="Sorunlu atıf adayı" deger={sorunlu} />
                    </dl>
                    {elle !== null && (elle < 0 ? (
                      <p className="text-sm text-bordo mt-3 mb-0">Tarama kayıtlarının sayısı toplam aday sayısını aşıyor.</p>
                    ) : (
                      <p className="text-sm text-soluk mt-3 mb-0">
                        <strong className="sayi text-metin block">{sayiBicim(sorunlu)} = {sayiBicim(taramaToplam)} + {sayiBicim(elle)}</strong>
                        Otomatik taramada {sayiBicim(taramaToplam)} aday bulundu. Tarama öncesinde {sayiBicim(elle)} kayıt elle derlendi.
                      </p>
                    ))}
                  </section>
                  <section aria-labelledby="baslik-yollama" className="lg:grid lg:row-span-3 lg:grid-rows-subgrid lg:gap-y-0">
                    <h3 id="baslik-yollama" className="text-lg mt-0 mb-2">Otomatik taramada yollama</h3>
                    <dl className="grid grid-cols-2 gap-4 m-0">
                      <Sayac baslik="Yollama hükmü tespit edilen" deger={yollamali} />
                      <Sayac baslik="Yollama hükmü tespit edilemeyen" deger={yollamasiz} vurgu />
                    </dl>
                    {taramaToplam !== null && (
                      <p className="text-sm text-soluk mt-3 mb-0">
                        <strong className="sayi text-metin block">{sayiBicim(taramaToplam)} = {sayiBicim(yollamali)} + {sayiBicim(yollamasiz)}</strong>
                        {sayiBicim(yollamali)} adayda yollama hükmü bulundu, {sayiBicim(yollamasiz)} adayda tespit edilemedi.
                        {elle !== null && elle > 0 && ' Elle derlenen kayıtlar bu ayrıma girmez.'}
                      </p>
                    )}
                  </section>
                </div>
                <p className="text-sm mt-4 mb-2">
                  Bir yollama hükmünün bulunması, incelenen atfı kapsadığını göstermez. Tespit edilememesi de
                  böyle bir hükmün bulunmadığını kanıtlamaz.
                </p>
                <details className="text-sm text-soluk">
                  <summary className="cursor-pointer text-lacivert-acik py-1">Yollama nedir ve adaylar nasıl belirlendi?</summary>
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
                <dl className="grid gap-x-6 gap-y-5 sm:grid-cols-3 m-0 mt-6">
                  <Sayac baslik="Taranan kanun" deger={s.taranan_duzenleme?.deger} />
                  <Sayac baslik="Lean önermesi bağlanan kayıt" deger={s.lean_kayit?.deger} payda={s.lean_kayit?.payda} />
                  <Sayac baslik="İnsan tarafından incelenen kayıt" deger={s.insan_incelemesi?.deger} />
                </dl>
                <p className="text-sm text-soluk mt-4 mb-0">
                  Son veri üretimi: {zamanBicim(m.uretim_zamani) ?? 'bilinmiyor'}. Kanun metinlerinin indirildiği tarih:{' '}
                  {m.kulliyat_tarihi ?? 'bilinmiyor'}.
                </p>
              </section>

              {e.ornek_bulgu && <OrnekBulguKarti o={e.ornek_bulgu} />}

              <EkKatmanNotu meta={m} />

              <section aria-labelledby="baslik-dagilim" className="grid gap-8 md:grid-cols-2">
                <h2 id="baslik-dagilim" className="sr-only">
                  Dağılımlar
                </h2>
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
              </section>

              <details className="border-t border-cizgi pt-3">
                <summary className="cursor-pointer font-semibold">Teknik ayrıntılar</summary>
                <div className="mt-3 space-y-4 text-sm">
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
