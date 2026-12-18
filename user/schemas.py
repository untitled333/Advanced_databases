import datetime
from typing import Literal

import pydantic

Role = Literal["admin", "user"]


def _check_login(value: str) -> str:
    if value != value.strip() or value == "":
        raise ValueError("login must not be empty or start/end with spaces")
    return value


class User(pydantic.BaseModel):
    id: int
    login: str
    password: str
    role: str
    created_at: datetime.datetime


class UserCreate(pydantic.BaseModel):
    login: str
    password: str
    _login_ok = pydantic.field_validator("login")(_check_login)


class UserSelfUpdate(pydantic.BaseModel):
    login: str
    password: str
    _login_ok = pydantic.field_validator("login")(_check_login)


class UserAdminWrite(pydantic.BaseModel):
    login: str
    password: str
    role: Role = "user"
    _login_ok = pydantic.field_validator("login")(_check_login)


class UserPublic(pydantic.BaseModel):
    id: int
    login: str
    role: str
    created_at: datetime.datetime