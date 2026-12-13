// Ek katmanlar sayfası: dosya yoksa boş durum, varsa ayrı etiketli gösterim (uydurma sayı yok).
import { describe, expect, it } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { kanunlar, kayitlar, meta } from './ornekler'

function ac(yol: string) {
  return render(
    <MemoryRouter initialEntries={[yol]}>
      <Rotalar />
    </MemoryRouter>,
  )
}

// Sentetik örnek: gerçek bir kayıt değildir, yalnız biçimi sınar.
const EK = {
  durum: 'mevcut',
  kaynak: 'results/ek_okuma/kabul.json',
  not: 'Dil modeli (yapay zekâ) okuması, ek tur.',
  aday_sayisi: 2,
  cikti_dosyasi: 1,
  ozet: { aday: 2, okunan: 2, kabul: 1, red: 1, kaniti_tutmayan: 0, dagilim: {} },
  kayitlar: [
    {
      id: 'G1', kume: 'genis', sonuc: 'kabul', karar: 'gercek_yollamasiz', karar_ad: 'Sorunlu atıf; yollama hükmü tespit edilemedi',
      kaynak_tur: 'KANUN', kaynak_no: '657', kaynak_anahtar: '657', kaynak_ad: 'DEVLET MEMURLARI KANUNU', kaynak_madde: '1',
      hedef_tur: 'kanun', hedef_no: '9999', hedef_ad: null, hedef_madde: '2', tur: 'hedef mülga', neden: 'örnek gerekçe',
      alinti_atif: null, alinti_mulga: null, mulga_eden: null, yollama: null, kanit_sorunu: null,
      yz_okumasi: true, insan_dogrulama: 'incelenmedi',
    },
    {
      id: 'G2', kume: 'genis', sonuc: 'red', karar: 'sahte', karar_ad: 'Sorun yok (yanlış alarm)',
      kaynak_tur: 'YONETMELIK', kaynak_no: '5', kaynak_anahtar: 'YONETMELIK:5_5', kaynak_ad: null, kaynak_madde: '3',
      hedef_tur: 'kanun', hedef_no: '657', hedef_ad: null, hedef_madde: '4', tur: 'hedef madde yok', neden: 'örnek',
      alinti_atif: null, alinti_mulga: null, mulga_eden: null, yollama: null, kanit_sorunu: null,
      yz_okumasi: true, insan_dogrulama: 'incelenmedi',
    },
  ],
}

describe('ek katmanlar', () => {
  it('dosyalar yoksa "henüz üretilmedi" gösterir, sayı uydurmaz', async () => {
    sahteFetch({ 'meta.json': meta(), 'ek_okuma.json': { durum: 'henuz_uretilmedi', kaynak: 'results/ek_okuma/kabul.json', not: '', ozet: null, aday_sayisi: null, cikti_dosyasi: null, kayitlar: [] } })
    ac('/ek')
    expect(await screen.findByText(/Ek okuma kabulü: henüz üretilmedi/)).toBeInTheDocument()
    expect(await screen.findByText(/Geniş tarama adayları: henüz üretilmedi/)).toBeInTheDocument()
    expect(screen.queryByRole('table')).toBeNull()
  })
  it('kabul edilen kayıt yapay zekâ okuması olarak, insan incelemesi "incelenmedi" ile gösterilir', async () => {
    sahteFetch({ 'meta.json': meta(), 'ek_okuma.json': EK, kanunlar, kayitlar })
    ac('/ek')
    const tablo = await screen.findByRole('table', { name: /dil modeli okuması; insan incelemesi değildir/ })
    const satirlar = within(tablo).getAllByRole('row')
    expect(satirlar).toHaveLength(2) // başlık + yalnız kabul edilen (varsayılan süzgeç)
    expect(within(tablo).getByText('G1')).toBeInTheDocument()
    expect(within(tablo).queryByText('G2')).toBeNull()
    expect(within(tablo).getByText('incelenmedi')).toBeInTheDocument()
    expect(screen.getByRole('heading', { name: /yapay zekâ okuması, ek tur/ })).toBeInTheDocument()
  })
})
