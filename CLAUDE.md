# Python / FastAPI — Project Conventions

## Stack
- **Language**: Python 3.11+
- **Framework**: FastAPI
- **Data validation**: Pydantic v2 (NOT v1)
- **ORM**: SQLAlchemy 2.x async (`AsyncSession`)
- **Linting**: Ruff (run automatically on every file write via hook)

## Architecture
- Follow the **repository pattern**: data access in `repositories/`, business logic in `services/`, HTTP layer in `routers/`
- Never put database queries directly in router functions
- Models live in `models/`, schemas in `schemas/`

## Async rules
- All route handlers MUST be `async def`
- Use `await` for all I/O: database calls, HTTP clients, file operations
- Never call blocking I/O in async context — use `asyncio.run_in_executor` if unavoidable

## Pydantic v2
- Use `model_config = ConfigDict(...)` (not `class Config`)
- Use `model_validator`, `field_validator` (not `@validator`, `@root_validator`)
- Response models: always declare `response_model=` on routes

## Error handling
- Raise `HTTPException` with appropriate status codes (422 for validation, 404 for not found, 409 for conflicts)
- Never expose raw exception messages to the client in production
- Log exceptions with `logger.exception()` before re-raising

## Dependencies
- Use `Depends()` for shared dependencies (DB session, current user, settings)
- One `get_db()` generator per request — never share sessions across requests

## Testing
- Use `pytest` + `httpx.AsyncClient` for async route tests
- Mock external services, never call them in unit tests
- Aim for ≥80% coverage on services/ and repositories/

## Do not
- Do not use `global` state or module-level mutable objects
- Do not bypass Pydantic validation with `.model_construct()` unless you have a documented reason
- Do not commit `.env` files — use `.env.example` with placeholder values
- Do not use `print()` for logging — use `logging` or `structlog`
