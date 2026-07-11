import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

export default defineConfig({
  plugins: [vue()],
  resolve: {
    alias: {
      '@': '/src'
    }
  },
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:8081',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/api/, '')
      },
      // 🔥 添加 /system 代理
      '/system': {
        target: 'http://localhost:8081',
        changeOrigin: true
      },
      // 🔥 添加 /auth 代理
      '/auth': {
        target: 'http://localhost:8081',
        changeOrigin: true
      }
    }
  }
})