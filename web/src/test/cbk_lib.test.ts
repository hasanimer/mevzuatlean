import { describe, expect, it } from 'vitest'
import { cbkAra, cbkBaslikAra, hedefEtiketi, hedefYolu, maddeGirdisiCoz, type Cbk } from '../lib/cbk'
import { maddeEtiketi, maddeEtiketiCumle } from '../lib/bicim'
import { maddeAnahtari } from '../lib/arama'

describe('maddeGirdisiCoz', () => {
  it('madde anahtarını üretir', () => {
    expect(maddeGirdisiCoz('5')).toEqual({ anahtar: '5' })
    expect(maddeGirdisiCoz('m. 5')).toEqual({ anahtar: '5' })
    expect(maddeGirdisiCoz('14/A')).toEqual({ anahtar: maddeAnahtari(null, '14/A') })
    expect(maddeGirdisiCoz('14/a')).toEqual({ anahtar: '14/A' })
    expect(maddeGirdisiCoz('ek 3')).toEqual({ anahtar: 'EK 3' })
    expect(maddeGirdisiCoz('geçici 2')).toEqual({ anahtar: 'GEÇİCİ 2' })
    expect(maddeGirdisiCoz('gecici 2')).toEqual({ anahtar: 'GEÇİCİ 2' })
    expect(maddeGirdisiCoz('mükerrer 298')).toEqual({ anahtar: 'MÜKERRER 298' })
    expect(maddeGirdisiCoz('ek geçici madde 7')).toEqual({ anahtar: 'EK GEÇİCİ 7' })
    expect(maddeGirdisiCoz('792/aa')).toEqual({ anahtar: '792/AA' })
    // Sitede 'm. 339/İ' diye gösterilen anahtar ve resmî metinden kopyalanan büyük harfli önek.
    expect(maddeGirdisiCoz('339/İ')).toEqual({ anahtar: '339/İ' })
    expect(maddeGirdisiCoz('m. 792/İ')).toEqual({ anahtar: '792/İ' })
    expect(maddeGirdisiCoz('GEÇİCİ 1')).toEqual({ anahtar: 'GEÇİCİ 1' })
    expect(maddeGirdisiCoz('Geçici 1')).toEqual({ anahtar: 'GEÇİCİ 1' })
  })
  it('fıkrayı ve geçersiz girdiyi ayırır', () => {
    expect(maddeGirdisiCoz('5/2')).toEqual({ fikra: '5' })
    expect(maddeGirdisiCoz('abc')).toBeNull()
    expect(maddeGirdisiCoz('')).toBeNull()
  })
})

describe('kanıt hedefi', () => {
  it('yol üretir; KHK ve bilinmeyen tür bağlantısızdır', () => {
    expect(hedefYolu({ hedef_tur: 'kanun', hedef_no: '5018', hedef_madde: '12' })).toBe('/kanun/5018/m/12')
    expect(hedefYolu({ hedef_tur: 'kanun', hedef_no: '5018', hedef_madde: null })).toBe('/kanun/5018')
    expect(hedefYolu({ hedef_tur: 'cbk', hedef_no: '2', hedef_madde: '4' })).toBe('/cbk/2/m/4')
    expect(hedefYolu({ hedef_tur: 'kanun', hedef_no: '657', hedef_madde: 'GEÇİCİ 3' })).toBe('/kanun/657/m/GE%C3%87%C4%B0C%C4%B0%203')
    expect(hedefYolu({ hedef_tur: 'khk', hedef_no: '375', hedef_madde: 'EK 33' })).toBeNull()
    expect(hedefYolu({})).toBeNull()
  })
  it('etiketi cümle içi biçimde yazar', () => {
    expect(hedefEtiketi({ hedef_tur: 'kanun', hedef_no: '5018', hedef_madde: '12' })).toBe('5018 sayılı Kanun m. 12')
    expect(hedefEtiketi({ hedef_tur: 'khk', hedef_no: '375', hedef_madde: 'EK 33' })).toBe('375 sayılı KHK ek m. 33')
    expect(hedefEtiketi({ hedef_tur: 'cbk', hedef_no: '2', hedef_madde: '4' })).toBe('CBK 2 m. 4')
    expect(hedefEtiketi({ hedef_tur: 'kanun', hedef_no: '5018', hedef_madde: null })).toBe('5018 sayılı Kanun')
    expect(hedefEtiketi({})).toBeNull()
    expect(hedefEtiketi({ hedef_tur: 'tuzuk', hedef_no: '1' })).toBeNull()
  })
})

describe('maddeEtiketiCumle', () => {
  it('ek ve geçici maddeyi küçük harfle yazar, maddeEtiketi değişmez', () => {
    expect(maddeEtiketiCumle('GEÇİCİ 3')).toBe('geçici m. 3')
    expect(maddeEtiketiCumle('EK 3')).toBe('ek m. 3')
    expect(maddeEtiketiCumle('4/A')).toBe('m. 4/A')
    expect(maddeEtiketiCumle(null)).toBe('')
    expect(maddeEtiketi('GEÇİCİ 3')).toBe('Geçici m. 3')
    expect(maddeEtiketi('MÜKERRER 298')).toBe('Mükerrer m. 298')
    expect(maddeEtiketiCumle('EK GEÇİCİ 7')).toBe('ek geçici m. 7')
    expect(maddeEtiketiCumle('İŞLENEMEYEN')).toBe('işlenemeyen hükümler')
  })
})

describe('cbkAra', () => {
  const liste: Cbk[] = [
    { no: '1', ad: 'Cumhurbaşkanlığı Teşkilatı', adet: 1, tarih: '2018-07-10', sayi: '30474', ilgili: 1, url: '' },
    { no: '17', ad: 'Kültür ve Turizm', adet: 1, tarih: '2019-03-01', sayi: '30700', ilgili: 0, url: '' },
  ]
  it('Resmî Gazete yılı ve sayısıyla bulur', () => {
    expect(cbkAra('2018', liste).map((x) => x.no)).toEqual(['1'])
    expect(cbkAra('30474', liste).map((x) => x.no)).toEqual(['1'])
    expect(cbkAra('2018', liste)[0].yol).toBe('/cbk/1')
    expect(cbkAra('2018', liste)[0].madde).toBeNull()
  })
  it('"cbk" önekiyle yıl numara aramasıdır', () => {
    expect(cbkAra('CBK 2018', liste)).toHaveLength(0)
  })
  it('kısa numara ve madde araması değişmez', () => {
    expect(cbkAra('1', liste).map((x) => x.no)).toEqual(['1'])
    expect(cbkAra('17', liste).map((x) => x.no)).toEqual(['17'])
    expect(cbkAra('CBK 1 m. 4/A', liste)[0].yol).toBe('/cbk/1/m/4%2FA')
    expect(cbkAra('CBK 1 geçici 3', liste)[0].madde).toBe('GEÇİCİ 3')
    expect(cbkAra('CBK 1 geçici madde 3', liste)[0].madde).toBe('GEÇİCİ 3')
    expect(cbkAra('CBK 1 m. 339/İ', liste)[0].yol).toBe('/cbk/1/m/339%2F%C4%B0')
    expect(cbkAra('CBK 1 GEÇİCİ 3', liste)[0].madde).toBe('GEÇİCİ 3')
    expect(cbkAra('teskilati', liste)[0].no).toBe('1')
    expect(cbkAra('CBK 99', liste)).toHaveLength(0)
  })
})

describe('cbkBaslikAra', () => {
  it('her sözcüğü katlayarak başlıkta arar', () => {
    const r = cbkBaslikAra('mevzuat genel', [['1', '7', 'Hukuk ve Mevzuat Genel Müdürlüğü'], ['1', '8', 'Genel Sekreter']])
    expect(r).toEqual([{ no: '1', madde: '7', baslik: 'Hukuk ve Mevzuat Genel Müdürlüğü', yol: '/cbk/1/m/7' }])
    expect(cbkBaslikAra('mudurlugu', [['4', 'GEÇİCİ 2', 'Genel Müdürlüğü']])[0].yol).toBe('/cbk/4/m/GE%C3%87%C4%B0C%C4%B0%202')
  })
  it('boş sorguda boş, en çok 20 sonuç döner', () => {
    const b: [string, string, string][] = Array.from({ length: 30 }, (_, i) => ['1', String(i + 1), 'Görev'])
    expect(cbkBaslikAra('  ', b)).toEqual([])
    expect(cbkBaslikAra('görev', b)).toHaveLength(20)
  })
})
