const API_BASE = 'http://localhost:8000/api'

async function request(path, options = {}) {
  const res = await fetch(API_BASE + path, {
    credentials: 'include',
    headers: { 'Content-Type': 'application/json' },
    ...options,
  })
  if (!res.ok) {
    const body = await res.json().catch(() => ({}))
    throw new Error(body.detail || 'Request failed')
  }
  return res.json()
}

export const api = {
  getProducts: () => request('/products'),
  getCart: () => request('/cart'),
  addToCart: (productId, quantity = 1) =>
    request('/cart/items', { method: 'POST', body: JSON.stringify({ productId, quantity }) }),
  updateQuantity: (productId, quantity) =>
    request(`/cart/items/${productId}`, { method: 'PATCH', body: JSON.stringify({ quantity }) }),
  removeItem: (productId) =>
    request(`/cart/items/${productId}`, { method: 'DELETE' }),
  checkout: () => request('/checkout', { method: 'POST' }),
  getOrderHistory: () => request('/orders'),
  getInvoiceUrl: (orderId) => `${API_BASE}/orders/${orderId}/invoice`,
}
