-- name: CreateUser :one
INSERT INTO users (login, password, role)
VALUES ($1, $2, $3)
RETURNING *;

-- name: GetUser :one
SELECT * FROM users
WHERE id = $1;

-- name: ListUsers :many
SELECT * FROM users
ORDER BY id;

-- name: UpdateUser :one
UPDATE users
SET login = $2, password = $3, role = $4
WHERE id = $1
RETURNING *;

-- name: DeleteUser :execrows
DELETE FROM users
WHERE id = $1;

-- name: SearchUsers :many
SELECT * FROM users
WHERE login ILIKE sqlc.arg(pattern)
ORDER BY login;

-- name: GetUserByLogin :one
SELECT * FROM users
WHERE login = $1 LIMIT 1;