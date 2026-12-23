# EventHive · Event Booking Database

## Project Overview
EventHive is a PostgreSQL database for an event booking platform.
Organizers publish events with a fixed number of seats, and users book tickets for them. The database keeps the full booking history, including cancelled bookings, and answers questions such as which events were never booked, which tech events still have seats, and how much each popular event has earned.

The project covers relational design (primary keys, foreign keys, constraints) and four SQL reports: an inner join, an existence check, filtering, and a grouped sales report.

---

## Design Considerations
- The database has three tables: `users`, `events` and `bookings`.
- One user can book the same event more than once, and one event can be booked by many users, so attendance is many-to-many through `bookings`.
- Roles (`attendee`, `organizer`) and booking statuses (`confirmed`, `cancelled`) use CHECK constraints, so only those values are accepted.
- A booking stores its own `total_price` (tickets × price **at the time of booking**). A later price change to the event does not change old bookings.
- `available_seats` always stays between 0 and `total_seats`. A new event starts with all its seats available.
- A confirmed booking takes seats away. Cancelling a booking gives them back, but the row stays in the history. Cancelled bookings are left out of sales and revenue.
- Money is stored as `NUMERIC(10,2)`. Event date and time is stored as `TIMESTAMPTZ` so time zones (such as Dhaka, UTC+06) are handled correctly.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at`. They fill in automatically, and a trigger refreshes `updated_at` whenever a row changes.

---

## Database Tables

### Users Table
Stores every account. Both attendees and organizers can book tickets.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (`attendee` or `organizer`, default `attendee`)
- created_at, updated_at

---

### Events Table
Stores the events that organizers run.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required)
- date (date and time, required)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats, starts equal to total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every booking a user makes. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (at least 1)
- total_price (0 or more, fixed at booking time)
- status (`confirmed` or `cancelled`, default `confirmed`)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events (organizes) | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings (makes) | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings (receives) | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attends) | M:N | M:N | A user can attend many events and an event can have many attendees. The `bookings` table sits in the middle and holds the ticket count, price and status. |

---

## ERD
[EventHive ERD](<!-- paste your public ERD link here -->)

---

## queries.sql Explanation

All four queries are in `queries.sql`, in order, each labelled with a comment (`-- Query 1` … `-- Query 4`).

---

### Query 1: INNER JOIN
Requirement:
Show every booking with the attendee's name and the event's title, including cancelled bookings, ordered by booking ID.

Explanation:
`bookings` is joined to `users` through `attendee_id` and to `events` through `event_id`, both with INNER JOIN.
The foreign keys guarantee that every booking has a real user and a real event, so no booking is lost.
There is no status filter, so confirmed and cancelled bookings both appear. `ORDER BY b.id` gives the required order.

---

### Query 2: NOT EXISTS
Requirement:
Find events that have never received a booking.

Explanation:
For each event, the inner SELECT looks for any row in `bookings` with that `event_id`.
NOT EXISTS keeps the event only when that search finds nothing.
The status is not checked, so an event whose only bookings were cancelled still has history and is not listed.

---

### Query 3: WHERE
Requirement:
List tech events with at least one free seat that start on or after `2027-02-01 09:00:00+06` (Dhaka time).

Explanation:
Three conditions are joined with AND: the category is `tech`, `available_seats` is above zero, and the start time is on or after the fixed cutoff. `>=` keeps an event that starts exactly at the cutoff.
The cutoff is written with its `+06` offset, so the result is the same whatever time zone the session uses.
The result is sorted by start time, then by event ID.

---

### Query 4: GROUP BY and HAVING
Requirement:
For events with more than two confirmed bookings, show the number of confirmed bookings, tickets sold and revenue.

Explanation:
WHERE removes cancelled bookings before grouping, because WHERE filters individual rows.
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.
COUNT gives the confirmed bookings, and SUM adds up tickets and the stored booking totals (the price at booking time).
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.
The result is sorted by revenue (highest first), then by event ID.

---

## Files
- `queries.sql`: the four graded queries
- `schema.sql`: table definitions with keys, constraints, defaults and timestamp triggers

---

## Key Features
- Three-table design with primary keys, foreign keys and CHECK constraints
- Ticket price stored on each booking at booking time
- Cancelled bookings kept in history but left out of revenue
- Uses INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
<!-- paste your viva video link here (unlisted YouTube or Google Drive "Anyone with the link") -->

---

## Conclusion
EventHive shows how an event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports, while keeping seat counts and revenue correct.
