# E-Commerce Data Warehouse

A production-style data warehouse built with PostgreSQL using a star schema design.
Includes 50,000+ sales transactions with complex SQL analytics for business insights.

## Architecture
```
fact_orders (50,000 rows)
    ├── dim_customer (1,000 customers)
    ├── dim_product (200 products)
    ├── dim_time (1,461 dates: 2021–2024)
    └── dim_location (100 locations)
```

## Tech Stack
- PostgreSQL 18
- Python (Faker, psycopg2, pandas)
- SQL (DDL, DML, Window Functions, CTEs)

## Project Structure
```
ecommerce_datawarehouse/
├── generate_data.py     # Synthetic data generator (50,000+ rows)
├── queries.sql          # 8 business KPI queries
└── README.md
```

## KPI Queries Included
1. Total Revenue and Profit by Year
2. Top Selling Product Categories
3. Revenue by Region
4. Monthly Revenue Trend (2023)
5. Customer Segmentation by Lifetime Value
6. Discount Impact on Profit Margin
7. Top 5 Revenue Generating States
8. Quarter-over-Quarter Revenue Growth

## Key Results
- Total Revenue (2021–2024): ~$185M
- Best performing region: East ($41.2M)
- Top category: Books ($48.3M)
- VIP customers (LTV > $50K): identified via segmentation query

## Setup Instructions
1. Install PostgreSQL and Python
2. Create database: `CREATE DATABASE ecommerce_dw;`
3. Run schema: copy DDL from queries.sql and execute in psql
4. Install dependencies: `pip install faker psycopg2-binary pandas`
5. Generate data: `python generate_data.py`
6. Run queries: open queries.sql in psql