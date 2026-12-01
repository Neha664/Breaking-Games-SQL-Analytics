CREATE TABLE "shopify_sales" (
"product_title" TEXT,
  "product_vendor" TEXT,
  "product_type" TEXT,
  "net_items_sold" INTEGER,
  "gross_sales" REAL,
  "discounts" REAL,
  "returns" REAL,
  "net_sales" REAL,
  "taxes" REAL,
  "total_sales" REAL
, product_id INTEGER);

CREATE TABLE "shopify_orders" (
"day" TEXT,
  "sale_id" TEXT,
  "order_name" TEXT,
  "product_title" TEXT,
  "gross_sales" REAL,
  "discounts" REAL,
  "returns" REAL,
  "net_sales" REAL,
  "shipping_charges" REAL,
  "return_fees" INTEGER,
  "taxes" REAL,
  "total_sales" REAL
);

CREATE TABLE "shopify_checkouts" (
"name" TEXT,
  "email" TEXT,
  "customer_id" INTEGER,
  "customer_name" TEXT,
  "financial_status" REAL,
  "fulfillment_status" TEXT,
  "accepts_marketing" TEXT,
  "currency" TEXT,
  "subtotal" REAL,
  "shipping" REAL,
  "taxes" REAL,
  "total" REAL,
  "discount_code" TEXT,
  "discount_amount" REAL,
  "shipping_method" TEXT,
  "created_at" TEXT,
  "lineitem_quantity" INTEGER,
  "lineitem_name" TEXT,
  "lineitem_price" REAL,
  "lineitem_sku" TEXT,
  "lineitem_discount" REAL,
  "billing_city" TEXT,
  "billing_province" TEXT,
  "billing_country" TEXT,
  "shipping_city" TEXT,
  "shipping_province" TEXT,
  "shipping_country" TEXT,
  "payment_method" TEXT,
  "refunded_amount" REAL,
  "vendor" TEXT,
  "risk_level" TEXT,
  "source" TEXT
);

CREATE TABLE "referrals" (
"referrer" TEXT,
  "landing_page" TEXT,
  "pageviews" INTEGER,
  "added_to_cart_rate" REAL,
  "pageviews_per_session" REAL,
  "conversion_rate" REAL,
  "bounce_rate" REAL,
  "checkout_sessions" INTEGER,
  "pageviews_previous_year" REAL,
  "added_to_cart_rate_previous_year" REAL,
  "pageviews_per_session_previous_year" REAL,
  "conversion_rate_previous_year" REAL,
  "bounce_rate_previous_year" REAL,
  "sessions_that_completed_checkout_previous_year" REAL
);

CREATE TABLE "meta_campaigns" (
"reporting_starts" TEXT,
  "reporting_ends" TEXT,
  "campaign_name" TEXT,
  "delivery_status" TEXT,
  "results" REAL,
  "result_indicator" TEXT,
  "reach" INTEGER,
  "frequency" REAL,
  "cost_per_result" REAL,
  "spend_usd" REAL,
  "impressions" INTEGER,
  "cpm_usd" REAL,
  "link_clicks" REAL,
  "shop_clicks" REAL,
  "cpc_usd" REAL,
  "ctr_link" REAL,
  "clicks_all" INTEGER,
  "ctr_all" REAL,
  "cpc_all_usd" REAL
);

CREATE TABLE "meta_ad_sets" (
"reporting_starts" TEXT,
  "reporting_ends" TEXT,
  "ad_set_name" TEXT,
  "delivery_status" TEXT,
  "results" REAL,
  "result_indicator" TEXT,
  "reach" INTEGER,
  "frequency" REAL,
  "cost_per_result" REAL,
  "spend_usd" REAL,
  "impressions" INTEGER,
  "cpm_usd" REAL,
  "link_clicks" REAL,
  "shop_clicks" REAL,
  "cpc_usd" REAL,
  "ctr_link" REAL,
  "clicks_all" INTEGER,
  "ctr_all" REAL,
  "cpc_all_usd" REAL
);

CREATE TABLE dim_product (
    product_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_title TEXT NOT NULL,
    product_slug TEXT
, category TEXT);

CREATE TABLE fact_product_performance(
  product_id INT,
  product_title TEXT,
  total_sales,
  units_sold,
  aov,
  total_pageviews
);

CREATE TABLE dim_referrer (
    referrer TEXT PRIMARY KEY,
    channel TEXT,
    channel_type TEXT
);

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

CREATE TABLE dashboard_metrics(
  total_revenue,
  total_meta_spend,
  meta_cost_per_checkout,
  real_abandonment_pct,
  top_product_pct
);

CREATE TABLE dashboard_leaderboard(
  product_title TEXT,
  total_sales REAL,
  net_items_sold INT,
  aov
);

CREATE VIEW dashboard_channels AS
SELECT dr.channel,
       SUM(r.pageviews) AS pageviews
FROM referrals r
JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer
GROUP BY dr.channel
ORDER BY pageviews DESC
LIMIT 6;
