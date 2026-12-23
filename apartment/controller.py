from datetime import date
from decimal import Decimal
from fastapi import APIRouter, Depends, Query, status

from user.schemas import User
from user.security import get_current_user
from .schemas import (
    ApartmentCreate,
    ApartmentDetailsOut,
    ApartmentOut,
    ApartmentSearchOut,
    ReviewCreate,
    ReviewOut,
    ReviewDetailsOut,
)
from .service import ApartmentService

router = APIRouter()
service = ApartmentService()


@router.post("/", response_model=ApartmentOut, status_code=status.HTTP_201_CREATED)
async def create_apartment(
    data: ApartmentCreate,
    current_user: User = Depends(get_current_user),
):
    return await service.create_apartment(owner_id=current_user.id, data=data)


@router.get("/search", response_model=list[ApartmentSearchOut])
async def search_apartments(
    check_in: date = Query(...),
    check_out: date = Query(...),
    city: str = Query(default=""),
    max_price: Decimal = Query(default=Decimal("0"), ge=0),
):
    return await service.search_available(
        city=city,
        max_price=max_price,
        check_in=check_in,
        check_out=check_out,
    )


@router.get("/{apartment_id}", response_model=ApartmentDetailsOut)
async def get_apartment(apartment_id: int):
    return await service.get_apartment_details(apartment_id)


@router.post(
    "/{apartment_id}/reviews",
    response_model=ReviewOut,
    status_code=status.HTTP_201_CREATED,
)
async def create_review(
    apartment_id: int,
    data: ReviewCreate,
    current_user: User = Depends(get_current_user),
):
    return await service.add_review(
        apartment_id=apartment_id,
        author_id=current_user.id,
        data=data,
    )

@router.get("/{apartment_id}/reviews", response_model=list[ReviewDetailsOut])
async def list_reviews(apartment_id: int):
    return await service.get_apartment_reviews(apartment_id)