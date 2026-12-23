from datetime import date
from decimal import Decimal
from sqlalchemy import text

from db import get_engine
from user.sqlc.queries import AsyncQuerier, CreateBookingParams


class BookingRepository:
    async def create(
        self,
        apartment_id: int,
        tenant_id: int,
        check_in: date,
        check_out: date,
        total_price: Decimal,
    ):
        async with get_engine().begin() as conn:
            q = AsyncQuerier(conn)
            return await q.create_booking(
                CreateBookingParams(
                    apartment_id=apartment_id,
                    tenant_id=tenant_id,
                    check_in=check_in,
                    check_out=check_out,
                    total_price=total_price,
                )
            )

    async def list_by_tenant(self, tenant_id: int):
        results = []
        async with get_engine().connect() as conn:
            q = AsyncQuerier(conn)
            async for row in q.list_bookings_with_details(tenant_id=tenant_id):
                results.append(row)
        return results

    async def run_status_cursor(self) -> dict:
        async with get_engine().begin() as conn:
            result = await conn.execute(
                text(
                    "SELECT expired_count, completed_count "
                    "FROM update_booking_statuses_with_cursor();"
                )
            )
            row = result.mappings().one()
            return {
                "expired_count": row["expired_count"],
                "completed_count": row["completed_count"],
            }