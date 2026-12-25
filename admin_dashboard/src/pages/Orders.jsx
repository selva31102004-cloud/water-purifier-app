import { useEffect, useState } from 'react'
import { collection, doc, onSnapshot, writeBatch } from 'firebase/firestore'
import { db } from '../services/firebase'
import { updateAndNotify } from '../services/notify'

const STATUSES = ['Placed', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled']

export default function Orders() {
  const [orders, setOrders] = useState([])
  const [filter, setFilter] = useState('all')
  const [error, setError] = useState('')

  useEffect(
    () =>
      onSnapshot(
        collection(db, 'orders'),
        (snap) => {
          const list = snap.docs.map((d) => ({ id: d.id, ...d.data() }))
          list.sort((a, b) => (b.createdAt?.seconds ?? Infinity) - (a.createdAt?.seconds ?? Infinity))
          setOrders(list)
        },
        (err) => setError(err.message),
      ),
    [],
  )

  async function setStatus(order, status) {
    setError('')
    try {
      const batch = writeBatch(db)
      batch.update(doc(db, 'orders', order.id), { status })
      await updateAndNotify(batch, order.userId, `Order ${status}`,
        `Your order of ₹${order.total} is now ${status}`)
    } catch (err) {
      setError(err.message)
    }
  }

  const shown = orders.filter((o) => filter === 'all' || (o.orderType ?? 'customer') === filter)

  return (
    <>
      <h2>Orders</h2>
      <select value={filter} onChange={(e) => setFilter(e.target.value)}>
        <option value="all">All orders</option>
        <option value="customer">Customer orders</option>
        <option value="dealer">Dealer orders</option>
      </select>
      {error && <p style={{ color: 'red' }}>{error}</p>}
      <table border="1" cellPadding="8" style={{ borderCollapse: 'collapse', width: '100%', marginTop: 12 }}>
        <thead>
          <tr><th>Date</th><th>Type</th><th>Customer</th><th>Address</th><th>Items</th><th>Total</th><th>Payment</th><th>Status</th></tr>
        </thead>
        <tbody>
          {shown.map((o) => (
            <tr key={o.id}>
              <td>{o.createdAt?.toDate().toLocaleString()}</td>
              <td>{o.orderType ?? 'customer'}</td>
              <td>{o.name}<br />{o.phone}</td>
              <td>{o.address}</td>
              <td>{o.items?.map((i) => <div key={i.name}>{i.name} x {i.quantity}</div>)}</td>
              <td>₹{o.total}</td>
              <td>{o.paymentStatus}</td>
              <td>
                <select value={o.status} onChange={(e) => setStatus(o, e.target.value)}>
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
