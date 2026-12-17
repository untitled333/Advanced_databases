import datetime
import pydantic

class UserCreate(pydantic.BaseModel):   
    login: str
    password: str


class UserSelfUpdate(pydantic.BaseModel):  
    login: str
    password: str


class UserAdminWrite(pydantic.BaseModel): 
    login: str
    password: str
    role: str = "user"


class UserPublic(pydantic.BaseModel):     
    id: int
    login: str
    role: str
    created_at: datetime.datetime