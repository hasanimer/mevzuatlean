import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { useVeri } from '../lib/veri'
import type { EkOkumaDosyasi, EkOkumaKaydi, GenisDosyasi } from '../lib/tipler'
import { HenuzUretilmedi, VeriYok, Yuklemeli } from '../bilesenler/Durum'
import { adBicim, sayiBicim, zamanBicim } from '../lib/bicim'
import { BELGE_TURU, GENIS_ETIKET, IKI_OKUMA_UYUMU, YZ_KARAR, etiket, etiketListesi } from '../lib/etiketler'

const KUME_AD: Record<string, string> = {
  genis: 'G: kanun dışı norm (KHK, CBK, yönetmelik, tüzük)',
}
const SONUC_AD: Record<string, string> = {
  kabul: 'Kodla kabul edildi',
  red: 'Sorun yok ya da belirsiz (okuma kararı)',
  kaniti_tutmayan: 'Alıntısı kodla doğrulanamadı (reddedildi)',
}

function kaynakEtiketi(r: EkOkumaKaydi): string {
  const ad = r.kaynak_ad ? adBicim(r.kaynak_ad) : null
  if (r.kaynak_tur === 'KANUN') return `${r.kaynak_no} sayılı${ad ? ' ' + ad : ' Kanun'}`
  return `${etiket(BELGE_TURU, r.kaynak_tur)} ${r.kaynak_no ?? r.kaynak_anahtar}${ad ? ' · ' + ad : ''}`
}

function hedefEtiketi(tur: string | null, no: string | null): string {
  return `${tur ? etiket(BELGE_TURU, tur) : 'Tür bilinmiyor'}${no ? ' ' + no : ''}`
}

function EkOkumaTablosu({ kayitlar }: { kayitlar: EkOkumaKaydi[] }) {
  const [sonuc, setSonuc] = useState<string>('kabul')
  const [kume, setKume] = useState<string>('hepsi')
  const [hepsi, setHepsi] = useState(false)
  const suzulen = useMemo(
    () => kayitlar.filter((r) => (sonuc === 'hepsi' || r.sonuc === sonuc) && (kume === 'hepsi' || r.kume === kume)),
    [kayitlar, sonuc, kume],
  )
  const gorunen = hepsi ? suzulen : suzulen.slice(0, 40)
  return (
    <div className="space-y-3">
      <div className="flex flex-wrap gap-4 text-sm items-end">
        <div>
          <label htmlFor="ek-sonuc" className="block text-soluk">
            Sonuç
          </label>
          <select id="ek-sonuc" value={sonuc} onChange={(e) => setSonuc(e.target.value)} className="border border-cizgi-guclu bg-yuzey px-2 py-1 rounded-sm">
            <option value="kabul">{SONUC_AD.kabul}</option>
            <option value="red">{SONUC_AD.red}</option>
            <option value="kaniti_tutmayan">{SONUC_AD.kaniti_tutmayan}</option>
            <option value="hepsi">Hepsi</option>
          </select>
        </div>
        <div>
          <label htmlFor="ek-kume" className="block text-soluk">
            Aday kümesi
          </label>
          <select id="ek-kume" value={kume} onChange={(e) => setKume(e.target.value)} className="border border-cizgi-guclu bg-yuzey px-2 py-1 rounded-sm">
            <option value="hepsi">Hepsi</option>
            <option value="genis">{KUME_AD.genis}</option>
          </select>
        </div>
        <p className="m-0 text-soluk" aria-live="polite">
          {sayiBicim(suzulen.length)} kayıt
        </p>
      </div>
      {suzulen.length === 0 ? (
        <VeriYok>Bu süzgeçle kayıt yok.</VeriYok>
      ) : (
        <div className="overflow-x-auto">
          <table className="w-full text-sm border-collapse">
            <caption className="sr-only">Ek okuma turu kayıtları (dil modeli okuması; insan incelemesi değildir)</caption>
            <thead>
              <tr className="border-b border-cizgi-guclu text-left">
                <th scope="col" className="py-1.5 pr-2">Kimlik</th>
                <th scope="col" className="py-1.5 pr-2">Atfı yapan</th>
                <th scope="col" className="py-1.5 pr-2">Atıf yapılan</th>
                <th scope="col" className="py-1.5 pr-2">Tür</th>
                <th scope="col" className="py-1.5 pr-2">Dil modeli kararı</th>
                <th scope="col" className="py-1.5 pr-2">İkinci okuma</th>
                <th scope="col" className="py-1.5">İnsan</th>
              </tr>
            </thead>
            <tbody>
              {gorunen.map((r) => (
                <tr key={r.id} className="border-b border-cizgi align-top">
                  <th scope="row" className="py-1.5 pr-2 font-mono font-normal text-left">
                    {r.id}
                  </th>
                  <td className="py-1.5 pr-2">
                    {r.kaynak_tur === 'KANUN' && r.kaynak_no ? <Link to={`/kanun/${r.kaynak_no}`}>{kaynakEtiketi(r)}</Link> : kaynakEtiketi(r)}
                    {r.kaynak_madde && <span className="text-soluk"> m. {r.kaynak_madde}</span>}
                  </td>
                  <td className="py-1.5 pr-2">
                    {r.hedef_tur === 'kanun' && r.hedef_no ? <Link to={`/kanun/${r.hedef_no}`}>{r.hedef_no}</Link> : hedefEtiketi(r.hedef_tur, r.hedef_no)}
                    {r.hedef_madde && <span> m. {r.hedef_madde}</span>}
                  </td>
                  <td className="py-1.5 pr-2">{r.tur}</td>
                  <td className="py-1.5 pr-2">
                    {etiket(YZ_KARAR, r.karar, r.karar_ad)}
                    <details>
                      <summary className="cursor-pointer text-xs text-soluk">Gerekçe ve alıntılar</summary>
                      <div className="text-xs space-y-1 mt-1">
                        {r.neden && <p className="m-0">{r.neden}</p>}
                        {r.alinti_atif && <blockquote className="m-0 border-l-2 border-bordo pl-2 font-serif">{r.alinti_atif}</blockquote>}
                        {r.alinti_mulga && <blockquote className="m-0 border-l-2 border-cizgi-guclu pl-2 font-serif">{r.alinti_mulga}</blockquote>}
                        {r.yollama?.hukum && <p className="m-0">Yollama: {r.yollama.hukum}</p>}
                        {r.kanit_sorunu && r.kanit_sorunu.length > 0 && <p className="m-0 text-bordo">Kanıt sorunu: {r.kanit_sorunu.join('; ')}</p>}
                      </div>
                    </details>
                  </td>
                  <td className="py-1.5 pr-2">
                    {r.iki_okuma_uyumu === 'gorus_ayriligi' ? (
                      <span className="text-bordo">{IKI_OKUMA_UYUMU.gorus_ayriligi}</span>
                    ) : r.iki_okuma_uyumu === 'uyusuyor' ? (
                      IKI_OKUMA_UYUMU.uyusuyor
                    ) : (
                      <span className="text-soluk">{IKI_OKUMA_UYUMU.ikinci_okuma_yok}</span>
                    )}
                    {r.ikinci_okuma?.ikinci_karar && r.iki_okuma_uyumu === 'gorus_ayriligi' && (
                      <span className="block text-xs text-soluk">İkinci okuma: {etiket(YZ_KARAR, r.ikinci_okuma.ikinci_karar)}</span>
                    )}
                    {r.ikinci_okuma?.gerekce && (
                      <details>
                        <summary className="cursor-pointer text-xs text-soluk">Gerekçe</summary>
                        <p className="m-0 mt-1 text-xs">{r.ikinci_okuma.gerekce}</p>
                      </details>
                    )}
                  </td>
                  <td className="py-1.5">{r.insan_dogrulama}</td>
                </tr>
              ))}
            </tbody>
          </table>
          {suzulen.length > 40 && (
            <button type="button" className="mt-2 text-sm underline text-lacivert-acik" onClick={() => setHepsi((h) => !h)} aria-expanded={hepsi}>
              {hepsi ? 'Daha az göster' : `Bütün ${sayiBicim(suzulen.length)} kaydı göster`}
            </button>
          )}
        </div>
      )}
    </div>
  )
}

function GenisTablosu({ veri }: { veri: GenisDosyasi }) {
  const [yalnizKalan, setYalnizKalan] = useState(true)
  const [hepsi, setHepsi] = useState(false)
  const suzulen = yalnizKalan ? veri.adaylar.filter((a) => a.politika_kalan) : veri.adaylar
  const gorunen = hepsi ? suzulen : suzulen.slice(0, 40)
  return (
    <div className="space-y-3">
      <label className="text-sm flex items-center gap-2">
        <input type="checkbox" checked={yalnizKalan} onChange={(e) => setYalnizKalan(e.target.checked)} />
        Yalnız eleme kurallarından geçen adaylar ({sayiBicim(veri.politika_sonrasi_kalan) ?? 'veri yok'})
      </label>
      <div className="overflow-x-auto">
        <table className="w-full text-sm border-collapse">
          <caption className="sr-only">Kanun dışı normlarda doğrulanmamış adaylar</caption>
          <thead>
            <tr className="border-b border-cizgi-guclu text-left">
              <th scope="col" className="py-1.5 pr-2">Kimlik</th>
              <th scope="col" className="py-1.5 pr-2">Atfı yapan belge</th>
              <th scope="col" className="py-1.5 pr-2">Atıf yapılan</th>
              <th scope="col" className="py-1.5 pr-2">Aday türü</th>
              <th scope="col" className="py-1.5">Durum</th>
            </tr>
          </thead>
          <tbody>
            {gorunen.map((a) => (
              <tr key={a.kimlik} className="border-b border-cizgi align-top">
                <th scope="row" className="py-1.5 pr-2 font-mono font-normal text-left">
                  {a.kimlik}
                </th>
                <td className="py-1.5 pr-2">
                  {etiket(BELGE_TURU, a.kaynak_tur)} {a.kaynak_no}
                  {a.kaynak_ad && <span className="block text-soluk">{adBicim(a.kaynak_ad).slice(0, 90)}</span>}
                  {a.kaynak_madde && <span className="text-soluk">m. {a.kaynak_madde}</span>}
                </td>
                <td className="py-1.5 pr-2">
                  {a.hedef_tur === 'kanun' && a.hedef_no ? <Link to={`/kanun/${a.hedef_no}`}>{a.hedef_no}</Link> : hedefEtiketi(a.hedef_tur, a.hedef_no)}
                  {a.hedef_madde && <> m. {a.hedef_madde}</>}
                  {a.baglam && (
                    <details>
                      <summary className="cursor-pointer text-xs text-soluk">Bağlam</summary>
                      <p className="text-xs font-serif m-0">{a.baglam}</p>
                    </details>
                  )}
                </td>
                <td className="py-1.5 pr-2">
                  {a.tur}
                  {a.etiketler.length > 0 && <span className="block text-xs text-soluk">{etiketListesi(GENIS_ETIKET, a.etiketler)}</span>}
                </td>
                <td className="py-1.5 text-soluk">{a.dogrulama}</td>
              </tr>
            ))}
          </tbody>
        </table>
        {suzulen.length > 40 && (
          <button type="button" className="mt-2 text-sm underline text-lacivert-acik" onClick={() => setHepsi((h) => !h)} aria-expanded={hepsi}>
            {hepsi ? 'Daha az göster' : `Bütün ${sayiBicim(suzulen.length)} adayı göster`}
          </button>
        )}
      </div>
    </div>
  )
}

export default function EkKatmanlar() {
  const ek = useVeri<EkOkumaDosyasi>('ek_okuma.json')
  const genis = useVeri<GenisDosyasi>('genis.json')
  return (
    <div className="space-y-10">
      <header>
        <h1 className="text-3xl mt-0 mb-2">Ek katmanlar</h1>
        <p className="text-soluk mt-0 max-w-prose">
          Bu sayfadaki kayıtlar ana bulgu kümesine (ML-A, ML-H) ve ana sayfadaki sayaçlara <strong>eklenmez</strong>. Ek okuma
          turu yapay zekâ (dil modeli) okumasıdır; geniş tarama adayları hiç okunmamıştır. İkisi de insan incelemesi
          değildir.
        </p>
      </header>

      <section aria-labelledby="ek-okuma-baslik" className="space-y-3">
        <h2 id="ek-okuma-baslik" className="text-xl mt-0">
          Ek okuma turu <span className="text-base font-normal text-soluk">(yapay zekâ okuması, ek tur)</span>
        </h2>
        <Yuklemeli y={ek} ne="Ek okuma" yok={<HenuzUretilmedi ne="Ek okuma" dosya="results/ek_okuma/kabul.json" />}>
          {(d) =>
            d.durum !== 'mevcut' ? (
              <>
                <HenuzUretilmedi ne="Ek okuma kabulü" dosya={d.kaynak} />
                <p className="text-sm text-soluk">
                  Aday: {sayiBicim(d.aday_sayisi) ?? 'veri yok'}; okuma çıktısı dosyası: {sayiBicim(d.cikti_dosyasi) ?? 'yok'}. Kodla
                  kabul (<code className="font-mono">python3 scripts/ek_okuma.py kabul</code>) çalışmadan okuma kararları
                  gösterilmez.
                </p>
              </>
            ) : (
              <>
                <p className="text-sm max-w-prose border-l-2 border-bordo pl-3">{d.not}</p>
                {d.ozet && (
                  <dl className="grid gap-3 grid-cols-2 sm:grid-cols-5 m-0 text-sm">
                    {(
                      [
                        ['Aday', d.ozet.aday],
                        ['Okunan', d.ozet.okunan],
                        ['Kodla kabul', d.ozet.kabul],
                        ['Sorun yok / belirsiz', d.ozet.red],
                        ['Alıntısı tutmayan', d.ozet.kaniti_tutmayan],
                      ] as [string, number][]
                    ).map(([ad, n]) => (
                      <div key={ad} className="border-t-2 border-lacivert pt-1">
                        <dt className="text-soluk">{ad}</dt>
                        <dd className="m-0 font-serif text-xl sayi">{sayiBicim(n) ?? 'veri yok'}</dd>
                      </div>
                    ))}
                  </dl>
                )}
                <EkOkumaTablosu kayitlar={d.kayitlar} />
              </>
            )
          }
        </Yuklemeli>
      </section>

      <section aria-labelledby="genis-baslik" className="space-y-3">
        <h2 id="genis-baslik" className="text-xl mt-0">
          Kanun dışı normlarda adaylar <span className="text-base font-normal text-soluk">(doğrulanmamış)</span>
        </h2>
        <Yuklemeli y={genis} ne="Geniş tarama" yok={<HenuzUretilmedi ne="Geniş tarama adayları" dosya="results/genis/adaylar.json" />}>
          {(g) =>
            g.durum !== 'mevcut' ? (
              <HenuzUretilmedi ne="Geniş tarama adayları" dosya={g.kaynak} />
            ) : (
              <>
                <p className="text-sm max-w-prose border-l-2 border-bordo pl-3">
                  Bu adaylar doğrulanmamıştır: hiçbiri okunmadı ve hiçbiri bir hukukçu tarafından incelenmedi. Üretim:{' '}
                  {zamanBicim(g.uretim_zamani) ?? 'veri yok'}. Toplam aday: {sayiBicim(g.toplam) ?? 'veri yok'}; eleme kurallarından geçen:{' '}
                  {sayiBicim(g.politika_sonrasi_kalan) ?? 'veri yok'}.
                  {g.politika_elenen_etiketler && g.politika_elenen_etiketler.length > 0 && (
                    <> Elenen gruplar: {etiketListesi(GENIS_ETIKET, g.politika_elenen_etiketler)}.</>
                  )}
                </p>
                {g.not && (
                  <details className="text-xs text-soluk max-w-prose">
                    <summary className="cursor-pointer">Teknik not</summary>
                    <p className="mt-1 mb-0">{g.not}</p>
                  </details>
                )}
                <GenisTablosu veri={g} />
              </>
            )
          }
        </Yuklemeli>
      </section>
    </div>
  )
}
