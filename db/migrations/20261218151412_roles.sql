-- migrate:up
CREATE TABLE roles (
    id   SMALLINT PRIMARY KEY,
    name VARCHAR(20) NOT NULL UNIQUE
);
INSERT INTO roles (id, name) VALUES (1, 'admin'), (2, 'user');

ALTER TABLE users ADD COLUMN role_id SMALLINT REFERENCES roles (id);

UPDATE users u
SET role_id = r.id
FROM roles r
WHERE r.name = lower(btrim(u.role));

ALTER TABLE users ALTER COLUMN role_id SET NOT NULL;
ALTER TABLE users ALTER COLUMN role_id SET DEFAULT 2;
CREATE INDEX users_role_id_idx ON users (role_id);
ALTER TABLE users DROP COLUMN role;

-- migrate:down
ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user';
UPDATE users u SET role = r.name FROM roles r WHERE r.id = u.role_id;
ALTER TABLE users DROP COLUMN role_id;
DROP TABLE roles;