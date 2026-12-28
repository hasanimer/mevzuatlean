import { describe, expect, it } from 'vitest'
import { hedefDurumu } from '../lib/etiketler'

describe('hedefDurumu', () => {
  it('Lean sonucu tarama türüne üstündür (aralık başlığıyla mülga madde, 506 m. 140)', () => {
    expect(hedefDurumu({ tur: 'hedef madde yok', sonuc: 'maddeMulga', hukuk_hedef_durumu: 'mulga', kaldirma: null })).toBe('madde_mulga')
  })
  it('sonuç yoksa tarama türüne düşer', () => {
    expect(hedefDurumu({ tur: 'hedef madde yok', sonuc: null, hukuk_hedef_durumu: null, kaldirma: null })).toBe('yok')
    expect(hedefDurumu({ tur: 'mülga kanuna atıf', sonuc: null, hukuk_hedef_durumu: null, kaldirma: null })).toBe('kanun_mulga')
  })
  it('taramanın bulamadığı ama mülga olan ek madde mülga sayılır (506 ek m. 24)', () => {
    expect(hedefDurumu({ tur: 'hedef madde yok', sonuc: null, hukuk_hedef_durumu: 'mulga', mulga_notu_yeri: 'metin', kaldirma: null })).toBe('madde_mulga')
    expect(hedefDurumu({ tur: 'hedef madde yok', sonuc: null, hukuk_hedef_durumu: null, mulga_notu_yeri: 'kaldiran', kaldirma: null })).toBe('madde_mulga')
  })
  it('gerçekten olmayan madde yok kalır', () => {
    expect(hedefDurumu({ tur: 'hedef madde yok', sonuc: 'maddeYok', hukuk_hedef_durumu: 'yok', kaldirma: null })).toBe('yok')
  })
})
