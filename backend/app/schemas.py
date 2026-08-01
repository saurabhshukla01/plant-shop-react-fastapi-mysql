from pydantic import BaseModel
from decimal import Decimal
from datetime import datetime
from typing import List


class ProductOut(BaseModel):
    id: int
    name: str
    light: str | None
    price: Decimal
    emoji: str | None
    image_url: str | None
    stock: int

    class Config:
        from_attributes = True


class AddCartItem(BaseModel):
    productId: int
    quantity: int = 1


class UpdateCartItem(BaseModel):
    quantity: int


class CartLineOut(BaseModel):
    product_id: int
    name: str
    price: Decimal
    emoji: str | None
    image_url: str | None
    light: str | None
    quantity: int
    line_total: Decimal


class CartOut(BaseModel):
    items: List[CartLineOut]
    total: Decimal


class CheckoutOut(BaseModel):
    orderId: int
    total: Decimal


class OrderItemOut(BaseModel):
    product_id: int
    name: str
    emoji: str | None
    quantity: int
    price_at_purchase: Decimal


class OrderOut(BaseModel):
    id: int
    total: Decimal
    status: str
    created_at: datetime
    items: List[OrderItemOut]
