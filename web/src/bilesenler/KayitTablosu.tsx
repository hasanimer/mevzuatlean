import { Link } from 'react-router-dom'
import type { KayitOzet } from '../lib/tipler'
import { adBicim } from '../lib/bicim'

/** Kanun durumunun sade adı (ham kod ekranda görünmez). */
export const KANUN_DURUMU: Record<string, string> = {
  yururlukte: 'Yürürlükte',
  mulga: 'Mülga',
  bilinmiyor: 'Durumu bilinmiyor',
}

/** Kanun durumunun kısa açıklaması (kanun sayfasındaki künyede gösterilir). */
export const KANUN_DURUMU_ACIKLAMA: Record<string, string> = {
  yururlukte: 'mevzuat.gov.tr güncel kanun listesinde yer alıyor',
  mulga: 'yürürlükten kaldırılmış',
  bilinmiyor:
    'bu kanunun metni çalışmaya alınmadı; yalnız başka kanunların ona yaptığı atıflardan biliniyor, yürürlük durumu denetlenmedi',
}

const SONUC_KISA: Record<string, string> = {
  kanunMulga: 'kanun mülga',
  maddeMulga: 'madde mülga',
  maddeYok: 'madde yok',
}

export function yollamaYazi(v: boolean | null): string {
  if (v === true) return 'var'
  if (v === false) return 'tespit edilemedi'
  return 'belirsiz'
}

export default function KayitTablosu({
  kayitlar,
  baslik,
  bos,
  vurgulu = [],
  vurguEtiketi = 'seçili madde',
}: {
  kayitlar: KayitOzet[]
  baslik?: string
  bos?: string
  /** Satırı vurgulanacak kayıt kimlikleri (ör. seçili maddeye ait kayıtlar). */
  vurgulu?: string[]
  vurguEtiketi?: string
}) {
  if (!kayitlar.length) return <p className="text-soluk italic">{bos ?? 'Kayıt yok.'}</p>
  const vurgu = new Set(vurgulu)
  return (
    <div className="overflow-x-auto kart-yuzey">
      {/* En küçük genişlik: dar ekranda sütunlar sözcük ortasından bölünmesin, tablo yatay kaysın. */}
      <table className="w-full min-w-[42rem] text-sm border-collapse">
        {baslik && (
          <caption className="text-left font-serif text-base font-semibold px-4 pt-3.5 pb-2.5 border-b border-cizgi bg-yuzey">
            {baslik}
          </caption>
        )}
        <thead>
          <tr className="border-b border-cizgi-guclu bg-yuzey-2/60 text-left font-mono text-[0.72rem] uppercase tracking-wider text-soluk">
            <th scope="col" className="py-2.5 pl-4 pr-3 font-semibold">Kimlik</th>
            <th scope="col" className="py-2.5 pr-3 font-semibold">Atfı yapan</th>
            <th scope="col" className="py-2.5 pr-3 font-semibold">Atıf yapılan</th>
            <th scope="col" className="py-2.5 pr-3 font-semibold">Sorun</th>
            <th scope="col" className="py-2.5 pr-3 font-semibold">Yollama</th>
            <th scope="col" className="py-2.5 pr-3 font-semibold">Lean</th>
            <th scope="col" className="py-2.5 pr-4 font-semibold">İnsan incelemesi</th>
          </tr>
        </thead>
        <tbody>
          {kayitlar.map((k) => (
            <tr
              key={k.kimlik}
              className={`border-b border-cizgi/80 last:border-b-0 align-top transition-colors hover:bg-yuzey-2/40 ${
                vurgu.has(k.kimlik) ? 'bg-lacivert-zemin/45' : ''
              }`}
            >
              <th
                scope="row"
                className={`py-2.5 pl-4 pr-3 font-normal whitespace-nowrap ${
                  vurgu.has(k.kimlik) ? 'border-l-3 border-l-lacivert-acik' : ''
                }`}
              >
                <Link to={`/bulgu/${k.kimlik}`} className="font-mono font-medium">
                  {k.kimlik}
                </Link>
                {vurgu.has(k.kimlik) && (
                  <span className="block font-mono text-[0.68rem] text-lacivert mt-0.5">{vurguEtiketi}</span>
                )}
              </th>
              <td className="py-2.5 pr-3">
                {k.kaynak.no ? <span className="sayi font-semibold">{k.kaynak.no}</span> : <span title={k.kaynak.ad ?? ''}>yönetmelik</span>}
                {k.kaynak.madde && <span className="text-soluk"> m. {k.kaynak.madde}</span>}
                {k.kaynak.ad && <span className="block text-xs text-soluk mt-0.5">{adBicim(k.kaynak.ad).slice(0, 70)}</span>}
              </td>
              <td className="py-2.5 pr-3">
                <span className="sayi font-semibold">{k.hedef.no ?? '?'}</span>
                {k.hedef.madde && <span className="text-soluk"> m. {k.hedef.madde}</span>}
                {k.hedef.ad && <span className="block text-xs text-soluk mt-0.5">{adBicim(k.hedef.ad).slice(0, 70)}</span>}
              </td>
              <td className="py-2.5 pr-3">{k.tur_ad}</td>
              <td className="py-2.5 pr-3">
                <span
                  className={`inline-block rounded-full px-2 py-0.5 text-xs font-medium ${
                    k.yollama_var === false
                      ? 'bg-bordo-zemin text-bordo'
                      : k.yollama_var === true
                        ? 'bg-lacivert-zemin text-lacivert'
                        : 'bg-yuzey-2 text-soluk'
                  }`}
                >
                  {yollamaYazi(k.yollama_var)}
                </span>
              </td>
              <td className="py-2.5 pr-3">
                {k.teorem_sayisi > 0 ? (
                  <span>
                    <span className="font-medium">{k.sonuc ? SONUC_KISA[k.sonuc] ?? k.sonuc : 'teorem var'}</span>
                    <span className="block font-mono text-[0.7rem] text-soluk sayi mt-0.5">{k.teorem_sayisi} teorem</span>
                  </span>
                ) : (
                  <span className="text-soluk">yok</span>
                )}
              </td>
              <td className="py-2.5 pr-4">{k.insan}</td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

/** Kanunlar arası atıf tablolarının nasıl okunacağı; "Atıf 0, sorunlu kayıt 1" satırlarını açıklar. */
export function AtifSayimiNotu() {
  return (
    <details className="text-xs text-soluk mt-1">
      <summary className="cursor-pointer">Bu tablo nasıl okunur?</summary>
      <div className="mt-1 space-y-1">
        <p className="m-0">
          “Atıf” sütunu, kanun metinlerinden otomatik olarak çıkarılan, numarayla yapılmış kanunlar arası atıfların sayısıdır.
          “Sorunlu kayıt” sütunu, iki kanun arasındaki sorunlu atıf kayıtlarının (bulguların) sayısıdır.
        </p>
        <p className="m-0">
          Bazı satırlarda atıf 0, sorunlu kayıt 1 ya da daha fazladır. Bu durumda kayıt ya ilk elle derlenen listeden (ML-H ile
          başlayan kayıtlar) gelir ya da atıf otomatik sayıma girmemiştir (ör. kanun adıyla yapılan atıflar sayılmaz). Ayrıntı
          için ilgili kayıt sayfasına bakın.
        </p>
      </div>
    </details>
  )
}
