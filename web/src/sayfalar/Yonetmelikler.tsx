import { cbkYolu } from '../lib/cbk'
import { etiket, YONETMELIK_HEDEF } from '../lib/etiketler'
import { useEffect, useState } from 'react'
import { Link, useParams } from 'react-router-dom'
import { Yuklemeli, VeriYok } from '../bilesenler/Durum'
import { adBicim, sayiBicim, tarihBicim } from '../lib/bicim'
import { durumlar, turler, useDizin, type Yonetmelik } from '../lib/yonetmelik'
import { useVeri } from '../lib/veri'
import { AtifAgi } from './YonetmelikAgi'

export interface Ayrinti {
  belge: { url: string; madde_sayisi: number | null; cakisma_bayraklari: string[]; erisim_zamani: string }
  dayanak: {
    madde: string | null
    metin_ozet: string | null
    hedefler: { hedef_tur: string; hedef_no: string; hedef_madde: string | null; durum: string }[]
  }
  adaylar: {
    aday_kimlik: string; kaynak_madde: string; baglam: string; sorun_turu: string
    gecis_hukmu: boolean; tarihsel_atif: boolean; yollama_bilgisi?: { aciklama: string }
  }[]
  bulgular: {
    kimlik: string; kaynak_madde: string; alinti_atif: string; alinti_mulga: string
    hedef_tur: string; hedef_kanun: string; hedef_madde: string | string[] | null; hedef_yonetmelik_kimlik: string | null
    mulga_eden: string | null; alinti_dogrulandi: boolean; karar: string
    okuma_durumu: string; insan_dogrulama: string; teorem: string | null
    yollama?: { hukum: string; alinti: string }
    birinci_okuma: { neden: string }; ikinci_okuma: { gerekce: string } | null
  }[]
}

function Liste({ ara }: { ara: (q: string) => Yonetmelik[] }) {
  const [q, sorgula] = useState('')
  const [tur, turSec] = useState('')
  const [durum, durumSec] = useState('')
  const [kayit, kayitSec] = useState('')
  const [adet, artir] = useState(25)
  const sonuc = ara(q).filter(b => (!tur || b.tur === tur) && (!durum || durum === b.durum)
    && (!kayit || (kayit === 'aday' ? b.aday : b.bulgular.length)))
  return <>
    <h1 className="text-3xl">Yönetmelikler</h1>
    <p className="max-w-[40em]">Bir yönetmelik seçerek dayanak hükümlerini, atıf yaptığı düzenlemeleri ve varsa inceleme kayıtlarını görün.</p>
    <div className="grid sm:grid-cols-3 gap-3 mt-6 max-w-[60rem]" onChange={() => artir(25)}>
      <input type="search" className="alan sm:col-span-3 h-14 px-4 text-lg" aria-label="Yönetmelik ara" placeholder="Ad, kurum, RG sayısı veya kimlik" value={q} onChange={e => sorgula(e.target.value)} />
      <select className="alan" aria-label="Tür" value={tur} onChange={e => turSec(e.target.value)}>
        <option value="">Tüm türler</option>
        {Object.entries(turler).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
      </select>
      <select className="alan" aria-label="Dayanak" value={durum} onChange={e => durumSec(e.target.value)}>
        <option value="">Tüm dayanak durumları</option>
        {Object.entries(durumlar).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
      </select>
      <select className="alan" aria-label="Kayıt" value={kayit} onChange={e => kayitSec(e.target.value)}>
        <option value="">Tüm kayıtlar</option><option value="aday">Doğrulanmamış aday bulunanlar</option>
        <option value="bulgu">Dil modeli bulgusu bulunanlar</option>
      </select>
    </div>
    <p role="status" className="mt-6 mb-2 font-semibold text-lacivert">{sayiBicim(sonuc.length)} yönetmelik</p>
    {sonuc.slice(0, adet).map(b => <article key={b.kimlik} className="border-t border-cizgi py-3">
      <Link className="font-semibold" to={'/yonetmelik/' + b.kimlik}>{adBicim(b.ad)}</Link>
      <div className="text-sm text-soluk mt-1">{b.kimlik} · {b.kurum || turler[b.tur]} · RG {tarihBicim(b.rg_tarih) || '—'} / {b.rg_sayi || '—'} · {durumlar[b.durum]}
        {b.aday > 0 && ' · ' + b.aday + ' aday'} {b.bulgular.join(', ')}</div>
    </article>)}
    {sonuc.length > adet && <button type="button" className="dugme" onClick={() => artir(adet + 25)}>Daha fazla göster</button>}
  </>
}

function Detay({ b, belgeler }: { b: Yonetmelik; belgeler: Map<string, Yonetmelik> }) {
  const parca = useVeri<Record<string, Ayrinti>>('yonetmelik/' + b.kimlik.slice(-2) + '.json.gz')
  useEffect(() => { document.title = adBicim(b.ad) + ' · MevzuatLean' }, [b])
  return <div className="space-y-6 wrap-anywhere">
    <Link to="/yonetmelik">← Yönetmelikler</Link>
    <h1 className="text-3xl max-w-[26em]">{adBicim(b.ad)}</h1>
    <p>{turler[b.tur]} · {b.kimlik} · {b.kurum || 'Kurum tespit edilemedi'}<br />
      Resmî Gazete · {tarihBicim(b.rg_tarih) || 'Tarih yok'} / {b.rg_sayi || 'Sayı yok'}</p>
    <Yuklemeli y={parca} ne="Yönetmelik">{veri => {
      const d = veri[b.kimlik]
      if (!d) return <VeriYok />
      const { belge, dayanak, adaylar, bulgular } = d
      return <>
        <p className="text-sm text-soluk">
          {belge.cakisma_bayraklari.includes('no_tertip_cakismasi') ? 'Kaynak adresi iki kayıtla eşleşiyor.' :
            belge.url && <a href={belge.url} target="_blank" rel="noopener noreferrer">Resmî kaynak ↗</a>}
          {' · '}Erişim denemesi {tarihBicim(belge.erisim_zamani)} · {belge.madde_sayisi ? belge.madde_sayisi + ' madde' : 'Madde verisi yok'}
        </p>
        <section className="border-t-2 border-lacivert pt-3 max-w-[48rem]">
          <h2 className="text-xl">Dayanak · {durumlar[b.durum]}</h2>
          {dayanak.metin_ozet && <p>{dayanak.madde === 'ayristirilamadi' ? 'Madde numarası belirlenemedi' : 'm. ' + dayanak.madde} — {dayanak.metin_ozet}</p>}
          {dayanak.hedefler.map((h, i) => <div key={i} className="text-sm">
            {h.hedef_tur === 'cb_kararname' ?
              <Link to={cbkYolu(h.hedef_no, h.hedef_madde)}>CBK {h.hedef_no}{h.hedef_madde && ' m. ' + h.hedef_madde}</Link>
              : <>{h.hedef_tur === 'kanun' ? 'Kanun' : 'KHK'} {h.hedef_no}{h.hedef_madde && ' m. ' + h.hedef_madde}</>} · {etiket(YONETMELIK_HEDEF, h.durum)}
          </div>)}
          <p className="text-soluk text-sm">Otomatik tarama yönetmeliğin hukuki geçerliliğini belirlemez.</p>
        </section>
        <h2 className="text-xl">Dil modeli bulguları ({bulgular.length})</h2>
        {bulgular.map(x => <article className="border-t border-cizgi pt-4 max-w-[48rem]" key={x.kimlik}>
          <strong>{x.kimlik} · m. {x.kaynak_madde} · {x.okuma_durumu === 'gorus_ayriligi' ? 'Görüş ayrılığı' : 'İki okuma uyuşuyor'}</strong>
          <div><Link to={'/harita?inceleme=' + x.kimlik}>İnceleme grafını aç · {x.kimlik}</Link></div>
          <p>“{x.alinti_atif}”</p><p>{x.alinti_mulga}</p>
          {x.yollama && <p>Yollama · {x.yollama.hukum} — {x.yollama.alinti}</p>}
          <details><summary>İki okumanın gerekçeleri</summary><p>{x.birinci_okuma.neden}</p><p>{x.ikinci_okuma?.gerekce}</p></details>
          <p className="text-sm">İnsan incelemesi · {x.insan_dogrulama}</p>
          {x.teorem && <p className="text-sm text-soluk">Lean yalnızca modellenen ilişkiyi kanıtlar. <code>{x.teorem}</code></p>}
        </article>)}
        <details><summary className="font-semibold">Doğrulanmamış adaylar ({adaylar.length})</summary>
          {adaylar.map(a => <article key={a.aday_kimlik} className="border-t border-cizgi py-3">
            <strong>{a.aday_kimlik} · m. {a.kaynak_madde} · {etiket(YONETMELIK_HEDEF, a.sorun_turu)}</strong>
            {a.gecis_hukmu && ' · Geçiş hükmü'}{a.tarihsel_atif && ' · Tarihsel atıf'}
            <p>{a.baglam}</p>{a.yollama_bilgisi?.aciklama}
          </article>)}
        </details>
        <Link to={'/harita?yonetmelik=' + b.kimlik}>Haritada aç →</Link>
        <AtifAgi b={b} belgeler={belgeler} />
      </>
    }}</Yuklemeli>
  </div>
}

export default function Yonetmelikler() {
  const { id } = useParams()
  const { y, ara, belgeler } = useDizin()
  const b = id && belgeler.get(id)
  return <Yuklemeli y={y} ne="Yönetmelik dizini">{liste => !liste.length ? <VeriYok /> :
    !id ? <Liste ara={ara} /> : b ? <Detay key={id} b={b} belgeler={belgeler} /> : <VeriYok>Yönetmelik bulunamadı.</VeriYok>
  }</Yuklemeli>
}
