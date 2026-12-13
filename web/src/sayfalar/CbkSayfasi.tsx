import { useEffect, useState } from 'react'
import { Link, useNavigate, useParams } from 'react-router-dom'
import { VeriYok, Yuklemeli } from '../bilesenler/Durum'
import { adBicim, maddeEtiketi, tarihBicim } from '../lib/bicim'
import { cbkAra, cbkYolu, type Cbk } from '../lib/cbk'
import { useVeri } from '../lib/veri'
import { useDizin } from '../lib/yonetmelik'

interface Metin {
  teoremler?: { madde: string; alinti: string; teorem: string; durum: string }[]
  maddeler: { m: string; b: string | null; p: string[] }[]
  ilgili: Record<string, { atif: number; dayanak: (string | null)[] }>
}

function Ilgili({ ilgili, madde }: { ilgili: Metin['ilgili']; madde?: string }) {
  const [adet, artir] = useState(15)
  const [acik, ac] = useState(false)
  const { y, belgeler } = useDizin(acik)
  const liste = Object.entries(ilgili).filter(([, x]) => !madde || x.dayanak.includes(madde))
  return <details onToggle={e => ac(e.currentTarget.open)} className="border-t border-cizgi pt-4">
    <summary className="cursor-pointer font-semibold">{madde ? 'Bu maddeyi dayanak gösteren yönetmelikler' : 'İlgili yönetmelikler'} ({liste.length})</summary>
    {acik && !!liste.length && <Yuklemeli y={y}>{() => <>
      {liste.slice(0, adet).map(([id, x]) => <p key={id}>
        <Link to={'/yonetmelik/' + id}>{adBicim(belgeler.get(id)?.ad) || id}</Link>
        {!madde && x.atif > 0 && ' · ' + x.atif + ' atıf'}
        {!madde && x.dayanak.length > 0 && ' · Dayanak ' + x.dayanak.map(m => m ? maddeEtiketi(m) : '(belge)').join(', ')}
      </p>)}
      {adet < liste.length && <button className="underline" onClick={() => artir(adet + 15)}>Daha fazla göster</button>}
    </>}</Yuklemeli>}
  </details>
}

function Detay({ belge, madde }: { belge: Cbk; madde?: string }) {
  const git = useNavigate()
  const veri = useVeri<Metin>('cbk/' + belge.no + '.json.gz')
  useEffect(() => { document.title = ('CBK ' + belge.no + ' ' + maddeEtiketi(madde)).trim() + ' · MevzuatLean' }, [belge, madde])
  return <article className="space-y-5">
    <Link to="/cbk">← Cumhurbaşkanlığı kararnameleri</Link>
    <h1 className="text-2xl">CBK {belge.no} · {adBicim(belge.ad)}</h1>
    <p>Resmî Gazete · {tarihBicim(belge.tarih) || '—'} / {belge.sayi || '—'} · <a href={belge.url} target="_blank" rel="noopener noreferrer">Resmî metni aç ↗</a></p>
    <Yuklemeli y={veri} ne="Kararname">{({ maddeler, ilgili, teoremler = [] }) => {
      const kanitlar = teoremler.filter(t => !madde || t.madde === madde)
      const i = maddeler.findIndex(x => x.m === madde)
      const m = maddeler[i]
      return <>
        {!maddeler.length ? <VeriYok>Yerel madde metni yok. Resmî kaynağa bakın.</VeriYok> : <>
          <label className="block">Maddeye git
            <select className="block w-full p-2 border border-cizgi bg-yuzey" value={m?.m || ''}
              onChange={e => git(cbkYolu(belge.no, e.target.value))}>
              <option value="">Tüm maddeler ({maddeler.length})</option>
              {maddeler.map(x => <option key={x.m} value={x.m}>{maddeEtiketi(x.m)} {x.b}</option>)}
            </select>
          </label>
          {madde && !m && <VeriYok>Aranan madde ayrıştırılan metinde bulunamadı.</VeriYok>}
          {m && <section className="max-w-prose">
            <h2 className="text-xl">{maddeEtiketi(m.m)} {m.b}</h2>
            {m.p.map((p, j) => <p key={j}>{p}</p>)}
            <div className="flex gap-4 flex-wrap">
              {i > 0 && <Link to={cbkYolu(belge.no, maddeler[i - 1].m)}>← Önceki madde</Link>}
              <Link to={cbkYolu(belge.no)}>Tüm maddeler</Link>
              {i + 1 < maddeler.length && <Link to={cbkYolu(belge.no, maddeler[i + 1].m)}>Sonraki madde →</Link>}
            </div>
          </section>}
        </>}
        {kanitlar.length > 0 && <details>
          <summary className="cursor-pointer font-semibold">Lean ile doğrulanan atıflar ({kanitlar.length})</summary>
          <p>Lean, modeldeki atıf kaydını ve hedef maddenin dizindeki durumunu doğrular. Hukuki geçerlilik ayrıca değerlendirilmelidir.</p>
          {kanitlar.map(t => <div key={t.teorem} className="my-3">
            <Link to={cbkYolu(belge.no, t.madde)}>{maddeEtiketi(t.madde)}</Link> · “{t.alinti}”
            <div>Dizindeki hedef madde {t.durum === 'yururlukte' ? 'yürürlükte' : t.durum}</div>
            <code className="break-all text-sm">{t.teorem}</code>
          </div>)}
        </details>}
        <Ilgili key={madde} ilgili={ilgili} madde={madde} />
        {!madde && <div className="grid gap-2 sm:grid-cols-2">{maddeler.map(x =>
          <Link key={x.m} to={cbkYolu(belge.no, x.m)}>{maddeEtiketi(x.m)} {x.b}</Link>)}</div>}
      </>
    }}</Yuklemeli>
  </article>
}

export default function CbkSayfasi() {
  const { no, madde } = useParams()
  const [q, ara] = useState('')
  const dizin = useVeri<Cbk[]>('cbk/dizin.json')
  return <Yuklemeli y={dizin} ne="CBK dizini">{liste => {
    const b = liste.find(x => x.no === no)
    if (no) return b ? <Detay key={no} belge={b} madde={madde} /> : <VeriYok>Kararname dizinde bulunamadı.</VeriYok>
    const eslesen = cbkAra(q, liste)
    return <>
      <h1 className="text-3xl">Cumhurbaşkanlığı kararnameleri</h1>
      <p>Dizindeki {liste.length} kararnamenin {liste.filter(x => x.adet).length} tanesini madde madde inceleyebilirsiniz. Bir madde seçerek ilgili yönetmeliklere ve varsa Lean kanıtlarına ulaşın.</p>
      <input className="w-full bg-yuzey border border-cizgi-guclu p-3" type="search" aria-label="Kararname ara"
        placeholder="Ad, numara veya CBK 1 m. 254" value={q} onChange={e => ara(e.target.value)} />
      <p role="status">{eslesen.length} sonuç</p>
      {eslesen.map(x => <article key={x.no} className="border-t border-cizgi py-3">
        <Link to={x.yol}>CBK {x.no} {maddeEtiketi(x.madde)} · {adBicim(x.ad)}</Link>
        <div className="text-sm text-soluk">{x.adet ? x.adet + ' madde' : 'Yerel metin yok'} · {x.ilgili} ilgili yönetmelik</div>
      </article>)}
    </>
  }}</Yuklemeli>
}
