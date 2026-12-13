import { describe, expect, it, vi } from 'vitest'
import { render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter, Route, Routes, useLocation, useNavigate } from 'react-router-dom'
import KanunAramaKutusu from '../bilesenler/KanunAramaKutusu'
import { kanunlar } from './ornekler'
import { sahteFetch } from './yardimci'

function Hedef() {
  const konum = useLocation()
  const git = useNavigate()
  return <button onClick={() => git(-1)}>Geri {konum.pathname}{konum.search}</button>
}

function ac() {
  sahteFetch({ 'kanunlar.json': kanunlar })
  render(
    <MemoryRouter>
      <Routes>
        <Route path="/" element={<KanunAramaKutusu buyuk />} />
        <Route path="*" element={<Hedef />} />
      </Routes>
    </MemoryRouter>,
  )
  return userEvent.setup()
}

describe('Kanun arama kutusu', () => {
  it('boş ve sonuçsuz sorgularda uyarır, alanı düzeltince uyarıyı kaldırır', async () => {
    const u = ac()
    const girdi = screen.getByRole('combobox')
    await u.click(screen.getByRole('button', { name: 'Ara' }))
    expect(screen.getByRole('status')).toHaveTextContent(/yazın/)
    await u.type(girdi, '9999{Enter}')
    expect(screen.getByRole('status')).toHaveTextContent(/bulunamadı/)
    await u.clear(girdi)
    await u.type(girdi, 'eşleşmeyen kanun{Enter}')
    expect(screen.getByRole('status')).toHaveTextContent(/bulunamadı/)
    await u.clear(girdi)
    await u.type(girdi, 'TBK')
    expect(screen.getByRole('status')).not.toHaveTextContent(/bulunamadı/)
  })

  it('fıkrayı açıklayıp maddeyi ancak kullanıcı seçerse açar', async () => {
    const u = ac()
    await u.type(screen.getByRole('combobox'), 'TBK 344/1{Enter}')
    expect(screen.getByRole('status')).toHaveTextContent(/Fıkra düzeyinde/)
    expect(screen.queryByRole('listbox')).not.toBeInTheDocument()
    await u.click(screen.getByRole('button', { name: /TBK 344 metnini aç/ }))
    expect(screen.getByRole('button', { name: 'Geri /kanun/6098/m/344' })).toBeInTheDocument()
  })

  it('tam adı ve maddeyi tıklayarak açar, geri gelince aramayı korur', async () => {
    const u = ac()
    const arama = 'Türk Borçlar Kanunu 344'
    await u.type(screen.getByRole('combobox'), arama)
    await u.click(await screen.findByRole('option', { name: /Türk Borçlar Kanunu.*m\. 344/ }))
    await u.click(screen.getByRole('button', { name: 'Geri /kanun/6098/m/344' }))
    expect(screen.getByRole('combobox')).toHaveValue(arama)
  })

  it('ok tuşuyla seçilen tertibi görünür kılar ve Enter ile açar', async () => {
    const u = ac()
    await u.type(screen.getByRole('combobox'), '657')
    const ikinci = await screen.findByRole('option', { name: /Eski Bir Kanun/ })
    const kaydir = vi.spyOn(ikinci, 'scrollIntoView')
    await u.keyboard('{ArrowDown}')
    expect(ikinci).toHaveAttribute('aria-selected', 'true')
    expect(kaydir).toHaveBeenCalledWith({ block: 'nearest' })
    await u.keyboard('{Enter}')
    expect(screen.getByRole('button', { name: 'Geri /kanun/657t3' })).toBeInTheDocument()
  })

  it('örnek bağlantıları doğrudan maddeye götürür', async () => {
    const u = ac()
    expect(screen.getByRole('link', { name: 'TBK 344' })).toHaveAttribute('href', '/kanun/6098/m/344')
    await u.click(screen.getByRole('link', { name: '657 m. 93' }))
    expect(screen.getByRole('button', { name: 'Geri /kanun/657/m/93' })).toBeInTheDocument()
  })
})
