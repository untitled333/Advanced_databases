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

INSERT INTO amenities (name) VALUES
    ('Wi-Fi'),
    ('Parking'),
    ('Air Conditioning'),
    ('Pet Friendly'),
    ('Kitchen')
ON CONFLICT (name) DO NOTHING;

INSERT INTO apartments (owner_id, title, description, city, address, price_per_night, rooms, area_sqm)
VALUES
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Cozy Studio in Center', 'Quiet modern studio near old town', 'Czestochowa', 'ul. Wolnosci 12', 220.00, 1, 34.5),
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Spacious Loft Apartment', 'Two-room loft with balcony and fast Wi-Fi', 'Katowice', 'ul. Mariacka 8', 350.00, 2, 58.0)
ON CONFLICT DO NOTHING;

INSERT INTO apartment_amenities (apartment_id, amenity_id)
SELECT a.id, am.id
FROM apartments a
JOIN amenities am ON am.name IN ('Wi-Fi', 'Kitchen', 'Air Conditioning')
WHERE a.title = 'Cozy Studio in Center'
ON CONFLICT DO NOTHING;

INSERT INTO apartment_amenities (apartment_id, amenity_id)
SELECT a.id, am.id
FROM apartments a
JOIN amenities am ON am.name IN ('Wi-Fi', 'Parking', 'Pet Friendly')
WHERE a.title = 'Spacious Loft Apartment'
ON CONFLICT DO NOTHING;

INSERT INTO bookings (apartment_id, tenant_id, check_in, check_out, total_price, status)
VALUES (
    (SELECT id FROM apartments WHERE title = 'Cozy Studio in Center' LIMIT 1),
    (SELECT id FROM users WHERE login = 'admin' LIMIT 1),
    CURRENT_DATE - INTERVAL '5 days',
    CURRENT_DATE - INTERVAL '2 days',
    660.00,
    'pending'
);

INSERT INTO bookings (apartment_id, tenant_id, check_in, check_out, total_price, status)
VALUES (
    (SELECT id FROM apartments WHERE title = 'Spacious Loft Apartment' LIMIT 1),
    (SELECT id FROM users WHERE login = 'admin' LIMIT 1),
    CURRENT_DATE - INTERVAL '10 days',
    CURRENT_DATE - INTERVAL '6 days',
    1400.00,
    'confirmed'
);

INSERT INTO reviews (apartment_id, author_id, rating, comment)
VALUES (
    (SELECT id FROM apartments WHERE title = 'Cozy Studio in Center' LIMIT 1),
    (SELECT id FROM users WHERE login = 'admin' LIMIT 1),
    5,
    'Very clean and great location!'
)
ON CONFLICT (apartment_id, author_id) DO NOTHING;

INSERT INTO apartments (owner_id, title, description, city, address, price_per_night, rooms, area_sqm)
VALUES
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Minimalist Studio Near Park', 'Bright studio with balcony, coffee machine and fast Wi-Fi', 'Krakow', 'ul. Karmelicka 24', 190.00, 1, 29.0),
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Panoramic Penthouse', 'Top-floor luxury apartment with terrace and city skyline view', 'Warsaw', 'ul. Zlota 44', 580.00, 3, 95.0),
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Scandinavian Family House', 'Two-story cozy house with private garden and BBQ area', 'Gdansk', 'ul. Oliwa 17', 420.00, 4, 120.0),
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Old Town Brick Loft', 'Stylish industrial loft in a renovated historic building', 'Wroclaw', 'ul. Swidnicka 10', 290.00, 2, 54.0),
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Cozy Mountain Cabin', 'Wooden chalet surrounded by pine forest with a fireplace', 'Zakopane', 'ul. Krupowki 92', 360.00, 3, 76.0),
    ((SELECT id FROM users WHERE login = 'admin' LIMIT 1), 'Smart Business Apartment', 'Quiet workspace, ultra-fast internet and underground parking', 'Katowice', 'ul. Chorzowska 6', 240.00, 1, 38.0)
ON CONFLICT DO NOTHING;

INSERT INTO apartment_amenities (apartment_id, amenity_id)
SELECT a.id, am.id
FROM apartments a
JOIN amenities am ON am.name IN ('Wi-Fi', 'Kitchen')
WHERE a.title IN ('Minimalist Studio Near Park', 'Old Town Brick Loft')
ON CONFLICT DO NOTHING;

INSERT INTO apartment_amenities (apartment_id, amenity_id)
SELECT a.id, am.id
FROM apartments a
JOIN amenities am ON am.name IN ('Wi-Fi', 'Parking', 'Air Conditioning', 'Kitchen')
WHERE a.title IN ('Panoramic Penthouse', 'Smart Business Apartment')
ON CONFLICT DO NOTHING;

INSERT INTO apartment_amenities (apartment_id, amenity_id)
SELECT a.id, am.id
FROM apartments a
JOIN amenities am ON am.name IN ('Wi-Fi', 'Parking', 'Pet Friendly', 'Kitchen')
WHERE a.title IN ('Scandinavian Family House', 'Cozy Mountain Cabin')
ON CONFLICT DO NOTHING;