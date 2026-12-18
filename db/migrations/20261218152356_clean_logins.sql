-- migrate:up
WITH ranked AS (
    SELECT id,
           row_number() OVER (PARTITION BY lower(btrim(login)) ORDER BY id) AS rn
    FROM users
)
UPDATE users u
SET login = btrim(u.login) || '_' || u.id
FROM ranked r
WHERE r.id = u.id AND r.rn > 1;

UPDATE users SET login = btrim(login) WHERE login <> btrim(login);

ALTER TABLE users
    ADD CONSTRAINT users_login_trimmed_check
    CHECK (login = btrim(login) AND login <> '');

-- migrate:down
ALTER TABLE users DROP CONSTRAINT users_login_trimmed_check;