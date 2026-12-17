-- Q1. Headline KPIs: how big is the business?
SELECT SUM(revenue) AS total_revenue,
	COUNT(DISTINCT invoice_no) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(revenue)/COUNT(DISTINCT invoice_no) AS avg_order_value
FROM sales;

-- Q2. Monthly revenue and month-over-month growth: is the business growing, and when does it peak?
WITH monthly_sales AS (
	SELECT year_month, SUM(revenue) AS total_revenue FROM sales
	GROUP BY year_month    
)
SELECT year_month, total_revenue AS revenue,
	LAG(total_revenue) OVER (ORDER BY year_month) AS prev_month_revenue,
    100.0*(total_revenue-LAG(total_revenue) OVER (ORDER BY year_month))/NULLIF(LAG(total_revenue) OVER (ORDER BY year_month), 0) AS mom_growth_pct
FROM monthly_sales
ORDER BY year_month;

-- Q3. Running total of revenue
SELECT year_month, SUM(SUM(revenue)) OVER (ORDER BY year_month) AS cumulative_revenue
FROM sales GROUP BY year_month ORDER BY year_month;

-- Q4. Top 10 products by revenue: what sells?
SELECT description, SUM(quantity) AS units_sold, SUM(revenue) AS revenue FROM sales 
GROUP BY description 
ORDER BY revenue 
DESC LIMIT 10;

-- Q5. Top 10 countries by revenue, with share of total
SELECT country, SUM(revenue) AS revenue,
	SUM(revenue)*100.0/SUM(SUM(revenue)) OVER () AS revenue_share_pct
FROM sales 
GROUP BY country 
ORDER BY revenue 
DESC LIMIT 10;

-- Q6. Top 10 customers by spend (ranking)
SELECT customer_id, SUM(revenue) AS total_spent,
	COUNT(DISTINCT invoice_no) AS orders,
	RANK() OVER (ORDER BY SUM(revenue) DESC) AS spend_rank
FROM sales 
GROUP BY customer_id 
ORDER BY spend_rank 
LIMIT 10;

-- Q7. Revenue concentration: what share of revenue comes from the top 20% of customers?
WITH cust AS (
	SELECT customer_id, SUM(revenue) AS spent,
		NTILE(5) OVER (ORDER BY SUM(revenue) DESC) AS quintile
    FROM sales 
	GROUP BY customer_id
)
SELECT SUM(spent) FILTER (WHERE quintile=1)*100.0/SUM(spent) AS top20_revenue_share_pct
FROM cust;

-- Q8. Repeat vs one-time customers
WITH orders AS (
	SELECT customer_id, COUNT(DISTINCT invoice_no) AS n_orders
    FROM sales GROUP BY customer_id
)
SELECT CASE WHEN n_orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
	COUNT(*) AS customers,
    COUNT(*)*100.0/SUM(COUNT(*)) OVER () AS pct
FROM orders GROUP BY 1;

-- Q9. When do customers buy? (weekday and hour)
SELECT weekday, COUNT(DISTINCT invoice_no) AS orders, SUM(revenue) AS revenue
FROM sales 
GROUP BY weekday 
ORDER BY revenue DESC;

SELECT hour, COUNT(DISTINCT invoice_no) AS orders, SUM(revenue) AS revenue
FROM sales 
GROUP BY hour 
ORDER BY hour;

-- Q10. Cohort retention: of customers who first bought in month X, how many return in later months?
WITH first_purchase AS (
    SELECT customer_id, MIN(year * 12 + month) AS cohort_idx
    FROM sales GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT s.customer_id, f.cohort_idx,
           (s.year * 12 + s.month) - f.cohort_idx AS months_since
    FROM sales s JOIN first_purchase f USING (customer_id)
),
cohort_sizes AS (
    SELECT cohort_idx, COUNT(*) AS cohort_size FROM first_purchase GROUP BY cohort_idx
)
SELECT TO_CHAR(make_date((a.cohort_idx - 1) / 12, ((a.cohort_idx - 1) % 12) + 1, 1), 'YYYY-MM') AS cohort_month,
       a.months_since,
       COUNT(*) AS active_customers,
       COUNT(*) * 100.0 / c.cohort_size AS retention_pct
FROM activity a JOIN cohort_sizes c USING (cohort_idx)
GROUP BY a.cohort_idx, a.months_since, c.cohort_size
ORDER BY a.cohort_idx, a.months_since;

-- Q11. RFM segmentation (view for Power BI)
CREATE OR REPLACE VIEW vw_customer_rfm AS
WITH base AS (
    SELECT customer_id,
           (SELECT MAX(order_date) FROM sales) + 1 - MAX(order_date) AS recency_days,
           COUNT(DISTINCT invoice_no) AS frequency,
           SUM(revenue) AS monetary
    FROM sales GROUP BY customer_id
)
SELECT *,
       CASE WHEN NTILE(4) OVER (ORDER BY recency_days DESC) >= 3
             AND NTILE(4) OVER (ORDER BY frequency) >= 3
             AND NTILE(4) OVER (ORDER BY monetary) >= 3  THEN 'Champions'
            WHEN NTILE(4) OVER (ORDER BY recency_days DESC) >= 3
             AND NTILE(4) OVER (ORDER BY frequency) >= 2  THEN 'Loyal / Potential'
            WHEN NTILE(4) OVER (ORDER BY recency_days DESC) <= 2
             AND NTILE(4) OVER (ORDER BY frequency) >= 3  THEN 'At Risk'
            WHEN NTILE(4) OVER (ORDER BY recency_days DESC) = 1
                                                          THEN 'Lost'
            ELSE 'Needs Attention' END AS segment
FROM base;

SELECT segment, COUNT(*) AS customers, SUM(monetary) AS revenue,
       SUM(monetary) * 100.0 / SUM(SUM(monetary)) OVER () AS revenue_share_pct
FROM vw_customer_rfm GROUP BY segment ORDER BY revenue DESC;