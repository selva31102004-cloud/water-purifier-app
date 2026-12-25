import { useEffect, useState } from 'react'
import { collection, deleteDoc, doc, getDoc, onSnapshot, setDoc } from 'firebase/firestore'
import { db } from '../services/firebase'

const EMPTY = { name: '', category: 'RO', price: '', description: '', imageUrl: '' }
const CATEGORIES = ['RO', 'UV', 'RO+UV', 'Gravity', 'Commercial']

export default function Products() {
  const [products, setProducts] = useState([])
  const [form, setForm] = useState(EMPTY)
  const [editId, setEditId] = useState(null)
  const [error, setError] = useState('')

  useEffect(
    () =>
      onSnapshot(
        collection(db, 'products'),
        (snap) => setProducts(snap.docs.map((d) => ({ id: d.id, ...d.data() }))),
        (err) => setError(err.message),
      ),
    [],
  )

  const change = (key) => (e) => setForm({ ...form, [key]: e.target.value })

  function reset() {
    setForm(EMPTY)
    setEditId(null)
  }

  async function save(e) {
    e.preventDefault()
    setError('')
    // Mobile app uses the product name as the document id
    const id = editId ?? form.name.trim()
    if (!id || id.includes('/')) return setError('Name venum, "/" use panna koodaadhu')
    try {
      const ref = doc(db, 'products', id)
      if (!editId && (await getDoc(ref)).exists()) return setError('Indha product already irukku')
      await setDoc(ref, {
        name: id,
        category: form.category,
        price: Number(form.price),
        description: form.description.trim(),
        imageUrl: form.imageUrl.trim(),
      })
      reset()
    } catch (err) {
      setError(err.message)
    }
  }

  async function remove(id) {
    if (!window.confirm(`Delete ${id}?`)) return
    try {
      await deleteDoc(doc(db, 'products', id))
    } catch (err) {
      setError(err.message)
    }
  }

  return (
    <>
      <h2>Products ({products.length})</h2>
      <form onSubmit={save} style={{ display: 'grid', gap: 8, maxWidth: 420, marginBottom: 16 }}>
        <input placeholder="Product name" value={form.name} onChange={change('name')} disabled={!!editId} required />
        <select value={form.category} onChange={change('category')}>
          {CATEGORIES.map((c) => <option key={c}>{c}</option>)}
        </select>
        <input type="number" min="1" placeholder="Price" value={form.price} onChange={change('price')} required />
        <textarea placeholder="Description" value={form.description} onChange={change('description')} required />
        <input type="url" placeholder="Cloudinary image URL" value={form.imageUrl} onChange={change('imageUrl')} />
        <button>{editId ? 'Update product' : 'Add product'}</button>
        {editId && <button type="button" onClick={reset}>Cancel</button>}
      </form>
      {error && <p style={{ color: 'red' }}>{error}</p>}
      <table border="1" cellPadding="8" style={{ borderCollapse: 'collapse', width: '100%' }}>
        <thead>
          <tr><th>Image</th><th>Name</th><th>Category</th><th>Price</th><th>Action</th></tr>
        </thead>
        <tbody>
          {products.map((p) => (
            <tr key={p.id}>
              <td>{p.imageUrl && <img src={p.imageUrl.replace('/upload/', '/upload/w_100/')} alt="" width="60" />}</td>
              <td>{p.name}</td>
              <td>{p.category}</td>
              <td>₹{p.price}</td>
              <td>
                <button onClick={() => { setEditId(p.id); setForm({ ...EMPTY, ...p }); window.scrollTo(0, 0) }}>Edit</button>{' '}
                <button onClick={() => remove(p.id)}>Delete</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </>
  )
}
