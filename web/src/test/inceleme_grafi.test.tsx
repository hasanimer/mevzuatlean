import { expect, it } from 'vitest'
import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { kayitAyrinti, kayitlar } from './ornekler'

function ac(kimlik: string, tur = 'kanun') {
  const fetch = sahteFetch({
    'kayitlar.json': kayitlar,
    'kayit/ML-A1.json': { ...kayitAyrinti, hedef: { ...kayitAyrinti.hedef, tur } },
    'yonetmelik/dizin.json': [{ kimlik: 'kky-123456', ad: 'Örnek Yönetmelik', bulgular: ['ML-Y1'] }],
    'yonetmelik/56.json.gz': { 'kky-123456': { bulgular: [{
      kimlik: 'ML-Y1', kaynak_madde: '3', hedef_tur: 'kanun', hedef_kanun: '657', hedef_madde: ['6', '7'],
      okuma_durumu: 'gorus_ayriligi', insan_dogrulama: 'incelenmedi', teorem: null,
      birinci_okuma: { neden: 'İlk gerekçe' }, ikinci_okuma: { gerekce: 'Diğer gerekçe' },
    }] } },
  })
  render(<MemoryRouter initialEntries={['/harita?inceleme=' + kimlik]}><Rotalar /></MemoryRouter>)
  return fetch
}

it('kanun kaynağını, Lean kanıtını ve insan incelemesini ayrı gösterir', async () => {
  const u = userEvent.setup()
  const fetch = ac('ML-A1')
  expect(await screen.findByText(kayitAyrinti.alinti_atif)).toBeInTheDocument()
  await u.click(screen.getByRole('button', { name: /Lean denetimi/ }))
  expect(screen.getByText('Mevzuat.Ornek.t1')).toBeInTheDocument()
  expect(screen.getByRole('button', { name: /İnsan incelemesi İncelenmedi/ })).toBeInTheDocument()
  expect(fetch.mock.calls.flat().join()).not.toMatch(/ag\.json|\.gz/)
  await u.selectOptions(screen.getByLabelText('İncelenecek kayıt'), 'ML-Y1')
  expect(await screen.findByText('Kanun 657 m. 6, m. 7')).toBeInTheDocument()
  expect(screen.queryByText('Mevzuat.Ornek.t1')).toBeNull()
})

it('görüş ayrılığında iki gerekçeyi de gösterir ve teorem uydurmaz', async () => {
  const u = userEvent.setup()
  ac('ML-Y1')
  await u.click(await screen.findByRole('button', { name: /Görüş ayrılığı/ }))
  expect(screen.getByText(/İlk gerekçe/)).toBeInTheDocument()
  expect(screen.getByText(/Diğer gerekçe/)).toBeInTheDocument()
  await u.click(screen.getByRole('button', { name: /Teorem yok/ }))
  expect(screen.getByText(/teorem üretilmedi/)).toBeInTheDocument()
})

it('KHK hedefini aynı numaralı kanuna bağlamaz', async () => {
  const u = userEvent.setup()
  ac('ML-A1', 'khk')
  await u.click(await screen.findByRole('button', { name: /KHK 657/ }))
  expect(screen.queryByText('Hedef kaydı aç')).toBeNull()
})

it('dizinde olmayan kimlik için dosya istemez', async () => {
  const fetch = ac('ML-Y9999')
  expect(await screen.findByText(/Bu kimlikle eşleşen/)).toBeInTheDocument()
  expect(fetch.mock.calls.flat().join()).not.toMatch(/9999|\.gz/)
})
