from fastapi import APIRouter, Depends, Request, Response, HTTPException
from fastapi.responses import StreamingResponse
from sqlalchemy.orm import Session
from typing import List

from app.database import get_db
from app.models import Order, OrderItem
from app.schemas import CheckoutOut, OrderOut, OrderItemOut
from app.session import get_or_create_session, get_cart
from app.invoice import build_invoice_pdf

router = APIRouter(prefix="/api", tags=["orders"])


def _order_to_schema(order: Order) -> OrderOut:
    items = [
        OrderItemOut(
            product_id=i.product_id,
            name=i.product.name,
            emoji=i.product.emoji,
            quantity=i.quantity,
            price_at_purchase=i.price_at_purchase,
        )
        for i in order.items
    ]
    return OrderOut(
        id=order.id,
        total=order.total,
        status=order.status,
        created_at=order.created_at,
        items=items,
    )


@router.post("/checkout", response_model=CheckoutOut, status_code=201)
def checkout(request: Request, response: Response, db: Session = Depends(get_db)):
    session_id = get_or_create_session(request, response, db)
    cart = get_cart(db, session_id)

    if not cart.items:
        raise HTTPException(400, "Cart is empty")

    total = sum(item.quantity * item.product.price for item in cart.items)

    # No real payment step here yet, so we mark the order completed immediately.
    # Swap "completed" for "pending" once a real payment step is added, and
    # flip it to "completed" only after the payment provider confirms success.
    order = Order(session_id=session_id, total=total, status="completed")
    db.add(order)
    db.flush()  # get order.id before commit

    for item in cart.items:
        db.add(OrderItem(
            order_id=order.id,
            product_id=item.product_id,
            quantity=item.quantity,
            price_at_purchase=item.product.price,
        ))
        db.delete(item)

    db.commit()
    db.refresh(order)

    return CheckoutOut(orderId=order.id, total=order.total)


@router.get("/orders", response_model=List[OrderOut])
def order_history(request: Request, response: Response, db: Session = Depends(get_db)):
    """Returns every completed order placed from this browser (session)."""
    session_id = get_or_create_session(request, response, db)
    orders = (
        db.query(Order)
        .filter(Order.session_id == session_id)
        .order_by(Order.created_at.desc())
        .all()
    )
    return [_order_to_schema(o) for o in orders]


@router.get("/orders/{order_id}", response_model=OrderOut)
def get_order(order_id: int, db: Session = Depends(get_db)):
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(404, "Order not found")
    return _order_to_schema(order)


@router.get("/orders/{order_id}/invoice")
def download_invoice(order_id: int, db: Session = Depends(get_db)):
    order = db.query(Order).filter(Order.id == order_id).first()
    if not order:
        raise HTTPException(404, "Order not found")

    pdf_buffer = build_invoice_pdf(order, order.items)

    headers = {
        "Content-Disposition": f'attachment; filename="invoice-order-{order.id}.pdf"'
    }
    return StreamingResponse(pdf_buffer, media_type="application/pdf", headers=headers)
