import { cert, getApps, initializeApp } from 'firebase-admin/app'
import { getAuth } from 'firebase-admin/auth'
import { getFirestore } from 'firebase-admin/firestore'
import { getMessaging } from 'firebase-admin/messaging'

function setup() {
  if (getApps().length) return
  initializeApp({
    credential: cert({
      projectId: process.env.FIREBASE_PROJECT_ID,
      clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
      privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
    }),
  })
}

async function readBody(req) {
  if (req.body) return req.body
  let text = ''
  for await (const chunk of req) text += chunk
  return JSON.parse(text || '{}')
}

function reply(res, code, data) {
  res.statusCode = code
  res.setHeader('Content-Type', 'application/json')
  res.end(JSON.stringify(data))
}

export default async function handler(req, res) {
  if (req.method !== 'POST') return reply(res, 405, { error: 'POST only' })
  try {
    setup()
    // Admin mattum dhaan push anuppa mudiyum
    const idToken = (req.headers.authorization ?? '').replace('Bearer ', '')
    const caller = await getAuth().verifyIdToken(idToken)
    const db = getFirestore()
    const admin = await db.doc(`users/${caller.uid}`).get()
    if (admin.data()?.role !== 'admin') return reply(res, 403, { error: 'Admin only' })

    const { userId, title, body } = await readBody(req)
    const user = await db.doc(`users/${userId}`).get()
    const token = user.data()?.fcmToken
    if (!token) return reply(res, 404, { error: 'User phone token illa' })

    await getMessaging().send({
      token,
      notification: { title, body },
      android: { priority: 'high' },
    })
    reply(res, 200, { sent: true })
  } catch (err) {
    reply(res, 500, { error: err.message })
  }
}
