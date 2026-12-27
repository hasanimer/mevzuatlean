import { describe, expect, it } from 'vitest'
import { aramaAyristir, aramaHedefi, kanunAra, katla, maddeAnahtari } from '../lib/arama'
import { KISALTMALAR } from '../lib/kisaltmalar'
import { kanunlar } from './ornekler'
import type { KanunOzet } from '../lib/tipler'

describe('arama ayrıştırıcısı: istenen yedi arama', () => {
  const durumlar: [string, string, string | null, string | null][] = [
    ['657', '657', null, null],
    ['657 m. 210', '657', '210', null],
    ['TBK 344', '6098', '344', 'TBK'],
    ['HMK 119', '6100', '119', 'HMK'],
    ['İİK 89', '2004', '89', 'İİK'],
    ['TCK 7', '5237', '7', 'TCK'],
    ['CMK 250', '5271', '250', 'CMK'],
  ]
  for (const [girdi, no, madde, kisaltma] of durumlar) {
    it(girdi, () => {
      expect(aramaAyristir(girdi)).toEqual({ tur: 'kanun', kanunNo: no, madde, kisaltma })
    })
  }
})

describe('arama ayrıştırıcısı: diğer biçimler', () => {
  it('küçük harf ve ASCII kısaltma', () => {
    expect(aramaAyristir('iik 89')).toMatchObject({ kanunNo: '2004', madde: '89' })
    expect(aramaAyristir('IIK 89')).toMatchObject({ kanunNo: '2004', madde: '89' })
    expect(aramaAyristir('tbk m.344')).toMatchObject({ kanunNo: '6098', madde: '344' })
  })
  it('"sayılı" ve "madde" sözcükleri', () => {
    expect(aramaAyristir('657 sayılı Kanun madde 210')).toMatchObject({ kanunNo: '657', madde: '210' })
    expect(aramaAyristir('657 md. 210')).toMatchObject({ kanunNo: '657', madde: '210' })
  })
  it('ek, geçici ve harfli madde', () => {
    expect(aramaAyristir('657 m. ek 9')).toMatchObject({ madde: 'EK 9' })
    expect(aramaAyristir('DMK geçici 2')).toMatchObject({ kanunNo: '657', madde: 'GEÇİCİ 2' })
    expect(aramaAyristir('2547 m. 53/a')).toMatchObject({ kanunNo: '2547', madde: '53/A' })
    expect(maddeAnahtari('gecici', '4')).toBe('GEÇİCİ 4')
  })
  it.each([
    ['VUK mükerrer 298', '213', 'MÜKERRER 298'], ['VUK mükerrer madde 298', '213', 'MÜKERRER 298'], ['213 m. mükerrer 298', '213', 'MÜKERRER 298'],
    ['213 mükerrer 298', '213', 'MÜKERRER 298'], ['VUK MÜKERRER 298', '213', 'MÜKERRER 298'], ['VUK mük. 298', '213', 'MÜKERRER 298'],
    ['DMK ek geçici 9', '657', 'EK GEÇİCİ 9'], ['DMK EK GEÇİCİ MADDE 9', '657', 'EK GEÇİCİ 9'], ['İİK 308/ç', '2004', '308/Ç'], ['İİK 309/ı', '2004', '309/I'],
  ])('mükerrer, ek geçici ve küçük harfli madde: %s', (girdi, kanunNo, madde) => {
    expect(aramaAyristir(girdi)).toMatchObject({ tur: 'kanun', kanunNo, madde })
  })
  it('kimlik ve metin', () => {
    expect(aramaAyristir('ML-A1029')).toEqual({ tur: 'kimlik', kimlik: 'ML-A1029' })
    expect(aramaAyristir('ml-h28')).toEqual({ tur: 'kimlik', kimlik: 'ML-H28' })
    expect(aramaAyristir('Devlet Memurları')).toEqual({ tur: 'metin', metin: 'Devlet Memurları' })
    expect(aramaAyristir('   ')).toEqual({ tur: 'bos' })
  })
  it('sayıyla başlayan ifadede ikinci sayı madde sayılmaz', () => {
    expect(aramaAyristir('657 210')).toEqual({ tur: 'metin', metin: '657 210' })
  })
  it('katlama', () => {
    expect(katla('İş K.')).toBe('ISK')
  })
})

describe('kanun araması', () => {
  const liste = kanunlar as unknown as KanunOzet[]
  it('aynı numaralı kanunları tertipleriyle döndürür, yeni tertip önce', () => {
    const s = kanunAra('657', liste)
    expect(s.map((k) => k.id)).toEqual(['657', '657t3'])
  })
  it('madde aramasında hedef adres madde konumudur', () => {
    const a = aramaAyristir('657 m. 210')
    expect(aramaHedefi(a, kanunAra('657 m. 210', liste))).toBe('/kanun/657/m/210')
    expect(aramaHedefi(aramaAyristir('TBK 344'), kanunAra('TBK 344', liste))).toBe('/kanun/6098/m/344')
  })
  it('adla arama Türkçe harflerden bağımsızdır', () => {
    expect(kanunAra('borclar', liste)[0]?.id).toBe('6098')
    expect(kanunAra('devlet memurları', liste)[0]?.id).toBe('657')
  })
  it.each([
    ['Türk Borçlar Kanunu 344', '/kanun/6098/m/344'],
    ['Turk Borclar Kanunu m. 344', '/kanun/6098/m/344'],
    ['Devlet Memurları Kanunu, madde 93', '/kanun/657/m/93'],
    ['Eski Bir Kanun 14/A', '/kanun/657t3/m/14%2FA'],
  ])('tam kanun adıyla maddeye gider: %s', (girdi, yol) => {
    expect(aramaHedefi(aramaAyristir(girdi), kanunAra(girdi, liste))).toBe(yol)
  })
  it('eksik veya yanlış adla rastgele bir kanunun maddesine gitmez', () => {
    expect(kanunAra('Kanun 344', liste)).toEqual([])
    expect(kanunAra('Türk Borçlar Kanunu 344/', liste)).toEqual([])
  })
  it.each([
    ['TBK 344/1', 'TBK 344'],
    ['Türk Borçlar Kanunu m. 344 / 2', 'Türk Borçlar Kanunu m. 344'],
    ['657 m. 14/A/2', '657 m. 14/A'],
  ])('fıkra numarasını sessizce atlamak yerine maddeyi önerir: %s', (girdi, oneri) => {
    const a = aramaAyristir(girdi)
    expect(a).toEqual({ tur: 'fikra', oneri })
    expect(aramaHedefi(a, kanunAra(girdi, liste))).toBeNull()
  })
  it('bilinmeyen numara boş döner (uydurma sonuç yok)', () => {
    expect(kanunAra('9999', liste)).toEqual([])
  })
})

describe('kısaltma sözlüğü veri üreticisiyle aynı', () => {
  const meta = import.meta.glob('../../public/veri/meta.json', { eager: true, import: 'default' }) as Record<string, { kisaltmalar?: Record<string, string> }>
  const m = Object.values(meta)[0]
  it.skipIf(!m)('meta.json kisaltmalar = KISALTMALAR', () => {
    expect(m!.kisaltmalar).toEqual(KISALTMALAR)
  })
})
