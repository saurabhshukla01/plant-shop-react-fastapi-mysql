import { useEffect, useState, useCallback } from 'react'
import { api } from './api'
import OrderHistory from './OrderHistory'

function ProductCard({ product, onAdd }) {
  const [added, setAdded] = useState(false)

  const handleAdd = async () => {
    await onAdd(product.id)
    setAdded(true)
    setTimeout(() => setAdded(false), 900)
  }

  return (
    <div className="card">
      <div className="card-art">
        {product.image_url ? (
          <img src={product.image_url} alt={product.name} />
        ) : (
          product.emoji
        )}
      </div>
      <div className="card-body">
        <h3>{product.name}</h3>
        <div className="light">{product.light}</div>
        <div className="price">${Number(product.price).toFixed(2)}</div>
        <div className="add-btn">
          <button className={added ? 'added' : ''} onClick={handleAdd}>
            {added ? 'Added ✓' : 'Add to cart'}
          </button>
        </div>
      </div>
    </div>
  )
}

function CartLine({ item, onInc, onDec, onRemove }) {
  return (
    <div className="cart-line">
      <div className="cart-line-info">
        {item.image_url && <img className="cart-thumb" src={item.image_url} alt={item.name} />}
        <div>
          <div className="name">{item.name}</div>
          <button className="remove-btn" onClick={() => onRemove(item.product_id)}>Remove</button>
        </div>
      </div>
      <div className="qty-controls">
        <button onClick={() => onDec(item)} aria-label="Decrease quantity">−</button>
        <span>{item.quantity}</span>
        <button onClick={() => onInc(item)} aria-label="Increase quantity">+</button>
      </div>
      <div className="line-price">${Number(item.line_total).toFixed(2)}</div>
    </div>
  )
}

export default function App() {
  const [products, setProducts] = useState([])
  const [cart, setCart] = useState({ items: [], total: 0 })
  const [cartOpen, setCartOpen] = useState(false)
  const [toast, setToast] = useState('')
  const [view, setView] = useState('shop') // 'shop' | 'history'

  const showToast = (msg) => {
    setToast(msg)
    setTimeout(() => setToast(''), 1600)
  }

  const refreshCart = useCallback(async () => {
    try {
      const data = await api.getCart()
      setCart(data)
    } catch (err) {
      showToast(err.message)
    }
  }, [])

  useEffect(() => {
    api.getProducts().then(setProducts).catch((err) => showToast(err.message))
    refreshCart()
  }, [refreshCart])

  const handleAdd = async (productId) => {
    try {
      await api.addToCart(productId, 1)
      await refreshCart()
    } catch (err) {
      showToast(err.message)
    }
  }

  const handleInc = async (item) => {
    try {
      await api.addToCart(item.product_id, 1)
      await refreshCart()
    } catch (err) {
      showToast(err.message)
    }
  }

  const handleDec = async (item) => {
    try {
      await api.updateQuantity(item.product_id, Math.max(0, item.quantity - 1))
      await refreshCart()
    } catch (err) {
      showToast(err.message)
    }
  }

  const handleRemove = async (productId) => {
    try {
      await api.removeItem(productId)
      await refreshCart()
    } catch (err) {
      showToast(err.message)
    }
  }

  const handleCheckout = async () => {
    try {
      const result = await api.checkout()
      showToast(`Order #${result.orderId} placed — $${Number(result.total).toFixed(2)}. View it in Order history.`)
      await refreshCart()
      setCartOpen(false)
    } catch (err) {
      showToast(err.message)
    }
  }

  const totalCount = cart.items.reduce((sum, i) => sum + i.quantity, 0)

  return (
    <>
      <header>
        <div className="logo">under<span>story</span></div>
        <div className="header-actions">
          <button className="history-link" onClick={() => setView('history')}>
            Order history
          </button>
          <div className="cart-toggle-wrap">
            <button id="cart-toggle" onClick={() => setCartOpen(true)}>
              Cart · {totalCount}
            </button>
            <div className={`badge ${totalCount > 0 ? 'show' : ''}`}>{totalCount}</div>
          </div>
        </div>
      </header>

      {view === 'history' ? (
        <OrderHistory onClose={() => setView('shop')} />
      ) : (
        <>
          <section className="hero">
            <h1>Slow green things for small rooms.</h1>
            <p>Each plant is potted to order and shipped with care instructions written for actual beginners. No Latin required.</p>
          </section>

          <main>
            <div className="grid">
              {products.map((p) => (
                <ProductCard key={p.id} product={p} onAdd={handleAdd} />
              ))}
            </div>
          </main>
        </>
      )}

      <div className={`overlay ${cartOpen ? 'open' : ''}`} onClick={() => setCartOpen(false)} />
      <aside className={`cart ${cartOpen ? 'open' : ''}`} aria-label="Shopping cart">
        <div className="cart-head">
          <h2>Your cart</h2>
          <button onClick={() => setCartOpen(false)} aria-label="Close cart">&times;</button>
        </div>
        <div className="cart-items">
          {cart.items.length === 0 ? (
            <div className="cart-empty">Nothing in here yet. Add a plant to get started.</div>
          ) : (
            cart.items.map((item) => (
              <CartLine
                key={item.product_id}
                item={item}
                onInc={handleInc}
                onDec={handleDec}
                onRemove={handleRemove}
              />
            ))
          )}
        </div>
        <div className="cart-foot">
          <div className="total-row">
            <span>Total</span>
            <span>${Number(cart.total).toFixed(2)}</span>
          </div>
          <button className="checkout-btn" disabled={cart.items.length === 0} onClick={handleCheckout}>
            Checkout
          </button>
        </div>
      </aside>

      <div className={`toast ${toast ? 'show' : ''}`}>{toast}</div>
    </>
  )
}
