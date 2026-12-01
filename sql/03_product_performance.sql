-- Breaking Games | SQL & Database Architecture Externship
-- Revenue rankings and inventory planning tiers
-- Original saved tab: project 2
-- SQLite dialect. Review before execution; some statements modify tables.

SELECT COUNT(*) FROM fact_product_performance;

--  Print heavy. Your flagships: the top sellers you reorder confidently.

SELECT product_title, total_sales, units_sold, aov, total_pageviews
FROM fact_product_performance
WHERE total_sales > 0
ORDER BY total_sales DESC
LIMIT 10;

-- Print light. The next tier: ranks 11–15 by revenue, proven sellers that didn't make the flagship list.

SELECT product_title, total_sales, units_sold, aov, total_pageviews
FROM fact_product_performance
WHERE total_sales > 0
ORDER BY total_sales DESC
LIMIT 5 OFFSET 10;

-- Don't print. Your clear cuts: the weakest revenue lines of the whole period.

SELECT product_title, total_sales, units_sold, total_pageviews
FROM fact_product_performance
ORDER BY total_sales ASC
LIMIT 10;
