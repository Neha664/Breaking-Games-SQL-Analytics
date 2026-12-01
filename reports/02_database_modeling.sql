-- Breaking Games | SQL & Database Architecture Externship
-- Product dimension, relationships and performance summary
-- Original saved tab: SQL 2
-- SQLite dialect. Review before execution; some statements modify tables.

-- Step 1: Create the table
CREATE TABLE dim_product (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_title TEXT NOT NULL,
    product_slug TEXT,
    category TEXT
);

-- Step 2: Fill the table

INSERT INTO dim_product (product_title)
SELECT DISTINCT product_title FROM shopify_sales;

--Step 3: Add the slugs

UPDATE dim_product
SET product_slug = LOWER(
    REPLACE(REPLACE(REPLACE(product_title, ' ', '-'), ':', ''), '*', '')
);

SELECT product_id, product_title, product_slug FROM dim_product LIMIT 10;
 
-- Step 4: Link sales to the table

ALTER TABLE shopify_sales ADD COLUMN product_id INTEGER;

UPDATE shopify_sales
SET product_id = (
    SELECT product_id FROM dim_product
    WHERE dim_product.product_title = shopify_sales.product_title
);

-- Step 5: Run the JOIN (the payoff)
SELECT ss.product_id, dp.product_title, ss.net_items_sold, ss.total_sales
FROM shopify_sales ss
INNER JOIN dim_product dp ON ss.product_id = dp.product_id
ORDER BY ss.total_sales DESC
LIMIT 5;

ALTER TABLE dim_product ADD COLUMN category TEXT;
select * from dim_product;

-------------------------------

SELECT dp.product_title, dp.product_slug, ss.total_sales
FROM dim_product dp
JOIN shopify_sales ss ON ss.product_id = dp.product_id
LEFT JOIN referrals r ON r.landing_page = '/products/' || dp.product_slug
WHERE r.landing_page IS NULL
ORDER BY ss.total_sales DESC;



SELECT r.landing_page, SUM(r.pageviews) AS total_pageviews
FROM referrals r
LEFT JOIN dim_product dp ON r.landing_page = '/products/' || dp.product_slug
WHERE r.landing_page LIKE '/products/%'
  AND dp.product_id IS NULL
GROUP BY r.landing_page
ORDER BY total_pageviews DESC;

---- KPIS

-- 1.
SELECT product_title AS product_name,
       net_items_sold AS units_sold,
       ROUND(total_sales, 2) AS total_revenue,
       ROUND(total_sales * 1.0 / net_items_sold, 2) AS avg_order_value
FROM shopify_sales
WHERE net_items_sold > 0
ORDER BY total_sales DESC
LIMIT 25;


---- Design Your Summary Table
DROP TABLE IF EXISTS fact_product_performance;

CREATE TABLE fact_product_performance AS
SELECT
    dp.product_id,
    dp.product_title,
    COALESCE(ss.total_sales, 0) AS total_sales,
    COALESCE(ss.net_items_sold, 0) AS units_sold,
    ROUND(COALESCE(ss.total_sales, 0) * 1.0 / NULLIF(ss.net_items_sold, 0), 2) AS aov,
    COALESCE((
        SELECT SUM(r.pageviews) FROM referrals r
        WHERE r.landing_page = '/products/' || dp.product_slug
    ), 0) AS total_pageviews
FROM dim_product dp
LEFT JOIN shopify_sales ss ON ss.product_id = dp.product_id;


SELECT COUNT(*) FROM fact_product_performance;  -- expected: 116
SELECT * FROM fact_product_performance ORDER BY total_sales DESC LIMIT 3;


DELETE FROM dim_product
WHERE product_id NOT IN (
    SELECT MIN(product_id) FROM dim_product GROUP BY product_title
);

UPDATE shopify_sales
SET product_id = (
    SELECT product_id FROM dim_product
    WHERE dim_product.product_title = shopify_sales.product_title
);

SELECT COUNT(*) FROM dim_product;   -- expect 116

SELECT * FROM dim_product;
