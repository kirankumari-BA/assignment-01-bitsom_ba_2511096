import duckdb

con = duckdb.connect()

queries = {
    "Q1 — Total orders per customer": """
        SELECT
            c.customer_id,
            c.name          AS customer_name,
            c.city,
            COUNT(o.order_id) AS total_orders
        FROM read_csv_auto('customers.csv') AS c
        LEFT JOIN read_json_auto('orders.json') AS o
            ON c.customer_id = o.customer_id
        GROUP BY c.customer_id, c.name, c.city
        ORDER BY total_orders DESC, c.name
    """,

    "Q2 — Top 3 customers by total order value": """
        SELECT
            c.customer_id,
            c.name              AS customer_name,
            c.city,
            COUNT(o.order_id)   AS total_orders,
            SUM(o.total_amount) AS total_order_value
        FROM read_csv_auto('customers.csv') AS c
        JOIN read_json_auto('orders.json') AS o
            ON c.customer_id = o.customer_id
        GROUP BY c.customer_id, c.name, c.city
        ORDER BY total_order_value DESC
        LIMIT 3
    """,

    "Q3 — Products purchased by Bangalore customers": """
        SELECT DISTINCT
            p.product_id,
            p.product_name,
            p.category,
            p.unit_price
        FROM read_csv_auto('customers.csv') AS c
        JOIN read_json_auto('orders.json') AS o
            ON c.customer_id = o.customer_id
        JOIN read_parquet('products.parquet') AS p
            ON o.order_id = p.order_id
        WHERE c.city = 'Bangalore'
        ORDER BY p.category, p.product_name
    """,

    "Q4 — Customer name, order date, product name, quantity": """
        SELECT
            c.name                      AS customer_name,
            CAST(o.order_date AS DATE)  AS order_date,
            p.product_name,
            p.quantity
        FROM read_csv_auto('customers.csv') AS c
        JOIN read_json_auto('orders.json') AS o
            ON c.customer_id = o.customer_id
        JOIN read_parquet('products.parquet') AS p
            ON o.order_id = p.order_id
        ORDER BY o.order_date DESC, c.name, p.product_name
    """
}

for title, sql in queries.items():
    print()
    print("=" * 65)
    print(f"  {title}")
    print("=" * 65)
    result = con.execute(sql).df()
    print(result.to_string(index=False))
    print(f"\n  {len(result)} row(s) returned.")

print()
print("=" * 65)
print("  All queries completed successfully.")
print("=" * 65)