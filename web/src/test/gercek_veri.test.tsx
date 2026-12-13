// Üretilmiş gerçek veriyle (web/public/veri) duman testleri. Veri üretilmemişse atlanır.
import { describe, expect, it } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { aramaAyristir, aramaHedefi, kanunAra } from '../lib/arama'
import type { KanunMetni, KanunOzet } from '../lib/tipler'

const dosyalar = import.meta.glob(
  [
    '../../public/veri/meta.json',
    '../../public/veri/kanunlar.json',
    '../../public/veri/kayitlar.json',
    '../../public/veri/kayit/ML-A1029.json',
    '../../public/veri/metin/{298,657,6098,6100,2004,5237,5271}.json',
    '../../public/veri/kanun/{657,657t3,6098,6100,2004,5237,5271}.json',
    '../../public/veri/ek_okuma.json',
    '../../public/veri/genis.json',
  ],
  { eager: true, import: 'default' },
) as Record<string, unknown>
const veri: Record<string, unknown> = Object.fromEntries(Object.entries(dosyalar).map(([k, v]) => [k.replace('../../public/veri/', ''), v]))
const var_ = 'kanunlar.json' in veri && 'meta.json' in veri

describe.skipIf(!var_)('gerçek veri', () => {
  it('ana sayfadaki örnek atfın iki maddesi de okunabilir', () => {
    const { maddeler } = veri['metin/298.json'] as KanunMetni
    expect(maddeler.find(m => m.m === '109')?.p.join(' ')).toMatch(/\b84\b/)
    expect(maddeler.find(m => m.m === '84')?.mulga).toBe(true)
  })
  it('yedi arama gerçek kanun listesinde çözülür ve madde metinde vardır', () => {
    const liste = veri['kanunlar.json'] as KanunOzet[]
    for (const q of ['657', '657 m. 210', 'TBK 344', 'HMK 119', 'İİK 89', 'TCK 7', 'CMK 250']) {
      const a = aramaAyristir(q)
      expect(a.tur).toBe('kanun')
      const s = kanunAra(q, liste)
      expect(s.length, q).toBeGreaterThan(0)
      if (a.tur === 'kanun' && a.madde) {
        const m = veri[`metin/${s[0].id}.json`] as KanunMetni | undefined
        expect(m, `metin/${s[0].id}.json`).toBeDefined()
        expect(m!.maddeler.some((x) => x.m === a.madde), `${q} maddesi`).toBe(true)
      }
    }
  })
  it('yedi arama doğru kanuna, tertibe ve adrese gider', () => {
    const liste = veri['kanunlar.json'] as KanunOzet[]
    const beklenen: [string, string, string, RegExp, string][] = [
      ['657', '657', '5', /^DEVLET MEMURLARI KANUNU$/, '/kanun/657'],
      ['657 m. 210', '657', '5', /^DEVLET MEMURLARI KANUNU$/, '/kanun/657/m/210'],
      ['TBK 344', '6098', '5', /^TÜRK BORÇLAR KANUNU$/, '/kanun/6098/m/344'],
      ['HMK 119', '6100', '5', /^HUKUK MUHAKEMELERİ KANUNU$/, '/kanun/6100/m/119'],
      ['İİK 89', '2004', '3', /^İCRA VE İFLAS KANUNU$/, '/kanun/2004/m/89'],
      ['TCK 7', '5237', '5', /^TÜRK CEZA KANUNU$/, '/kanun/5237/m/7'],
      ['CMK 250', '5271', '5', /^CEZA MUHAKEMESİ KANUNU$/, '/kanun/5271/m/250'],
    ]
    for (const [q, id, tertip, ad, yol] of beklenen) {
      const s = kanunAra(q, liste)
      expect(s[0]?.id, q).toBe(id)
      expect(s[0]?.tertip, q).toBe(tertip)
      expect(s[0]?.ad ?? '', q).toMatch(ad)
      expect(aramaHedefi(aramaAyristir(q), s), q).toBe(yol)
    }
  })
  it('657 m. 210 kanun sayfasında madde metniyle açılır', async () => {
    sahteFetch(veri)
    render(
      <MemoryRouter initialEntries={['/kanun/657/m/210']}>
        <Rotalar />
      </MemoryRouter>,
    )
    expect(await screen.findByRole('heading', { level: 1, name: /657 sayılı Devlet Memurları Kanunu/ })).toBeInTheDocument()
    expect(await screen.findByRole('heading', { level: 3, name: /m\. 210.*Cenaze giderleri/ })).toBeInTheDocument()
    // aynı numaralı 3. tertip düzenleme ayrıca gösterilir
    expect(await screen.findByText(/Aynı numaralı başka düzenleme var/)).toBeInTheDocument()
  })
  it('ek katmanlar sayfası gerçek veriyle açılır; ek okuma ana sayılara karışmaz', async () => {
    sahteFetch(veri)
    render(
      <MemoryRouter initialEntries={['/ek']}>
        <Rotalar />
      </MemoryRouter>,
    )
    expect(await screen.findByRole('heading', { level: 1, name: 'Ek katmanlar' })).toBeInTheDocument()
    expect(screen.getAllByText(/eklenmez/).length).toBeGreaterThan(0)
    const meta = veri['meta.json'] as { sayaclar: Record<string, { deger: number }> }
    const kayitlar = veri['kayitlar.json'] as { kimlik: string }[]
    expect(kayitlar.every((k) => /^ML-[AH]\d+$/.test(k.kimlik))).toBe(true)
    expect(meta.sayaclar.sorunlu_aday.deger).toBeLessThanOrEqual(kayitlar.length)
  })
  it('ana sayfada adayların kaynağı ve yollama ayrımı ayrı gruplarda gösterilir', async () => {
    sahteFetch(veri)
    render(
      <MemoryRouter initialEntries={['/']}>
        <Rotalar />
      </MemoryRouter>,
    )
    const meta = veri['meta.json'] as { sayaclar: Record<string, { deger: number; payda?: number }>; ornek_bulgu?: { kimlik: string } | null }
    const s = meta.sayaclar
    const sayaclar = await screen.findAllByTestId('sayac')
    const basliklar = sayaclar.map((x) => x.querySelector('dt')?.textContent)
    expect(basliklar.slice(0, 4)).toEqual([
      'İncelenen atıf',
      'Sorunlu atıf adayı',
      'Yollama hükmü tespit edilen',
      'Yollama hükmü tespit edilemeyen',
    ])
    // Son iki sayaç yalnızca otomatik tarama kayıtlarını böler.
    expect(s.sorunlu_aday.deger).toBeLessThanOrEqual(s.incelenen_atif.deger)
    expect(s.yollamali.deger + s.yollamasiz.deger).toBeLessThanOrEqual(s.sorunlu_aday.deger)
    // Lean sayacı payda olarak sorunlu atıf adayını kullanır
    expect(s.lean_kayit.payda).toBe(s.sorunlu_aday.deger)
    for (const t of screen.getAllByTestId('dagilim-toplam')) {
      expect(t.textContent).toBe(s.sorunlu_aday.deger.toLocaleString('tr-TR'))
    }
    expect(screen.queryByText(/ana sayaçtan .* farklıdır/)).not.toBeInTheDocument()
    expect(screen.queryByText(/Lean tarafından doğrulanan/)).not.toBeInTheDocument()
    if (meta.ornek_bulgu) {
      const kart = screen.getByRole('heading', { name: 'Örnek bulgu' }).closest('section')!
      expect(within(kart).getByRole('link', { name: new RegExp(meta.ornek_bulgu.kimlik) })).toBeInTheDocument()
    }
  })
  it('657 iki tertiple listelenir', () => {
    const s = kanunAra('657', veri['kanunlar.json'] as KanunOzet[])
    expect(s.length).toBeGreaterThanOrEqual(2)
    expect(new Set(s.map((k) => k.tertip)).size).toBe(s.length)
  })
  it.skipIf(!('kayit/ML-A1029.json' in veri))('ML-A1029 bulgu sayfası gerçek veriyle açılır', async () => {
    sahteFetch(veri)
    render(
      <MemoryRouter initialEntries={['/bulgu/ML-A1029']}>
        <Rotalar />
      </MemoryRouter>,
    )
    expect(await screen.findByRole('heading', { level: 1, name: /4572.*506/ })).toBeInTheDocument()
    expect(screen.getAllByText(/incelenmedi/).length).toBeGreaterThan(0)
  })
})
