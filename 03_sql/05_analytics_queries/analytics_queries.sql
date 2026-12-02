/*
    olist data warehouse - analytics queries

    purpose:
    use the gold layer to answer business questions about sales,
    customers, sellers, payments and delivery performance.

*/


USE [olist_dwh];
GO

/*==============================================================
  q1: monthly revenue and order count trend (2017-2018)
==============================================================*/

-- business objective:
-- analyse monthly revenue and order volumes to understand
-- business performance between 2017 and 2018.

SELECT
    d.year_number,
    d.month_number,
    d.month_name,
    SUM(fs.price) AS monthly_revenue,
    COUNT(DISTINCT fs.order_id) AS order_count
FROM [gold].[fact_sales] AS fs
INNER JOIN [gold].[dim_date] AS d
    ON fs.order_date_key = d.date_key
WHERE d.year_number BETWEEN 2017 AND 2018
GROUP BY
    d.year_number,
    d.month_number,
    d.month_name
ORDER BY
    d.year_number,
    d.month_number;
GO


/*==============================================================
  q2: top 10 product categories by revenue
==============================================================*/

-- business objective:
-- identify the product categories that generate the most revenue.
/*==============================================================
  q2: top 10 product categories (english) by revenue
==============================================================*/

-- business objective:
-- identify the top 10 english product categories generating
-- the highest revenue.

SELECT TOP 10
    p.product_category_name_english,
    SUM(fs.price) AS total_revenue

FROM [gold].[fact_sales] AS fs

INNER JOIN [gold].[dim_product] AS p
    ON fs.product_key = p.product_key

WHERE p.product_category_name_english IS NOT NULL
    AND p.product_category_name_english <> 'Unknown'

GROUP BY
    p.product_category_name_english

ORDER BY
    total_revenue DESC;

GO


/*==============================================================
  q3: top 10 sellers by revenue and average review score
==============================================================*/

-- business objective:
-- identify the sellers generating the most revenue and compare
-- their performance with the average review score they receive.

WITH order_seller_pairs AS
(
    SELECT DISTINCT
        order_id,
        seller_key
    FROM [gold].[fact_sales]
),
seller_revenue AS
(
    SELECT
        seller_key,
        SUM(price) AS total_revenue
    FROM [gold].[fact_sales]
    GROUP BY seller_key
),
seller_reviews AS
(
    SELECT
        osp.seller_key,
        AVG(CAST(fr.review_score AS DECIMAL(10,2))) AS average_review_score
    FROM order_seller_pairs AS osp
    INNER JOIN [gold].[fact_reviews] AS fr
        ON osp.order_id = fr.order_id
    WHERE fr.review_score IS NOT NULL
    GROUP BY osp.seller_key
)
SELECT TOP 10
    s.seller_id,
    s.seller_state,
    sr.total_revenue,
    sv.average_review_score
FROM seller_revenue AS sr
INNER JOIN [gold].[dim_seller] AS s
    ON sr.seller_key = s.seller_key
LEFT JOIN seller_reviews AS sv
    ON sr.seller_key = sv.seller_key
ORDER BY
    sr.total_revenue DESC;
GO


/*==============================================================
  q4: percentage of orders delivered late by customer state
==============================================================*/

-- business objective:
-- identify the customer states experiencing the highest
-- percentage of late deliveries.

WITH order_delivery_status AS
(
    SELECT DISTINCT
        order_id,
        customer_key,
        is_late
    FROM [gold].[fact_sales]
    WHERE is_late IS NOT NULL
)
SELECT
    c.customer_state,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN ods.is_late = 1 THEN 1 ELSE 0 END) AS late_orders,
    CAST(
        100.0 * SUM(CASE WHEN ods.is_late = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS late_delivery_percentage
FROM order_delivery_status AS ods
INNER JOIN [gold].[dim_customer] AS c
    ON ods.customer_key = c.customer_key
WHERE c.customer_state IS NOT NULL
  AND c.customer_state <> 'Unknown'
GROUP BY
    c.customer_state
ORDER BY
    late_delivery_percentage DESC;
GO


/*==============================================================
  q5: average delivery days by seller state to customer state
      (top 10 routes)
==============================================================*/

-- business objective:
-- identify the ten seller-to-customer state routes with the
-- highest order volumes and compare their average delivery days.

WITH order_routes AS
(
    SELECT DISTINCT
        order_id,
        seller_key,
        customer_key,
        days_to_deliver
    FROM [gold].[fact_sales]
    WHERE days_to_deliver IS NOT NULL
)
SELECT TOP 10
    s.seller_state,
    c.customer_state,
    COUNT(DISTINCT r.order_id) AS order_count,
    AVG(CAST(r.days_to_deliver AS DECIMAL(10,2))) AS average_delivery_days
FROM order_routes AS r
INNER JOIN [gold].[dim_seller] AS s
    ON r.seller_key = s.seller_key
INNER JOIN [gold].[dim_customer] AS c
    ON r.customer_key = c.customer_key
WHERE s.seller_state IS NOT NULL
  AND c.customer_state IS NOT NULL
  AND s.seller_state <> 'Unknown'
  AND c.customer_state <> 'Unknown'
GROUP BY
    s.seller_state,
    c.customer_state
ORDER BY
    order_count DESC,
    average_delivery_days DESC;
GO


/*==============================================================
  q6: payment type mix by revenue and average installments
==============================================================*/

-- business objective:
-- understand how much revenue comes from each payment type
-- and how many instalments customers use on average.

WITH payment_type_summary AS
(
    SELECT
        pt.payment_type,
        SUM(fp.payment_value) AS total_payment_value,
        AVG(CAST(fp.payment_installments AS DECIMAL(10,2))) AS average_installments
    FROM [gold].[fact_payments] AS fp
    INNER JOIN [gold].[dim_payment_type] AS pt
        ON fp.payment_type_key = pt.payment_type_key
    GROUP BY
        pt.payment_type
)
SELECT
    payment_type,
    total_payment_value,
    CAST(
        100.0 * total_payment_value
        / NULLIF(SUM(total_payment_value) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS revenue_percentage,
    average_installments
FROM payment_type_summary
ORDER BY
    total_payment_value DESC;
GO


/*==============================================================
  q7: repeat customer rate
==============================================================*/

-- business objective:
-- calculate the percentage of customers who placed more than
-- one order. customer_unique_id identifies the actual customer.

WITH customer_orders AS
(
    SELECT DISTINCT
        fs.order_id,
        dc.customer_unique_id
    FROM [gold].[fact_sales] AS fs
    INNER JOIN [gold].[dim_customer] AS dc
        ON fs.customer_key = dc.customer_key
    WHERE dc.customer_unique_id IS NOT NULL
      AND dc.customer_unique_id <> 'Unknown'
),
orders_per_customer AS
(
    SELECT
        customer_unique_id,
        COUNT(*) AS order_count
    FROM customer_orders
    GROUP BY
        customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    CAST(
        100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS repeat_customer_percentage
FROM orders_per_customer;
GO


/*==============================================================
  q8: does late delivery affect review scores?
==============================================================*/

-- business objective:
-- compare the average review score for late deliveries against
-- on-time or early deliveries.

WITH order_delivery_status AS
(
    SELECT
        order_id,
        MAX(CASE WHEN is_late = 1 THEN 1 ELSE 0 END) AS is_late
    FROM [gold].[fact_sales]
    WHERE is_late IS NOT NULL
    GROUP BY
        order_id
)
SELECT
    CASE
        WHEN ods.is_late = 1 THEN 'late'
        ELSE 'on_time_or_early'
    END AS delivery_status,
    COUNT(*) AS review_count,
    AVG(CAST(fr.review_score AS DECIMAL(10,2))) AS average_review_score
FROM [gold].[fact_reviews] AS fr
INNER JOIN order_delivery_status AS ods
    ON fr.order_id = ods.order_id
WHERE fr.review_score IS NOT NULL
GROUP BY
    ods.is_late
ORDER BY
    ods.is_late DESC;
GO


