from __future__ import annotations

from db import get_engine
from .schemas import User
from .sqlc.queries import AsyncQuerier


def _to_user(row) -> User | None:
    return None if row is None else User.model_validate(row, from_attributes=True)


class UserRepository:
    async def create(self, login: str, password_hash: str, role: str = "user") -> User | None:
        async with get_engine().begin() as conn:
            return _to_user(await AsyncQuerier(conn).create_user(
                login=login, password=password_hash, role_name=role))

    async def get(self, user_id: int) -> User | None:
        async with get_engine().connect() as conn:
            return _to_user(await AsyncQuerier(conn).get_user(id=user_id))

    async def list(self) -> list[User]:
        async with get_engine().connect() as conn:
            return [_to_user(u) async for u in AsyncQuerier(conn).list_users()]

    async def update(self, user_id: int, login: str, password_hash: str, role: str) -> User | None:
        async with get_engine().begin() as conn:
            return _to_user(await AsyncQuerier(conn).update_user(
                id=user_id, login=login, password=password_hash, role_name=role))

    async def delete(self, user_id: int) -> bool:
        async with get_engine().begin() as conn:
            rows = await AsyncQuerier(conn).delete_user(id=user_id)
            return rows > 0

    async def search(self, query: str) -> list[User]:
        async with get_engine().connect() as conn:
            return [_to_user(u) async for u in AsyncQuerier(conn).search_users(pattern=f"%{query}%")]

    async def get_by_login(self, login: str) -> User | None:
        async with get_engine().connect() as conn:
            return _to_user(await AsyncQuerier(conn).get_user_by_login(login=login))