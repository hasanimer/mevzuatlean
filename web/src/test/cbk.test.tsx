import { it, expect } from 'vitest'
import { screen, render } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { cbkAra } from '../lib/cbk'

const belge = { no: '1', ad: 'Cumhurbaşkanlığı Teşkilatı', adet: 1, tarih: null, sayi: '30474', ilgili: 1, url: '' }

it('CBK ve kanun numaralarını ayırır, harfli maddeyi kodlar', () => {
  expect(cbkAra('CBK 1 m. 4/A', [belge])[0].yol).toBe('/cbk/1/m/4%2FA')
  expect(cbkAra('teskilati', [belge])[0].no).toBe('1')
  expect(cbkAra('CBK 17', [belge])).toHaveLength(0)
})

it('ana aramadan CBK maddesine ve dayanak gösteren yönetmeliğe gider', async () => {
  const u = userEvent.setup()
  sahteFetch({
    'kanunlar.json': [], 'cbk/dizin.json': [belge],
    'cbk/1.json.gz': { maddeler: [{ m: '254', b: 'Görev', p: ['Madde metni örneği'] }],
      ilgili: { 'kky-352545': { atif: 3, dayanak: ['254'] } } },
    'yonetmelik/dizin.json': [{ kimlik: 'kky-352545', ad: 'Örnek Yönetmelik', bulgular: [] }],
  })
  render(<MemoryRouter><Rotalar /></MemoryRouter>)
  await u.type(screen.getByRole('combobox'), 'CBK 1 m. 254')
  await screen.findByRole('option', { name: /CBK 1 m. 254/ })
  await u.keyboard('{Enter}')
  expect(await screen.findByText('Madde metni örneği')).toBeInTheDocument()
  await u.click(screen.getByText(/Bu maddeyi dayanak/))
  expect(await screen.findByRole('link', { name: 'Örnek Yönetmelik' })).toHaveAttribute('href', '/yonetmelik/kky-352545')
})
