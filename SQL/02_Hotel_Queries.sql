-- 02_Hotel_Queries.sql



-- Q1. For every user, get user_id and last booked room_no

SELECT u.user_id,
       u.name,
       b.room_no AS last_booked_room_no,
       b.booking_date AS last_booking_date
FROM users u
LEFT JOIN (
    SELECT booking_id, user_id, room_no, booking_date,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) AS rn
    FROM bookings
) b ON u.user_id = b.user_id AND b.rn = 1
ORDER BY u.user_id;


-- Q2. Get booking_id and total billing amount of bookings created in November 2021


SELECT b.booking_id,
       COALESCE(SUM(bc.item_quantity * it.item_rate), 0) AS total_billing_amount
FROM bookings b
LEFT JOIN booking_commercials bc ON b.booking_id = bc.booking_id
LEFT JOIN items it ON bc.item_id = it.item_id
WHERE strftime('%Y', b.booking_date) = '2021'
  AND strftime('%m', b.booking_date) = '11'
GROUP BY b.booking_id
ORDER BY b.booking_id;


-- Q3. Bills > 1000 raised in October 2021


SELECT bc.bill_id,
       SUM(bc.item_quantity * it.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items it ON bc.item_id = it.item_id
WHERE strftime('%Y', bc.bill_date) = '2021'
  AND strftime('%m', bc.bill_date) = '10'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * it.item_rate) > 1000
ORDER BY bill_amount DESC;


-- Q4. Most ordered & least ordered item per month (2021)


WITH monthly_item_qty AS (
    SELECT strftime('%Y-%m', bc.bill_date) AS month,
           bc.item_id,
           SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    WHERE strftime('%Y', bc.bill_date) = '2021'
    GROUP BY strftime('%Y-%m', bc.bill_date), bc.item_id
),
most AS (
    SELECT month, item_id, total_qty,
           ROW_NUMBER() OVER (PARTITION BY month ORDER BY total_qty DESC, item_id) AS rn
    FROM monthly_item_qty
),
least AS (
    SELECT month, item_id, total_qty,
           ROW_NUMBER() OVER (PARTITION BY month ORDER BY total_qty ASC, item_id) AS rn
    FROM monthly_item_qty
)

-- Most ordered items
SELECT 'most_ordered' AS type,
       m.month,
       m.item_id,
       it.item_name,
       m.total_qty
FROM most m
JOIN items it ON m.item_id = it.item_id
WHERE m.rn = 1

UNION ALL

-- Least ordered items
SELECT 'least_ordered' AS type,
       l.month,
       l.item_id,
       it2.item_name,
       l.total_qty
FROM least l
JOIN items it2 ON l.item_id = it2.item_id
WHERE l.rn = 1

ORDER BY month, type;


-- Q5. Customers with second-highest bill value per month


WITH bill_sums AS (
    SELECT bc.bill_id,
           strftime('%Y-%m', bc.bill_date) AS month,
           SUM(bc.item_quantity * it.item_rate) AS bill_amount,
           b.user_id
    FROM booking_commercials bc
    LEFT JOIN items it ON bc.item_id = it.item_id
    LEFT JOIN bookings b ON bc.booking_id = b.booking_id
    WHERE strftime('%Y', bc.bill_date) = '2021'
    GROUP BY bc.bill_id, month, b.user_id
),
ranked AS (
    SELECT month,
           bill_id,
           user_id,
           bill_amount,
           DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS rnk
    FROM bill_sums
)

SELECT r.month,
       r.bill_id,
       r.user_id,
       u.name AS user_name,
       r.bill_amount
FROM ranked r
LEFT JOIN users u ON r.user_id = u.user_id
WHERE r.rnk = 2
ORDER BY r.month;
