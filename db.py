from sqlalchemy.ext.asyncio import AsyncEngine, create_async_engine

_engine: AsyncEngine | None = None


async def connect() -> None:
    global _engine
    if _engine is None:
        _engine = create_async_engine(
            ""
        )


async def disconnect() -> None:
    global _engine
    if _engine is not None:
        await _engine.dispose()
        _engine = None


def get_engine() -> AsyncEngine:
    if _engine is None:
        raise RuntimeError("Error: database engine not initialized")
    return _engine