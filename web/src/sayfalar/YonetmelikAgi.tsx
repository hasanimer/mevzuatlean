import { AtifAkisi, type Baglanti } from './AtifAkisi'
import { useState } from 'react'
import { Link } from 'react-router-dom'
import { Yuklemeli, VeriYok } from '../bilesenler/Durum'
import { adBicim } from '../lib/bicim'
import type { KanunOzet } from '../lib/tipler'
import { useVeri } from '../lib/veri'
import { useDizin, type Yonetmelik } from '../lib/yonetmelik'

type Giden = { hedef: string; sayi: number }[]
type Gelen = { kaynak: string; sayi: number }[]
interface Atiflar {
  gelen_kanun: Gelen
  gelen_yonetmelik: Gelen
  giden_kanun: Giden
  giden_yonetmelik: Giden
  giden_khk: Giden
  giden_cbk: Giden
  ic_atif: number
  cozulemeyen: number
}
type Iliski = { id: string; iliski: 'dayanak' | 'atif' | 'kanun_atfi'; sayi: number }
const iliskiAdi = { dayanak: 'Dayanak', atif: 'Yönetmelikten kanuna atıf', kanun_atfi: 'Kanundan yönetmeliğe atıf' }

export function Ilgili({ no }: { no: string }) {
  const ilgili = useVeri<Record<string, Iliski[]>>('yonetmelik/ilgili.json')
  const satirlar = ilgili.durum === 'mevcut' ? ilgili.veri[no] : undefined
  const [acik, ac] = useState(false)
  const { y, belgeler } = useDizin(acik)
  if (!satirlar?.length) return null
  const gruplar = new Map<string, string[]>()
  for (const x of satirlar) {
    const etiket = iliskiAdi[x.iliski] + ' (' + x.sayi + ')'
    gruplar.set(x.id, [...(gruplar.get(x.id) ?? []), etiket])
  }
  return <details onToggle={e => ac(e.currentTarget.open)} className="border-t border-cizgi py-4">
    <summary className="text-lg">İlgili yönetmelikler ({gruplar.size})</summary>
    <p className="text-sm">Eşleştirme kanun numarasına dayanır. Tertip ayrımı yapılmadı.</p>
    {acik && <Yuklemeli y={y}>{() => <ul className="pl-5 space-y-1">{[...gruplar].map(([id, bilgiler]) => <li key={id}>
      <Link to={'/yonetmelik/' + id}>{adBicim(belgeler.get(id)?.ad) || id}</Link> · {bilgiler.join(' · ')}
    </li>)}</ul>}</Yuklemeli>}
  </details>
}

export function AtifAgi({ b, belgeler, harita = false }: {
  b: Yonetmelik; belgeler: Map<string, Yonetmelik>; harita?: boolean
}) {
  const ag = useVeri<Record<string, Atiflar>>('yonetmelik/' + b.kimlik.slice(-2) + '.json')
  const kanunlar = useVeri<KanunOzet[]>('kanunlar.json')
  const [adet, artir] = useState(6)
  const [filtre, sec] = useState('')
  function dugum(id: string, n: number, tur: string): Baglanti {
    const yon = belgeler.get(id)
    const kanun = tur === 'Kanun' && kanunlar.durum === 'mevcut' && kanunlar.veri.find(k => k.id === id)
    const yol = tur === 'CBK' ? '/cbk/' + id : yon ? (harita ? '/harita?yonetmelik=' : '/yonetmelik/') + id : kanun ? '/kanun/' + id : null
    const ad = yon ? adBicim(yon.ad) : tur + ' ' + id + (kanun ? ' · ' + adBicim(kanun.ad) : '')
    return { id, tur, sayi: n, ad, yol }
  }
  function liste(baslik: string, satirlar: Baglanti[]) {
    const gorunen = satirlar.filter(x => !filtre || x.tur === filtre).sort((a, b) => b.sayi - a.sayi)
    return <div>
      <strong>{baslik} ({gorunen.length})</strong>
      <ul className="mt-2">
        {gorunen.slice(0, adet).map(x => <li key={x.tur + x.id} className="flex gap-4 justify-between border-t border-cizgi py-2.5">
          {x.yol ? <Link to={x.yol}>{x.ad}</Link> : x.ad}
          <span className="sayi text-soluk shrink-0">{x.sayi} atıf</span>
        </li>)}
      </ul>
      {gorunen.length > adet && <button type="button" className="metin-dugme" onClick={() => artir(adet + 20)}>Daha fazla göster</button>}
    </div>
  }
  return <Yuklemeli y={ag} ne="Yönetmelik ağı">{veri => {
    const a = veri[b.kimlik]
    if (!a) return <VeriYok />
    const gelen = [...a.gelen_kanun.map(e => dugum(e.kaynak, e.sayi, 'Kanun')),
      ...a.gelen_yonetmelik.map(e => dugum(e.kaynak, e.sayi, 'Yönetmelik'))]
    const giden = [...a.giden_kanun.map(e => dugum(e.hedef, e.sayi, 'Kanun')),
      ...a.giden_yonetmelik.map(e => dugum(e.hedef, e.sayi, 'Yönetmelik')),
      ...a.giden_khk.map(e => dugum(e.hedef, e.sayi, 'KHK')), ...a.giden_cbk.map(e => dugum(e.hedef, e.sayi, 'CBK'))]
    return <section className="space-y-3">
      <h2 className="text-xl">Atıf ağı</h2>
      <p className="text-sm text-soluk">Yönetmelik içi atıf · {a.ic_atif}  /  Çözülemeyen · {a.cozulemeyen}</p>
      <AtifAkisi gelen={gelen} giden={giden} ad={adBicim(b.ad)} yol={'/yonetmelik/' + b.kimlik}
        filtre={filtre} sec={tur => { sec(tur); artir(6) }} />
      <div className="grid md:grid-cols-2 gap-x-12 gap-y-8 text-sm">
        {liste('Atıf yapanlar', gelen)}
        {liste('Atıf yapılanlar', giden)}
      </div>
    </section>
  }}</Yuklemeli>
}

export function YonetmelikHaritasi({ id }: { id: string }) {
  const { y, ara, belgeler } = useDizin()
  const [q, sorgula] = useState('')
  const b = belgeler.get(id)
  const secenekler = ara(q).slice(0, 8)
  return <Yuklemeli y={y} ne="Yönetmelikler">{() => <>
    <input type="search" className="alan w-full max-w-[52rem]" aria-label="Haritada yönetmelik ara"
      placeholder="Yönetmelik adı, kurum veya kimlik" value={q} onChange={e => sorgula(e.target.value)} />
    {(q || !id) && <ul className="[&_a]:inline-block [&_a]:py-1.5">{secenekler.map(x => <li key={x.kimlik}>
      <Link to={'/harita?yonetmelik=' + x.kimlik} onClick={() => sorgula('')}>{adBicim(x.ad)} · {x.kimlik}</Link>
    </li>)}</ul>}
    {q && !secenekler.length && <VeriYok>Eşleşme bulunamadı.</VeriYok>}
    {b ? <AtifAgi key={id} b={b} belgeler={belgeler} harita /> : id && <VeriYok>Yönetmelik bulunamadı.</VeriYok>}
  </>}</Yuklemeli>
}
