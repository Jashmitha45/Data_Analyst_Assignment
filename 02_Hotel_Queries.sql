-- Q1: For every user in the system, get the user_id and last booked room_no
SELECT 
    u.user_id,
    b.room_no
FROM users u
JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);
-- Q2: Get booking_id and total billing amount of every booking created in November 2021
SELECT 
    bc.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON b.booking_id = bc.booking_id
WHERE MONTH(b.booking_date)=11 AND YEAR(b.booking_date)=2021
GROUP BY bc.booking_id;
-- Q3: Get bill_id and bill amount of all bills raised in October 2021 having amount > 1000
SELECT 
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date)=10 AND YEAR(bc.bill_date)=2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;
-- Q4: Determine the most ordered and least ordered item of each month of year 2021
WITH monthly_orders AS (
    SELECT 
        MONTH(bill_date) AS month_no,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE YEAR(bill_date)=2021
    GROUP BY MONTH(bill_date), item_id
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty DESC) AS rnk_max,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty ASC) AS rnk_min
    FROM monthly_orders
)
SELECT 
    month_no,
    item_id,
    total_qty,
    CASE 
        WHEN rnk_max = 1 THEN 'Most Ordered'
        WHEN rnk_min = 1 THEN 'Least Ordered'
    END AS status
FROM ranked
WHERE rnk_max = 1 OR rnk_min = 1;
-- Q5: Find the customers with the second highest bill value of each month of 2021
WITH bill_summary AS (
    SELECT 
        MONTH(bc.bill_date) AS month_no,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON b.booking_id = bc.booking_id
    WHERE YEAR(bc.bill_date)=2021
    GROUP BY MONTH(bc.bill_date), b.user_id
),
ranked AS (
    SELECT *,
        DENSE_RANK() OVER (PARTITION BY month_no ORDER BY bill_amount DESC) AS bill_rank
    FROM bill_summary
)
SELECT month_no, user_id, bill_amount
FROM ranked
WHERE bill_rank = 2;
