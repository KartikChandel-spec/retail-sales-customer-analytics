import pandas as pd

df = pd.read_excel("data/raw/Online Retail.xlsx")
df["InvoiceNo"] = df["InvoiceNo"].astype(str)
df["StockCode"] = df["StockCode"].astype(str)
df["InvoiceDate"] = pd.to_datetime(df["InvoiceDate"])

df = df.drop_duplicates() #Remove duplicate
df = df.dropna(subset=["CustomerID", "InvoiceDate", "StockCode", "Quantity", "UnitPrice"]) #Removing rows contain missing value
df = df[~df["InvoiceNo"].str.startswith("C")] #Removing cancelled orders / #Remove the order that is cancelled
df = df[(df["Quantity"] > 0) & (df["UnitPrice"] > 0)] #Filter out the product

non_product = ["POST", "D", "DOT", "M", "m", "BANK CHARGES", "CRUK", "S", "AMAZONFEE", "B", "PADS", "C2"]
df = df[~df["StockCode"].isin(non_product)]

df["Description"] = df["Description"].str.strip().str.upper()
df["CustomerID"] = df["CustomerID"].astype("Int64")

df["Revenue"] = df["Quantity"] * df["UnitPrice"]
df["Date"] = df["InvoiceDate"].dt.date
df["Year"] = df["InvoiceDate"].dt.year
df["Month"] = df["InvoiceDate"].dt.month
df["YearMonth"] = df["InvoiceDate"].dt.to_period("M").astype(str)
df["Weekday"] = df["InvoiceDate"].dt.day_name()
df["Hour"] = df["InvoiceDate"].dt.hour
df = df.drop(columns=["InvoiceDate"])

df.to_csv("online_retail_clean.csv", index=False)