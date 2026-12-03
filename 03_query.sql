USE hotel_reservation;

-- ==========================================
-- PART A: DATA MANIPULATION (INSERT, UPDATE, DELETE)
-- ==========================================

-- DML 1: Insert a new walk-in guest
INSERT INTO guests (full_name, phone, email, nationality)
VALUES ('Test Guest', '012-999-999', 'test.guest@email.com', 'Cambodian');

-- DML 2: Update guest phone number and confirm a pending reservation
UPDATE guests
SET phone = '012-999-888'
WHERE email = 'test.guest@email.com';

UPDATE reservations
SET status = 'Confirmed'
WHERE reservation_id = 23;

-- DML 3: Delete the temporary test guest
DELETE FROM guests
WHERE email = 'test.guest@email.com';

-- ==========================================
-- PART B: 8 MEANINGFUL SELECT QUERIES
-- ==========================================

-- Query 1: List all currently available rooms with their type, capacity, and nightly rate
SELECT
    r.room_number,
    r.floor,
    rt.type_name,
    rt.capacity,
    rt.price_per_night
FROM rooms r
INNER JOIN room_types rt ON r.type_id = rt.type_id
WHERE r.status = 'Available'
ORDER BY rt.price_per_night ASC;

-- Query 2: Full reservation overview showing guest, assigned room(s), staff handler, and stay duration
SELECT
    res.reservation_id,
    g.full_name AS guest_name,
    r.room_number,
    s.full_name AS handled_by,
    res.check_in,
    res.check_out,
    DATEDIFF(res.check_out, res.check_in) AS nights,
    res.status
FROM reservations res
INNER JOIN guests g ON res.guest_id = g.guest_id
LEFT JOIN staff s ON res.staff_id = s.staff_id
INNER JOIN reservation_rooms rr ON res.reservation_id = rr.reservation_id
INNER JOIN rooms r ON rr.room_id = r.room_id
ORDER BY res.check_in DESC;

-- Query 3: Total revenue and transaction count grouped by payment method
SELECT
    method,
    COUNT(payment_id) AS total_transactions,
    SUM(amount) AS total_revenue,
    ROUND(AVG(amount), 2) AS avg_payment
FROM payments
GROUP BY method
ORDER BY total_revenue DESC;

-- Query 4: Top-spending guests who paid more than the overall average payment amount (Subquery + HAVING)
SELECT
    g.guest_id,
    g.full_name,
    g.nationality,
    SUM(p.amount) AS total_spent
FROM guests g
INNER JOIN reservations res ON g.guest_id = res.guest_id
INNER JOIN payments p ON res.reservation_id = p.reservation_id
GROUP BY g.guest_id, g.full_name, g.nationality
HAVING SUM(p.amount) > (
    SELECT AVG(amount) FROM payments
)
ORDER BY total_spent DESC;

-- Query 5: Staff hierarchy showing each employee and their direct manager (Self Join)
SELECT
    e.staff_id,
    e.full_name AS employee_name,
    e.position,
    COALESCE(m.full_name, 'Top Management') AS manager_name
FROM staff e
LEFT JOIN staff m ON e.manager_id = m.staff_id
ORDER BY manager_name, e.staff_id;

-- Query 6: Most popular hotel services ranked by total revenue generated
SELECT
    sv.service_name,
    COUNT(rs.reservation_id) AS times_ordered,
    SUM(rs.quantity) AS total_units,
    SUM(rs.quantity * sv.price) AS service_revenue
FROM services sv
INNER JOIN reservation_services rs ON sv.service_id = rs.service_id
GROUP BY sv.service_id, sv.service_name
ORDER BY service_revenue DESC
LIMIT 10;

-- Query 7: Find rooms that have never been booked (LEFT JOIN + IS NULL)
SELECT
    r.room_id,
    r.room_number,
    r.floor,
    rt.type_name,
    rt.price_per_night
FROM rooms r
INNER JOIN room_types rt ON r.type_id = rt.type_id
LEFT JOIN reservation_rooms rr ON r.room_id = rr.room_id
WHERE rr.reservation_id IS NULL;

-- Query 8: Monthly booking summary (excluding cancelled reservations)
SELECT
    DATE_FORMAT(check_in, '%Y-%m') AS booking_month,
    COUNT(reservation_id) AS total_reservations,
    ROUND(AVG(DATEDIFF(check_out, check_in)), 1) AS avg_stay_nights
FROM reservations
WHERE status != 'Cancelled'
GROUP BY DATE_FORMAT(check_in, '%Y-%m')
ORDER BY booking_month ASC;