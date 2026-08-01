import { useEffect, useState } from 'react'
import { api } from './api'

export default function OrderHistory({ onClose }) {
  const [orders, setOrders] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    api.getOrderHistory()
      .then(setOrders)
      .catch((err) => setError(err.message))
      .finally(() => setLoading(false))
  }, [])

  return (
    <div className="history-page">
      <div className="history-head">
        <h2>Order history</h2>
        <button onClick={onClose} className="back-btn">&larr; Back to shop</button>
      </div>

      {loading && <p className="history-status">Loading your orders…</p>}
      {error && <p className="history-status">{error}</p>}
      {!loading && !error && orders.length === 0 && (
        <p className="history-status">You haven't placed any orders yet.</p>
      )}

      <div className="history-list">
        {orders.map((order) => (
          <div key={order.id} className="history-card">
            <div className="history-card-top">
              <div>
                <div className="history-order-id">Order #{order.id}</div>
                <div className="history-date">
                  {new Date(order.created_at).toLocaleDateString(undefined, {
                    year: 'numeric', month: 'long', day: 'numeric',
                  })}
                </div>
              </div>
              <span className={`status-pill status-${order.status}`}>{order.status}</span>
            </div>

            <ul className="history-items">
              {order.items.map((item) => (
                <li key={item.product_id}>
                  <span>{item.emoji} {item.name} × {item.quantity}</span>
                  <span>${(item.quantity * item.price_at_purchase).toFixed(2)}</span>
                </li>
              ))}
            </ul>

            <div className="history-card-bottom">
              <div className="history-total">Total: ${Number(order.total).toFixed(2)}</div>
              <a
                className="invoice-btn"
                href={api.getInvoiceUrl(order.id)}
                target="_blank"
                rel="noopener noreferrer"
              >
                Download invoice
              </a>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}
