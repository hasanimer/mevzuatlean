import { expect, it } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { kanun657, kanunlar } from './ornekler'

const b = { kimlik: 'kky-123456', ad: 'Örnek Yönetmelik', tur: 'KKY', kurum: 'Örnek Kurum', durum: 'tamam', aday: 0, bulgular: ['ML-Y1'] }
const ag = { gelen_kanun: [], gelen_yonetmelik: [], giden_kanun: [{ hedef: '657', sayi: 2 }],
  giden_yonetmelik: [], giden_khk: [], giden_cbk: [{ hedef: '1', sayi: 3 }], ic_atif: 1, cozulemeyen: 0 }
function ac(yol: string) {
  const fetch = sahteFetch({
    'kanunlar.json': kanunlar, 'kanun/657.json': kanun657, 'kayitlar.json': [],
    'yonetmelik/dizin.json': [b, { ...b, kimlik: 'kky-123457', ad: 'Başka Yönetmelik', durum: 'eksik_metin', bulgular: [] }],
    'yonetmelik/56.json': { [b.kimlik]: ag },
    'yonetmelik/56.json.gz': { [b.kimlik]: { belge: { cakisma_bayraklari: [] }, dayanak: { hedefler: [] },
      adaylar: [], bulgular: [{ kimlik: 'ML-Y1', kaynak_madde: '1', okuma_durumu: 'gorus_ayriligi', birinci_okuma: {}, insan_dogrulama: 'incelenmedi' }] } },
    'yonetmelik/ilgili.json': { '657': [{ id: b.kimlik, iliski: 'dayanak', sayi: 1 }, { id: b.kimlik, iliski: 'atif', sayi: 2 }] },
  })
  render(<MemoryRouter initialEntries={[yol]}><Rotalar /></MemoryRouter>)
  return fetch
}

it('ana arama Türkçe harfleri eşler, ayrıntı seçilince yüklenir', async () => {
  const u = userEvent.setup()
  const fetch = ac('/')
  expect(fetch.mock.calls.flat().join()).not.toContain('dizin.json')
  await u.type(screen.getByRole('combobox'), 'ornek yonetmelik')
  await screen.findByRole('option', { name: /kky-123456/ })
  await u.keyboard('{Enter}')
  expect(await screen.findByText(/Görüş ayrılığı/)).toBeInTheDocument()
  expect(screen.getByText(/İnsan incelemesi · incelenmedi/)).toBeInTheDocument()
  expect(screen.queryByText(/Lean yalnızca/)).toBeNull()
})

it('eksik metinler ayrı filtrelenir', async () => {
  const u = userEvent.setup()
  ac('/yonetmelik')
  await u.selectOptions(await screen.findByLabelText('Dayanak'), 'eksik_metin')
  expect(screen.getByText('1 yönetmelik')).toBeInTheDocument()
  expect(screen.getByText('Başka Yönetmelik')).toBeInTheDocument()
})

it('harita yalnızca ilgili ağı yükler', async () => {
  const fetch = ac('/harita?yonetmelik=kky-123456')
  expect(await screen.findByRole('link', { name: /Kanun 657/ })).toHaveAttribute('href', '/kanun/657')
  const u = userEvent.setup()
  const filtre = screen.getByRole('button', { name: 'Giden · CBK · 3 atıf' })
  expect(screen.getByText(/Giden · 5 atıf/)).toBeInTheDocument()
  await u.click(filtre)
  expect(filtre).toHaveAttribute('aria-pressed', 'true')
  expect(screen.queryByRole('link', { name: /Kanun 657/ })).toBeNull()
  await u.click(screen.getByRole('button', { name: /filtresini kaldır/ }))
  expect(screen.getByRole('link', { name: /Kanun 657/ })).toBeInTheDocument()
  expect(fetch.mock.calls.flat().join()).not.toMatch(/ag\.json|\.gz/)
})

it('kanundaki farklı ilişki türlerini tek yönetmelik altında gösterir', async () => {
  const u = userEvent.setup()
  ac('/kanun/657')
  const baslik = await screen.findByText('İlgili yönetmelikler (1)')
  await u.click(baslik)
  const liste = within(baslik.parentElement!)
  expect(await liste.findByRole('link', { name: 'Örnek Yönetmelik' })).toHaveAttribute('href', '/yonetmelik/kky-123456')
  expect(liste.getByText(/Dayanak \(1\).*atıf \(2\)/)).toBeInTheDocument()
})
