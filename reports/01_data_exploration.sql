-- Breaking Games | SQL & Database Architecture Externship
-- Source exploration, counts, null checks and baseline KPIs
-- Original saved tab: SQL 1
-- SQLite dialect. Review before execution; some statements modify tables.

SELECT product_title, net_items_sold, total_sales
FROM shopify_sales
ORDER BY total_sales DESC
LIMIT 5;

SELECT COUNT(*) FROM shopify_sales;
SELECT COUNT(*) FROM shopify_orders;
SELECT COUNT(*) FROM shopify_checkouts;
SELECT COUNT(*) FROM referrals;
SELECT COUNT(*) FROM meta_ad_sets;
SELECT COUNT(*) FROM meta_campaigns;

-- FINDING TOP SALES PRODUCTS AND THEIR STOCK  FROM SHOPIFY SALES
SELECT * FROM shopify_sales;

SELECT product_title, total_sales
FROM shopify_sales
WHERE net_items_sold > 50
ORDER BY total_sales DESC
LIMIT 10;

SELECT product_type, COUNT(*) AS n_products, ROUND(SUM(total_sales), 2) AS revenue
FROM shopify_sales
GROUP BY product_type
ORDER BY revenue DESC;

-- META_ COMPAIGN .. EXPLORING AND FIXING NULL VALUES IN RESULTS COLUMN

SELECT * FROM meta_campaigns;

SELECT COUNT(*) FROM meta_campaigns WHERE results IS NULL;

SELECT COUNT(*) FROM meta_campaigns WHERE results = 0;

SELECT AVG(results) FROM meta_campaigns;

-- you turn the blanks into zeros first with COALESCE, then average

SELECT AVG(COALESCE(results, 0)) FROM meta_campaigns;

SELECT SUM(results) as SUM_WITH_BLANKS, SUM(COALESCE(results, 0)) AS SUM_WITH_0S FROM meta_campaigns;


-- 1.Top 10 best-selling products by units sold
SELECT product_title, net_items_sold
FROM shopify_sales
ORDER BY net_items_sold DESC
LIMIT 10;

--2.Top 10 products by total revenue 
SELECT product_title, total_sales
FROM shopify_sales
ORDER BY total_sales DESC
LIMIT 10;

--3. How many products are in the catalog?
SELECT COUNT(*) FROM  shopify_sales;

-- 4.Total Meta ad spend across all campaigns
SELECT * from meta_campaigns;
SELECT  SUM(spend_usd) AS TOTAL_SPEND FROM meta_campaigns;


-- 5.How many unique checkout sessions started?
SELECT * FROM shopify_checkouts;

SELECT COUNT(DISTINCT name) FROM shopify_checkouts;
