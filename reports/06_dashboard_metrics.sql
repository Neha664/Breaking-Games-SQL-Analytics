-- Breaking Games | SQL & Database Architecture Externship
-- Dashboard KPI snapshot, leaderboard and channel summary
-- Original saved tab: projectn 5
-- SQLite dialect. Review before execution; some statements modify tables.

-- 1. dashboard_metrics (TABLE: frozen snapshot of your 5 headline KPIs)

DROP TABLE IF EXISTS dashboard_metrics;



CREATE TABLE dashboard_metrics AS

SELECT

    (SELECT ROUND(SUM(total_sales), 2) FROM shopify_sales) AS total_revenue,

    (SELECT ROUND(SUM(spend_usd), 2) FROM meta_campaigns) AS total_meta_spend,

    ROUND(

        (SELECT SUM(spend_usd) FROM meta_campaigns) /

        (SELECT SUM(r.checkout_sessions)

         FROM referrals r

         JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer

         WHERE dr.channel = 'Meta Paid Social')

    , 2) AS meta_cost_per_checkout,

    ROUND(100.0 *

        (SELECT COUNT(DISTINCT name) FROM clean_checkouts

         WHERE substr(created_at, 1, 7) = '2026-08') /

        ((SELECT COUNT(DISTINCT name) FROM clean_checkouts

          WHERE substr(created_at, 1, 7) = '2026-08') +

         (SELECT COUNT(DISTINCT order_name) FROM shopify_orders)), 1) AS real_abandonment_pct,

    ROUND(100.0 *

        (SELECT MAX(total_sales) FROM shopify_sales) /

        (SELECT SUM(total_sales) FROM shopify_sales), 1) AS top_product_pct;



-- 2. dashboard_leaderboard (TABLE: fixed top-10 product table with precomputed AOV)

DROP TABLE IF EXISTS dashboard_leaderboard;



CREATE TABLE dashboard_leaderboard AS

SELECT product_title,

       total_sales,

       net_items_sold,

       ROUND(total_sales / net_items_sold, 2) AS aov

FROM shopify_sales

ORDER BY total_sales DESC

LIMIT 10;



-- 3. dashboard_channels (VIEW: dynamic channel summary for the traffic chart)

DROP VIEW IF EXISTS dashboard_channels;



CREATE VIEW dashboard_channels AS

SELECT dr.channel,

       SUM(r.pageviews) AS pageviews

FROM referrals r

JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer

GROUP BY dr.channel

ORDER BY pageviews DESC

LIMIT 6;



-- 4. Verify all three reads

SELECT * FROM dashboard_metrics;

SELECT * FROM dashboard_leaderboard;

SELECT * FROM dashboard_channels;



--------------------------------------------
