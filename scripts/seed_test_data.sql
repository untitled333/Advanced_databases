INSERT INTO users (login, password, role, created_at)
SELECT 'user' || i, md5(i::text),
 CASE WHEN i % 1000 = 0 THEN 'Admin' WHEN i % 7 = 0 THEN 'USER ' ELSE
'user' END,
 now()
FROM generate_series(1, 100000) AS i;
-- loginy różniące się tylko wielkością liter lub spacją na końcu
INSERT INTO users (login, password, role, created_at)
SELECT upper('user' || i), 'x', 'user', now() FROM generate_series(1,
100000, 5000) AS i;
INSERT INTO users (login, password, role, created_at)
SELECT 'user' || i || ' ', 'x', 'user', now() FROM generate_series(3,
100000, 7000) AS i;