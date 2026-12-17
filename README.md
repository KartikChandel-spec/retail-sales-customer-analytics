# Retail Sales & Customer Analytics

End-to-end data analytics project on an online retail dataset using **Python, SQL and Power BI**.

## Business Problem
An online retailer wants to know what drives its revenue: which products and countries sell best, who its most valuable customers are, and how many customers come back.

## Dataset
[UCI Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail): about 540K transactions from a UK-based retailer, Dec 2010 to Dec 2011. See `data/raw/README.md` for setup.

## Tools
| Tool | Used for |
|---|---|
| Python (pandas) | Data cleaning and feature creation |
| SQL | Business queries, customer analysis |
| Power BI | Interactive dashboard |

## Project Structure
retail-sales-customer-analytics/
├── data/
│   └── raw/
│       └── README.md    # dataset download instructions (data not committed)
├── .gitignore
├── README.md
└── clean_data.py        # data cleaning script
```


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

## How to Run
1. Download the dataset from the link above and place `Online Retail.xlsx` in `data/raw/`.
2. Install dependencies: `pip install pandas openpyxl`
3. Run: `python clean_data.py`
4. The cleaned file `online_retail_clean.csv` is created in the project folder (it is git-ignored).

## Key Insights
*(added after the SQL and Power BI analysis)*

## Dashboard Preview
*(screenshot added after the Power BI step)*
