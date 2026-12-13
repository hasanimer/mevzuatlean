import { afterEach, describe, expect, it, vi } from 'vitest'
import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { MemoryRouter, useLocation } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'

const belge = {
  no: '1', ad: 'CUMHURBAŞKANLIĞI TEŞKİLATI HAKKINDA CUMHURBAŞKANLIĞI KARARNAMESİ', tarih: '2018-07-10', sayi: '30474',
  url: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=1', adet: 2, ilgili: 2, teorem: 3,
}
const metinsiz = { no: '17', ad: 'ÖRNEK KARARNAME', tarih: '2018-09-01', sayi: '30522', url: 'https://example.org/17', adet: 0, ilgili: 0 }
const ucuncu = { no: '5', ad: 'BAŞKA KARARNAME', tarih: '2018-07-12', sayi: '30476', url: '', adet: 3, ilgili: 9 }

const ALINTI = '5018 sayılı Kanunun 12 nci maddesi'
const KHK_ALINTI = '375 sayılı Kanun Hükmünde Kararnamenin ek 33 üncü maddesi'

const maddeler = [
  { m: '254', b: 'Görev [3]', p: [`(1) Bu madde ${ALINTI} ile ${KHK_ALINTI} hükümlerine göre uygulanır. [4]`, 'a) Bent metni.'] },
  { m: '255', b: 'Yetki', p: ['(1) İkinci madde metni.'] },
]

const teoremler = [
  { madde: '254', alinti: ALINTI, hedef_tur: 'kanun', hedef_no: '5018', hedef_madde: '12', durum: 'yururlukte', teorem: 'Mevzuat.Hukuk.Cbk.x', url: null },
  { madde: '254', alinti: KHK_ALINTI, hedef_tur: 'khk', hedef_no: '375', hedef_madde: 'EK 33', durum: 'yururlukte', teorem: 'Mevzuat.Hukuk.Cbk.y', url: null },
]

const ilgili = {
  'kky-1': { atif: 0, dayanak: ['254'], ad: 'A Yönetmeliği' },
  'kky-2': { atif: 0, dayanak: [null], ad: 'B Yönetmeliği' },
}

function dosyalar(ek: Record<string, unknown> = {}) {
  return {
    'kanunlar.json': [],
    'cbk/dizin.json': [belge, metinsiz, ucuncu],
    'cbk/1.json.gz': { maddeler, ilgili, teoremler, disarida_sayi: 2, veri_gunu: 20261212 },
    ...ek,
  }
}

function Konum() {
  return <span data-testid="konum">{useLocation().pathname}</span>
}

function ac(yol: string) {
  return render(<MemoryRouter initialEntries={[yol]}><Rotalar /><Konum /></MemoryRouter>)
}

afterEach(() => {
  vi.useRealTimers()
})

describe('CBK madde formu', () => {
  it('select yerine madde numarası formu: geçersiz, bulunamayan ve geçerli girdi', async () => {
    sahteFetch(dosyalar())
    const u = userEvent.setup()
    ac('/cbk/1')
    const alan = await screen.findByLabelText('Maddeye git')
    expect(screen.queryAllByRole('option')).toHaveLength(0)
    await u.type(alan, 'abc')
    await u.click(screen.getByRole('button', { name: 'Göster' }))
    expect(screen.getByRole('alert')).toHaveTextContent('Madde numarasını 5, 14/A, ek 3 veya geçici 2 biçiminde girin.')
    expect(alan).toHaveAttribute('aria-invalid', 'true')
    await u.clear(alan)
    await u.type(alan, '999{Enter}')
    expect(screen.getByRole('alert')).toHaveTextContent('m. 999 bu kararnamenin ayrıştırılmış metninde bulunamadı.')
    expect(screen.getByTestId('konum')).toHaveTextContent('/cbk/1')
    await u.clear(alan)
    await u.type(alan, '254{Enter}')
    expect(await screen.findByText('a) Bent metni.')).toBeInTheDocument()
    expect(screen.getByTestId('konum')).toHaveTextContent('/cbk/1/m/254')
  })
  it('fıkra girdisi maddenin tamamını önerir', async () => {
    sahteFetch(dosyalar())
    const u = userEvent.setup()
    ac('/cbk/1')
    await u.type(await screen.findByLabelText('Maddeye git'), '255/2{Enter}')
    expect(screen.getByRole('alert')).toHaveTextContent('Fıkra seçimi desteklenmiyor')
    await u.click(screen.getByRole('button', { name: 'm. 255 metnini aç' }))
    expect(await screen.findByText('(1) İkinci madde metni.')).toBeInTheDocument()
  })
})

describe('CBK madde görünümü', () => {
  it('dayanak yönetmelikleri tıklamadan ve yönetmelik dizini indirilmeden gösterir', async () => {
    const f = sahteFetch(dosyalar())
    ac('/cbk/1/m/254')
    expect(await screen.findByRole('link', { name: 'A Yönetmeliği' })).toHaveAttribute('href', '/yonetmelik/kky-1')
    const alt = screen.getByRole('heading', { name: 'Kararnamenin tamamını dayanak gösterenler (1)' })
    expect(alt.nextElementSibling).toHaveTextContent('B Yönetmeliği')
    expect(f.mock.calls.some(([u]) => String(u).includes('yonetmelik/dizin.json'))).toBe(false)
  })
  it('konum izi, başlık ve sekme başlığı', async () => {
    sahteFetch(dosyalar())
    ac('/cbk/1/m/254')
    expect(await screen.findByRole('heading', { level: 1, name: 'CBK 1 m. 254' })).toBeInTheDocument()
    const iz = screen.getByRole('navigation', { name: 'Konum' })
    expect(within(iz).getByRole('link', { name: 'CBK 1' })).toHaveAttribute('href', '/cbk/1')
    expect(await screen.findByRole('heading', { level: 2, name: /^m\. 254.*· Görev$/ })).toBeInTheDocument()
    await waitFor(() => expect(document.title).toBe('CBK 1 m. 254 · MevzuatLean'))
  })
  it('kanıt hedefi bağlanır, KHK bağlanmaz, alıntı vurgulanır ve iki yönlü gezinme odak taşır', async () => {
    sahteFetch(dosyalar())
    const u = userEvent.setup()
    ac('/cbk/1/m/254')
    expect(await screen.findByRole('heading', { name: 'Bu maddedeki doğrulanmış atıflar (2)' })).toBeInTheDocument()
    expect(screen.getByRole('link', { name: '5018 sayılı Kanun m. 12' })).toHaveAttribute('href', '/kanun/5018/m/12')
    expect(screen.queryByRole('link', { name: '375 sayılı KHK ek m. 33' })).toBeNull()
    expect(screen.getByText(/375 sayılı KHK ek m\. 33/)).toBeInTheDocument()
    expect(screen.getAllByText('dizinde yürürlükte')).toHaveLength(2)
    expect(screen.getByText(/Bu kararnamede 2 atıf modele alınamadı\. Veri günü: 12\.12\.2026\./)).toBeInTheDocument()
    const vurgu = document.getElementById('atif-0')!
    expect(vurgu.tagName).toBe('MARK')
    expect(vurgu).toHaveClass('atif-vurgu')
    expect(vurgu).toHaveTextContent(ALINTI)
    // satır içi dipnot işareti üst simge
    expect(screen.getByText('[4]').tagName).toBe('SUP')
    expect(screen.getByText('Köşeli parantezli numaralar resmî metnin dipnotlarıdır; dipnot metni için resmî metne bakın.')).toBeInTheDocument()
    await u.click(screen.getAllByRole('button', { name: 'Metinde göster' })[0])
    expect(document.activeElement).toBe(vurgu)
    await u.click(screen.getByRole('button', { name: /^K1/ }))
    expect(document.activeElement).toBe(document.getElementById('kanit-0'))
    expect(document.activeElement?.tagName).toBe('LI')
  })
  it('kanıtsız madde', async () => {
    sahteFetch(dosyalar())
    ac('/cbk/1/m/255')
    expect(await screen.findByText('Bu maddede Lean ile doğrulanmış atıf yok.')).toBeInTheDocument()
    expect(screen.getByText('Bu maddeyi dayanak gösteren yönetmelik bulunamadı.')).toBeInTheDocument()
  })
  it('iki gezinme, madde değişince odak yeni başlıkta, listeye dönünce madde bağlantısında', async () => {
    sahteFetch(dosyalar())
    const u = userEvent.setup()
    ac('/cbk/1/m/254')
    const ust = await screen.findByRole('navigation', { name: 'Madde gezinmesi (üst)' })
    expect(screen.getByRole('navigation', { name: 'Madde gezinmesi (alt)' })).toBeInTheDocument()
    await u.click(within(ust).getByRole('link', { name: 'm. 255' }))
    const baslik = await screen.findByRole('heading', { level: 2, name: /m\. 255/ })
    await waitFor(() => expect(baslik).toHaveFocus())
    await u.click(within(screen.getByRole('navigation', { name: 'Madde gezinmesi (üst)' })).getByRole('link', { name: 'CBK 1 madde listesi' }))
    expect(screen.getByTestId('konum')).toHaveTextContent(/^\/cbk\/1$/)
    await waitFor(() => expect(document.activeElement).toBe(document.getElementById('m-255')))
  })
  it('geçmişten (Geri düğmesi, POP) gelen eski "geldigi" durumu odağı eski maddeye götürmez', async () => {
    sahteFetch(dosyalar())
    render(<MemoryRouter initialEntries={[{ pathname: '/cbk/1', state: { geldigi: '255' } }]}><Rotalar /></MemoryRouter>)
    const baglanti = await screen.findByRole('link', { name: /^m\. 255/ })
    await act(async () => { await new Promise(r => setTimeout(r, 20)) })
    expect(baglanti).not.toHaveFocus()
  })
  it('bulunamayan madde açık uyarı verir', async () => {
    sahteFetch(dosyalar())
    ac('/cbk/1/m/999')
    expect(await screen.findByRole('alert')).toHaveTextContent('m. 999 bu kararnamenin ayrıştırılmış metninde bulunamadı.')
    expect(screen.getByRole('link', { name: 'CBK 1 madde listesi' })).toHaveAttribute('href', '/cbk/1')
  })
})

describe('CBK kararname görünümü', () => {
  const mulgaVeri = {
    maddeler: [{ m: '60', b: null, p: ['(Mülga:RG-2/5/2019-30762-C.K.-34/16 md.)'] }, ...maddeler],
    ilgili: { 'kky-3': { atif: 2, dayanak: ['254', null], ad: 'C YÖNETMELİĞİ' } },
    teoremler: [],
  }
  it('mülga madde dizinde üstü çizili ve erişilebilir adıyla, madde görünümünde rozetle', async () => {
    sahteFetch(dosyalar({ 'cbk/1.json.gz': mulgaVeri }))
    ac('/cbk/1')
    const bag = await screen.findByRole('link', { name: /m\. 60.*\(mülga\)/ })
    expect(bag).toHaveClass('line-through')
    expect(screen.getByRole('heading', { level: 1, name: 'CBK 1' })).toBeInTheDocument()
    expect(screen.getByText('3 madde · 1 ilgili yönetmelik')).toBeInTheDocument()
  })
  it('mülga rozeti', async () => {
    sahteFetch(dosyalar({ 'cbk/1.json.gz': mulgaVeri }))
    ac('/cbk/1/m/60')
    const h = await screen.findByRole('heading', { level: 2, name: /m\. 60/ })
    expect(within(h).getByText('mülga')).toBeInTheDocument()
  })
  it('ilgili yönetmelikte dayanak maddeleri bağlanır, belge düzeyi dayanak yazılır', async () => {
    sahteFetch(dosyalar({ 'cbk/1.json.gz': mulgaVeri }))
    const u = userEvent.setup()
    ac('/cbk/1')
    const bolum = (await screen.findByRole('heading', { name: 'İlgili yönetmelikler (1)' })).closest('section')!
    await u.click(within(bolum).getByText('Yönetmelikleri göster'))
    expect(await within(bolum).findByRole('link', { name: 'C Yönetmeliği' })).toHaveAttribute('href', '/yonetmelik/kky-3')
    expect(within(bolum).getByRole('link', { name: 'm. 254' })).toHaveAttribute('href', '/cbk/1/m/254')
    expect(bolum).toHaveTextContent('kararnamenin tamamı')
    expect(bolum).toHaveTextContent('2 atıf')
  })
  it('ilgili yönetmelik yoksa boş durum metni', async () => {
    sahteFetch(dosyalar({ 'cbk/1.json.gz': { maddeler, ilgili: {}, teoremler } }))
    ac('/cbk/1')
    expect(await screen.findByText('Bu kararnameyi dayanak gösteren ya da ona atıf yapan yönetmelik bulunamadı.')).toBeInTheDocument()
    expect(screen.queryByText('Yönetmelikleri göster')).toBeNull()
  })
  it('kanıt başlığı summary içinde değildir', async () => {
    sahteFetch(dosyalar())
    ac('/cbk/1')
    const h = await screen.findByRole('heading', { name: 'Lean ile doğrulanan atıflar (2)' })
    expect(h.closest('summary')).toBeNull()
    expect(screen.getByText('Kanıtları göster').tagName).toBe('SUMMARY')
  })
  it('uzun kararnamede dizin kapalı gelir, başlık süzgeci açar ve süzer', async () => {
    const uzun = Array.from({ length: 61 }, (_, i) => ({ m: String(i + 1), b: i === 6 ? 'Hukuk ve Mevzuat Genel Müdürlüğü [2]' : 'Görev ' + (i + 1), p: ['(1) Metin.'] }))
    sahteFetch(dosyalar({ 'cbk/1.json.gz': { maddeler: uzun, ilgili: {}, teoremler: [] } }))
    const u = userEvent.setup()
    ac('/cbk/1')
    const ozet = await screen.findByText('Bütün maddeleri göster (61)')
    expect(ozet.closest('details')).not.toHaveAttribute('open')
    expect(screen.queryByRole('link', { name: /^m\. 7 / })).toBeNull()
    await u.type(screen.getByLabelText('Başlıkta ara'), 'mevzuat genel')
    expect(ozet.closest('details')).toHaveAttribute('open')
    expect(screen.getByRole('link', { name: 'm. 7 Hukuk ve Mevzuat Genel Müdürlüğü' })).toBeInTheDocument()
    expect(await screen.findByText('1 madde gösteriliyor')).toBeInTheDocument()
  })
  it('bölüm başlığı sonraki maddelerin grubunu başlatır', async () => {
    const bolumlu = [
      { m: '1', b: 'Amaç', p: ['(1) Metin.', 'İKİNCİ BÖLÜM', 'Teşkilat'] },
      { m: '2', b: 'Teşkilat', p: ['(1) Metin.'] },
    ]
    sahteFetch(dosyalar({ 'cbk/1.json.gz': { maddeler: bolumlu, ilgili: {}, teoremler: [] } }))
    ac('/cbk/1')
    expect(await screen.findByRole('heading', { level: 3, name: 'İKİNCİ BÖLÜM · Teşkilat' })).toBeInTheDocument()
  })
  it('bölüm grup başlığında ve madde kartında dipnot işaretleri gösterilmez', async () => {
    const bolumlu = [
      { m: '1', b: 'Amaç', p: ['(1) Metin.', 'İKİNCİ BÖLÜM', 'Aile ve Sosyal Hizmetler Bakanlığı [45] [46]'] },
      { m: '2', b: 'Teşkilat', p: ['(1) Metin.'] },
    ]
    sahteFetch(dosyalar({ 'cbk/1.json.gz': { maddeler: bolumlu, ilgili: {}, teoremler: [] } }))
    ac('/cbk/1')
    expect(await screen.findByRole('heading', { level: 3, name: 'İKİNCİ BÖLÜM · Aile ve Sosyal Hizmetler Bakanlığı' })).toBeInTheDocument()
    cleanup()
    ac('/cbk/1/m/1')
    expect(await screen.findByText('İKİNCİ BÖLÜM · Aile ve Sosyal Hizmetler Bakanlığı')).toBeInTheDocument()
  })
  it('uzun dizin kapalıyken durum metni listenin kapalı olduğunu söyler', async () => {
    const uzun = Array.from({ length: 61 }, (_, i) => ({ m: String(i + 1), b: 'Görev ' + (i + 1), p: ['(1) Metin.'] }))
    sahteFetch(dosyalar({ 'cbk/1.json.gz': { maddeler: uzun, ilgili: {}, teoremler: [] } }))
    ac('/cbk/1')
    await screen.findByText('Bütün maddeleri göster (61)')
    expect(screen.getByText('61 madde (liste kapalı)')).toHaveAttribute('role', 'status')
    expect(screen.queryByText(/madde gösteriliyor/)).toBeNull()
  })
  it('"Daha fazla göster" son sayfayı açınca odak ilk yeni öğeye geçer', async () => {
    const kanitlar = Array.from({ length: 17 }, (_, i) => ({ ...teoremler[0], madde: '254', teorem: 'Mevzuat.Hukuk.Cbk.t' + i }))
    sahteFetch(dosyalar({ 'cbk/1.json.gz': { maddeler, ilgili, teoremler: kanitlar } }))
    const u = userEvent.setup()
    ac('/cbk/1')
    await u.click(await screen.findByText('Kanıtları göster'))
    await u.click(screen.getByRole('button', { name: 'Daha fazla göster (kalan 2)' }))
    expect(screen.queryByRole('button', { name: /Daha fazla göster/ })).toBeNull()
    await waitFor(() => expect(document.activeElement).not.toBe(document.body))
    expect(document.activeElement?.tagName).toBe('A')
    expect(document.getElementById('kanit-15')?.contains(document.activeElement)).toBe(true)
  })
})

describe('CBK liste görünümü', () => {
  it('künye, süzgeç, sıralama ve yerel metni olmayan kararname', async () => {
    sahteFetch(dosyalar())
    const u = userEvent.setup()
    ac('/cbk')
    expect(await screen.findByLabelText('Kararname ara')).toBeInTheDocument()
    expect(screen.getByText(/RG 10\.07\.2018 \/ 30474/)).toBeInTheDocument()
    expect(screen.getByText(/3 doğrulanmış atıf/)).toBeInTheDocument()
    expect(screen.queryByText(/0 ilgili yönetmelik/)).toBeNull()
    expect(screen.getByText(/Yalnız resmî metin/)).toBeInTheDocument()
    const basliklar = () => screen.getAllByRole('heading', { level: 2 }).map(h => h.textContent)
    expect(basliklar()[0]).toMatch(/^CBK 1 /)
    await u.selectOptions(screen.getByLabelText('Sırala'), 'İlgili yönetmelik sayısı')
    expect(basliklar()[0]).toMatch(/^CBK 5 /)
    await u.selectOptions(screen.getByLabelText('Sırala'), 'Doğrulanmış atıf sayısı')
    expect(basliklar()[0]).toMatch(/^CBK 1 /)
    await u.click(screen.getByLabelText('Yalnız madde metni olanlar'))
    expect(screen.queryByText(/Yalnız resmî metin/)).toBeNull()
    expect(screen.queryByRole('link', { name: /CBK 17/ })).toBeNull()
  })
  it('Resmî Gazete yılı ve sayısıyla arar; durum duyurusu gecikmeli güncellenir', async () => {
    sahteFetch(dosyalar())
    ac('/cbk')
    const kutu = await screen.findByLabelText('Kararname ara')
    expect(screen.getByRole('status')).toHaveTextContent('3 kararname')
    vi.useFakeTimers()
    fireEvent.change(kutu, { target: { value: '30474' } })
    expect(screen.getAllByRole('heading', { level: 2 })).toHaveLength(1)
    expect(screen.getByRole('status')).toHaveTextContent('3 kararname')
    act(() => { vi.advanceTimersByTime(300) })
    expect(screen.getByRole('status')).toHaveTextContent('“30474” için 1 kararname')
    fireEvent.change(kutu, { target: { value: '2018' } })
    act(() => { vi.advanceTimersByTime(300) })
    expect(screen.getByRole('status')).toHaveTextContent('“2018” için 3 kararname')
  })
  it('madde başlığında arar', async () => {
    sahteFetch(dosyalar({ 'cbk/basliklar.json': [['1', '7', 'Hukuk ve Mevzuat Genel Müdürlüğü'], ['1', '8', 'Diğer']] }))
    const u = userEvent.setup()
    ac('/cbk')
    await u.type(await screen.findByLabelText('Kararname ara'), 'mevzuat genel')
    expect(await screen.findByRole('heading', { name: 'Madde başlığında (1)' })).toBeInTheDocument()
    expect(screen.getByRole('link', { name: 'CBK 1 m. 7 · Hukuk ve Mevzuat Genel Müdürlüğü' })).toHaveAttribute('href', '/cbk/1/m/7')
  })
  it('yalnız madde başlığında eşleşme varken duyuru "eşleşen yok" demez', async () => {
    sahteFetch(dosyalar({ 'cbk/basliklar.json': [['1', '7', 'Hukuk ve Mevzuat Genel Müdürlüğü'], ['1', '8', 'Diğer']] }))
    const u = userEvent.setup()
    ac('/cbk')
    await u.type(await screen.findByLabelText('Kararname ara'), 'mevzuat genel')
    await screen.findByRole('heading', { name: 'Madde başlığında (1)' })
    await waitFor(() => expect(screen.getByRole('status')).toHaveTextContent('“mevzuat genel” için 0 kararname, madde başlığında 1 sonuç'))
    expect(screen.getByRole('status')).not.toHaveTextContent(/Eşleşen kararname yok/)
  })
  it('numara ve madde yönlendirmesi biçimindeki aramada başlık dosyası indirilmez', async () => {
    const f = sahteFetch(dosyalar({ 'cbk/basliklar.json': [] }))
    const u = userEvent.setup()
    ac('/cbk')
    await u.type(await screen.findByLabelText('Kararname ara'), 'CBK 1 m. 254')
    await u.clear(screen.getByLabelText('Kararname ara'))
    await u.type(screen.getByLabelText('Kararname ara'), '2018')
    expect(f.mock.calls.some(([x]) => String(x).includes('basliklar.json'))).toBe(false)
  })
  it('dizinde olmayan kararname', async () => {
    sahteFetch(dosyalar())
    ac('/cbk/999')
    expect(await screen.findByRole('heading', { name: 'Kararname bulunamadı' })).toBeInTheDocument()
    await waitFor(() => expect(document.title).toBe('Kararname bulunamadı · MevzuatLean'))
  })
})
