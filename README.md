# Retail Sales & Customer Analytics

End-to-end data analytics project on an online retail dataset using **Python, SQL (PostgreSQL) and Power BI**.

## Business Problem
The goal is to answer the questions a retailer would ask of its sales data: which products and countries drive revenue, who the most valuable customers are, and how many customers come back.

## About This Project
The dataset is from 2010-2011, so the findings describe that period and do not reflect today's market. I chose it because it is real transaction data from an actual retailer, with the problems real data has: missing customer IDs, cancelled orders, duplicates and non-product entries. Recent retail datasets of this size are not freely available, so I used this one to show the full workflow I can handle: cleaning with Python, analysis in SQL, and a Power BI dashboard.

## Dataset
[UCI Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail): about 540K transactions from a UK-based retailer, Dec 2010 to Dec 2011. Setup steps are in `data/raw/README.md`.

## Tools
| Tool | Used for |
|---|---|
| Python (pandas) | Data cleaning and feature creation |
| PostgreSQL | Business queries, RFM segmentation, cohort retention |
| Power BI | Interactive dashboard |

## Project Structure
```
retail-sales-customer-analytics/
├── data/
│   └── raw/
│       └── README.md        # dataset download instructions (data not committed)
├── sql/
│   ├── 01_create_tables.sql # table schema
│   └── 02_business_queries.sql  # KPIs, trends, RFM and cohort views
├── .gitignore
├── README.md
└── clean_data.py            # data cleaning script
```

## Workflow
`Online Retail.xlsx` → **Python** (clean) → `online_retail_clean.csv` → **PostgreSQL** (`sales` table, analysis, views) → **Power BI** (dashboard)

## Data Cleaning (`clean_data.py`)
| Step | Rule | Reason |
|---|---|---|
| 1 | Removed exact duplicate rows | Repeated entry errors |
| 2 | Removed rows with missing CustomerID | Customer-level analysis needs an ID |
| 3 | Removed cancelled invoices (InvoiceNo starts with "C") | Returns, not sales |
| 4 | Removed Quantity <= 0 or UnitPrice <= 0 | Adjustments, not sales |
| 5 | Removed non-product codes (POST, DOT, M, BANK CHARGES, etc.) | Fees and postage, not products |
| 6 | Standardized descriptions (trimmed, uppercase) | Consistent grouping |

**Features added:** Revenue, Date, Year, Month, YearMonth, Weekday, Hour

**Note:** Removing rows with a missing CustomerID and cancelled invoices makes total revenue lower than the raw total.

## SQL Analysis (`sql/`)
- KPIs: revenue, orders, customers, average order value
- Monthly revenue with month-over-month growth and running total
- Top products, countries and customers (window functions: `LAG`, `RANK`, `NTILE`)
- Revenue concentration and repeat vs one-time customers
- `vw_customer_rfm`: RFM segmentation view(Query written by AI)
- `vw_cohort_retention`: cohort retention view(Query written by AI)

## Key Insights
- The cleaned data covers **4,334 customers** and about **8.74M** in revenue.
- **Champions are 31% of customers (1,335) but generate 75% of revenue.**
- **At Risk customers (654) hold 11.9% of revenue**, making them the main win-back target.
- *(More insights added after the remaining queries and the dashboard.)*

## Recommendations
- Reward and retain Champions with loyalty offers, since losing a few costs the most.
- Run a win-back campaign for the At Risk segment.

## How to Run
1. Download the dataset from the link above and place `Online Retail.xlsx` in `data/raw/`.
2. Install dependencies: `pip install pandas openpyxl`
3. Run: `python clean_data.py`. This creates `online_retail_clean.csv` in the project folder (git-ignored).
4. In PostgreSQL, create a database `retail_analytics`, run `sql/01_create_tables.sql`, and import the CSV into the `sales` table.
5. Run `sql/02_business_queries.sql`.

## Dashboard Preview
<img width="1330" height="742" alt="image" src="https://github.com/user-attachments/assets/2790cf20-b664-4b7f-b619-7fe55b66d78c" />

