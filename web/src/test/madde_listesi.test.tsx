import { render, screen } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { expect, it } from 'vitest'
import MaddeListesi from '../bilesenler/MaddeListesi'

it('aynı numaralı maddelerden biri yürürlükteyse numarayı mülga göstermez', () => {
  render(
    <MemoryRouter>
      <MaddeListesi
        maddeler={[
          { m: '1', b: 'Kalkan', mulga: true },
          { m: '2', b: 'Süren', mulga: false },
          { m: 'GEÇİCİ 13', b: 'İkili', mulga: true, ayni: [{ mulga: false }] },
          { m: 'GEÇİCİ 14', b: 'İkisi de kalkan', mulga: true, ayni: [{ mulga: true }] },
        ]}
        secili={null} yol={(m) => '/' + m} baslik="Maddeler" form={null}
      />
    </MemoryRouter>,
  )
  const mulga = screen.getAllByRole('link').filter((a) => a.classList.contains('mulga')).map((a) => a.textContent)
  expect(mulga).toHaveLength(2)
  expect(mulga[0]).toContain('Kalkan')
  expect(mulga[1]).toContain('İkisi de kalkan')
})
