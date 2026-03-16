-- E-Commerce Data Warehouse Schema
-- Star Schema: 1 Fact Table + 4 Dimension Tables

CREATE TABLE dim_customer (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    email VARCHAR(150),
    gender VARCHAR(10),
    age INT,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(50)
);

CREATE TABLE dim_product (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(150),
    category VARCHAR(100),
    sub_category VARCHAR(100),
    brand VARCHAR(100),
    unit_price DECIMAL(10,2)
);

CREATE TABLE dim_time (
    time_id SERIAL PRIMARY KEY,
    order_date DATE,
    day INT,
    month INT,
    quarter INT,
    year INT,
    weekday VARCHAR(20)
);

CREATE TABLE dim_location (
    location_id SERIAL PRIMARY KEY,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(50),
    region VARCHAR(50)
);

CREATE TABLE fact_orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES dim_customer(customer_id),
    product_id INT REFERENCES dim_product(product_id),
    time_id INT REFERENCES dim_time(time_id),
    location_id INT REFERENCES dim_location(location_id),
    quantity INT,
    unit_price DECIMAL(10,2),
    discount DECIMAL(4,2),
    total_amount DECIMAL(10,2),
    profit DECIMAL(10,2)
);