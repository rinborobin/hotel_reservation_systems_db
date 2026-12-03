USE hotel_reservation;

-- 1. VIEW: Complete reservation billing breakdown (Room Cost + Service Cost vs. Amount Paid)
CREATE OR REPLACE VIEW v_reservation_billing AS
SELECT
    res.reservation_id,
    g.full_name AS guest_name,
    res.status,
    DATEDIFF(res.check_out, res.check_in) AS nights,
    COALESCE(room_totals.room_cost, 0) AS room_cost,
    COALESCE(service_totals.service_cost, 0) AS service_cost,
    COALESCE(room_totals.room_cost, 0) + COALESCE(service_totals.service_cost, 0) AS grand_total,
    COALESCE(payment_totals.total_paid, 0) AS total_paid
FROM reservations res
INNER JOIN guests g ON res.guest_id = g.guest_id
LEFT JOIN (
    SELECT
        rr.reservation_id,
        SUM(rt.price_per_night * DATEDIFF(r2.check_out, r2.check_in)) AS room_cost
    FROM reservation_rooms rr
    INNER JOIN rooms rm ON rr.room_id = rm.room_id
    INNER JOIN room_types rt ON rm.type_id = rt.type_id
    INNER JOIN reservations r2 ON rr.reservation_id = r2.reservation_id
    GROUP BY rr.reservation_id
) room_totals ON res.reservation_id = room_totals.reservation_id
LEFT JOIN (
    SELECT
        rs.reservation_id,
        SUM(rs.quantity * sv.price) AS service_cost
    FROM reservation_services rs
    INNER JOIN services sv ON rs.service_id = sv.service_id
    GROUP BY rs.reservation_id
) service_totals ON res.reservation_id = service_totals.reservation_id
LEFT JOIN (
    SELECT
        reservation_id,
        SUM(amount) AS total_paid
    FROM payments
    GROUP BY reservation_id
) payment_totals ON res.reservation_id = payment_totals.reservation_id;

-- Test the billing view
SELECT * FROM v_reservation_billing ORDER BY grand_total DESC;

-- 2. INDEXES: Speed up date-range searches and payment reporting
CREATE INDEX idx_reservations_dates ON reservations (check_in, check_out);
CREATE INDEX idx_payments_paid_date ON payments (paid_date);

-- 3. STORED PROCEDURE: Check in a guest and automatically mark their assigned room(s) as Occupied
DELIMITER //

CREATE PROCEDURE sp_check_in_reservation(IN p_reservation_id INT)
BEGIN
    UPDATE reservations
    SET status = 'Checked-In'
    WHERE reservation_id = p_reservation_id
      AND status = 'Confirmed';

    UPDATE rooms r
    INNER JOIN reservation_rooms rr ON r.room_id = rr.room_id
    SET r.status = 'Occupied'
    WHERE rr.reservation_id = p_reservation_id;
END //

DELIMITER ;

-- Example usage:
-- CALL sp_check_in_reservation(20);