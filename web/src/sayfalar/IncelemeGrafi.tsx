import { useState, type ReactNode } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import { VeriYok, Yuklemeli } from '../bilesenler/Durum'
import SayfaDipnotlari from '../bilesenler/SayfaDipnotlari'
import TeoremBaglantisi from '../bilesenler/TeoremBaglantisi'
import { adBicim, maddeEtiketi } from '../lib/bicim'
import { etiket, HAT_ONCESI_DURUM, YZ_KARAR, yollamaDurumu } from '../lib/etiketler'
import type { KayitAyrinti, KayitOzet } from '../lib/tipler'
import { cbkYolu } from '../lib/cbk'
import { useVeri } from '../lib/veri'
import type { Yonetmelik } from '../lib/yonetmelik'
import type { Ayrinti } from './Yonetmelikler'

type Dugum = { baslik: string; ozet: string; icerik: ReactNode; uyari?: boolean }
type Bulgu = Ayrinti['bulgular'][number]
const turler: Record<string, string> = { kanun: 'Kanun', khk: 'KHK', cb_kararname: 'CBK', anayasa: 'Anayasa' }

function Graf({ kimlik, yol, dugumler, eksikler }: {
  kimlik: string; yol: string; dugumler: Dugum[]; eksikler: string[]
}) {
  const [secili, sec] = useState(0)
  const aktif = dugumler[secili]
  function dugum(i: number) {
    const d = dugumler[i]
    return <button type="button" aria-label={d.baslik + ' ' + d.ozet} aria-pressed={i === secili} aria-controls="inceleme-detay"
      className={`w-full text-left border p-3 sm:p-4 wrap-anywhere hover:bg-yuzey-2 ${i === secili
        ? 'border-lacivert bg-yuzey-2 outline-1 outline-lacivert' : 'border-cizgi-guclu'}`}
      onClick={() => sec(i)}>
      <span className="block text-sm text-soluk mb-0.5">{d.baslik}</span>
      <strong className={d.uyari ? 'text-bordo' : 'text-lacivert'}>{d.ozet}</strong>
    </button>
  }
  return <section aria-label="İnceleme grafı" className="space-y-4">
    <div className="flex flex-wrap items-center justify-between gap-2">
      <h2 className="m-0 text-xl">{kimlik}</h2>
      <Link to={yol}>Kaydı aç →</Link>
    </div>
    <div className="grid md:grid-cols-[1fr_2rem_1fr_2rem_1fr] text-sm">
      {dugum(0)}<span aria-hidden className="self-center justify-self-center rotate-90 md:rotate-0">→</span>
      {dugum(1)}<span aria-hidden className="self-center justify-self-center rotate-90 md:rotate-0">→</span>{dugum(2)}
    </div>
    <svg aria-hidden="true" className="hidden md:block w-full h-12 -my-4 text-cizgi-guclu" viewBox="0 0 600 48" preserveAspectRatio="none">
      <path d="M300 0V48 M100 48V24H500V48" fill="none" stroke="currentColor" strokeWidth="1.5" />
    </svg>
    <div className="grid gap-2 md:grid-cols-3 md:gap-8 text-sm">
      <span className="text-soluk md:hidden">İnceleme kayıtları</span>
      {dugum(3)}{dugum(4)}{dugum(5)}
    </div>
    <section id="inceleme-detay" aria-live="polite" className="border-t-2 border-lacivert pt-3 wrap-anywhere max-w-[48rem]">
      <h3 className="mt-0 text-lg">{aktif.baslik} · {aktif.ozet}</h3>
      {aktif.icerik}
    </section>
    <div className="text-sm text-soluk">
      {eksikler.length > 0 && <p><strong>Bu kayıtta bulunmayanlar</strong> · {eksikler.join(', ')}</p>}
      Bağlantılar aynı bulguya ait kayıtları gösterir. Lean yalnızca modeldeki önermeyi kanıtlar.
      Dil modeli okuması ve Lean denetimi insan incelemesi yerine geçmez.
    </div>
  </section>
}

function incelemeler(teoremler: ReactNode[], insan: string, neden?: string | null, ayrilik?: boolean): Dugum[] {
  return [
    { baslik: 'Lean denetimi', ozet: teoremler.length ? teoremler.length + ' teorem' : 'Teorem yok',
      icerik: teoremler.length ? <ul>{teoremler.map((t, i) => <li key={i}>{t}</li>)}</ul> : neden || 'Kayıtla eşleşen teorem bulunamadı.' },
    { baslik: 'İnsan incelemesi', ozet: ayrilik ? 'Görüş ayrılığı' : insan === 'incelenmedi' ? 'İncelenmedi' : etiket({}, insan),
      uyari: ayrilik, icerik: insan === 'incelenmedi' ? 'Bu bulgu için insan incelemesi kaydedilmemiş.' : etiket({}, insan) },
  ]
}

function eksikler(k: { alinti_atif: string | null; alinti_mulga: string | null }, teorem: boolean) {
  return [!k.alinti_atif && 'atıf alıntısı', !k.alinti_mulga && 'kaldırma alıntısı', !teorem && 'Lean teoremi'].filter((s): s is string => !!s)
}

function KanunGrafi({ k }: { k: KayitAyrinti }) {
  const hedef = k.hedef.tur === 'anayasa' ? 'Anayasa' : [turler[k.hedef.tur || 'kanun'], k.hedef.no].join(' ')
  const teoremler = k.teoremler.map(t => <><TeoremBaglantisi url={t.url}>{t.ad}</TeoremBaglantisi>
    {t.onerme && <p className="font-mono text-sm">{t.onerme}</p>}</>)
  return <Graf kimlik={k.kimlik} yol={'/bulgu/' + k.kimlik} eksikler={eksikler(k, !!teoremler.length)} dugumler={[
    { baslik: 'Kaynak hüküm', ozet: (k.kaynak.no || 'Yönetmelik') + ' ' + maddeEtiketi(k.kaynak.madde),
      icerik: <>{adBicim(k.kaynak.ad) || k.kaynak.serbest_metin}<p>{k.alinti_atif || k.kaynak_hukum?.metin || 'Kaynak metin yok.'}</p>
        {k.kaynak.id && <Link to={'/kanun/' + k.kaynak.id}>Kaynak kanunu aç</Link>}</> },
    { baslik: 'Atıf yapılan hüküm', ozet: hedef + (k.hedef.madde_gosterim ? ' m. ' + k.hedef.madde_gosterim : ''),
      icerik: <>{adBicim(k.hedef.ad) || k.hedef.serbest_metin}<p>{k.tur_ad}</p>{k.hedef_hukum?.metin}
        <SayfaDipnotlari notlar={k.hedef_hukum?.dipnotlar} belirsiz={k.hedef_hukum?.dipnotlar_belirsiz} />
        {k.hedef.id && k.hedef.tur !== 'khk' && <p><Link to={'/kanun/' + k.hedef.id}>Hedef kaydı aç</Link></p>}</> },
    { baslik: 'Değişiklik ve yollama', ozet: k.mulga_eden || 'Yollama ' + yollamaDurumu(k.yollama_var, k.insan_dogrulama),
      icerik: <>{k.alinti_mulga}<p>Yollama {yollamaDurumu(k.yollama_var, k.insan_dogrulama)}. {k.yollama?.hukum}</p>{k.yollama?.alinti}</> },
    { baslik: 'Dil modeli okuması', ozet: k.yz_okumasi ? 'Okuma kaydı var' : 'Ayrı okuma kaydı yok',
      icerik: <>{k.yz_okumasi?.karar_ad || etiket(HAT_ONCESI_DURUM, k.hat_oncesi_durum)}<p>{k.yz_okumasi?.gerekce || k.ozet}</p></> },
    ...incelemeler(teoremler, k.insan_dogrulama.durum, k.teorem_yok_nedeni, k.insan_dogrulama.gorus_ayriligi),
  ]} />
}

function YonetmelikGrafi({ b, x }: { b: Yonetmelik; x: Bulgu }) {
  const maddeler = Array.isArray(x.hedef_madde) ? x.hedef_madde.map(maddeEtiketi).join(', ') : maddeEtiketi(x.hedef_madde)
  const ayrilik = x.okuma_durumu === 'gorus_ayriligi'
  const hedef = x.hedef_yonetmelik_kimlik || [turler[x.hedef_tur], x.hedef_kanun].join(' ')
  return <Graf kimlik={x.kimlik} yol={'/yonetmelik/' + b.kimlik} eksikler={eksikler(x, !!x.teorem)} dugumler={[
    { baslik: 'Kaynak hüküm', ozet: b.kimlik + ' ' + maddeEtiketi(x.kaynak_madde),
      icerik: <>{adBicim(b.ad)}<p>{x.alinti_atif}</p><Link to={'/harita?yonetmelik=' + b.kimlik}>Atıf ağına geç</Link></> },
    { baslik: 'Atıf yapılan hüküm', ozet: hedef + ' ' + maddeler,
      icerik: <>{x.hedef_tur === 'cb_kararname' && <Link to={cbkYolu(x.hedef_kanun, Array.isArray(x.hedef_madde) ? null : x.hedef_madde)}>Kararnameyi aç</Link>}
        {x.hedef_yonetmelik_kimlik && <Link to={'/yonetmelik/' + x.hedef_yonetmelik_kimlik}>Hedef yönetmeliği aç</Link>}
        <p>{x.alinti_mulga || 'Hedef alıntısı yok.'}</p>{x.alinti_dogrulandi && 'Alıntılar kaynak metinle eşleşti.'}</> },
    { baslik: 'Değişiklik ve yollama', ozet: x.mulga_eden || 'Düzenleme belirtilmedi',
      icerik: <>{x.alinti_mulga}<p>{x.yollama?.hukum || 'Yollama tespit edilemedi.'}</p>{x.yollama?.alinti}</> },
    { baslik: 'Dil modeli okuması', ozet: ayrilik ? 'Görüş ayrılığı' : x.okuma_durumu === 'iki_okuma_uyusuyor' ? 'İki okuma uyuşuyor' : 'Durum bilinmiyor',
      uyari: ayrilik, icerik: <>{etiket(YZ_KARAR, x.karar)}<p><strong>İlk okuma</strong> · {x.birinci_okuma.neden}</p>
        <p><strong>İkinci okuma</strong> · {x.ikinci_okuma?.gerekce || 'Gerekçe yok.'}</p></> },
    ...incelemeler(x.teorem ? [<code>{x.teorem}</code>] : [], x.insan_dogrulama, ayrilik ? 'İki okuma arasında görüş ayrılığı olduğu için teorem üretilmedi.' : null),
  ]} />
}

function Secim({ kimlik, belge }: { kimlik: string; belge?: Yonetmelik }) {
  const kayit = useVeri<KayitAyrinti>(!belge && /^ML-[AH]\d+$/.test(kimlik) ? 'kayit/' + kimlik + '.json' : null)
  const parca = useVeri<Record<string, Ayrinti>>(belge ? 'yonetmelik/' + belge.kimlik.slice(-2) + '.json.gz' : null)
  if (!belge) return <Yuklemeli y={kayit} ne="Bulgu">{k => <KanunGrafi k={k} />}</Yuklemeli>
  return <Yuklemeli y={parca} ne="Yönetmelik bulgusu">{veri => {
    const x = veri[belge.kimlik]?.bulgular.find(v => v.kimlik === kimlik)
    return x ? <YonetmelikGrafi b={belge} x={x} /> : <VeriYok>Bulgu bulunamadı.</VeriYok>
  }}</Yuklemeli>
}

export default function IncelemeGrafi({ kimlik }: { kimlik: string }) {
  const git = useNavigate()
  const kanun = useVeri<KayitOzet[]>('kayitlar.json')
  const yon = useVeri<Yonetmelik[]>('yonetmelik/dizin.json')
  const kayitlar = kanun.durum === 'mevcut' ? kanun.veri : []
  const bulgular = yon.durum === 'mevcut' ? yon.veri.flatMap(b => b.bulgular.map(id => ({ id, b })))
    .sort((a, b) => Number(a.id.slice(4)) - Number(b.id.slice(4))) : []
  const belge = bulgular.find(x => x.id === kimlik)?.b
  const dizin = kimlik.startsWith('ML-Y') ? yon : kanun
  const ornekler = [kayitlar.find(x => x.kume === 'tarama')?.kimlik, kayitlar.find(x => x.kume === 'hat_oncesi')?.kimlik, bulgular[0]?.id]
  return <>
    <label className="block text-sm font-semibold">İncelenecek kayıt
      <select className="alan block w-full max-w-[52rem] mt-1.5 font-normal"
        value={kimlik} onChange={e => git('/harita?inceleme=' + e.target.value)}>
        <option value="">Kayıt seçin</option>
        {['tarama', 'hat_oncesi'].map(k => <optgroup key={k} label={k === 'tarama' ? 'Kanun taraması' : 'İlk inceleme'}>
          {kayitlar.filter(x => x.kume === k).map(x => <option key={x.kimlik} value={x.kimlik}>{x.kimlik} · {x.kaynak.no || 'Yönetmelik'} {maddeEtiketi(x.kaynak.madde)} → {x.hedef.no} · {x.tur_ad}</option>)}
        </optgroup>)}
        <optgroup label="Yönetmelikler">{bulgular.map(({ id, b }) => <option key={id} value={id}>{id} · {adBicim(b.ad)}</option>)}</optgroup>
      </select>
    </label>
    {!kimlik && [kanun, yon].some(y => y.durum === 'yok' || y.durum === 'hata') && <VeriYok>Bazı kayıt dizinleri yüklenemedi.</VeriYok>}
    {!kimlik ? <div className="flex flex-wrap gap-4">{ornekler.map(id =>
      id && <Link key={id} to={'/harita?inceleme=' + id}>{id} örneğini aç</Link>)}</div>
      : dizin.durum === 'yukleniyor' ? <p>Yükleniyor…</p>
      : dizin.durum !== 'mevcut' ? <VeriYok>Kayıt dizini yüklenemedi.</VeriYok>
      : belge || kayitlar.some(x => x.kimlik === kimlik) ? <Secim key={kimlik} kimlik={kimlik} belge={belge} />
      : <VeriYok>Bu kimlikle eşleşen kayıt bulunamadı.</VeriYok>}
  </>
}
