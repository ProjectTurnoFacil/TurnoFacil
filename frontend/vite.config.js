import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// https://vite.dev/config/
export default defineConfig({
  plugins: [
    react(),
    tailwindcss()
  ],
<<<<<<< HEAD
  build: {
    outDir: '../public',
    emptyOutDir: true
  },
=======
>>>>>>> 7d8292d47e0bfb2b611920c658701aaac51084b3
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:3001',
        changeOrigin: true
      }
    }
  }
})
