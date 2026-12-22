-- checking data types
select table_name, column_name, data_type
from information_schema.columns
where table_schema = 'public';

-- checking number of records in each table

-- checking number of records in each table
SELECT 'orders' AS table_name, COUNT(*) AS total_rows FROM olist_orders_dataset
UNION ALL
SELECT 'customers', COUNT(*) FROM olist_customers_dataset
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL
SELECT 'payments', COUNT(*) FROM olist_order_payments_dataset
UNION ALL
SELECT 'reviews', COUNT(*) FROM olist_order_reviews_dataset
UNION ALL
SELECT 'products', COUNT(*) FROM olist_products_dataset
UNION ALL
SELECT 'sellers', COUNT(*) FROM olist_sellers_dataset
UNION ALL
SELECT 'geolocation', COUNT(*) FROM olist_geolocation_dataset
UNION ALL
SELECT 'category_translation', COUNT(*) FROM product_category_name_translation;

SELECT COUNT(DISTINCT(customer_unique_id)) FROM olist_customers_dataset LIMIT 10;

-- chack missing values
select * from olist_orders_dataset limit 2;
select count(*) as total_rows,
count(*) filter (where order_id is null) as missing_order_id,
count(*) filter (where customer_id is null) as missing_customer_id,
count(*) filter (where order_status is null) as missing_order_status,
count(*) filter (where order_purchase_timestamp is null) as missing_purchase_date,
count(*) filter (where order_approved_at is null) as missing_approved_date,
count(*) filter (where order_delivered_carrier_date is null) as missing_carrier_date,
count(*) filter (where order_delivered_customer_date is null) as missing_customer_date,
count(*) filter (where order_estimated_delivery_date is null) as missing_estimated_date
from olist_orders_dataset;

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product_id,
    COUNT(*) FILTER (WHERE seller_id IS NULL) AS missing_seller_id,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
    COUNT(*) FILTER (WHERE freight_value IS NULL) AS missing_freight
FROM olist_order_items_dataset;

-- check order status distribution

SELECT order_status, COUNT(*) FROM olist_orders_dataset GROUP BY order_status;

-- validate delivery timestamps

SELECT COUNT(*) AS invalid_delivery_records
FROM olist_orders_dataset
WHERE order_delivered_customer_date < order_delivered_carrier_date
OR order_delivered_carrier_date < order_purchase_timestamp;

-- check duplicate pk

SELECT seller_id, COUNT(*) AS record_count
FROM olist_sellers_dataset
GROUP BY seller_id
HAVING COUNT(*)>1;

-- order summary view

CREATE OR REPLACE VIEW vw_order_summary AS

WITH item_summary AS (
    -- Aggregate order items at order level
    SELECT
        order_id,
        COUNT(*) AS total_items,
        COUNT(DISTINCT product_id) AS unique_products,
        COUNT(DISTINCT seller_id) AS unique_sellers,
        SUM(price) AS item_revenue,
        SUM(freight_value) AS total_freight
    FROM olist_order_items_dataset
    GROUP BY order_id
),

payment_summary AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment,
        COUNT(*) AS payment_records,
        STRING_AGG(
            DISTINCT payment_type,
            ',' ORDER BY payment_type
        ) AS payment_methods
    FROM olist_order_payments_dataset
    GROUP BY order_id
),

review_summary AS (
	-- Aggregate reviews at order level
    SELECT
        order_id,
        ROUND(AVG(review_score)::numeric, 2) AS avg_review_score,
        COUNT(*) AS total_reviews
    FROM olist_order_reviews_dataset
    GROUP BY order_id
),

orders_cleaned AS (
    -- Convert TEXT date columns into TIMESTAMP
    SELECT
        order_id,
        customer_id,
        order_status,
        NULLIF(order_purchase_timestamp, '')::TIMESTAMP
            AS order_purchase_timestamp,
        NULLIF(order_approved_at, '')::TIMESTAMP
            AS order_approved_at,
        NULLIF(order_delivered_carrier_date, '')::TIMESTAMP
            AS order_delivered_carrier_date,
        NULLIF(order_delivered_customer_date, '')::TIMESTAMP
            AS order_delivered_customer_date,
        NULLIF(order_estimated_delivery_date, '')::TIMESTAMP
            AS order_estimated_delivery_date
    FROM olist_orders_dataset
)

SELECT
    -- Order information
    o.order_id,
    o.customer_id,

    -- Customer information
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,

    -- Order status and dates
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    -- Item information
    COALESCE(i.total_items, 0) AS total_items,
    COALESCE(i.unique_products, 0) AS unique_products,
    COALESCE(i.unique_sellers, 0) AS unique_sellers,

    -- Revenue and freight
    COALESCE(i.item_revenue, 0) AS item_revenue,
    COALESCE(i.total_freight, 0) AS total_freight,
    COALESCE(i.item_revenue, 0)
        + COALESCE(i.total_freight, 0) AS order_value,

    -- Payment information
    p.total_payment,
    p.payment_records,
    p.payment_methods,

    -- Review information
    r.avg_review_score,
    COALESCE(r.total_reviews, 0) AS total_reviews,

    -- Delivery performance classification
    CASE
        WHEN o.order_status <> 'delivered'
            THEN 'Not Delivered'
        WHEN o.order_delivered_customer_date IS NULL
            OR o.order_estimated_delivery_date IS NULL
            THEN 'Delivery Date Missing'
			
        WHEN o.order_delivered_customer_date
			<= o.order_estimated_delivery_date
			THEN 'On Time'

		ELSE 'Late'
    END AS delivery_status,

    -- Calculate delivery time in days
    CASE
        WHEN o.order_status = 'delivered'
            AND o.order_delivered_customer_date IS NOT NULL
            AND o.order_purchase_timestamp IS NOT NULL
            AND o.order_delivered_customer_date >= o.order_purchase_timestamp
            AND (
                o.order_delivered_carrier_date IS NULL
                OR o.order_delivered_carrier_date >= o.order_purchase_timestamp
            )
            AND (
                o.order_delivered_carrier_date IS NULL
                OR o.order_delivered_customer_date >= o.order_delivered_carrier_date
            )
            THEN ROUND(
                (
                    EXTRACT(
                        EPOCH FROM (
                            o.order_delivered_customer_date
                            - o.order_purchase_timestamp
                        )
                    ) / 86400.0
                )::NUMERIC,
                2
            )
        ELSE NULL
    END AS delivery_days

FROM orders_cleaned o

LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id

LEFT JOIN item_summary i
    ON o.order_id = i.order_id

LEFT JOIN payment_summary p
    ON o.order_id = p.order_id

LEFT JOIN review_summary r
    ON o.order_id = r.order_id;


SELECT * FROM vw_order_summary LIMIT 10;


-- product summary view

CREATE OR REPLACE VIEW vw_product_summary AS

SELECT

    -- Order item information
    oi.order_id,
    oi.order_item_id,

    -- Customer information
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,

    -- Order information
    o.order_status,

    NULLIF(o.order_purchase_timestamp, '')::TIMESTAMP
        AS order_purchase_timestamp,

    NULLIF(o.order_delivered_customer_date, '')::TIMESTAMP
        AS order_delivered_customer_date,

    NULLIF(o.order_estimated_delivery_date, '')::TIMESTAMP
        AS order_estimated_delivery_date,

    -- Product information
    oi.product_id,
    p.product_category_name,

    COALESCE(
        t.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category_name,

    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,

    -- Seller information
    oi.seller_id,
    s.seller_city,
    s.seller_state,

    -- Revenue and freight information
    oi.price,
    oi.freight_value

FROM olist_order_items_dataset oi

INNER JOIN olist_orders_dataset o
    ON oi.order_id = o.order_id

LEFT JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id

LEFT JOIN olist_products_dataset p
    ON oi.product_id = p.product_id

LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name

LEFT JOIN olist_sellers_dataset s
	ON oi.seller_id = s.seller_id;


SELECT * FROM vw_product_summary;

SELECT
	category_name,
	COUNT(*) AS total_items
FROM vw_product_summary
WHERE category_name = 'Unknown'
GROUP BY category_name
ORDER BY total_items DESC;

-- business kpi analysis
SELECT
    COUNT(*) AS delivered_orders,

    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    ROUND((SUM(item_revenue))::NUMERIC, 2) AS total_revenue,
    ROUND((SUM(item_revenue)
        / NULLIF(COUNT(*), 0)
    )::NUMERIC, 2) AS average_order_value,

    ROUND(
        (AVG(total_freight))::NUMERIC, 2
    ) AS average_freight_per_order,

    ROUND(
        (AVG(avg_review_score))::NUMERIC, 2
    ) AS average_review_score
FROM vw_order_summary WHERE order_status = 'delivered';












