USE hotel_reservation;

INSERT INTO guests (full_name, phone, email, nationality)
VALUES ('Test Guest', '012-999-999', 'test.guest@email.com', 'Cambodian');


UPDATE guests
SET phone = '012-999-888'
WHERE email = 'test.guest@email.com';


UPDATE reservations
SET status = 'Confirmed'
WHERE reservation_id = 23;

UPDATE rooms
SET status = 'Available'
WHERE room_number = '105';


DELETE FROM guests
WHERE email = 'test.guest@email.com';





SELECT
    type_name AS room_category,
    price_per_night,
    capacity
FROM room_types
WHERE type_name LIKE '%Suite%'
ORDER BY price_per_night DESC;



SELECT
    service_name AS service,
    price AS service_price
FROM services
ORDER BY price DESC
LIMIT 5;




SELECT
    COUNT(payment_id) AS total_payments,
    SUM(amount) AS total_revenue,
    AVG(amount) AS average_payment,
    MIN(amount) AS lowest_payment,
    MAX(amount) AS highest_payment
FROM payments;



SELECT
    method AS payment_method,
    COUNT(payment_id) AS total_transactions,
    SUM(amount) AS total_revenue
FROM payments
GROUP BY method
HAVING SUM(amount) > 2000
ORDER BY total_revenue DESC;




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



SELECT
    res.reservation_id,
    g.full_name AS guest_name,
    r.room_number,
    res.check_in,
    res.check_out,
    res.status
FROM reservations res
INNER JOIN guests g ON res.guest_id = g.guest_id
INNER JOIN reservation_rooms rr ON res.reservation_id = rr.reservation_id
INNER JOIN rooms r ON rr.room_id = r.room_id
ORDER BY res.check_in DESC;




SELECT
    sv.service_name,
    SUM(rs.quantity) AS total_units_sold,
    SUM(rs.quantity * sv.price) AS total_service_revenue
FROM services sv
INNER JOIN reservation_services rs ON sv.service_id = rs.service_id
GROUP BY sv.service_id, sv.service_name
ORDER BY total_service_revenue DESC
LIMIT 5;




SELECT
    r.room_id,
    r.room_number,
    r.floor,
    r.status
FROM rooms r
LEFT JOIN reservation_rooms rr ON r.room_id = rr.room_id
WHERE rr.reservation_id IS NULL;




SELECT
    e.staff_id,
    e.full_name AS employee_name,
    e.position,
    m.full_name AS manager_name
FROM staff e
LEFT JOIN staff m ON e.manager_id = m.staff_id
ORDER BY e.staff_id ASC;



SELECT
    g.full_name AS guest_name,
    g.nationality,
    p.amount,
    p.method,
    p.paid_date
FROM payments p
INNER JOIN reservations res ON p.reservation_id = res.reservation_id
INNER JOIN guests g ON res.guest_id = g.guest_id
WHERE p.amount > (
    SELECT AVG(amount)
    FROM payments
)
ORDER BY p.amount DESC;