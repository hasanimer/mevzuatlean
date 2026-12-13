import { lazy, Suspense } from 'react'
import { Route, Routes } from 'react-router-dom'
import Duzen from './bilesenler/Duzen'
import AnaSayfa from './sayfalar/AnaSayfa'
import KanunKontrol from './sayfalar/KanunKontrol'
import KanunSayfasi from './sayfalar/KanunSayfasi'
import BulguSayfasi from './sayfalar/BulguSayfasi'
import VeriIndir from './sayfalar/VeriIndir'
import Yontem from './sayfalar/Yontem'
import EkKatmanlar from './sayfalar/EkKatmanlar'
import Bulunamadi from './sayfalar/Bulunamadi'
import { Yukleniyor } from './bilesenler/Durum'

const CbkSayfasi = lazy(() => import('./sayfalar/CbkSayfasi'))
const Yonetmelikler = lazy(() => import('./sayfalar/Yonetmelikler'))
const HaritaSayfasi = lazy(() => import('./sayfalar/HaritaSayfasi'))

/** Yönlendirme tablosu; testler MemoryRouter ile doğrudan kullanır. */
export function Rotalar() {
  return (
    <Routes>
      <Route element={<Duzen />}>
        <Route index element={<AnaSayfa />} />
        <Route
          path="harita"
          element={
            <Suspense fallback={<Yukleniyor ne="Harita" />}>
              <HaritaSayfasi />
            </Suspense>
          }
        />
        <Route path="yonetmelik/:id?" element={<Suspense fallback={<Yukleniyor />}><Yonetmelikler /></Suspense>} />
        {['cbk', 'cbk/:no', 'cbk/:no/m/:madde'].map(path =>
          <Route key={path} path={path} element={<Suspense fallback={<Yukleniyor />}><CbkSayfasi /></Suspense>} />)}
        <Route path="kanun" element={<KanunKontrol />} />
        <Route path="kanun/:id" element={<KanunSayfasi />} />
        <Route path="kanun/:id/m/:madde" element={<KanunSayfasi />} />
        <Route path="bulgu/:kimlik" element={<BulguSayfasi />} />
        <Route path="ek" element={<EkKatmanlar />} />
        <Route path="indir" element={<VeriIndir />} />
        <Route path="yontem" element={<Yontem />} />
        <Route path="*" element={<Bulunamadi />} />
      </Route>
    </Routes>
  )
}
