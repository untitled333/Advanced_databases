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

-- name: CreateApartment :one
INSERT INTO apartments (owner_id, title, description, city, address, price_per_night, rooms, area_sqm)
VALUES (
    sqlc.arg(owner_id),
    sqlc.arg(title),
    sqlc.arg(description),
    sqlc.arg(city),
    sqlc.arg(address),
    sqlc.arg(price_per_night),
    sqlc.arg(rooms),
    sqlc.arg(area_sqm)
)
RETURNING *;

-- name: GetApartmentDetailsById :one
SELECT
    a.id,
    a.title,
    a.description,
    a.city,
    a.address,
    a.price_per_night,
    a.rooms,
    a.area_sqm,
    a.is_available,
    a.created_at,
    u.id AS owner_id,
    u.login AS owner_login,
    COALESCE(AVG(r.rating), 0)::float AS avg_rating,
    COUNT(DISTINCT r.id)::int AS reviews_count,
    COALESCE(
        ARRAY_AGG(DISTINCT am.name) FILTER (WHERE am.name IS NOT NULL),
        '{}'
    ) AS amenities
FROM apartments a
JOIN users u ON u.id = a.owner_id
LEFT JOIN reviews r ON r.apartment_id = a.id
LEFT JOIN apartment_amenities aa ON aa.apartment_id = a.id
LEFT JOIN amenities am ON am.id = aa.amenity_id
WHERE a.id = sqlc.arg(id)
GROUP BY a.id, u.id, u.login;

-- name: SearchAvailableApartments :many
SELECT
    a.id,
    a.title,
    a.city,
    a.address,
    a.price_per_night,
    a.rooms,
    a.area_sqm,
    u.login AS owner_login,
    COALESCE(AVG(r.rating), 0)::float AS avg_rating
FROM apartments a
JOIN users u ON u.id = a.owner_id
LEFT JOIN reviews r ON r.apartment_id = a.id
WHERE a.is_available = true
  AND (sqlc.arg(city)::text = '' OR LOWER(a.city) = LOWER(sqlc.arg(city)))
  AND (sqlc.arg(max_price)::numeric = 0 OR a.price_per_night <= sqlc.arg(max_price))
  AND NOT EXISTS (
      SELECT 1 FROM bookings b
      WHERE b.apartment_id = a.id
        AND b.status IN ('pending', 'confirmed')
        AND b.check_in < sqlc.arg(check_out)::date
        AND b.check_out > sqlc.arg(check_in)::date
  )
GROUP BY a.id, u.login
ORDER BY a.price_per_night ASC;

-- name: CreateBooking :one
INSERT INTO bookings (apartment_id, tenant_id, check_in, check_out, total_price)
VALUES (
    sqlc.arg(apartment_id),
    sqlc.arg(tenant_id),
    sqlc.arg(check_in),
    sqlc.arg(check_out),
    sqlc.arg(total_price)
)
RETURNING *;

-- name: ListBookingsWithDetails :many
SELECT
    b.id,
    b.check_in,
    b.check_out,
    b.total_price,
    b.status,
    a.id AS apartment_id,
    a.title AS apartment_title,
    a.city AS apartment_city,
    u.login AS tenant_login
FROM bookings b
JOIN apartments a ON a.id = b.apartment_id
JOIN users u ON u.id = b.tenant_id
WHERE b.tenant_id = sqlc.arg(tenant_id)
ORDER BY b.created_at DESC;

-- name: CreateReview :one
INSERT INTO reviews (apartment_id, author_id, rating, comment)
VALUES (
    sqlc.arg(apartment_id),
    sqlc.arg(author_id),
    sqlc.arg(rating),
    sqlc.arg(comment)
)
RETURNING *;

-- name: ListReviewsByApartment :many
SELECT
    r.id,
    r.apartment_id,
    r.rating,
    r.comment,
    r.created_at,
    u.id AS author_id,
    u.login AS author_login
FROM reviews r
JOIN users u ON u.id = r.author_id
WHERE r.apartment_id = sqlc.arg(apartment_id)
ORDER BY r.created_at DESC;