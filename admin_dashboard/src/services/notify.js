import { collection, doc, serverTimestamp } from 'firebase/firestore'
import { auth, db } from './firebase'

// In-app notification + status update, apram phone push
export async function updateAndNotify(batch, userId, title, body) {
  batch.set(doc(collection(db, 'notifications')), {
    userId,
    title,
    body,
    createdAt: serverTimestamp(),
  })
  await batch.commit()

  const response = await fetch('/api/notify', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${await auth.currentUser.getIdToken()}`,
    },
    body: JSON.stringify({ userId, title, body }),
  })
  const data = await response.json()
  if (!response.ok) throw new Error(`Status saved, push pogala: ${data.error}`)
}
