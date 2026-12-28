// Bulgu sayfasının anlaşılırlığı: "Kısaca" kutusu, iç kodların düz Türkçe gösterimi, bölüm sırası ve ortak etiket sözlüğü.
// Örnek kayıtlar sentetiktir (gerçek veri dosyası varsa ML-A29 ayrıca denenir).
import { describe, expect, it } from 'vitest'
import { render, screen, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { Rotalar } from '../App'
import { sahteFetch } from './yardimci'
import { kayitAyrinti, meta } from './ornekler'
import { bulguKisaca, etiket, hukukcuYollamaBuldu, kodlariCevir, KESINLIK, olayYazi, yollamaDurumu } from '../lib/etiketler'

function ac(yol: string) {
  return render(
    <MemoryRouter initialEntries={[yol]}>
      <Rotalar />
    </MemoryRouter>,
  )
}

/** Yollaması olan, denetimi bulunan sentetik kayıt (ML-A29'un biçimini taklit eder). */
const yollamali = {
  ...kayitAyrinti,
  hedef: { ...kayitAyrinti.hedef, id: '5434', no: '5434', ad: 'EMEKLİ SANDIĞI KANUNU', maddeler: ['104'], madde_gosterim: '104' },
  kaynak: { ...kayitAyrinti.kaynak, madde: '93', madde_gosterim: '93' },
  yollama_var: true,
  yollama: { hukum: '5510 m.104/1', alinti: 'Örnek yollama alıntısı.' },
  yz_okumasi: { karar: 'gercek_yollamali', karar_ad: 'Sorunlu atıf; genel yollama hükmü var', gerekce: 'Örnek gerekçe.', kaynak: 'results/dogrulama/cikti_1.json', not: 'x' },
  ozet: 'Örnek gerekçe.',
  oncelik: 'Düşük',
  hukuk_hedef_durumu: 'mulga',
  hukuk_hedef_durumu_ad: 'hedef mülga',
  kaldirma: { kaldiran_duzenleme: '5510/106', kaldirma_turu: 'mulga', kaldirma_tarihi: '2006-05-31', tarih_turu: 'şerhteki tarih' },
  aym: { karar: 'kapsam_disi', aciklama: 'Örnek açıklama.', kaynak: 'results/aym_iptal_okuma.json' },
  resmi_kaynaklar: [{ ad: '657 sayılı kanun (kaynak)', url: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=657&MevzuatTur=1&MevzuatTertip=5' }],
  zaman_cizelgesi: [{ tarih: '2006-05-31', olay: 'Kaldırma (mulga): 5510/106', rol: 'ilga', kaynak: 'şerh' }],
  denetim: {
    kaynak: 'results/denetim/bulgu_denetimi.json',
    kategoriler: [{ anahtar: 'mulga_madde', ad: 'Mülga maddeye atıf', durum: 'var', kesinlik: 'veriden', dayanak: 'Örnek dayanak.' }],
    sorular: [
      { anahtar: 's2_kaldirma', cevap: '5510 sayılı Kanun, 106', dayanak: 'mulga_eden ve alinti_mulga alanları', kesinlik: 'veriden' },
      { anahtar: 's3_kaldirma_iptali', cevap: 'Hayır (okuma sonucu).', dayanak: "karar 'kapsam_disi'", kesinlik: 'model_okumasi' },
      { anahtar: 's6_karsilik_hukum', cevap: 'Bilinmiyor: karşılık hüküm araştırılmadı.', dayanak: 'Veride karşılık hüküm alanı yok.', kesinlik: 'bilinmiyor' },
      { anahtar: 's8_uygulama_belirsizligi', cevap: 'düşük', dayanak: 'Öncelik kuralı: O6', kesinlik: 'kural' },
    ],
    oncelik: { duzey: 'Düşük', kural: 'O6', gerekce: ['Yollama hükmü var.'], sinirlilik: ['Bu derecelendirme hukuki kesinlik değildir.'] },
  },
}

/** <code> içindeki dosya yolları dışında görünen metin. */
function gorunenMetin(kok: HTMLElement): string {
  const kopya = kok.cloneNode(true) as HTMLElement
  kopya.querySelectorAll('code, pre, a[href^="https://github.com"]').forEach((e) => e.remove())
  return kopya.textContent ?? ''
}

describe('bulgu sayfası anlaşılırlığı', () => {
  it('taramanın bulamadığı yollamayı hukukçu bulduysa sayfa "tespit edilemedi" ile çelişmez', async () => {
    const insan = { durum: 'Yollama bulundu', inceleyen: 'inceleyen-1', tarih: '2026-12-27', not: 'Örnek hüküm m. 8.', kaynak: null }
    const k = { ...kayitAyrinti, yollama_var: false, yollama: null, insan_dogrulama: insan }
    sahteFetch({ 'meta.json': meta(), 'kayit/ML-A1.json': k })
    ac('/bulgu/ML-A1')
    const kisaca = await screen.findByRole('region', { name: 'Kısaca' })
    expect(kisaca.className).not.toContain('bordo')
    expect(kisaca).toHaveTextContent('hukukçu incelemesi bir yollama hükmü buldu')
    expect(kisaca).toHaveTextContent('Hukukçu incelemesi: Yollama bulundu.')
    expect(screen.getByText('Örnek hüküm m. 8.')).toBeInTheDocument()
    expect(kisaca).not.toHaveTextContent('böyle bir hükmün bulunmadığı')
    expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('(yollama hükmünü hukukçu incelemesi buldu)')
    expect(screen.getByText('hukukçu incelemesi buldu (taramada tespit edilemedi)')).toBeInTheDocument()
  })

  it('görüş ayrılığı varsa ya da karar başkaysa tarama sonucu olduğu gibi kalır', () => {
    expect(hukukcuYollamaBuldu(false, { durum: 'Yollama bulundu', gorus_ayriligi: true })).toBe(false)
    expect(hukukcuYollamaBuldu(false, { durum: 'Doğrulandı' })).toBe(false)
    expect(hukukcuYollamaBuldu(true, { durum: 'Yollama bulundu' })).toBe(false)
    expect(yollamaDurumu(false, { durum: 'Yollama bulundu', gorus_ayriligi: true })).toBe('tespit edilemedi')
  })

  it('yollaması olan kayıtta "Kısaca" kutusu nötr renkte ve başlık nitelikli', async () => {
    sahteFetch({ 'meta.json': meta(), 'kayit/ML-A1.json': yollamali })
    ac('/bulgu/ML-A1')
    const kisaca = await screen.findByRole('region', { name: 'Kısaca' })
    expect(kisaca.className).toContain('border-lacivert')
    expect(kisaca.className).not.toContain('bordo')
    expect(kisaca).toHaveTextContent('Kayıtta bu atfı karşılayabilecek bir yollama hükmü var: 5510 m.104/1.')
    expect(kisaca).toHaveTextContent('yapay zekâ (dil modeli) okumasına dayanır')
    expect(kisaca).toHaveTextContent('Kaldıran düzenleme: 5510/106 (nottaki tarih 31.05.2006')
    expect(kisaca).toHaveTextContent('Yeni karşılık hüküm araştırılmadı.')
    expect(kisaca).toHaveTextContent('İnceleme önceliği: düşük (yollama hükmü var).')
    expect(kisaca).toHaveTextContent('bir hukukçu tarafından incelenmedi')
    // resmî kaynak bağlantısı kutunun içinde
    expect(within(kisaca).getByRole('link', { name: '657 sayılı kanun (kaynak)' })).toHaveAttribute('href', expect.stringContaining('mevzuat.gov.tr'))
    expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('Mülga maddeye atıf (kayıtta yollama hükmü var)')
    // sorun türü kartı alarm renginde değil
    const kart = screen.getByText('Sorun türü (aday)').parentElement as HTMLElement
    expect(kart.className).not.toContain('border-bordo')
    // hukuki görüş dili kullanılmaz
    expect(kisaca.textContent).not.toMatch(/büyük olasılıkla|doğrulayın/i)
  })

  it('yollaması tespit edilemeyen kayıtta bordo kalır, "yok" denmez', async () => {
    sahteFetch({ 'meta.json': meta(), 'kayit/ML-A1.json': kayitAyrinti })
    ac('/bulgu/ML-A1')
    const kisaca = await screen.findByRole('region', { name: 'Kısaca' })
    expect(kisaca.className).toContain('border-bordo')
    expect(kisaca).toHaveTextContent('yollama hükmü tespit edilemedi; bu, böyle bir hükmün bulunmadığı anlamına gelmez')
    expect(kisaca.textContent).not.toMatch(/yollama (hükmü )?yok/i)
    expect(screen.getByRole('heading', { level: 1 })).toHaveTextContent('(yollama hükmü tespit edilemedi)')
  })

  it('iç kodlar ve ham JSON görünmez; boş listeler gösterilmez', async () => {
    sahteFetch({ 'meta.json': meta(), 'kayit/ML-A1.json': yollamali })
    const { container } = ac('/bulgu/ML-A1')
    await screen.findByRole('region', { name: 'Kısaca' })
    const metin = gorunenMetin(container)
    for (const kod of ['kapsam_disi', 'model_okumasi', 'mulga_eden', 'alinti_mulga', '(mulga)']) {
      expect(metin, kod).not.toContain(kod)
    }
    expect(metin).not.toMatch(/Kural: O\d/)
    expect(metin).not.toContain('[]')
    expect(metin).not.toContain('{"')
    expect(metin).toContain('İptal kararı bu hükme ilişkin değil')
    expect(metin).toContain('Dayanağı: yapay zekâ (dil modeli) okuması')
    expect(metin).toContain('Dayanağı: metinden kodla doğrulandı')
    expect(metin).toContain('Kaldırma (mülga): 5510/106')
  })

  it('bölüm sırası: Kısaca → kaynak/hedef → yollama → zaman çizelgesi → teknik ayrıntılar (kapalı)', async () => {
    sahteFetch({ 'meta.json': meta(), 'kayit/ML-A1.json': yollamali })
    const { container } = ac('/bulgu/ML-A1')
    await screen.findByRole('region', { name: 'Kısaca' })
    const sira = ['b-kisaca', 'b-hukumler', 'b-yollama', 'b-zaman', 'b-teknik'].map((id) => container.querySelector(`#${id}`))
    sira.forEach((e) => expect(e).not.toBeNull())
    for (let i = 1; i < sira.length; i++) {
      expect(sira[i - 1]!.compareDocumentPosition(sira[i]!) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    }
    const teknik = container.querySelector('#b-teknik') as HTMLDetailsElement
    expect(teknik.tagName).toBe('DETAILS')
    expect(teknik.open).toBe(false)
    // sekiz soru ve Lean teknik ayrıntının içinde
    for (const id of ['b-denetim', 'b-lean']) expect(teknik.querySelector(`#${id}`)).not.toBeNull()
    // "Gerekçe" bölümü (özetin kelimesi kelimesine tekrarı) kaldırıldı
    expect(screen.queryByRole('heading', { name: 'Gerekçe' })).toBeNull()
    expect(screen.getAllByText('Örnek gerekçe.')).toHaveLength(1)
  })

  it('Lean sonucu ve genişletilmiş model tıklanınca açılan tanımla açıklanır', async () => {
    sahteFetch({ 'meta.json': meta(), 'kayit/ML-A1.json': yollamali })
    ac('/bulgu/ML-A1')
    await screen.findByRole('region', { name: 'Kısaca' })
    expect(screen.getByText('Eski model: Hedef madde mülga · Genişletilmiş model: hedef mülga')).toBeInTheDocument()
    const tanim = screen.getByText(/ne demek\?/).closest('details') as HTMLDetailsElement
    expect(tanim.open).toBe(false)
    expect(tanim).toHaveTextContent('Eski model maddeleri yalnız numarasıyla tanır')
    expect(tanim).toHaveTextContent('ek, geçici ve mükerrer maddeleri')
    expect(tanim).toHaveTextContent('Atfın hukuki sonucunu ve yorumunu denetlemez')
  })
})

describe('etiket sözlüğü', () => {
  it('bilinen kodu çevirir, bilinmeyeni alt çizgisiz yazar, boş değere "bilinmiyor" der', () => {
    expect(etiket(KESINLIK, 'model_okumasi')).toBe('yapay zekâ (dil modeli) okuması')
    expect(etiket(KESINLIK, 'yeni_bir_kod')).toBe('yeni bir kod')
    expect(etiket(KESINLIK, null)).toBe('bilinmiyor')
  })
  it('"tespit edilemedi" ile "yok" ayrımını korur', () => {
    expect(yollamaDurumu(true)).toBe('var')
    expect(yollamaDurumu(false)).toBe('tespit edilemedi')
    expect(yollamaDurumu(null)).toBe('belirsiz')
  })
  it('serbest metindeki alan adlarını ve kuralları çevirir', () => {
    expect(kodlariCevir('mulga_eden ve alinti_mulga alanları')).toBe('kaldıran düzenleme ve mülgalık notu alanları')
    expect(kodlariCevir('Öncelik kuralı: O6')).toBe('Öncelik kuralı: Yollama hükmü var')
    expect(olayYazi('Kaldırma (iptal): AYM')).toBe('Kaldırma (iptal): AYM')
    expect(olayYazi('Kaldırma (mulga): 5510/106')).toBe('Kaldırma (mülga): 5510/106')
  })
})

describe('Kısaca: hat öncesi kayıtta yollama notu', () => {
  // Gerekçe: ML-H2'de yollama_var boş ama ilk elle derlenen listede yollama notu var; öncelik gerekçesi
  // "yollama hükmü var" derken Kısaca "belirlenemedi" deyip kendisiyle çelişiyordu.
  const temel = {
    kume: 'hat_oncesi',
    kaynak: { no: '5271', ad: 'CEZA MUHAKEMESİ KANUNU', madde: '85' },
    hedef: { no: '5271', ad: 'CEZA MUHAKEMESİ KANUNU', madde_gosterim: '250' },
    tur: 'Hedef madde mülga',
    sonuc: null,
    mulga_eden: null,
    zaman_cizelgesi: [],
    yollama_var: null,
    oncelik: 'Düşük',
    denetim: null,
    insan_dogrulama: { durum: 'incelenmedi' },
  }
  it('listedeki yollama notunu kaynağını belirterek aktarır, "var" diye kesinleştirmez', () => {
    const { cumleler, yollamali } = bulguKisaca({ ...temel, yollama: { hukum: null, alinti: 'Örnek yollama notu.' } } as never)
    const metin = cumleler.join(' ')
    expect(metin).toContain('İlk elle derlenen listede şu yollama notu var: “Örnek yollama notu.”')
    expect(metin).not.toContain('belirlenemedi')
    expect(yollamali).toBe(false)
  })
  it('eski model "yok", genişletilmiş model "mülga" diyorsa ikisini birlikte yazar', () => {
    // Türü henüz düzeltilmemiş kayıtlar için: genişletilmiş model maddeyi mülga buluyorsa Kısaca yalnız "bulunamadı" demez.
    const { cumleler } = bulguKisaca({ ...temel, sonuc: 'maddeYok', hukuk_hedef_durumu: 'mulga', yollama: null } as never)
    expect(cumleler.join(' ')).toContain('genişletilmiş modele göre ise madde yürürlükten kaldırılmıştır (mülga)')
    // Eski model önerme üretmemişse (sonuc boş) tarama türü "hedef madde yok" esas alınır.
    const ikinci = bulguKisaca({ ...temel, tur: 'hedef madde yok', sonuc: null, hukuk_hedef_durumu: 'mulga', yollama: null } as never)
    expect(ikinci.cumleler.join(' ')).toContain('genişletilmiş modele göre ise madde yürürlükten kaldırılmıştır (mülga)')
  })
  it('taramanın bulamadığı mülga ek maddede "bulunamadı" demez; notun nerede olduğunu söyler', () => {
    const girdi = { ...temel, tur: 'hedef madde yok', sonuc: null, yollama: null }
    const metinde = bulguKisaca({ ...girdi, hukuk_hedef_durumu: 'mulga', mulga_notu_yeri: 'metin' } as never).cumleler.join(' ')
    expect(metinde).toContain('Kanun metnindeki nota göre atıf yapılan madde yürürlükten kaldırılmıştır (mülga).')
    expect(metinde).not.toContain('bulunamadı')
    // 5434 ek m. 73: kaldıran hüküm maddeyi sayıyor, birleştirilmiş metinde not yok (ML-A1090).
    const kaldiranda = bulguKisaca({ ...girdi, hukuk_hedef_durumu: null, mulga_notu_yeri: 'kaldiran' } as never).cumleler.join(' ')
    expect(kaldiranda).toContain('birleştirilmiş metnine bu maddenin mülga notu işlenmemiştir')
    expect(kaldiranda).not.toContain('bulunamadı')
  })
  it('not da yoksa "belirlenemedi" der', () => {
    const { cumleler } = bulguKisaca({ ...temel, yollama: null } as never)
    expect(cumleler.join(' ')).toContain('Yollama hükmü olup olmadığı bu kayıtta belirlenemedi.')
  })
})

describe('ek katmanlar sözlüğü', () => {
  it('belge türü ve aday etiketleri ham kodla gösterilmez', async () => {
    const genis = {
      durum: 'mevcut',
      kaynak: 'results/genis/adaylar.json',
      not: 'Teknik not.',
      uretim_zamani: '2026-12-11T10:00:00Z',
      toplam: 1,
      politika_sonrasi_kalan: 1,
      politika_elenen_etiketler: ['degistiren_kanun'],
      ozet: null,
      adaylar: [
        {
          kimlik: 'G1', kaynak_tur: 'CB_YONETMELIK', kaynak_no: '5', kaynak_tertip: 5, kaynak_ad: null, kaynak_madde: '3',
          hedef_tur: 'khk', hedef_no: '375', hedef_ad: null, hedef_madde: '2', tur: 'hedef mülga', etiketler: ['ayni_belge', 'gecici_ek_kaynak'],
          politika_kalan: true, baglam: null, dogrulama: 'doğrulanmadı', insan_dogrulama: 'incelenmedi',
        },
      ],
    }
    sahteFetch({ 'meta.json': meta(), 'genis.json': genis })
    const { container } = ac('/ek')
    const tablo = await screen.findByRole('table', { name: /doğrulanmamış adaylar/ })
    expect(within(tablo).getByText(/Cumhurbaşkanlığı yönetmeliği 5/)).toBeInTheDocument()
    expect(within(tablo).getByText(/KHK 375/)).toBeInTheDocument()
    expect(within(tablo).getByText('aynı belge içinde atıf, atfı yapan ek ya da geçici madde')).toBeInTheDocument()
    const metin = gorunenMetin(container)
    for (const kod of ['CB_YONETMELIK', 'ayni_belge', 'gecici_ek_kaynak', 'degistiren_kanun']) expect(metin, kod).not.toContain(kod)
  })
})

// Gerçek veri varsa ML-A29 sayfası da denenir (üretilmemişse atlanır).
const gercek = import.meta.glob(['../../public/veri/kayit/ML-A29.json', '../../public/veri/meta.json'], { eager: true, import: 'default' }) as Record<string, unknown>
const a29 = gercek['../../public/veri/kayit/ML-A29.json']
describe.skipIf(!a29)('gerçek veri: ML-A29', () => {
  it('Kısaca yollamayı anar, kutu nötr renkte, ham kod görünmez', async () => {
    sahteFetch({ 'meta.json': gercek['../../public/veri/meta.json'], 'kayit/ML-A29.json': a29 })
    const { container } = ac('/bulgu/ML-A29')
    const kisaca = await screen.findByRole('region', { name: 'Kısaca' })
    expect(kisaca.className).toContain('border-lacivert')
    expect(kisaca).toHaveTextContent('yollama hükmü var: 5510 m.104/1')
    const metin = gorunenMetin(container)
    for (const kod of ['kapsam_disi', 'model_okumasi', 'mulga_eden', 'eslesme', 'Kural: O6', '[]']) expect(metin, kod).not.toContain(kod)
  })
})
