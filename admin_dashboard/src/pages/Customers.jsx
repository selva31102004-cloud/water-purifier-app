import { useEffect, useState } from 'react'
import { collection, onSnapshot, query, where } from 'firebase/firestore'
import { db } from '../services/firebase'

export default function Customers() {
  const [users, setUsers] = useState([])
  const [orders, setOrders] = useState([])
  const [error, setError] = useState('')

  useEffect(() => {
    const read = (snap) => snap.docs.map((d) => ({ id: d.id, ...d.data() }))
    const fail = (err) => setError(err.message)
    const stopUsers = onSnapshot(
      query(collection(db, 'users'), where('role', '==', 'customer')),
      (s) => setUsers(read(s)),
      fail,
    )
    const stopOrders = onSnapshot(collection(db, 'orders'), (s) => setOrders(read(s)), fail)
    return () => {
      stopUsers()
      stopOrders()
    }
  }, [])

  return (
    <>
      <h2>Customers ({users.length})</h2>
      {error && <p style={{ color: 'red' }}>{error}</p>}
      <table border="1" cellPadding="8" style={{ borderCollapse: 'collapse', width: '100%' }}>
        <thead>
          <tr><th>Name</th><th>Email</th><th>Phone</th><th>Address</th><th>Orders</th></tr>
        </thead>
        <tbody>
          {users.map((u) => {
            const mine = orders
              .filter((o) => o.userId === u.id)
              .sort((a, b) => (b.createdAt?.seconds ?? 0) - (a.createdAt?.seconds ?? 0))
            return (
              <tr key={u.id}>
                <td>{u.name}</td>
                <td>{u.email}</td>
                <td>{mine[0]?.phone ?? '-'}</td>
                <td>{mine[0]?.address ?? '-'}</td>
                <td>{mine.length}</td>
              </tr>
            )
          })}
        </tbody>
      </table>
    </>
  )
}
