from datetime import date
from decimal import Decimal
from db import get_engine
from user.sqlc.queries import (
    AsyncQuerier,
    CreateApartmentParams,
)


class ApartmentRepository:
    async def create(
        self,
        owner_id: int,
        title: str,
        description: str | None,
        city: str,
        address: str,
        price_per_night: Decimal,
        rooms: int,
        area_sqm: Decimal,
    ):
        async with get_engine().begin() as conn:
            q = AsyncQuerier(conn)
            return await q.create_apartment(
                CreateApartmentParams(
                    owner_id=owner_id,
                    title=title,
                    description=description,
                    city=city,
                    address=address,
                    price_per_night=price_per_night,
                    rooms=rooms,
                    area_sqm=area_sqm,
                )
            )

    async def get_details(self, apartment_id: int):
        async with get_engine().connect() as conn:
            q = AsyncQuerier(conn)
            return await q.get_apartment_details_by_id(id=apartment_id)

    async def search_available(
        self,
        city: str,
        max_price: Decimal,
        check_in: date,
        check_out: date,
    ):
        results = []
        async with get_engine().connect() as conn:
            q = AsyncQuerier(conn)
            async for row in q.search_available_apartments(
                city=city,
                max_price=max_price,
                check_in=check_in,
                check_out=check_out,
            ):
                results.append(row)
        return results

    async def create_review(
        self,
        apartment_id: int,
        author_id: int,
        rating: int,
        comment: str | None,
    ):
        async with get_engine().begin() as conn:
            q = AsyncQuerier(conn)
            return await q.create_review(
                apartment_id=apartment_id,
                author_id=author_id,
                rating=rating,
                comment=comment,
            )

    async def list_reviews(self, apartment_id: int):
        results = []
        async with get_engine().connect() as conn:
            q = AsyncQuerier(conn)
            async for row in q.list_reviews_by_apartment(apartment_id=apartment_id):
                results.append(row)
        return results