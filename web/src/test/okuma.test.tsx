import { describe, expect, it } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { kanun657, kanunlar, kayitlar, meta, metin657 } from './ornekler'

const DOSYALAR = {
  'meta.json': meta(),
  'kanunlar.json': kanunlar,
  'kayitlar.json': kayitlar,
  'kanun/657.json': kanun657,
  'metin/657.json': metin657,
}

function ac(yol: string) {
  const f = sahteFetch(DOSYALAR)
  render(<MemoryRouter initialEntries={[yol]}><Rotalar /></MemoryRouter>)
  return { f, u: userEvent.setup() }
}

describe('madde okuma düzeni', () => {
  it('madde listesi seçili maddeyi işaretler ve komşu maddeye götürür', async () => {
    const { u } = ac('/kanun/657/m/210')
    const liste = within(await screen.findByRole('navigation', { name: 'Bütün maddeler' }))
    expect(liste.getByRole('link', { current: true })).toHaveAttribute('href', '/kanun/657/m/210')
    await u.click(liste.getByRole('link', { name: /^m\. 209/ }))
    expect(await screen.findByRole('heading', { level: 3, name: /m\. 209/ })).toHaveFocus()
    expect(liste.getByRole('link', { current: true })).toHaveAttribute('href', '/kanun/657/m/209')
  })
  it('üst çubuk komşu maddeye götürür, metin künyeden önce gelir', async () => {
    const { u } = ac('/kanun/657/m/210')
    const ust = within(await screen.findByRole('navigation', { name: 'Madde gezinmesi (üst)' }))
    const madde = screen.getByRole('heading', { level: 3, name: /m\. 210/ })
    const kunye = screen.getByRole('heading', { name: 'Künye' })
    expect(madde.compareDocumentPosition(kunye) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    await u.click(ust.getByRole('link', { name: 'm. 209' }))
    expect(await screen.findByRole('heading', { level: 3, name: /m\. 209/ })).toHaveFocus()
  })
})

describe('sayfa altı dipnotları', () => {
  it('madde metninin dışında, uyarısıyla gösterilir; notu olmayan maddede bölüm açılmaz', async () => {
    const not = '(1) Bu fıkranın uygulanması ile ilgili olarak Bütçe Kanununa bakınız.'
    const maddeler = metin657.maddeler.map((m) => (m.m === '210' ? { ...m, d: ['(2) Bu maddenin notu.'], d_belirsiz: [not] } : m))
    sahteFetch({ ...DOSYALAR, 'metin/657.json': { ...metin657, maddeler } })
    render(<MemoryRouter initialEntries={['/kanun/657/m/210']}><Rotalar /></MemoryRouter>)
    const bolum = await screen.findByRole('group', { name: 'Sayfa altı dipnotları' })
    expect(within(bolum).getByText(not)).toBeInTheDocument()
    expect(within(bolum).getByText(/başka bir maddeyle ya da kanunun bütünüyle ilgili olabilir/)).toBeInTheDocument()
    const kesin = screen.getByRole('group', { name: 'Dipnotlar' })
    expect(kesin).toHaveTextContent('(2) Bu maddenin notu.')
    expect(kesin).not.toHaveTextContent('başka bir maddeyle')
    expect(bolum.closest('.hukum-metni')).toBeNull()
    await userEvent.setup().click(within(screen.getByRole('navigation', { name: 'Bütün maddeler' })).getByRole('link', { name: /^m\. 209/ }))
    expect(screen.queryByRole('group', { name: 'Sayfa altı dipnotları' })).toBeNull()
    expect(screen.queryByRole('group', { name: 'Dipnotlar' })).toBeNull()
  })
})

describe('üst şeritteki arama', () => {
  it('kendi araması olan sayfada ikinci kutu göstermez', async () => {
    ac('/')
    expect(await screen.findAllByRole('search')).toHaveLength(1)
  })
  it('kanun listesini ancak kullanılınca indirir ve maddeyi açar', async () => {
    const { f, u } = ac('/yontem')
    const kutu = screen.getByRole('combobox')
    expect(f.mock.calls.flat().join()).not.toContain('kanunlar.json')
    await u.type(kutu, '657 m. 210')
    await screen.findByText(/Anlaşılan: 657 sayılı kanun, m\. 210/)
    await u.keyboard('{Enter}')
    expect(await screen.findByRole('heading', { level: 3, name: /m\. 210/ })).toBeInTheDocument()
  })
})
