from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.exc import IntegrityError

from .repository import UserRepository
from .schemas import UserCreate, UserSelfUpdate, UserAdminWrite, UserPublic
from .security import get_current_user, require_admin, hash_password
from .sqlc.models import User

router = APIRouter()
repository = UserRepository()

LOGIN_TAKEN = HTTPException(
    status_code=status.HTTP_400_BAD_REQUEST,
    detail="User with this login already exists",
)
NOT_FOUND = HTTPException(
    status_code=status.HTTP_404_NOT_FOUND, detail="User not found"
)

@router.post("/register", response_model=UserPublic, status_code=status.HTTP_201_CREATED)
async def register(data: UserCreate):
    try:
        return await repository.create(data.login, hash_password(data.password), "user")
    except IntegrityError:
        raise LOGIN_TAKEN


@router.get("/me", response_model=UserPublic)
async def get_me(current: User = Depends(get_current_user)):
    return current


@router.put("/me", response_model=UserPublic)
async def update_me(data: UserSelfUpdate, current: User = Depends(get_current_user)):
    try:
        return await repository.update(
            current.id, data.login, hash_password(data.password), current.role
        )
    except IntegrityError:
        raise LOGIN_TAKEN


@router.post("", response_model=UserPublic, status_code=status.HTTP_201_CREATED,
             dependencies=[Depends(require_admin)])
async def create_user(data: UserAdminWrite):
    try:
        return await repository.create(data.login, hash_password(data.password), data.role)
    except IntegrityError:
        raise LOGIN_TAKEN


@router.get("", response_model=list[UserPublic], dependencies=[Depends(require_admin)])
async def list_users():
    return await repository.list()


@router.get("/search", response_model=list[UserPublic], dependencies=[Depends(require_admin)])
async def search_users(q: str):
    return await repository.search(q)


@router.get("/{id}", response_model=UserPublic, dependencies=[Depends(require_admin)])
async def get_user(id: int):
    user = await repository.get(id)
    if user is None:
        raise NOT_FOUND
    return user


@router.put("/{id}", response_model=UserPublic, dependencies=[Depends(require_admin)])
async def update_user(id: int, data: UserAdminWrite):
    try:
        updated = await repository.update(id, data.login, hash_password(data.password), data.role)
    except IntegrityError:
        raise LOGIN_TAKEN
    if updated is None:
        raise NOT_FOUND
    return updated


@router.delete("/{id}", status_code=status.HTTP_204_NO_CONTENT,
               dependencies=[Depends(require_admin)])
async def delete_user(id: int):
    if not await repository.delete(id):
        raise NOT_FOUND