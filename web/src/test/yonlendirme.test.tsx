import { describe, expect, it } from 'vitest'
import { render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { rotaBasligi } from '../bilesenler/Duzen'
import { kanun657, kanunlar, kayitAyrinti, kayitlar, meta, metin657 } from './ornekler'

function ac(yol: string) {
  return render(
    <MemoryRouter initialEntries={[yol]}>
      <Rotalar />
    </MemoryRouter>,
  )
}

const SURUM = '0123456789abcdef0123456789abcdef01234567'
const DOSYALAR = {
  'meta.json': meta({ commit: SURUM }),
  'kanunlar.json': kanunlar,
  'kayitlar.json': kayitlar,
  'kayit/ML-A1.json': kayitAyrinti,
  'kanun/657.json': kanun657,
  'metin/657.json': metin657,
}

describe('yönlendirme', () => {
  it('bulgu sayfası kalıcı adresle açılır', async () => {
    sahteFetch(DOSYALAR)
    ac('/bulgu/ML-A1')
    expect(await screen.findByRole('heading', { level: 1, name: /657.*209/ })).toBeInTheDocument()
    expect(screen.getByRole('heading', { name: 'Kaynak ve hedef hüküm' })).toBeInTheDocument()
    expect(screen.getByRole('heading', { name: 'Lean teoremi' })).toBeInTheDocument()
    const lean = await screen.findByRole('link', { name: /Ornek.lean#L7/ })
    expect(lean).toHaveAttribute('href', `https://github.com/hasanimer/mevzuatlean/blob/${SURUM}/MevzuatLean/Gen/Ornek.lean#L7`)
    // dil modeli okuması insan incelemesi olarak gösterilmez
    expect(screen.getAllByText('incelenmedi').length).toBeGreaterThan(0)
  })
  it('kanundaki eski teorem bağlantısı veri sürümüne gider, sabit bağlantı korunur', async () => {
    const t = kayitAyrinti.teoremler[0]
    const sabit = t.url.replace('/main/', '/' + 'a'.repeat(40) + '/')
    sahteFetch({
      ...DOSYALAR,
      'kanun/657.json': { ...kanun657, teoremler: [
        { ...t, kimlik: 'ML-A1' }, { ...t, kimlik: 'ML-A2', ad: 'Sabit', url: sabit },
      ] },
    })
    ac('/kanun/657')
    expect(await screen.findByRole('link', { name: t.ad })).toHaveAttribute('href', t.url.replace('/main/', `/${SURUM}/`))
    expect(screen.getByRole('link', { name: 'Sabit' })).toHaveAttribute('href', sabit)
  })
  it('sürüm bilgisi yoksa değişken dal bağlantısı yerine dosya ve satır gösterilir', async () => {
    sahteFetch({ ...DOSYALAR, 'meta.json': meta({ commit: null }) })
    ac('/bulgu/ML-A1')
    expect(await screen.findByText(/Ornek.lean#L7/)).toBeInTheDocument()
    expect(screen.queryByRole('link', { name: /Ornek.lean#L7/ })).toBeNull()
  })
  it('olmayan bulgu: bulunamadı', async () => {
    sahteFetch(DOSYALAR)
    ac('/bulgu/ML-A99999')
    expect(await screen.findByRole('heading', { name: 'Kayıt bulunamadı' })).toBeInTheDocument()
  })
  it('geçersiz kimlik dosya istemez', async () => {
    const f = sahteFetch(DOSYALAR)
    ac('/bulgu/..%2Fmeta')
    expect(await screen.findByRole('heading', { name: 'Kayıt bulunamadı' })).toBeInTheDocument()
    expect(f.mock.calls.some((c) => String(c[0]).includes('kayit/'))).toBe(false)
  })
  it('kanun sayfası madde konumuna gider ve metni gösterir', async () => {
    sahteFetch(DOSYALAR)
    ac('/kanun/657/m/210')
    expect(await screen.findByRole('heading', { level: 1, name: /657 sayılı Devlet Memurları Kanunu/ })).toBeInTheDocument()
    expect(await screen.findByText(/cenaze giderleri kurumlarınca ödenir/)).toBeInTheDocument()
    // Madde başlığı düzey 3'tür; altındaki "m. 210 ile ilgili sorunlu atıflar" kutusu da başlık taşır (düzey 4).
    expect(screen.getByRole('heading', { level: 3, name: /m\. 210/ })).toBeInTheDocument()
    // aynı numaralı kanun uyarısı
    expect(screen.getByText(/Aynı numaralı başka düzenleme var/)).toBeInTheDocument()
    expect(screen.getByRole('heading', { name: 'Değişiklik geçmişi' })).toBeInTheDocument()
  })
  it('olmayan madde açık uyarı verir', async () => {
    sahteFetch(DOSYALAR)
    ac('/kanun/657/m/999')
    expect(await screen.findByText(/m\. 999 bu kanunun ayrıştırılmış metninde bulunamadı/)).toBeInTheDocument()
  })
  it('madde değişince odak yeni başlığa gider, fıkra isteği sessiz kalmaz', async () => {
    sahteFetch(DOSYALAR)
    const u = userEvent.setup()
    ac('/kanun/657/m/210')
    const alan = await screen.findByLabelText('Maddeye git')
    await u.type(alan, '209/1{Enter}')
    expect(screen.getByRole('alert')).toHaveTextContent('Fıkra seçimi desteklenmiyor')
    await u.click(screen.getByRole('button', { name: 'm. 209 metnini aç' }))
    expect(await screen.findByRole('heading', { level: 3, name: /m\. 209/ })).toHaveFocus()
    expect(alan).toHaveValue('')
    await u.click(screen.getByRole('link', { name: /m\. 210 →/ }))
    expect(await screen.findByRole('heading', { level: 3, name: /m\. 210/ })).toHaveFocus()
    await u.type(alan, 'abc{Enter}')
    expect(screen.getByRole('alert')).toHaveTextContent('Madde numarasını')
  })
  it.each([503, 404, 200])('atıf dosyası alınamadığında veya eksik olduğunda boş sonuç göstermez (%i)', async (status) => {
    const u = userEvent.setup()
    const f = sahteFetch(DOSYALAR, { 'kayitlar.json': Response.json([], { status }) })
    ac('/kanun/657/m/210')
    expect(await screen.findByText(/cenaze giderleri/)).toBeInTheDocument()
    expect(await screen.findByRole('alert')).toHaveTextContent('Atıf kayıtları yüklenemedi.')
    expect(screen.getByText('Bu maddenin atıfları kontrol edilemedi.')).toBeInTheDocument()
    expect(screen.queryByText(/sorunlu atıf kaydı yok/i)).toBeNull()
    expect(f.mock.calls.filter(([ad]) => String(ad).endsWith('/kayitlar.json'))).toHaveLength(1)
    const tekrar = sahteFetch(DOSYALAR)
    await u.click(screen.getByRole('button', { name: 'Yeniden dene' }))
    expect(await screen.findByRole('heading', { name: /m\. 210 ile ilgili sorunlu/ })).toBeInTheDocument()
    expect(screen.queryByText('Atıf kayıtları yüklenemedi.')).toBeNull()
    expect(tekrar).toHaveBeenCalledTimes(1)
  })
  it('başarıyla gelen ve bu kanuna bağlı kaydı olmayan veri boş sonuç verir', async () => {
    sahteFetch({ ...DOSYALAR, 'kanun/657.json': { ...kanun657, kayitlar_kaynak: [], kayitlar_hedef: [] }, 'kayitlar.json': [] })
    ac('/kanun/657/m/210')
    expect(await screen.findByRole('heading', { name: 'm. 210 için sorunlu atıf kaydı yok' })).toBeInTheDocument()
    expect(screen.queryByRole('alert')).toBeNull()
  })
  it('bilinmeyen adres', async () => {
    sahteFetch(DOSYALAR)
    ac('/olmayan-sayfa')
    expect(await screen.findByRole('heading', { name: 'Sayfa bulunamadı' })).toBeInTheDocument()
  })
  it('gezinme bağlantısı ve arama kutusu', async () => {
    sahteFetch(DOSYALAR)
    const u = userEvent.setup()
    ac('/')
    await u.click(screen.getByRole('link', { name: 'Kanun kontrolü' }))
    expect(await screen.findByRole('heading', { level: 1, name: 'Kanun kontrolü' })).toBeInTheDocument()
    const kutu = screen.getByRole('combobox')
    await u.type(kutu, '657 m. 210')
    expect(await screen.findByText(/Anlaşılan: 657 sayılı kanun, m\. 210/)).toBeInTheDocument()
    await u.keyboard('{Enter}')
    expect(await screen.findByText(/cenaze giderleri kurumlarınca ödenir/)).toBeInTheDocument()
  })

  it('madde sayfası maddenin kendi sorunlu atfını ve maddeye yapılan atfı metnin altında gösterir', async () => {
    sahteFetch(DOSYALAR)
    ac('/kanun/657/m/210')
    const kutu = await screen.findByRole('heading', { level: 4, name: /m\. 210 ile ilgili sorunlu atıflar/ })
    const bolum = kutu.closest('section')!
    expect(bolum).toHaveTextContent(/Bu maddenin metnindeki atıflar \(1\)/)
    expect(bolum).toHaveTextContent(/aynı Kanunun m\. 209 hükmüne atıf yapıyor/)
    // "tespit edilemedi" ile "yok" ayrımı korunur
    expect(bolum).toHaveTextContent(/Yollama hükmü: tespit edilemedi/)
    expect(within(bolum).getByRole('link', { name: 'ML-A1' })).toHaveAttribute('href', '/bulgu/ML-A1')
    // hedef madde sayfasında aynı kayıt "bu maddeye yapılan" olarak görünür
    ac('/kanun/657/m/209')
    expect(await screen.findByText(/Başka hükümlerin bu maddeye yaptığı atıflar \(1\)/)).toBeInTheDocument()
  })
  it('kanunun kendi maddelerine yaptığı atıf iki tabloda tekrarlanmaz', async () => {
    sahteFetch(DOSYALAR)
    ac('/kanun/657')
    expect(await screen.findByText(/Kanunun kendi maddelerine yaptığı 1 sorunlu atıf yalnız üstteki tabloda gösterilir/)).toBeInTheDocument()
    expect(screen.getAllByRole('link', { name: 'ML-A1' })).toHaveLength(1)
  })
  it('sekme başlığı rotayla değişir', async () => {
    sahteFetch(DOSYALAR)
    const u = userEvent.setup()
    ac('/kanun/657/m/210')
    await waitFor(() => expect(document.title).toBe('657 sayılı Kanun m. 210 · MevzuatLean'))
    await u.click(screen.getByRole('link', { name: 'Yöntem ve sınırlılıklar' }))
    await waitFor(() => expect(document.title).toBe('Yöntem ve sınırlılıklar · MevzuatLean'))
    await u.click(screen.getByRole('link', { name: 'Veri indirme' }))
    await waitFor(() => expect(document.title).toBe('Veri indirme · MevzuatLean'))
  })
  it('CBK rotalarının sekme başlığı', () => {
    expect(rotaBasligi('/cbk/1')).toBe('CBK 1 · MevzuatLean')
    expect(rotaBasligi('/cbk/1/m/4%2FA')).toBe('CBK 1 m. 4/A · MevzuatLean')
    expect(rotaBasligi('/cbk/1/m/GE%C3%87%C4%B0C%C4%B0%203')).toBe('CBK 1 geçici m. 3 · MevzuatLean')
    expect(rotaBasligi('/cbk')).toBe('Cumhurbaşkanlığı kararnameleri · MevzuatLean')
  })
  it('tema seçimi doğrudan ve yön tuşlarıyla yapılabilir', async () => {
    sahteFetch(DOSYALAR)
    const u = userEvent.setup()
    ac('/')
    const secim = within(screen.getByRole('group', { name: 'Renk teması' }))
    await u.click(secim.getByRole('radio', { name: 'Koyu' }))
    expect(document.documentElement.dataset.tema).toBe('koyu')
    await u.keyboard('{ArrowLeft}')
    expect(secim.getByRole('radio', { name: 'Sistem' })).toBeChecked()
    expect(document.documentElement.dataset.tema).toBe('sistem')
  })
  it('dar ekran menü düğmesi listeyi açar ve kapatır', async () => {
    sahteFetch(DOSYALAR)
    const u = userEvent.setup()
    ac('/')
    const dugme = screen.getByRole('button', { name: /Menü/ })
    expect(dugme).toHaveAttribute('aria-expanded', 'false')
    await u.click(dugme)
    expect(dugme).toHaveAttribute('aria-expanded', 'true')
    await u.keyboard('{Escape}')
    expect(dugme).toHaveAttribute('aria-expanded', 'false')
    expect(dugme).toHaveFocus()
    await u.click(dugme)
    const menu = within(screen.getByRole('navigation', { name: 'Ana gezinme' }))
    expect(menu.getByRole('link', { name: 'Veri indirme' })).toBeInTheDocument()
    const etkin = menu.getByRole('link', { name: 'Ana sayfa' })
    expect(etkin).toHaveAttribute('aria-current', 'page')
    await u.click(etkin)
    expect(dugme).toHaveAttribute('aria-expanded', 'false')
  })
})
