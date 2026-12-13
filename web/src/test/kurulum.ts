import '@testing-library/jest-dom/vitest'
import { afterEach, vi } from 'vitest'
import { cleanup } from '@testing-library/react'
import { onbellegiTemizle } from '../lib/veri'

afterEach(() => {
  cleanup()
  onbellegiTemizle()
  vi.unstubAllGlobals()
})

// jsdom'da olmayan tarayıcı işlevleri
if (!window.matchMedia) {
  Object.defineProperty(window, 'matchMedia', {
    value: (q: string) => ({ matches: false, media: q, onchange: null, addEventListener() {}, removeEventListener() {}, addListener() {}, removeListener() {}, dispatchEvent: () => false }),
  })
}
window.scrollTo = () => {}
Element.prototype.scrollIntoView = function () {}
