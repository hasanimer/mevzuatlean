import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { HashRouter } from 'react-router-dom'
import { Rotalar } from './App'
import './index.css'

createRoot(document.getElementById('kok')!).render(
  <StrictMode>
    <HashRouter>
      <Rotalar />
    </HashRouter>
  </StrictMode>,
)
