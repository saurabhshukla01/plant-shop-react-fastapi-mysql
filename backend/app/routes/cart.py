from fastapi import APIRouter, Depends, Request, Response, HTTPException
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import CartItem, Product
from app.schemas import AddCartItem, UpdateCartItem, CartOut, CartLineOut
from app.session import get_or_create_session, get_cart

router = APIRouter(prefix="/api/cart", tags=["cart"])


@router.get("", response_model=CartOut)
def view_cart(request: Request, response: Response, db: Session = Depends(get_db)):
    session_id = get_or_create_session(request, response, db)
    cart = get_cart(db, session_id)

    lines = []
    total = 0
    for item in cart.items:
        line_total = item.quantity * item.product.price
        total += line_total
        lines.append(CartLineOut(
            product_id=item.product_id,
            name=item.product.name,
            price=item.product.price,
            emoji=item.product.emoji,
            image_url=item.product.image_url,
            light=item.product.light,
            quantity=item.quantity,
            line_total=line_total,
        ))

    return CartOut(items=lines, total=total)


@router.post("/items", status_code=201)
def add_item(payload: AddCartItem, request: Request, response: Response, db: Session = Depends(get_db)):
    if payload.quantity < 1:
        raise HTTPException(400, "quantity must be at least 1")

    session_id = get_or_create_session(request, response, db)
    cart = get_cart(db, session_id)

    product = db.query(Product).filter(Product.id == payload.productId).first()
    if not product:
        raise HTTPException(404, "Product not found")

    existing = db.query(CartItem).filter(
        CartItem.cart_id == cart.id, CartItem.product_id == payload.productId
    ).first()

    if existing:
        existing.quantity += payload.quantity
    else:
        db.add(CartItem(cart_id=cart.id, product_id=payload.productId, quantity=payload.quantity))

    db.commit()
    return {"ok": True}


@router.patch("/items/{product_id}")
def update_item(product_id: int, payload: UpdateCartItem, request: Request, response: Response, db: Session = Depends(get_db)):
    if payload.quantity < 0:
        raise HTTPException(400, "quantity must be 0 or greater")

    session_id = get_or_create_session(request, response, db)
    cart = get_cart(db, session_id)

    item = db.query(CartItem).filter(
        CartItem.cart_id == cart.id, CartItem.product_id == product_id
    ).first()

    if not item:
        raise HTTPException(404, "Item not in cart")

    if payload.quantity == 0:
        db.delete(item)
    else:
        item.quantity = payload.quantity

    db.commit()
    return {"ok": True}


@router.delete("/items/{product_id}")
def remove_item(product_id: int, request: Request, response: Response, db: Session = Depends(get_db)):
    session_id = get_or_create_session(request, response, db)
    cart = get_cart(db, session_id)

    item = db.query(CartItem).filter(
        CartItem.cart_id == cart.id, CartItem.product_id == product_id
    ).first()

    if item:
        db.delete(item)
        db.commit()

    return {"ok": True}
