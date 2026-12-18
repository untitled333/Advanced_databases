-- name: CreateUser :one
WITH new_user AS (
    INSERT INTO users (login, password, role_id)
    VALUES (
        sqlc.arg(login),
        sqlc.arg(password),
        (SELECT r.id FROM roles r WHERE r.name = sqlc.arg(role_name))
    )
    RETURNING *
)
SELECT u.id, u.login, u.password, r.name AS role, u.created_at
FROM new_user u
JOIN roles r ON r.id = u.role_id;

-- name: GetUser :one
SELECT u.id, u.login, u.password, r.name AS role, u.created_at
FROM users u
JOIN roles r ON r.id = u.role_id
WHERE u.id = sqlc.arg(id);

-- name: ListUsers :many
SELECT u.id, u.login, u.password, r.name AS role, u.created_at
FROM users u
JOIN roles r ON r.id = u.role_id
ORDER BY u.id;

-- name: UpdateUser :one
WITH upd AS (
    UPDATE users
    SET login = sqlc.arg(login),
        password = sqlc.arg(password),
        role_id = (SELECT r.id FROM roles r WHERE r.name = sqlc.arg(role_name))
    WHERE users.id = sqlc.arg(id)
    RETURNING *
)
SELECT u.id, u.login, u.password, r.name AS role, u.created_at
FROM upd u
JOIN roles r ON r.id = u.role_id;

-- name: DeleteUser :execrows
DELETE FROM users
WHERE id = sqlc.arg(id);

-- name: SearchUsers :many
SELECT u.id, u.login, u.password, r.name AS role, u.created_at
FROM users u
JOIN roles r ON r.id = u.role_id
WHERE u.login ILIKE sqlc.arg(pattern)
ORDER BY u.login;

-- name: GetUserByLogin :one
SELECT u.id, u.login, u.password, r.name AS role, u.created_at
FROM users u
JOIN roles r ON r.id = u.role_id
WHERE lower(u.login) = lower(sqlc.arg(login))
LIMIT 1;