-- migrate:up

CREATE TABLE apartments (
    id SERIAL PRIMARY KEY,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    price_per_night NUMERIC(10, 2) NOT NULL CHECK (price_per_night > 0),
    rooms INTEGER NOT NULL CHECK (rooms > 0),
    area_sqm NUMERIC(6, 2) NOT NULL CHECK (area_sqm > 0),
    is_available BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_apartments_city ON apartments(city);
CREATE INDEX idx_apartments_price ON apartments(price_per_night);

CREATE TABLE amenities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE apartment_amenities (
    apartment_id INTEGER NOT NULL REFERENCES apartments(id) ON DELETE CASCADE,
    amenity_id INTEGER NOT NULL REFERENCES amenities(id) ON DELETE CASCADE,
    PRIMARY KEY (apartment_id, amenity_id)
);

CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    apartment_id INTEGER NOT NULL REFERENCES apartments(id) ON DELETE CASCADE,
    tenant_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    total_price NUMERIC(10, 2) NOT NULL CHECK (total_price >= 0),
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'confirmed', 'cancelled', 'completed', 'expired')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT chk_booking_dates CHECK (check_out > check_in)
);

CREATE INDEX idx_bookings_apartment_dates ON bookings(apartment_id, check_in, check_out);

CREATE TABLE reviews (
    id SERIAL PRIMARY KEY,
    apartment_id INTEGER NOT NULL REFERENCES apartments(id) ON DELETE CASCADE,
    author_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT uq_review_user_apartment UNIQUE (apartment_id, author_id)
);

CREATE OR REPLACE FUNCTION update_booking_statuses_with_cursor()
RETURNS TABLE (
    expired_count INTEGER,
    completed_count INTEGER
) AS $$
DECLARE
    v_expired INTEGER := 0;
    v_completed INTEGER := 0;
    v_booking RECORD;
    cur_bookings CURSOR FOR
        SELECT id, status, check_in, check_out
        FROM bookings
        WHERE status IN ('pending', 'confirmed')
        FOR UPDATE;
BEGIN
    OPEN cur_bookings;
    LOOP
        FETCH cur_bookings INTO v_booking;
        EXIT WHEN NOT FOUND;

        -- Якщо бронювання не підтверджено, а дата заїзду вже настала -> expired
        IF v_booking.status = 'pending' AND v_booking.check_in <= CURRENT_DATE THEN
            UPDATE bookings SET status = 'expired' WHERE CURRENT OF cur_bookings;
            v_expired := v_expired + 1;
        -- Якщо бронювання було підтверджено, а дата виїзду вже минула -> completed
        ELSIF v_booking.status = 'confirmed' AND v_booking.check_out < CURRENT_DATE THEN
            UPDATE bookings SET status = 'completed' WHERE CURRENT OF cur_bookings;
            v_completed := v_completed + 1;
        END IF;
    END LOOP;
    CLOSE cur_bookings;

    RETURN QUERY SELECT v_expired, v_completed;
END;
$$ LANGUAGE plpgsql;

-- migrate:down
DROP FUNCTION IF EXISTS update_booking_statuses_with_cursor();
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS apartment_amenities;
DROP TABLE IF EXISTS amenities;
DROP TABLE IF EXISTS apartments;