-- Breaking Games | SQL & Database Architecture Externship
-- Cart abandonment, segmentation and adjusted checkout analysis
-- Original saved tab: project 4
-- SQLite dialect. Review before execution; some statements modify tables.

SELECT 

    (SELECT COUNT(DISTINCT name) FROM shopify_checkouts) AS carts_started,

    (SELECT COUNT(DISTINCT order_name) FROM shopify_orders) AS completed_orders,

    ROUND(100.0 * (1 - 

        (SELECT COUNT(DISTINCT order_name) FROM shopify_orders) * 1.0 /

        (SELECT COUNT(DISTINCT name) FROM shopify_checkouts)

    ), 1) AS abandonment_pct;

	

SELECT 

    COUNT(DISTINCT name) AS unique_carts,

    COUNT(*) AS line_items,

    COUNT(DISTINCT email) AS unique_emails,

    ROUND(AVG(lineitem_quantity), 2) AS avg_qty_per_line,

    MAX(lineitem_quantity) AS max_qty,

    COUNT(DISTINCT billing_country) AS countries

FROM shopify_checkouts;



-- ✅ One row per cart: same number here, right number everywhere



SELECT SUM(total) FROM (

    SELECT DISTINCT name, total FROM shopify_checkouts

);



------------------------------------------------------------------------------------------------------ step 2



SELECT

    substr(created_at, 12, 2) AS hour_of_day,

    COUNT(DISTINCT name) AS carts_started

FROM shopify_checkouts

GROUP BY hour_of_day

ORDER BY hour_of_day;





SELECT

    CASE strftime('%w', substr(created_at, 1, 10))

        WHEN '0' THEN 'Sun'

        WHEN '1' THEN 'Mon'

        WHEN '2' THEN 'Tue'

        WHEN '3' THEN 'Wed'

        WHEN '4' THEN 'Thu'

        WHEN '5' THEN 'Fri'

        WHEN '6' THEN 'Sat'

    END AS day_of_week,

    COUNT(DISTINCT name) AS carts

FROM shopify_checkouts

GROUP BY day_of_week

ORDER BY strftime('%w', substr(created_at, 1, 10));



--Per-Product Abandonment



SELECT

    lineitem_name,

    COUNT(DISTINCT name) AS carts_containing,

    SUM(lineitem_quantity) AS total_units_added

FROM shopify_checkouts

WHERE lineitem_name IS NOT NULL

GROUP BY lineitem_name

ORDER BY carts_containing DESC

LIMIT 20;



--Geography



SELECT

    billing_country,

    COUNT(DISTINCT name) AS carts

FROM shopify_checkouts

WHERE billing_country IS NOT NULL

GROUP BY billing_country

ORDER BY carts DESC

LIMIT 10;





-- Shipping Cost as a Driver



SELECT

    CASE

        WHEN shipping = 0 THEN '0 (free)'

        WHEN shipping / NULLIF(subtotal, 0) < 0.10 THEN '1: <10%'

        WHEN shipping / NULLIF(subtotal, 0) < 0.25 THEN '2: 10-25%'

        WHEN shipping / NULLIF(subtotal, 0) < 0.50 THEN '3: 25-50%'

        ELSE '4: >50%'

    END AS shipping_ratio_bucket,

    COUNT(DISTINCT name) AS carts

FROM shopify_checkouts

WHERE subtotal > 0

GROUP BY shipping_ratio_bucket

ORDER BY shipping_ratio_bucket;



--Follow the Steps Below

 

--Step 1: Find the Most Abandoned Products





SELECT

    sc.lineitem_name,

    COUNT(DISTINCT sc.name) AS carts_with_product,

    -- Count of orders in shopify_orders where product_title matches

    (SELECT COUNT(DISTINCT order_name)

     FROM shopify_orders so

     WHERE so.product_title = sc.lineitem_name) AS orders_with_product

FROM shopify_checkouts sc

WHERE sc.lineitem_name IS NOT NULL

GROUP BY sc.lineitem_name

ORDER BY carts_with_product DESC

LIMIT 20;



-- Step 2: Check the Time-of-Day Distribution

SELECT

    substr(created_at, 12, 2) AS hour,

    COUNT(DISTINCT name) AS carts

FROM shopify_checkouts

GROUP BY hour

ORDER BY hour;



-- Day of week

SELECT strftime('%w', substr(created_at, 1, 10)) AS dow,

       COUNT(DISTINCT name) AS carts

FROM shopify_checkouts GROUP BY dow ORDER BY dow;



-- Top 10 billing countries

SELECT billing_country, COUNT(DISTINCT name) AS carts

FROM shopify_checkouts

WHERE billing_country IS NOT NULL

GROUP BY billing_country

ORDER BY carts DESC LIMIT 10;



-- Cart size: how many different products are in a cart

SELECT products_in_cart, COUNT(*) AS carts FROM (

    SELECT name, COUNT(*) AS products_in_cart FROM shopify_checkouts GROUP BY name

)

GROUP BY products_in_cart ORDER BY products_in_cart;



-- Discount usage

SELECT CASE WHEN has_code THEN 'code' ELSE 'no code' END AS discount,

       COUNT(*) AS carts

FROM (SELECT name, MAX(discount_code IS NOT NULL) AS has_code

      FROM shopify_checkouts GROUP BY name)

GROUP BY has_code;



--------------------------------------------------------------- -----------------step 3

--The SQL Query That Sorts Customers into These Groups

WITH email_stats AS (

    SELECT

        email,

        COUNT(DISTINCT name) AS cart_count,

        MAX(lineitem_quantity) AS max_qty,

        COUNT(DISTINCT billing_country) AS country_count

    FROM shopify_checkouts

    WHERE email IS NOT NULL

    GROUP BY email

)

SELECT

    email,

    cart_count,

    max_qty,

    country_count,

    CASE

        WHEN max_qty > 5 OR cart_count > 5 OR country_count > 1 THEN 'Risky'

        WHEN cart_count >= 2 THEN 'Repeat real'

        ELSE 'Real (one-time)'

    END AS segment

FROM email_stats

ORDER BY segment DESC, max_qty DESC, cart_count DESC, email

LIMIT 55;





------- The SQL Query That Counts Each Group

WITH email_stats AS (

    SELECT

        email,

        COUNT(DISTINCT name) AS cart_count,

        MAX(lineitem_quantity) AS max_qty,

        COUNT(DISTINCT billing_country) AS country_count

    FROM shopify_checkouts

    WHERE email IS NOT NULL

    GROUP BY email

),

segmented AS (

    SELECT

        email,

        cart_count,

        CASE

            WHEN max_qty > 5 OR cart_count > 5 OR country_count > 1 THEN 'Risky'

            WHEN cart_count >= 2 THEN 'Repeat real'

            ELSE 'Real (one-time)'

        END AS segment

    FROM email_stats

)

SELECT

    segment,

    COUNT(*) AS customers,

    SUM(cart_count) AS carts,

    ROUND(100.0 * SUM(cart_count) /

        (SELECT COUNT(DISTINCT name) FROM shopify_checkouts), 1) AS pct_of_all_carts

FROM segmented

GROUP BY segment

ORDER BY customers DESC;



------------------- The View Query for Breaking Games

DROP VIEW IF EXISTS clean_checkouts;



CREATE VIEW clean_checkouts AS

SELECT *

FROM shopify_checkouts

WHERE

    -- Exclude the WHOLE cart if any of its lines has a suspicious quantity

    name NOT IN (

        SELECT name FROM shopify_checkouts

        WHERE lineitem_quantity > 5

    )

    -- Exclude every cart from an email that started more than 5 carts

    -- (COALESCE keeps carts with no email instead of dropping them)

    AND COALESCE(email, '') NOT IN (

        SELECT email FROM shopify_checkouts

        WHERE email IS NOT NULL

        GROUP BY email HAVING COUNT(DISTINCT name) > 5

    );



	

-- How to Check That the View Worked

SELECT

    COUNT(DISTINCT name) AS clean_carts,

    -- compare to raw shopify_checkouts

    (SELECT COUNT(DISTINCT name) FROM shopify_checkouts) AS raw_carts

FROM clean_checkouts;







SELECT

    substr(created_at, 12, 2) AS hour,

    COUNT(DISTINCT name) AS carts

FROM clean_checkouts

GROUP BY hour

ORDER BY hour;







-- Step 3A: Inspect high-quantity excluded carts (lineitem_quantity > 5)

SELECT name, lineitem_name, lineitem_quantity, lineitem_price,

       lineitem_quantity * lineitem_price AS line_total

FROM shopify_checkouts

WHERE name IN (

    SELECT name FROM shopify_checkouts WHERE lineitem_quantity > 5

)

ORDER BY lineitem_quantity DESC, name;



-- Step 3B: Inspect repeat-email excluded carts (> 5 carts per email)

SELECT email, name, created_at, lineitem_name, lineitem_quantity

FROM shopify_checkouts

WHERE email IN (

    SELECT email FROM shopify_checkouts

    WHERE email IS NOT NULL

    GROUP BY email HAVING COUNT(DISTINCT name) > 5

)

ORDER BY email, created_at;



-- Step 4: Naive vs. Adjusted Abandonment Rate

SELECT 

    'Naive (mismatched windows)' AS metric,

    (SELECT COUNT(DISTINCT name) FROM shopify_checkouts) AS carts,

    (SELECT COUNT(DISTINCT order_name) FROM shopify_orders) AS orders,

    ROUND(100.0 * (1 - 

        (SELECT COUNT(DISTINCT order_name) FROM shopify_orders) * 1.0 /

        (SELECT COUNT(DISTINCT name) FROM shopify_checkouts)

    ), 1) AS abandonment_pct

UNION ALL

SELECT 

    'Adjusted (August 2026, clean)',

    (SELECT COUNT(DISTINCT name) FROM clean_checkouts

     WHERE substr(created_at, 1, 7) = '2026-08'),

    (SELECT COUNT(DISTINCT order_name) FROM shopify_orders),

    ROUND(100.0 * 

        (SELECT COUNT(DISTINCT name) FROM clean_checkouts

         WHERE substr(created_at, 1, 7) = '2026-08') /

        ((SELECT COUNT(DISTINCT name) FROM clean_checkouts

          WHERE substr(created_at, 1, 7) = '2026-08') +

         (SELECT COUNT(DISTINCT order_name) FROM shopify_orders))

    , 1);
