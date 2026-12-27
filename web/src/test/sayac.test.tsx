import { describe, expect, it } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import Sayac from '../bilesenler/Sayac'
import Dagilim from '../bilesenler/Dagilim'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { meta } from './ornekler'

describe('sayaçlar uydurma üretmez', () => {
  it('değer yoksa "veri yok"', () => {
    render(<dl><Sayac baslik="İncelenen atıf" deger={null} /></dl>)
    expect(screen.getByText('veri yok')).toBeInTheDocument()
  })
  it('undefined da "veri yok"', () => {
    render(<dl><Sayac baslik="X" deger={undefined} /></dl>)
    expect(screen.getByText('veri yok')).toBeInTheDocument()
  })
  it('sıfır sıfır olarak yazılır', () => {
    render(<dl><Sayac baslik="İnsan tarafından incelenen kayıt" deger={0} /></dl>)
    expect(screen.getByText('0')).toBeInTheDocument()
    expect(screen.queryByText('veri yok')).not.toBeInTheDocument()
  })
  it('Türkçe binlik ayırıcı', () => {
    render(<dl><Sayac baslik="Y" deger={15140} /></dl>)
    expect(screen.getByText('15.140')).toBeInTheDocument()
  })

  it('payda "274 / 287" biçiminde yazılır', () => {
    render(<dl><Sayac baslik="Lean önermesi bağlanan kayıt" deger={274} payda={287} /></dl>)
    expect(screen.getByTestId('sayac')).toHaveTextContent('274 / 287')
  })
  it('dağılım toplamı yazılır; sayaçtan farklıysa fark gizlenmez', () => {
    render(<Dagilim baslik="D" satirlar={[{ ad: 'a', sayi: 2 }, { ad: 'b', sayi: 1 }]} beklenenToplam={2} />)
    expect(screen.getByTestId('dagilim-toplam')).toHaveTextContent('3')
    expect(screen.getByText(/ana sayaçtan \(2\) farklıdır/)).toBeInTheDocument()
  })

  it('ana sayfa: eksik sayaç "veri yok", insan incelemesi 0', async () => {
    sahteFetch({ 'meta.json': meta(), 'kanunlar.json': [] })
    render(
      <MemoryRouter initialEntries={['/']}>
        <Rotalar />
      </MemoryRouter>,
    )
    const sayaclar = await screen.findAllByTestId('sayac')
    // Adayların kaynağı ve otomatik taramada yollama için ikişer sayaç, ayrıca taranan kanun, Lean ve insan.
    expect(sayaclar).toHaveLength(7)
    const incelenen = sayaclar.find((s) => within(s).queryByText('İncelenen atıf'))!
    expect(within(incelenen).getByText('veri yok')).toBeInTheDocument()
    const insan = sayaclar.find((s) => within(s).queryByText('İnsan tarafından incelenen kayıt'))!
    expect(within(insan).getByText('0')).toBeInTheDocument()
    expect(screen.getByText(/Değişiklik kaydı: henüz üretilmedi/)).toBeInTheDocument()
    // Sırada yeni sayaç yoksa değer uydurulmaz
    const yollamali = sayaclar.find((s) => within(s).queryByText('Yollama hükmü tespit edilen'))!
    expect(within(yollamali).getByText('veri yok')).toBeInTheDocument()
    expect(screen.queryByText(/\d+ = \d+ \+ \d+/)).not.toBeInTheDocument()
    expect(screen.queryByText(/kayıt elle derlendi/)).not.toBeInTheDocument()
  })

  it('arama girişten hemen sonra, insan incelemesi uyarısı görünür, yöntem açıklaması kapalıdır', async () => {
    sahteFetch({ 'meta.json': meta(), 'kanunlar.json': [] })
    render(
      <MemoryRouter>
        <Rotalar />
      </MemoryRouter>,
    )
    const uyari = await screen.findByText('Kayıtları henüz bir hukukçu incelemedi.')
    const arama = screen.getByRole('search')
    const baslik = screen.getByRole('heading', { level: 1 })
    expect(baslik.nextElementSibling?.nextElementSibling).toBe(arama)
    expect(arama.compareDocumentPosition(uyari) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(uyari).toBeVisible()
    expect(screen.getByText('Sonuçlar nasıl değerlendirilmeli?').closest('details')).not.toHaveAttribute('open')
  })

  it.each([
    [287, 162, 97, '287 = 259 + 28', '259 = 162 + 97'],
    [19, 0, 12, '19 = 12 + 7', '12 = 0 + 12'],
  ] as const)('adayların kaynağı ve yollama dağılımı ayrı gösterilir (%i toplam aday)', async (aday, karsilanan, kalan, kaynak, dagilim) => {
    const sayaclar = {
      ...meta().sayaclar,
      sorunlu_aday: { deger: aday },
      yollamali: { deger: karsilanan },
      yollamasiz: { deger: kalan },
    }
    sahteFetch({ 'meta.json': meta({ sayaclar }), 'kanunlar.json': [] })
    render(
      <MemoryRouter>
        <Rotalar />
      </MemoryRouter>,
    )
    const adaylar = await screen.findByRole('region', { name: 'Adayların kaynağı' })
    const yollama = screen.getByRole('region', { name: 'Otomatik taramada yollama' })
    expect(within(adaylar).getByText(kaynak)).toBeVisible()
    expect(within(yollama).getByText(dagilim)).toBeVisible()
    expect(yollama).toHaveTextContent('Elle derlenen kayıtlar bu ayrıma girmez.')
    expect(screen.queryByText(/her sayı bir öncekinin içinden çıkar/)).not.toBeInTheDocument()
  })

  it('otomatik tarama toplamı aday sayısını aştığında eksi kayıt üretmeden farkı gösterir', async () => {
    const sayaclar = { ...meta().sayaclar, yollamali: { deger: 3 }, insan_incelemesi: { deger: 1 } }
    sahteFetch({ 'meta.json': meta({ sayaclar }), 'kanunlar.json': [] })
    render(
      <MemoryRouter>
        <Rotalar />
      </MemoryRouter>,
    )
    expect(await screen.findByText('Tarama kayıtlarının sayısı toplam aday sayısını aşıyor.')).toBeVisible()
    expect(screen.queryByText(/kayıt elle derlendi/)).not.toBeInTheDocument()
    expect(screen.getByText('1 kayıt insan incelemesinden geçti.')).toBeVisible()
  })

  it.each([[0, /insan incelemesi başlamadı/], [24, /yalnız 24 kayıt insan incelemesinden geçti/]])(
    'yöntem sayfası insan incelemesini sayaçtan yazar: %i',
    async (deger, metin) => {
      sahteFetch({ 'meta.json': meta({ sayaclar: { ...meta().sayaclar, insan_incelemesi: { deger } } }) })
      render(
        <MemoryRouter initialEntries={['/yontem']}>
          <Rotalar />
        </MemoryRouter>,
      )
      expect(await screen.findByText(metin)).toBeInTheDocument()
    },
  )

  it('ana sayfa: ham kodlar düz Türkçe, geliştirici dökümü kapalı ayrıntıda, örnek bulgu veriden', async () => {
    sahteFetch({
      'meta.json': meta({
        karar_dagilimi: { gercek_yollamali: 3, gercek_yollamasiz: 2, sahte: 7, belirsiz: 1 },
        ornek_bulgu: {
          kimlik: 'ML-A1', secim_kurali: 'kural', kaynak_no: '657', kaynak_ad: 'DEVLET MEMURLARI KANUNU', kaynak_madde: '210',
          kaynak_baslik: 'Cenaze giderleri', hedef_no: '657', hedef_ad: 'DEVLET MEMURLARI KANUNU', ayni_kanun: true,
          hedef_madde: '209', hedef_baslik: 'Tedavi yardımı', tur_ad: 'Mülga maddeye atıf', mulga_eden: '5510/106',
          oncelik: 'Yüksek', insan: 'incelenmedi',
        },
      }),
      'kanunlar.json': [],
    })
    const { container } = render(
      <MemoryRouter initialEntries={['/']}>
        <Rotalar />
      </MemoryRouter>,
    )
    expect(await screen.findByText(/yollamayla karşılanan 3 · karşılığı bulunamayan 2 · gerçek sorun değil \(elenen\) 7 · belirsiz 1/)).toBeInTheDocument()
    expect(container.textContent).not.toMatch(/gercek_yollama|sahte \d/)
    expect(screen.getByText(/elenen 7 aday da insan tarafından denetlenmedi/)).toBeInTheDocument()
    const ayrinti = screen.getByText('Teknik ayrıntılar').closest('details')!
    expect(ayrinti).not.toHaveAttribute('open')
    expect(within(ayrinti).getByText(/Veri bileşenlerinin durumu/)).toBeInTheDocument()
    expect(screen.getByRole('heading', { name: 'Örnek bulgu' })).toBeInTheDocument()
    expect(screen.getByText(/kaldıran: 5510 sayılı düzenleme, m\. 106/)).toBeInTheDocument()
    expect(screen.getByRole('link', { name: /Kaydın ayrıntısını görün \(ML-A1\)/ })).toHaveAttribute('href', '/bulgu/ML-A1')
  })

  it('ana sayfa: meta.json yoksa sayı uydurulmaz', async () => {
    sahteFetch({ 'kanunlar.json': [] })
    render(
      <MemoryRouter initialEntries={['/']}>
        <Rotalar />
      </MemoryRouter>,
    )
    expect(await screen.findByText(/Özet veri: henüz üretilmedi/)).toBeInTheDocument()
    expect(screen.queryAllByTestId('sayac')).toHaveLength(0)
  })
})
