-- 04_Clinic_Queries.sql

-- B1. Find the revenue we got from each sales channel in a given year Replace '2021' with the desired year.

SELECT cs.sales_channel,
       SUM(cs.amount) AS revenue
FROM clinic_sales cs
WHERE strftime('%Y', cs.datetime) = '2021'
GROUP BY cs.sales_channel
ORDER BY revenue DESC;


-- B2. Find top 10 most valuable customers for a given year (by total spend) Replace '2021' with the desired year.

SELECT cs.uid,
       COALESCE(c.name, 'UNKNOWN') AS customer_name,
       SUM(cs.amount) AS total_spent
FROM clinic_sales cs
LEFT JOIN customer c ON cs.uid = c.uid
WHERE strftime('%Y', cs.datetime) = '2021'
GROUP BY cs.uid
ORDER BY total_spent DESC
LIMIT 10;

-- B3. Find month-wise revenue, expense, profit, status (profitable / not-profitable) for a given year. Replace '2021' with the desired year.

WITH rev AS (
    SELECT strftime('%Y-%m', datetime) AS month,
           SUM(amount) AS revenue
    FROM clinic_sales
    WHERE strftime('%Y', datetime) = '2021'
    GROUP BY strftime('%Y-%m', datetime)
),
exp AS (
    SELECT strftime('%Y-%m', datetime) AS month,
           SUM(amount) AS expense
    FROM expenses
    WHERE strftime('%Y', datetime) = '2021'
    GROUP BY strftime('%Y-%m', datetime)
),
months AS (
    -- union of months present in revenue or expense so we show all months
    SELECT month FROM rev
    UNION
    SELECT month FROM exp
)
SELECT m.month,
       COALESCE(r.revenue, 0) AS revenue,
       COALESCE(e.expense, 0) AS expense,
       (COALESCE(r.revenue,0) - COALESCE(e.expense,0)) AS profit,
       CASE WHEN (COALESCE(r.revenue,0) - COALESCE(e.expense,0)) > 0 THEN 'profitable' ELSE 'not-profitable' END AS status
FROM months m
LEFT JOIN rev r ON m.month = r.month
LEFT JOIN exp e ON m.month = e.month
ORDER BY m.month;


-- B4. For each city find the most profitable clinic for a given month Replace '2021-09' with the desired YYYY-MM

WITH clinic_profit AS (
    SELECT cs.cid,
           cl.city,
           COALESCE(SUM(cs.amount), 0) AS revenue,
           COALESCE((SELECT SUM(amount) FROM expenses ex WHERE ex.cid = cs.cid AND strftime('%Y-%m', ex.datetime) = '2021-09'), 0) AS expense
    FROM clinic_sales cs
    JOIN clinics cl ON cs.cid = cl.cid
    WHERE strftime('%Y-%m', cs.datetime) = '2021-09'
    GROUP BY cs.cid, cl.city
),
-- Note: above subquery for expenses ensures expenses are month-limited per clinic even if sales rows absent.
ranked AS (
    SELECT cp.cid,
           cp.city,
           cp.revenue,
           cp.expense,
           (cp.revenue - cp.expense) AS profit,
           ROW_NUMBER() OVER (PARTITION BY cp.city ORDER BY (cp.revenue - cp.expense) DESC) AS rn
    FROM clinic_profit cp
)
SELECT cid,
       city,
       revenue,
       expense,
       profit
FROM ranked
WHERE rn = 1
ORDER BY city;


-- B5. For each state find the second least profitable clinic for a given month  Replace '2021-09' with the desired YYYY-MM "Second least profitable" = second in ascending order of profit per state (rn = 2)

WITH clinic_profit_state AS (
    -- aggregate revenue and expense per clinic for the month
    SELECT cl.cid,
           cl.state,
           COALESCE(sales_sum.revenue, 0) AS revenue,
           COALESCE(exp_sum.expense, 0) AS expense,
           COALESCE(sales_sum.revenue, 0) - COALESCE(exp_sum.expense, 0) AS profit
    FROM clinics cl
    LEFT JOIN (
        SELECT cid, SUM(amount) AS revenue
        FROM clinic_sales
        WHERE strftime('%Y-%m', datetime) = '2021-09'
        GROUP BY cid
    ) sales_sum ON cl.cid = sales_sum.cid
    LEFT JOIN (
        SELECT cid, SUM(amount) AS expense
        FROM expenses
        WHERE strftime('%Y-%m', datetime) = '2021-09'
        GROUP BY cid
    ) exp_sum ON cl.cid = exp_sum.cid
),
ranked_state AS (
    SELECT cid,
           state,
           revenue,
           expense,
           profit,
           ROW_NUMBER() OVER (PARTITION BY state ORDER BY profit ASC, cid) AS rn
    FROM clinic_profit_state
)
SELECT cid,
       state,
       revenue,
       expense,
       profit
FROM ranked_state
WHERE rn = 2
ORDER BY state;


