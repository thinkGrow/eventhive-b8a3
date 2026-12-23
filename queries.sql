-- EventHive · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history: every booking (cancelled ones included) with the
-- attendee's name and the event's title.
-- INNER JOIN across all three tables, lowest booking ID first.
SELECT
    b.id             AS booking_id,
    u.name           AS attendee_name,
    e.id             AS event_id,
    e.title          AS event_title,
    b.tickets_booked AS tickets_booked,
    b.total_price    AS total_price,
    b.status         AS status
FROM bookings AS b
INNER JOIN users  AS u ON u.id = b.attendee_id
INNER JOIN events AS e ON e.id = b.event_id
ORDER BY b.id ASC;
