--check the number of records in each table

SELECT 'guests' AS table_name, COUNT(*) AS row_count FROM guests
UNION ALL SELECT 'room_types', COUNT(*) FROM room_types
UNION ALL SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'reservations', COUNT(*) FROM reservations
UNION ALL SELECT 'reservation_rooms', COUNT(*) FROM reservation_rooms
UNION ALL SELECT 'services', COUNT(*) FROM services
UNION ALL SELECT 'reservation_services', COUNT(*) FROM reservation_services
UNION ALL SELECT 'payments', COUNT(*) FROM payments;