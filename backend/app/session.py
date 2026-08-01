import uuid
from fastapi import Request, Response
from sqlalchemy.orm import Session
from app.models import Cart

SESSION_COOKIE = "session_id"


def get_or_create_session(request: Request, response: Response, db: Session) -> str:
    session_id = request.cookies.get(SESSION_COOKIE)

    if not session_id:
        session_id = str(uuid.uuid4())
        response.set_cookie(
            key=SESSION_COOKIE,
            value=session_id,
            httponly=True,
            samesite="lax",
            max_age=60 * 60 * 24 * 30,  # 30 days
        )

    cart = db.query(Cart).filter(Cart.session_id == session_id).first()
    if not cart:
        cart = Cart(session_id=session_id)
        db.add(cart)
        db.commit()
        db.refresh(cart)

    return session_id


def get_cart(db: Session, session_id: str) -> Cart:
    return db.query(Cart).filter(Cart.session_id == session_id).first()
