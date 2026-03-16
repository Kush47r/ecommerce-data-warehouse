import random
import psycopg2
from faker import Faker
from datetime import date, timedelta

fake = Faker()
random.seed(42)
Faker.seed(42)

# --- DB CONNECTION --- change password if different
conn = psycopg2.connect(
    host="localhost",
    database="ecommerce_dw",
    user="postgres",
    password="ResidentEvilx16x"
)
cur = conn.cursor()

print("Connected to DB...")

# --- DIMENSION: Customers (1000 customers)
print("Inserting customers...")
genders = ['Male', 'Female']
for _ in range(1000):
    cur.execute("""
        INSERT INTO dim_customer (customer_name, email, gender, age, city, state, country)
        VALUES (%s, %s, %s, %s, %s, %s, %s)
    """, (
        fake.name(),
        fake.email(),
        random.choice(genders),
        random.randint(18, 65),
        fake.city(),
        fake.state(),
        'USA'
    ))

# --- DIMENSION: Products (200 products)
print("Inserting products...")
categories = {
    'Electronics': ['Laptops', 'Phones', 'Tablets', 'Accessories'],
    'Clothing': ['Men', 'Women', 'Kids', 'Sports'],
    'Home & Kitchen': ['Furniture', 'Appliances', 'Decor', 'Storage'],
    'Books': ['Fiction', 'Non-Fiction', 'Education', 'Comics'],
    'Sports': ['Fitness', 'Outdoor', 'Team Sports', 'Water Sports']
}
brands = ['Nike', 'Apple', 'Samsung', 'Sony', 'IKEA', 'Adidas', 'Amazon', 'Generic']

for _ in range(200):
    cat = random.choice(list(categories.keys()))
    sub = random.choice(categories[cat])
    cur.execute("""
        INSERT INTO dim_product (product_name, category, sub_category, brand, unit_price)
        VALUES (%s, %s, %s, %s, %s)
    """, (
        fake.catch_phrase(),
        cat,
        sub,
        random.choice(brands),
        round(random.uniform(5.0, 1500.0), 2)
    ))

# --- DIMENSION: Location (100 locations)
print("Inserting locations...")
regions = ['North', 'South', 'East', 'West', 'Central']
for _ in range(100):
    cur.execute("""
        INSERT INTO dim_location (city, state, country, region)
        VALUES (%s, %s, %s, %s)
    """, (
        fake.city(),
        fake.state(),
        'USA',
        random.choice(regions)
    ))

# --- DIMENSION: Time (generate dates 2021-2024)
print("Inserting time dimension...")
start_date = date(2021, 1, 1)
end_date = date(2024, 12, 31)
delta = end_date - start_date
dates_inserted = {}

for i in range(delta.days + 1):
    d = start_date + timedelta(days=i)
    cur.execute("""
        INSERT INTO dim_time (order_date, day, month, quarter, year, weekday)
        VALUES (%s, %s, %s, %s, %s, %s)
        RETURNING time_id
    """, (
        d,
        d.day,
        d.month,
        (d.month - 1) // 3 + 1,
        d.year,
        d.strftime('%A')
    ))
    time_id = cur.fetchone()[0]
    dates_inserted[d] = time_id

conn.commit()
print("Dimensions done. Inserting 50,000 orders...")

# --- FACT: Orders (50,000 rows)
for i in range(50000):
    order_date = start_date + timedelta(days=random.randint(0, delta.days))
    time_id = dates_inserted[order_date]
    quantity = random.randint(1, 10)
    unit_price = round(random.uniform(5.0, 1500.0), 2)
    discount = round(random.choice([0.0, 0.05, 0.10, 0.15, 0.20]), 2)
    total_amount = round(quantity * unit_price * (1 - discount), 2)
    profit = round(total_amount * random.uniform(0.05, 0.40), 2)

    cur.execute("""
        INSERT INTO fact_orders (customer_id, product_id, time_id, location_id,
                                 quantity, unit_price, discount, total_amount, profit)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
    """, (
        random.randint(1, 1000),
        random.randint(1, 200),
        time_id,
        random.randint(1, 100),
        quantity,
        unit_price,
        discount,
        total_amount,
        profit
    ))

    if i % 5000 == 0:
        print(f"  {i}/50000 orders inserted...")
        conn.commit()

conn.commit()
cur.close()
conn.close()
print("Done! 50,000 orders inserted successfully.")