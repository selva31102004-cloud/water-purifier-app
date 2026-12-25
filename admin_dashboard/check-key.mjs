import { cert } from 'firebase-admin/app'
import { loadEnv } from 'vite'

const env = loadEnv('development', process.cwd(), '')
const id = env.FIREBASE_PROJECT_ID ?? ''
const email = env.FIREBASE_CLIENT_EMAIL ?? ''
const key = (env.FIREBASE_PRIVATE_KEY ?? '').replace(/\\n/g, '\n')

console.log('1. Project id  :', id || 'MISSING')
console.log('2. Email ok    :', email.endsWith(`@${id}.iam.gserviceaccount.com`))
console.log('3. Key format  :', key.trim().startsWith('-----BEGIN PRIVATE KEY-----') &&
  key.trim().endsWith('-----END PRIVATE KEY-----'))

const response = await fetch('https://www.googleapis.com', { method: 'HEAD' })
const diff = Math.round((Date.now() - new Date(response.headers.get('date'))) / 1000)
console.log('4. PC time diff:', diff, 'seconds')

try {
  await cert({ projectId: id, clientEmail: email, privateKey: key }).getAccessToken()
  console.log('5. Google login: OK')
} catch (err) {
  console.log('5. Google login: FAILED -', err.message)
}
