import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'
import notify from './api/notify.js'

export default defineConfig(({ mode }) => {
  Object.assign(process.env, loadEnv(mode, process.cwd(), 'FIREBASE_'))
  return {
    plugins: [
      react(),
      {
        // Local la /api/notify work aaga. Vercel la api folder thaana odum
        name: 'local-api',
        configureServer(server) {
          server.middlewares.use('/api/notify', notify)
        },
      },
    ],
  }
})
