/// <reference types="vitest/config" />
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// Göreli taban yolu: derleme çıktısı GitHub Pages alt dizininde ya da herhangi bir statik sunucuda çalışır.
// Yönlendirme HashRouter ile yapılır (#/kanun/657), sunucu tarafı yönlendirme gerekmez.
export default defineConfig({
  base: './',
  plugins: [react(), tailwindcss()],
  build: {
    target: 'es2022',
    chunkSizeWarningLimit: 900,
  },
  test: {
    environment: 'jsdom',
    setupFiles: ['./src/test/kurulum.ts'],
    globals: false,
    css: false,
  },
})
