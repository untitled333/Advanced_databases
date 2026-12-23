from datetime import date
from decimal import Decimal
from fastapi import HTTPException, status

from .repository import ApartmentRepository
from .schemas import ApartmentCreate, ReviewCreate


class ApartmentService:
    def __init__(self, repo: ApartmentRepository | None = None):
        self.repo = repo or ApartmentRepository()

    async def create_apartment(self, owner_id: int, data: ApartmentCreate):
        return await self.repo.create(
            owner_id=owner_id,
            title=data.title,
            description=data.description,
            city=data.city,
            address=data.address,
            price_per_night=data.price_per_night,
            rooms=data.rooms,
            area_sqm=data.area_sqm,
        )

    async def get_apartment_details(self, apartment_id: int):
        apt = await self.repo.get_details(apartment_id)
        if apt is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Apartment not found",
            )
        return apt

    async def search_available(
        self,
        city: str,
        max_price: Decimal,
        check_in: date,
        check_out: date,
    ):
        if check_out <= check_in:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="check_out must be after check_in",
            )
        return await self.repo.search_available(
            city=city,
            max_price=max_price,
            check_in=check_in,
            check_out=check_out,
        )

    async def add_review(self, apartment_id: int, author_id: int, data: ReviewCreate):
        apt = await self.repo.get_details(apartment_id)
        if apt is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Apartment not found",
            )
        return await self.repo.create_review(
            apartment_id=apartment_id,
            author_id=author_id,
            rating=data.rating,
            comment=data.comment,
        )

    async def list_reviews(self, apartment_id: int):
        results = []
        async with get_engine().connect() as conn:
            q = AsyncQuerier(conn)
            async for row in q.list_reviews_by_apartment(apartment_id=apartment_id):
                results.append(row)
        return results

    async def get_apartment_reviews(self, apartment_id: int):
        apt = await self.repo.get_details(apartment_id)
        if apt is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Apartment not found",
            )
        return await self.repo.list_reviews(apartment_id)