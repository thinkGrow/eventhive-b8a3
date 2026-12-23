-- EventHive · schema.sql
-- Database: PostgreSQL
-- Creates the three tables (users, events, bookings) with their keys,
-- constraints, defaults and automatic timestamps.

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS users;

-- ---------------------------------------------------------------------
-- users
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id         INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(255) NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,                      -- hashed, never plain text
    role       VARCHAR(20)  NOT NULL DEFAULT 'attendee'
               CHECK (role IN ('attendee', 'organizer')),
    created_at TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- events
-- ---------------------------------------------------------------------
CREATE TABLE events (
    id              INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title           VARCHAR(150)  NOT NULL,                -- not unique: titles may repeat
    description     TEXT          NOT NULL,
    category        VARCHAR(50)   NOT NULL,
    date            TIMESTAMPTZ   NOT NULL,                -- date and time of the event
    location        VARCHAR(150)  NOT NULL,
    total_seats     INT           NOT NULL CHECK (total_seats > 0),
    available_seats INT           NOT NULL,
    price           NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    organizer_id    INT           NOT NULL REFERENCES users (id),
    created_at      TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT events_available_seats_range
        CHECK (available_seats BETWEEN 0 AND total_seats)
);

-- ---------------------------------------------------------------------
-- bookings
-- ---------------------------------------------------------------------
CREATE TABLE bookings (
    id             INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id       INT           NOT NULL REFERENCES events (id),
    attendee_id    INT           NOT NULL REFERENCES users (id),
    tickets_booked INT           NOT NULL CHECK (tickets_booked >= 1),
    total_price    NUMERIC(10,2) NOT NULL CHECK (total_price >= 0), -- price snapshot at booking time
    status         VARCHAR(20)   NOT NULL DEFAULT 'confirmed'
                   CHECK (status IN ('confirmed', 'cancelled')),
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ   NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------------
-- A new event starts with all seats available
-- (fills available_seats from total_seats when it is not given)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION set_initial_available_seats()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.available_seats IS NULL THEN
        NEW.available_seats := NEW.total_seats;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_events_initial_seats
BEFORE INSERT ON events
FOR EACH ROW EXECUTE FUNCTION set_initial_available_seats();

-- ---------------------------------------------------------------------
-- Refresh updated_at whenever a row changes
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_events_updated_at
BEFORE UPDATE ON events
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_bookings_updated_at
BEFORE UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION set_updated_at();
