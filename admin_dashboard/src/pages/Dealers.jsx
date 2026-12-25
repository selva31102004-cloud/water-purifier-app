import { useEffect, useState } from 'react'
import { collection, doc, onSnapshot, updateDoc } from 'firebase/firestore'
import { db } from '../services/firebase'

export default function Dealers() {
  const [dealers, setDealers] = useState([])
  const [error, setError] = useState('')

  useEffect(
    () =>
      onSnapshot(
        collection(db, 'dealers'),
        (snap) => setDealers(snap.docs.map((d) => ({ id: d.id, ...d.data() }))),
        (err) => setError(err.message),
      ),
    [],
  )

  async function setStatus(id, status) {
    try {
      await updateDoc(doc(db, 'dealers', id), { status })
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <>
      <h2>Dealer Registrations</h2>
      {error && <p style={{ color: 'red' }}>{error}</p>}
      <table border="1" cellPadding="8" style={{ borderCollapse: 'collapse', width: '100%' }}>
        <thead>
          <tr><th>Name</th><th>Business</th><th>Phone</th><th>Email</th><th>Status</th><th>Action</th></tr>
        </thead>
        <tbody>
          {dealers.map((d) => (
            <tr key={d.id}>
              <td>{d.name}</td>
              <td>{d.businessName}</td>
              <td>{d.phone}</td>
              <td>{d.email}</td>
              <td>{d.status}</td>
              <td>
                <button onClick={() => setStatus(d.id, 'approved')}>Approve</button>{' '}
                <button onClick={() => setStatus(d.id, 'rejected')}>Reject</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </>
  )
}
