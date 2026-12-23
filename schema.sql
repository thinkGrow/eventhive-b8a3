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
