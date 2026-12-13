import { describe, expect, it } from 'vitest'
import { baslikTemiz, dipnotIsaretle, maddeAyir, paragrafTuru } from '../lib/cbkMetin'

describe('baslikTemiz', () => {
  it('dipnot işaretlerini atar', () => {
    expect(baslikTemiz('Genel Sekreter [2]')).toBe('Genel Sekreter')
    expect(baslikTemiz('Restorasyon Dairesi Başkanlığı [8] [9]')).toBe('Restorasyon Dairesi Başkanlığı')
  })
  it('boş başlıkta null döner', () => {
    expect(baslikTemiz(null)).toBeNull()
    expect(baslikTemiz(' [3] ')).toBeNull()
  })
})

describe('paragrafTuru', () => {
  const durumlar: [string, string][] = [
    ['(1) Cumhurbaşkanı Devletin başıdır.', 'fikra'],
    ['a) Bakanlığın görevleri şunlardır:', 'bent'],
    ['ı) Diğer görevler.', 'bent'],
    ['1) Alt bent metni.', 'altbent'],
    ['(a) Alt bent metni.', 'altbent'],
    ['(Mülga:RG-2/5/2019-30762-C.K.-34/16 md.)', 'not'],
    ['(Ek:RG-24/10/2019-30928-CK-48/9 md.) (Mülga:RG-28/3/2025-32855-CK-183/12 md.)', 'not'],
    ['(İptal: Anayasa Mahkemesinin 26/10/2023 tarihli ve E.:2018/118; K.:2023/180 sayılı Kararı ile)', 'not'],
    ['[45] 4/8/2018 tarihli ve 30499 sayılı Resmî Gazete', 'dipnot'],
    ['İKİNCİ BÖLÜM', 'bolum'],
    ['BİRİNCİ BÖLÜM [249]', 'bolum'],
    ['DÖRDÜNCÜ KISIM', 'bolum'],
    ['Aile ve Sosyal Hizmetler Bakanlığı', 'duz'],
    ['24/7/2018', 'duz'],
  ]
  for (const [p, tur] of durumlar) it(`${p.slice(0, 30)} -> ${tur}`, () => expect(paragrafTuru(p)).toBe(tur))

  it('metin içeren değişiklik notunu not saymaz', () => {
    expect(paragrafTuru('(Değişik:RG-2/5/2019-30762-C.K.-34/16 md.) Bakanlık şunları yapar')).toBe('duz')
  })
})

describe('maddeAyir', () => {
  it('son paragraflardaki bölüm başlığını ayırır', () => {
    const a = maddeAyir(['(1) x', 'İKİNCİ BÖLÜM', 'Aile ve Sosyal Hizmetler Bakanlığı'])
    expect(a.govde).toEqual(['(1) x'])
    expect(a.sonrakiBolum).toEqual(['İKİNCİ BÖLÜM', 'Aile ve Sosyal Hizmetler Bakanlığı'])
    expect(a.mulga).toBe(false)
  })

  it('son üç paragrafın dışındaki bölüm başlığını ayırmaz', () => {
    const p = ['(1) x', 'BİRİNCİ BÖLÜM', 'Ad', 'Amaç ve kapsam', '(1) y', '(2) z']
    const a = maddeAyir(p)
    expect(a.sonrakiBolum).toBeNull()
    expect(a.govde).toEqual(p)
  })

  it('BÖLÜM satırının önündeki KISIM satırlarını da ayırır (CBK 1 m. 19, 37, 524)', () => {
    const m19 = maddeAyir(['(1) x', '(2) y [24]', 'DÖRDÜNCÜ KISIM', 'CUMHURBAŞKANLIĞI POLİTİKA KURULLARI', 'BİRİNCİ BÖLÜM', 'Kurulların Oluşumu'])
    expect(m19.govde).toEqual(['(1) x', '(2) y [24]'])
    expect(m19.sonrakiBolum).toEqual(['DÖRDÜNCÜ KISIM', 'CUMHURBAŞKANLIĞI POLİTİKA KURULLARI', 'BİRİNCİ BÖLÜM', 'Kurulların Oluşumu'])
    const m37 = maddeAyir(['ı) Strateji ve Bütçe Başkanlığı', 'i) Türkiye Varlık Fonu', 'ALTINCI KISIM', 'BAKANLIKLAR', 'BİRİNCİ BÖLÜM', 'Adalet Bakanlığı'])
    expect(m37.govde).toEqual(['ı) Strateji ve Bütçe Başkanlığı', 'i) Türkiye Varlık Fonu'])
    expect(m37.sonrakiBolum?.[0]).toBe('ALTINCI KISIM')
    const m524 = maddeAyir(['(1) Bakanlıklara bağlı kuruluşlar tabidir.', 'YEDİNCİ KISIM', 'YATIRIM VE FİNANS OFİSİ [248]', 'BİRİNCİ BÖLÜM [249]', 'Kuruluş ve Tanımlar'])
    expect(m524.govde).toEqual(['(1) Bakanlıklara bağlı kuruluşlar tabidir.'])
    expect(m524.sonrakiBolum).toEqual(['YEDİNCİ KISIM', 'YATIRIM VE FİNANS OFİSİ [248]', 'BİRİNCİ BÖLÜM [249]', 'Kuruluş ve Tanımlar'])
  })

  it('KISIM satırından önceki büyük harfli olmayan paragrafı ayırmaz', () => {
    const a = maddeAyir(['(1) x', 'Ara metin', 'BİRİNCİ BÖLÜM', 'Ad'])
    expect(a.govde).toEqual(['(1) x', 'Ara metin'])
  })

  it('ayrıştırıcının eklediği "MADDE n" paragrafını sonraki bölüme katmaz (CBK 4 m. 118)', () => {
    const p = ['(1) x', '(2) y', '(3) z', 'ONUNCU BÖLÜM', 'Devlet Su İşleri Genel Müdürlüğü', 'Amaç ve kapsam',
      'MADDE 119 ‒ (1) Bu Bölümün amacı düzenlemektir.']
    const a = maddeAyir(p)
    expect(a.sonrakiBolum).toBeNull()
    expect(a.govde).toEqual(p)
    const b = maddeAyir(['(1) x', 'ONUNCU BÖLÜM', 'Ad', 'MADDE 119 ‒ (1) y'])
    expect(b.sonrakiBolum).toBeNull()
    expect(b.govde).toHaveLength(4)
  })

  it('sondaki dipnotları ayırır, sonra bölüm başlığını arar', () => {
    const a = maddeAyir(['(1) x', '[1] a', '[2] b'])
    expect(a.dipnotlar).toHaveLength(2)
    expect(a.govde).toEqual(['(1) x'])
    const b = maddeAyir(['(1) x', 'ÜÇÜNCÜ BÖLÜM', 'Ad', '[1] a'])
    expect(b.sonrakiBolum).toEqual(['ÜÇÜNCÜ BÖLÜM', 'Ad'])
    expect(b.dipnotlar).toEqual(['[1] a'])
  })

  it('yalnız notlardan oluşan maddeyi mülga ya da iptal sayar', () => {
    expect(maddeAyir(['(Mülga:RG-2/5/2019-30762-C.K.-34/16 md.)']).mulga).toBe('mulga')
    expect(maddeAyir(['(İptal: Anayasa Mahkemesinin 26/10/2023 tarihli ve E.:2018/118; K.:2023/180 sayılı Kararı ile)']).mulga).toBe('iptal')
    // Not zincirinde son kaldırma işareti belirleyicidir.
    expect(maddeAyir(['(Değişik:RG-29/3/2022-31793-CK-96/11 md.) (İptal: Anayasa Mahkemesinin 1/2/2024 tarihli Kararı ile)']).mulga).toBe('iptal')
    expect(maddeAyir(['(Ek:RG-24/10/2019-30928-CK-48/9 md.) (Mülga:RG-28/3/2025-32855-CK-183/12 md.)']).mulga).toBe('mulga')
    expect(maddeAyir(['(Mülga:RG-1/1/2020-1-CK-1/1 md.)', 'DÖRDÜNCÜ BÖLÜM', 'Ad']).mulga).toBe('mulga')
  })

  it('parantez içi boşluklu ve sonu noktalı kaldırma notlarını tanır (CBK 2 geçici 4, CBK 4 m. 788)', () => {
    const gec4 = '(Ek:RG-26/12/2019-30990-CK-54/2 md.) ( İptal madde: Anayasa Mahkemesinin 13/12/2022 Tarihli ve E: 2020/28, K: 2022/156 Sayılı Kararı ile.)'
    expect(paragrafTuru(gec4)).toBe('not')
    expect(maddeAyir([gec4]).mulga).toBe('iptal')
    const m788 = '(Mülga:RG-8/3/2022-31772 – CK-95/30 md.) .'
    expect(paragrafTuru(m788)).toBe('not')
    expect(maddeAyir([m788]).mulga).toBe('mulga')
    expect(paragrafTuru('( Mülga:RG-1/1/2020-1-CK-1/1 md.)')).toBe('not')
  })

  it('metni olan ya da kaldırma işareti taşımayan maddeyi mülga saymaz', () => {
    expect(maddeAyir(['(Mülga:RG-2/5/2019-30762-C.K.-34/16 md.)', '(1) Yeni metin']).mulga).toBe(false)
    expect(maddeAyir(['(Ek:RG-24/10/2019-30928-CK-48/9 md.)']).mulga).toBe(false)
    expect(maddeAyir([]).mulga).toBe(false)
  })
})

describe('dipnotIsaretle', () => {
  it('köşeli parantezli işaretleri ayrı parça yapar', () => {
    expect(dipnotIsaretle('Bakanlık [12] görev yapar.[3]')).toEqual([
      { metin: 'Bakanlık ', dipnot: false },
      { metin: '[12]', dipnot: true },
      { metin: ' görev yapar.', dipnot: false },
      { metin: '[3]', dipnot: true },
    ])
    expect(dipnotIsaretle('düz metin')).toEqual([{ metin: 'düz metin', dipnot: false }])
  })
})
