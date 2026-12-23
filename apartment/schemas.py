from datetime import datetime
from decimal import Decimal
from pydantic import BaseModel, Field


class ApartmentCreate(BaseModel):
    title: str = Field(..., min_length=3, max_length=150)
    description: str | None = None
    city: str = Field(..., min_length=2, max_length=100)
    address: str = Field(..., min_length=3, max_length=255)
    price_per_night: Decimal = Field(..., gt=0)
    rooms: int = Field(..., gt=0)
    area_sqm: Decimal = Field(..., gt=0)


class ApartmentOut(BaseModel):
    id: int
    owner_id: int
    title: str
    description: str | None = None
    city: str
    address: str
    price_per_night: Decimal
    rooms: int
    area_sqm: Decimal
    is_available: bool
    created_at: datetime


class ApartmentDetailsOut(BaseModel):
    id: int
    title: str
    description: str | None = None
    city: str
    address: str
    price_per_night: Decimal
    rooms: int
    area_sqm: Decimal
    is_available: bool
    created_at: datetime
    owner_id: int
    owner_login: str
    avg_rating: float
    reviews_count: int
    amenities: list[str]


class ApartmentSearchOut(BaseModel):
    id: int
    title: str
    city: str
    address: str
    price_per_night: Decimal
    rooms: int
    area_sqm: Decimal
    owner_login: str
    avg_rating: float


class ReviewCreate(BaseModel):
    rating: int = Field(..., ge=1, le=5)
    comment: str | None = Field(default=None, max_length=1000)


class ReviewOut(BaseModel):
    id: int
    apartment_id: int
    author_id: int
    rating: int
    comment: str | None = None
    created_at: datetime

class ReviewDetailsOut(BaseModel):
    id: int
    apartment_id: int
    rating: int
    comment: str | None = None
    created_at: datetime
    author_id: int
    author_login: str