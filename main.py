from apartment import router as apartment_router
from booking import router as booking_router
from fastapi import FastAPI
from db import connect, disconnect
from user import router as user_router
from user.repository import UserRepository
from user.security import hash_password
from fastapi.staticfiles import StaticFiles

app = FastAPI(title="User Management API")

async def create_default_admin() -> None:
    repo = UserRepository()
    if await repo.get_by_login("admin") is None:
        await repo.create("admin", hash_password("admin123"), "admin")

@app.on_event("startup")
async def startup_event():
    await connect()
    await create_default_admin()

@app.on_event("shutdown")
async def shutdown_event():
    await disconnect()

app.include_router(user_router, prefix="/users", tags=["users"])
app.include_router(apartment_router, prefix="/apartments", tags=["apartments"])
app.include_router(booking_router, prefix="/bookings", tags=["bookings"])
app.mount("/", StaticFiles(directory="static", html=True), name="static")