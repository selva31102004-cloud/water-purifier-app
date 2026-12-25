import { useState } from 'react'
import { signInWithEmailAndPassword } from 'firebase/auth'
import { auth } from '../services/firebase'

export default function Login() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState('')

  async function submit(e) {
    e.preventDefault()
    setError('')
    try {
      await signInWithEmailAndPassword(auth, email, password)
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <form onSubmit={submit} style={{ maxWidth: 320, margin: '80px auto', display: 'grid', gap: 12 }}>
      <h2>Admin Login</h2>
      <input type="email" placeholder="Email" value={email} required
        onChange={(e) => setEmail(e.target.value)} />
      <input type="password" placeholder="Password" value={password} required
        onChange={(e) => setPassword(e.target.value)} />
      <button>Login</button>
      {error && <p style={{ color: 'red' }}>{error}</p>}
    </form>
  )
}
