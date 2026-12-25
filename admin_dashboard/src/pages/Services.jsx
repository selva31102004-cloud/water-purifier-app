import { useEffect, useState } from 'react'
import { collection, doc, onSnapshot, writeBatch } from 'firebase/firestore'
import { db } from '../services/firebase'
import { updateAndNotify } from '../services/notify'

const STATUSES = ['Requested', 'Assigned', 'Completed', 'Cancelled']

export default function Services() {
  const [requests, setRequests] = useState([])
  const [error, setError] = useState('')

  useEffect(
    () =>
      onSnapshot(
        collection(db, 'service_requests'),
        (snap) => setRequests(snap.docs.map((d) => ({ id: d.id, ...d.data() }))),
        (err) => setError(err.message),
      ),
    [],
  )

  async function setStatus(request, status) {
    setError('')
    try {
      const batch = writeBatch(db)
      batch.update(doc(db, 'service_requests', request.id), { status })
      await updateAndNotify(batch, request.userId, `Service ${status}`,
        `Your ${request.type} request is now ${status}`)
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <>
      <h2>Service Requests</h2>
      {error && <p style={{ color: 'red' }}>{error}</p>}
      <table border="1" cellPadding="8" style={{ borderCollapse: 'collapse', width: '100%' }}>
        <thead>
          <tr><th>Service</th><th>Date</th><th>Name</th><th>Phone</th><th>Address</th><th>Notes</th><th>Status</th></tr>
        </thead>
        <tbody>
          {requests.map((r) => (
            <tr key={r.id}>
              <td>{r.type}</td>
              <td>{r.date}</td>
              <td>{r.name}</td>
              <td>{r.phone}</td>
              <td>{r.address}</td>
              <td>{r.notes}</td>
              <td>
                <select value={r.status} onChange={(e) => setStatus(r, e.target.value)}>
                  {STATUSES.map((s) => <option key={s}>{s}</option>)}
                </select>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </>
  )
}
