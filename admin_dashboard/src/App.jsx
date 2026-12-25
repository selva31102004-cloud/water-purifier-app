import { useEffect, useState } from 'react'
import { onAuthStateChanged, signOut } from 'firebase/auth'
import { doc, getDoc } from 'firebase/firestore'
import { auth, db } from './services/firebase'
import Login from './pages/Login'
import Dealers from './pages/Dealers'
import Orders from './pages/Orders'
import Products from './pages/Products'
import Customers from './pages/Customers'
import Services from './pages/Services'

const PAGES = { Orders, Products, Dealers, Customers, Services }

export default function App() {
  const [state, setState] = useState('loading') // loading | out | admin | denied

  const [tab, setTab] = useState('Orders')
  const Page = PAGES[tab]

  useEffect(
    () =>
      onAuthStateChanged(auth, async (user) => {
        if (!user) return setState('out')
        setState('loading')
        try {
          const snap = await getDoc(doc(db, 'users', user.uid))
          setState(snap.data()?.role === 'admin' ? 'admin' : 'denied')
        } catch {
          setState('denied')
        }
      }),
    [],
  )

  if (state === 'loading') return <p>Loading...</p>
  if (state === 'out') return <Login />

  return (
    <div style={{ padding: 24, fontFamily: 'sans-serif' }}>
      <button style={{ float: 'right' }} onClick={() => signOut(auth)}>Logout</button>
      <h1 style={{ color: '#1565C0' }}>Water Purifier Admin</h1>
      {state === 'admin' ? (
        <>
          {Object.keys(PAGES).map((name) => (
            <button key={name} onClick={() => setTab(name)} disabled={tab === name} style={{ marginRight: 8 }}>
              {name}
            </button>
          ))}
          <Page />
        </>
      ) : (
        <p>Admin access illa.</p>
      )}
    </div>
  )
}
