from fastapi import APIRouter, Depends, status

from user.schemas import User
from user.security import get_current_user, require_admin
from .schemas import BookingCreate, BookingDetailsOut, BookingOut, CursorResultOut
from .service import BookingService

router = APIRouter()
service = BookingService()


@router.post("/", response_model=BookingOut, status_code=status.HTTP_201_CREATED)
async def create_booking(
    data: BookingCreate,
    current_user: User = Depends(get_current_user),
):
    return await service.create_booking(tenant_id=current_user.id, data=data)


@router.get("/my", response_model=list[BookingDetailsOut])
async def my_bookings(current_user: User = Depends(get_current_user)):
    return await service.get_my_bookings(tenant_id=current_user.id)


@router.post("/refresh-statuses", response_model=CursorResultOut)
async def refresh_booking_statuses(_admin: User = Depends(require_admin)):
    return await service.refresh_statuses_with_cursor()