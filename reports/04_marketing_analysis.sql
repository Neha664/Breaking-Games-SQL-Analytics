-- Breaking Games | SQL & Database Architecture Externship
-- Referral classification, paid media and campaign performance
-- Original saved tab: project 3
-- SQLite dialect. Review before execution; some statements modify tables.

-- PROJECT 3

SELECT * FROM meta_campaigns LIMIT 10;

SELECT 
    delivery_status,
    COUNT(*) AS n_campaigns,
    ROUND(SUM(spend_usd), 2) AS total_spend
FROM meta_campaigns
GROUP BY delivery_status
ORDER BY total_spend DESC;

--TASK 2

SELECT 
    COALESCE(NULLIF(referrer, ''), 'direct') AS referrer,
    SUM(pageviews) AS pageviews
FROM referrals
GROUP BY referrer
ORDER BY pageviews DESC
LIMIT 50;

DROP TABLE IF EXISTS dim_referrer;

CREATE TABLE dim_referrer (
    referrer TEXT PRIMARY KEY,
    channel TEXT,
    channel_type TEXT
);

INSERT INTO dim_referrer (referrer)
SELECT DISTINCT COALESCE(NULLIF(referrer, ''), 'direct') FROM referrals;

UPDATE dim_referrer SET channel = 'Direct & Unattributed', channel_type = 'Direct'
WHERE referrer IN ('direct');

UPDATE dim_referrer SET channel = 'Meta Paid Social', channel_type = 'Paid'
WHERE referrer IN ('facebook','instagram','meta');

UPDATE dim_referrer SET channel = 'Organic Search & AI', channel_type = 'Search'
WHERE referrer IN ('google','bing','duckduckgo','brave','yahoo!','yandex','ecosia','qwant','chatgpt','perplexity');

UPDATE dim_referrer SET channel = 'Paid Display & Ad Networks', channel_type = 'Paid'
WHERE referrer IN ('googlesyndication','syndicatedsearch');

UPDATE dim_referrer SET channel = 'Owned (Email & Brand Sites)', channel_type = 'Owned'
WHERE referrer IN ('gmail','klaviyo','office','dwellingsofeldervaleshop','poopthegame',
                   'mixtapethegame','mensamindgames','printplaygames','uncleandytoys');

UPDATE dim_referrer SET channel = 'Community, Content & Events', channel_type = 'Community'
WHERE referrer IN ('boardgamegeek','boardgamearena','youtube','reddit','boardlife','tabletopbellhop',
                   'cardboardedison','tiktok','pinterest','linkedin','linktr','rafalreyzer',
                   'mapyourshow','gencon','kickstarter');

UPDATE dim_referrer SET channel = 'Noise & Internal', channel_type = 'Excluded'
WHERE referrer IN ('admagic','trafficheap','shopifybooster','robots','force','clickup',
                   'sheet2site-staging','shopify','rapidand','tenereteam');

-- Catch-all (always last)
UPDATE dim_referrer SET channel = 'Other', channel_type = 'Other'
WHERE channel IS NULL;

SELECT dr.channel, dr.channel_type, SUM(r.pageviews) AS pageviews
FROM referrals r
JOIN dim_referrer dr
  ON dr.referrer = COALESCE(NULLIF(r.referrer, ''), 'direct')
GROUP BY dr.channel, dr.channel_type
ORDER BY pageviews DESC;

--------------------------------------------------------------------------------------

--  Query 1: Facebook cost per pageview and per checkout

WITH fb_spend AS (
    SELECT ROUND(SUM(spend_usd), 2) AS total_spend
    FROM meta_campaigns
    WHERE delivery_status IN ('active', 'inactive')
),
fb_traffic AS (
    SELECT SUM(r.pageviews) AS pageviews, SUM(r.checkout_sessions) AS checkouts
    FROM referrals r
    JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer
    WHERE dr.channel = 'Meta Paid Social'
)
SELECT fs.total_spend, ft.pageviews, ft.checkouts,
    ROUND(fs.total_spend / NULLIF(ft.pageviews, 0), 4) AS cost_per_pageview,
    ROUND(fs.total_spend / NULLIF(ft.checkouts, 0), 2) AS cost_per_checkout_session
FROM fb_spend fs, fb_traffic ft;

--Query 2: Which products got the Facebook traffic

SELECT dp.product_title,
    COALESCE(SUM(CASE WHEN dr.channel = 'Meta Paid Social' THEN r.pageviews END), 0) AS fb_pageviews,
    COALESCE(ss.net_items_sold, 0) AS units_sold,
    COALESCE(ROUND(ss.total_sales, 2), 0) AS revenue
FROM dim_product dp
LEFT JOIN referrals r ON r.landing_page LIKE '%' || dp.product_slug || '%'
LEFT JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer
LEFT JOIN shopify_sales ss ON ss.product_id = dp.product_id
GROUP BY dp.product_id, dp.product_title, ss.net_items_sold, ss.total_sales
HAVING fb_pageviews > 100
ORDER BY fb_pageviews DESC
LIMIT 15;


-----------------------
SELECT dr.channel,
    SUM(r.pageviews) AS pageviews,
    SUM(r.checkout_sessions) AS checkouts,
    ROUND(100.0 * SUM(r.checkout_sessions) / NULLIF(SUM(r.pageviews), 0), 3) AS conversion_rate_pct,
    CASE WHEN dr.channel = 'Meta Paid Social'
         THEN (SELECT ROUND(SUM(spend_usd), 2) FROM meta_campaigns) END AS spend,
    CASE WHEN dr.channel = 'Meta Paid Social'
         THEN ROUND((SELECT SUM(spend_usd) FROM meta_campaigns) / NULLIF(SUM(r.pageviews), 0), 4) END AS cost_per_pageview,
    CASE WHEN dr.channel = 'Meta Paid Social'
         THEN ROUND((SELECT SUM(spend_usd) FROM meta_campaigns) / NULLIF(SUM(r.checkout_sessions), 0), 2) END AS cost_per_checkout_session
FROM referrals r
JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer
GROUP BY dr.channel
ORDER BY pageviews DESC;



SELECT dr.channel,
    SUM(r.pageviews) AS pageviews,
    SUM(r.checkout_sessions) AS checkouts,
    ROUND(100.0 * SUM(r.checkout_sessions) / NULLIF(SUM(r.pageviews), 0), 3) AS conv_pct
FROM referrals r
JOIN dim_referrer dr ON COALESCE(NULLIF(r.referrer, ''), 'direct') = dr.referrer
WHERE dr.channel NOT IN ('Other', 'Noise & Internal')
GROUP BY dr.channel
HAVING SUM(r.pageviews) > 100
ORDER BY conv_pct DESC;

-------------------------------------------------------

SELECT 
    campaign_name,
    spend_usd,
    impressions,
    link_clicks,
    ROUND(ctr_link, 3) AS ctr_pct,
    ROUND(cpc_usd, 2) AS cpc_usd
FROM meta_campaigns
WHERE link_clicks > 0
ORDER BY ctr_link DESC
LIMIT 10;

-- Query 1: Most Efficient (Lowest Cost Per Result)
SELECT 
    campaign_name,
    delivery_status,
    spend_usd,
    results,
    ROUND(cost_per_result, 2) AS cost_per_result_usd
FROM meta_campaigns
WHERE results IS NOT NULL AND results > 0
  AND delivery_status IN ('active', 'inactive')
ORDER BY cost_per_result ASC
LIMIT 10;

-- Query 2: Highest CTR (Most Engaging)

SELECT 
    campaign_name,
    impressions,
    link_clicks,
    ROUND(ctr_link, 3) AS ctr_pct,
    spend_usd
FROM meta_campaigns
WHERE impressions > 1000   -- exclude noise from low-volume campaigns
  AND ctr_link IS NOT NULL
ORDER BY ctr_link DESC
LIMIT 10;

-- Query 3: Highest Volume (Most Results)

SELECT 
    campaign_name,
    spend_usd,
    results,
    result_indicator,
    ROUND(cost_per_result, 2) AS cost_per_result_usd
FROM meta_campaigns
WHERE results IS NOT NULL AND results > 0
ORDER BY results DESC
LIMIT 10;

-- Query 4: The Bottom (Campaigns to Cut)

SELECT 
    campaign_name,
    delivery_status,
    spend_usd,
    impressions,
    link_clicks,
    results,
    ROUND(cost_per_result, 2) AS cost_per_result_usd
FROM meta_campaigns
WHERE spend_usd > 100   -- ignore campaigns that barely ran
  AND (
       (results IS NULL OR results = 0)            -- no conversions
    OR (cost_per_result > 100)                     -- absurdly expensive
    OR (ctr_link < 0.1 AND impressions > 10000)    -- weak CTR at scale
  )
ORDER BY spend_usd DESC;

--
SELECT 
    result_indicator,
    COUNT(*) AS n_campaigns,
    ROUND(SUM(spend_usd), 2) AS total_spend,
    ROUND(AVG(cost_per_result), 2) AS avg_cost_per_result
FROM meta_campaigns
GROUP BY result_indicator;
