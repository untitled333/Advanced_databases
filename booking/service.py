from decimal import Decimal
from fastapi import HTTPException, status

from apartment.repository import ApartmentRepository
from .repository import BookingRepository
from .schemas import BookingCreate


class BookingService:
    def __init__(
        self,
        repo: BookingRepository | None = None,
        apartment_repo: ApartmentRepository | None = None,
    ):
        self.repo = repo or BookingRepository()
        self.apartment_repo = apartment_repo or ApartmentRepository()

    async def create_booking(self, tenant_id: int, data: BookingCreate):
        if data.check_out <= data.check_in:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="check_out must be after check_in",
            )

        apt = await self.apartment_repo.get_details(data.apartment_id)
        if apt is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Apartment not found",
            )

        nights = (data.check_out - data.check_in).days
        total_price = Decimal(nights) * Decimal(str(apt.price_per_night))

        return await self.repo.create(
            apartment_id=data.apartment_id,
            tenant_id=tenant_id,
            check_in=data.check_in,
            check_out=data.check_out,
            total_price=total_price,
        )

    async def get_my_bookings(self, tenant_id: int):
        return await self.repo.list_by_tenant(tenant_id)

    async def refresh_statuses_with_cursor(self) -> dict:
        return await self.repo.run_status_cursor()