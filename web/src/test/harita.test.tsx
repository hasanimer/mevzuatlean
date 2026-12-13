import { describe, expect, it, vi } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { sahteFetch } from './yardimci'
import type { AgVerisi } from '../lib/tipler'
import type { Dugum, HaritaGorunumu } from '../lib/harita'
import HaritaSayfasi from '../sayfalar/HaritaSayfasi'

// jsdom WebGL sağlamaz. Tuvale gönderilen düğüm ve bağlantıları metin olarak denetle.
vi.mock('../sayfalar/HaritaTuval', () => ({
  default: ({ gorunum }: { gorunum: HaritaGorunumu }) => (
    <div role="img" aria-label="Atıf ağı">{[...gorunum.dugumler.keys()].join(',')} / {[...gorunum.kenarAnahtarlari].join(',')}</div>
  ),
}))

function dugum(id: string, alan = 'idare'): Dugum {
  return { id, no: id, ad: null, alan, durum: 'yururlukte', giden: 0, gelen: 0, sorunlu: 0 }
}

const ag: AgVerisi = {
  aciklama: '',
  bagsiz_kanun_sayisi: 0,
  dugumler: [dugum('657'), dugum('5237', 'ceza'), dugum('6098', 'medeni'), dugum('6100', 'usul')],
  kenarlar: [
    ['657', '5237', 7, 0],
    ['5237', '657', 3, 2],
    ['657', '6098', 0, 1],
    ['6100', '657', 4, 0],
    ['6100', '6098', 6, 3],
  ],
}

async function ac(veri = ag) {
  sahteFetch({ 'ag.json': veri })
  render(<MemoryRouter><HaritaSayfasi /></MemoryRouter>)
  const ayrinti = await screen.findByRole('button', { name: 'Ayrıntılı ağı ve tabloyu aç' })
  expect(screen.queryByRole('img')).toBeNull()
  await userEvent.click(ayrinti)
  await screen.findByRole('img')
  return userEvent.setup()
}

describe('mevzuat haritası', () => {
  it('seçim ve filtreler tuvale, iki yöne, bağlantılara ve kanun toplamlarına birlikte uygulanır', async () => {
    const u = await ac()
    expect(screen.getByText(/4 kanun · 5 bağlantı · 3 sorunlu bağlantı/)).toBeInTheDocument()
    await u.type(screen.getByLabelText('Haritada bul'), '657{Enter}')
    expect(screen.getByText('Yaptığı atıflar (2 kanun, 7 atıf)')).toBeInTheDocument()
    expect(screen.getByText('Aldığı atıflar (2 kanun, 7 atıf)')).toBeInTheDocument()
    await u.click(screen.getByLabelText('Yalnız sorunlu bağlantıları göster'))
    expect(screen.getByRole('img')).toHaveTextContent('657,5237,6098 / 5237>657,657>6098')
    expect(screen.getByText(/3 kanun · 2 bağlantı · 2 sorunlu bağlantı/)).toBeInTheDocument()
    // Sıfır otomatik atıf sayısı, sorunlu kayıt içeren bağlantıyı gizlemez.
    await u.click(screen.getByText('Yaptığı atıflar (1 kanun, 0 atıf)'))
    expect(screen.getByText('Aldığı atıflar (1 kanun, 3 atıf)')).toBeInTheDocument()
    const panel = within(screen.getByRole('region', { name: /Seçili kanun 657/ }))
    expect(panel.getByRole('link', { name: '6098' })).toHaveAttribute('href', '/kanun/6098')
    const tablo = within(screen.getByRole('table', { name: 'Görünen bağlantılar' }))
    expect(tablo.getAllByRole('row')).toHaveLength(3)
    await u.click(screen.getByText(/En çok atıf yapan/))
    const toplamlar = within(screen.getByRole('table', { name: 'Kanunlara göre atıf sayıları' }))
    const satir = toplamlar.getByRole('link', { name: '657' }).closest('tr')!
    expect(within(satir).getAllByRole('cell').slice(-3).map((t) => t.textContent)).toEqual(['0', '3', '3'])
    await u.click(screen.getByText(/Hukuk alanları/))
    await u.click(screen.getByLabelText(/Ceza ve infaz/))
    expect(screen.getByRole('img')).toHaveTextContent('657,6098 / 657>6098')
    expect(panel.getByText('Aldığı atıflar (0 kanun)')).toBeInTheDocument()
    expect(tablo.queryByText('5237')).not.toBeInTheDocument()
    expect(toplamlar.queryByText('5237')).not.toBeInTheDocument()
    expect(within(satir).getAllByRole('cell').slice(-3).map((t) => t.textContent)).toEqual(['0', '0', '1'])
  })

  it('bağlantısız kalan seçimi açıklar, alan gizlenince seçimi kaldırır, filtreler temizlenebilir', async () => {
    const u = await ac()
    await u.type(screen.getByLabelText('Haritada bul'), '657{Enter}')
    await u.click(screen.getByLabelText('Yalnız sorunlu bağlantıları göster'))
    await u.click(screen.getByText(/Hukuk alanları/))
    await u.click(screen.getByLabelText(/Ceza ve infaz/))
    await u.click(screen.getByLabelText(/Medeni hukuk/))
    expect(screen.getByText(/Seçili kanunun bu filtrelere uyan bağlantısı yok/)).toBeInTheDocument()
    expect(screen.queryByRole('table')).not.toBeInTheDocument()
    await u.click(screen.getByLabelText(/İdare, teşkilat/))
    expect(screen.queryByRole('button', { name: 'Seçimi kaldır' })).not.toBeInTheDocument()
    expect(screen.getByText(/seçim kaldırıldı/)).toBeInTheDocument()
    await u.click(screen.getByRole('button', { name: 'Bul' }))
    expect(screen.getByText(/657 sayılı kanunun alanı gizli/)).toBeInTheDocument()
    await u.click(screen.getByRole('button', { name: 'Filtreleri temizle' }))
    expect(screen.getByText(/4 kanun · 5 bağlantı · 3 sorunlu bağlantı/)).toBeInTheDocument()
  })

  it('tüm bağlantılara erişilir ve filtre değişince ilk sayfaya dönülür', async () => {
    const diger = Array.from({ length: 26 }, (_, i) => dugum(String(i + 1)))
    const u = await ac({
      ...ag,
      dugumler: [dugum('657'), ...diger],
      kenarlar: diger.map((d) => ['657', d.id, 1, d.id === '1' ? 1 : 0]),
    })
    await u.click(screen.getByRole('button', { name: 'Sonraki' }))
    expect(screen.getByText('26–26 / 26')).toBeInTheDocument()
    const tablo = () => within(screen.getByRole('table', { name: 'Görünen bağlantılar' }))
    expect(tablo().getByRole('link', { name: '26' })).toBeInTheDocument()
    await u.click(screen.getByLabelText('Yalnız sorunlu bağlantıları göster'))
    expect(tablo().getByRole('link', { name: '1' })).toBeInTheDocument()
    expect(screen.queryByRole('button', { name: 'Sonraki' })).not.toBeInTheDocument()
  })
})

it('sade görünümde atıf yönlerini ayırır ve kanunlar arasında geçiş yapar', async () => {
  const u = await ac()
  await u.click(screen.getByText('Sade görünüme dön'))
  await u.type(screen.getByLabelText('Haritada bul'), '657{Enter}')
  expect(screen.getByText('Bu kanuna atıf yapanlar (2)')).toBeInTheDocument()
  expect(screen.getByText('Bu kanunun atıf yaptıkları (2)')).toBeInTheDocument()
  await u.click(screen.getByRole('button', { name: /6100 .*4 atıf/ }))
  expect(screen.getByText('Bu kanuna atıf yapanlar (0)')).toBeInTheDocument()
})
