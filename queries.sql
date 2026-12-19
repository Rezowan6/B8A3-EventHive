-- Query 1: Booking History
SELECT
    b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status
FROM bookings AS b
INNER JOIN users AS u
    ON b.attendee_id = u.id
INNER JOIN events AS e
    ON b.event_id = e.id
ORDER BY b.id ASC;


-- Query 2: Events with No Booking History
SELECT
    e.id AS event_id,
    e.title,
    e.category
FROM events AS e
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings AS b
    WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query 3: Available Tech Events
SELECT
    e.id AS event_id,
    e.title,
    e.available_seats,
    e.price
FROM events AS e
WHERE e.category = 'tech'
  AND e.available_seats > 0
  AND e.event_date >= TIMESTAMPTZ '2027-02-01 09:00:00+06'
ORDER BY e.event_date ASC, e.id ASC;




