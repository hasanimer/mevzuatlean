import { describe, expect, it } from 'vitest'
import { getir, guvenliKimlik } from '../lib/veri'
import { sahteFetch } from './yardimci'
import { atifVurgula } from '../lib/vurgu'

describe('veri yükleme', () => {
  it('var olan dosya: mevcut', async () => {
    sahteFetch({ 'a.json': { x: 1 } })
    expect(await getir('a.json')).toEqual({ durum: 'mevcut', veri: { x: 1 } })
  })
  it('404: yok (uydurma veri yok)', async () => {
    sahteFetch({})
    expect(await getir('olmayan.json')).toEqual({ durum: 'yok' })
  })
  it('JSON olmayan yanıt (geliştirme sunucusunun index.html dönmesi): yok', async () => {
    sahteFetch({}, { 'b.json': new Response('<!doctype html>', { status: 200, headers: { 'content-type': 'text/html' } }) })
    expect(await getir('b.json')).toEqual({ durum: 'yok' })
  })
  it('sunucu hatası: hata', async () => {
    sahteFetch({}, { 'c.json': new Response('x', { status: 500 }) })
    expect(await getir('c.json')).toMatchObject({ durum: 'hata' })
  })
  it('önbellek: aynı dosya bir kez istenir', async () => {
    const f = sahteFetch({ 'd.json': [1] })
    await getir('d.json')
    await getir('d.json')
    expect(f).toHaveBeenCalledTimes(1)
  })
  it('güvenli kimlik: yol geçişi reddedilir', () => {
    expect(guvenliKimlik('657t3')).toBe('657t3')
    expect(guvenliKimlik('../meta')).toBeNull()
    expect(guvenliKimlik('a/b')).toBeNull()
  })
})

describe('atıf vurgusu', () => {
  it('kanun numarasını ve madde ifadesini vurgular', () => {
    const p = atifVurgula('24/2/1968 tarihli ve 1005 sayılı Kanunun 2 nci maddesinin birinci fıkrası', '1005', ['2'])
    const v = p.filter((x) => x.vurgu).map((x) => x.metin)
    expect(v).toContain('1005 sayılı')
    expect(v.some((x) => x.startsWith('2 nci madde'))).toBe(true)
    expect(p.map((x) => x.metin).join('')).toBe('24/2/1968 tarihli ve 1005 sayılı Kanunun 2 nci maddesinin birinci fıkrası')
  })
  it('ek madde öneki', () => {
    const p = atifVurgula('506 sayılı Kanununun ek 24 üncü maddesi ve', '506', ['EK 24'])
    expect(p.filter((x) => x.vurgu).map((x) => x.metin)).toContain('ek 24 üncü maddesi')
  })
  it('eşleşme yoksa metni değiştirmez', () => {
    expect(atifVurgula('hiçbir atıf yok', '9', ['5'])).toEqual([{ metin: 'hiçbir atıf yok', vurgu: false }])
  })
})
