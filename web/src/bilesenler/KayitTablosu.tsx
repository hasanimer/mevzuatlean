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

export function yollamaYazi(v: boolean | null, insan?: string): string {
  if (v === true) return 'var'
  if (v === false) return insan === 'Yollama bulundu' ? 'taramada tespit edilemedi' : 'tespit edilemedi'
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
  if (!kayitlar.length) return <p className="text-soluk m-0">{bos ?? 'Kayıt yok.'}</p>
  const vurgu = new Set(vurgulu)
  // Dar ekranda satırlar ızgaraya döner; display değişince kaybolan tablo anlamı rollerle korunur.
  return (
    <table role="table" className="kayit-tablo">
      {baslik && <caption>{baslik}</caption>}
      <thead role="rowgroup">
        <tr role="row">
          <th role="columnheader" scope="col">Kimlik</th>
          <th role="columnheader" scope="col">Atfı yapan</th>
          <th role="columnheader" scope="col">Atıf yapılan</th>
          <th role="columnheader" scope="col">Sorun</th>
          <th role="columnheader" scope="col">Yollama</th>
          <th role="columnheader" scope="col">Lean</th>
          <th role="columnheader" scope="col">İnsan incelemesi</th>
        </tr>
      </thead>
      <tbody role="rowgroup">
        {kayitlar.map((k) => (
          <tr role="row" key={k.kimlik} className={vurgu.has(k.kimlik) ? 'secili' : undefined}>
            <th role="rowheader" scope="row">
              <Link to={`/bulgu/${k.kimlik}`}>{k.kimlik}</Link>
              {vurgu.has(k.kimlik) && <span className="block text-xs font-normal text-metin">{vurguEtiketi}</span>}
            </th>
            <td role="cell" data-b="Atfı yapan">
              {k.kaynak.no ? <strong className="sayi">{k.kaynak.no}</strong> : <span title={k.kaynak.ad ?? ''}>yönetmelik</span>}
              {k.kaynak.madde && <> m. {k.kaynak.madde}</>}
              {k.kaynak.ad && <span className="block text-soluk">{adBicim(k.kaynak.ad).slice(0, 70)}</span>}
            </td>
            <td role="cell" data-b="Atıf yapılan">
              <strong className="sayi">{k.hedef.no ?? '?'}</strong>
              {k.hedef.madde && <> m. {k.hedef.madde}</>}
              {k.hedef.ad && <span className="block text-soluk">{adBicim(k.hedef.ad).slice(0, 70)}</span>}
            </td>
            <td role="cell" data-b="Sorun">{k.tur_ad}</td>
            <td role="cell" data-b="Yollama">
              <span className={k.yollama_var === false ? 'text-bordo' : k.yollama_var === true ? undefined : 'text-soluk'}>{yollamaYazi(k.yollama_var, k.insan)}</span>
            </td>
            <td role="cell" data-b="Lean">
              {k.teorem_sayisi > 0 ? (
                <>
                  {k.sonuc ? SONUC_KISA[k.sonuc] ?? k.sonuc : 'teorem var'}
                  <span className="block text-soluk sayi">{k.teorem_sayisi} teorem</span>
                </>
              ) : (
                <span className="text-soluk">yok</span>
              )}
            </td>
            <td role="cell" data-b="İnsan incelemesi">{k.insan}</td>
          </tr>
        ))}
      </tbody>
    </table>
  )
}

/** Kanunlar arası atıf tablolarının nasıl okunacağı; "Atıf 0, sorunlu kayıt 1" satırlarını açıklar. */
export function AtifSayimiNotu() {
  return (
    <details className="text-sm text-soluk mt-1">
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
