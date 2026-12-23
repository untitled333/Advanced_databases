from datetime import date, datetime
from decimal import Decimal
from pydantic import BaseModel


class BookingCreate(BaseModel):
    apartment_id: int
    check_in: date
    check_out: date


class BookingOut(BaseModel):
    id: int
    apartment_id: int
    tenant_id: int
    check_in: date
    check_out: date
    total_price: Decimal
    status: str
    created_at: datetime


class BookingDetailsOut(BaseModel):
    id: int
    check_in: date
    check_out: date
    total_price: Decimal
    status: str
    apartment_id: int
    apartment_title: str
    apartment_city: str
    tenant_login: str


class CursorResultOut(BaseModel):
    expired_count: int
    completed_count: int