CREATE TABLE sales (
    invoice_no   VARCHAR(20),
    stock_code   VARCHAR(20),
    description  TEXT,
    quantity     INT,
    unit_price   NUMERIC(10,2),
    customer_id  INT,
    country      VARCHAR(50),
    revenue      NUMERIC(12,2),
    order_date   DATE,
    year         INT,
    month        INT,
    year_month   VARCHAR(7),
    weekday      VARCHAR(10),
    hour         INT
);

SELECT COUNT(*) FROM sales;
SELECT ROUND(SUM(revenue),2) FROM sales;
SELECT * FROM sales LIMIT 5;