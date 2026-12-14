-- Approach 1: Window Function (RANK) + Subquery
-- Ranks each customer's orders chronologically and filters for the first order (order_rank = 1).
SELECT 
    ROUND(
        AVG(
            CASE 
                WHEN RankedOrders.order_date = RankedOrders.customer_pref_delivery_date THEN 100.0 
                ELSE 0.0 
            END
        ), 
        2
    ) AS immediate_percentage
FROM (
    SELECT 
        order_date,
        customer_pref_delivery_date,
        RANK() OVER (
            PARTITION BY customer_id 
            ORDER BY order_date ASC
        ) AS order_rank
    FROM Delivery
) AS RankedOrders
WHERE RankedOrders.order_rank = 1;


-- Approach 2: Self-Join (Without Subquery)
-- Joins each order with any earlier order for the same customer and keeps only the earliest one (d2.delivery_id IS NULL).
SELECT 
    ROUND(
        AVG(
            CASE 
                WHEN d1.order_date = d1.customer_pref_delivery_date THEN 100.0 
                ELSE 0.0 
            END
        ), 
        2
    ) AS immediate_percentage
FROM Delivery AS d1
LEFT JOIN Delivery AS d2
    ON d1.customer_id = d2.customer_id
    AND d1.order_date > d2.order_date
WHERE d2.delivery_id IS NULL;
