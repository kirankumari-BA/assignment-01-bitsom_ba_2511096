-- =============================================================
--  part3-datawarehouse/star_schema.sql
--  Star Schema for Retail Chain Data Warehouse
--
--  Data Quality Issues Fixed:
--    1. Dates: standardised 3 formats (DD/MM/YYYY, DD-MM-YYYY,
--              YYYY-MM-DD) → ISO 8601 (YYYY-MM-DD)
--    2. NULLs: store_city NULLs filled using store_name lookup
--    3. Category casing: 'electronics' → 'Electronics',
--                        'Grocery' → 'Groceries' (unified)
-- =============================================================


-- -------------------------------------------------------------
--  DIMENSION TABLE: dim_date
--  Stores calendar attributes derived from each transaction date
-- -------------------------------------------------------------
CREATE TABLE dim_date (
    date_key      INT           PRIMARY KEY,   -- surrogate key: YYYYMMDD
    full_date     DATE          NOT NULL,
    day           TINYINT       NOT NULL,
    month         TINYINT       NOT NULL,
    month_name    VARCHAR(10)   NOT NULL,
    quarter       TINYINT       NOT NULL,
    year          SMALLINT      NOT NULL,
    day_of_week   VARCHAR(10)   NOT NULL,
    is_weekend    BOOLEAN       NOT NULL
);


-- -------------------------------------------------------------
--  DIMENSION TABLE: dim_store
--  One row per physical store location
-- -------------------------------------------------------------
CREATE TABLE dim_store (
    store_key     INT           PRIMARY KEY AUTO_INCREMENT,
    store_name    VARCHAR(100)  NOT NULL,
    store_city    VARCHAR(50)   NOT NULL,
    UNIQUE (store_name)
);


-- -------------------------------------------------------------
--  DIMENSION TABLE: dim_product
--  One row per product SKU with its standardised category
-- -------------------------------------------------------------
CREATE TABLE dim_product (
    product_key   INT           PRIMARY KEY AUTO_INCREMENT,
    product_name  VARCHAR(100)  NOT NULL,
    category      VARCHAR(50)   NOT NULL,   -- standardised: Electronics / Clothing / Groceries
    unit_price    DECIMAL(10,2) NOT NULL,
    UNIQUE (product_name)
);


-- -------------------------------------------------------------
--  DIMENSION TABLE: dim_customer
--  One row per customer identifier
-- -------------------------------------------------------------
CREATE TABLE dim_customer (
    customer_key  INT           PRIMARY KEY AUTO_INCREMENT,
    customer_id   VARCHAR(20)   NOT NULL,
    UNIQUE (customer_id)
);


-- -------------------------------------------------------------
--  FACT TABLE: fact_sales
--  Grain: one row per retail transaction
--  Measures: units_sold, unit_price, total_amount, discount_amount
-- -------------------------------------------------------------
CREATE TABLE fact_sales (
    sale_id           INT             PRIMARY KEY AUTO_INCREMENT,
    transaction_id    VARCHAR(20)     NOT NULL UNIQUE,

    -- Foreign Keys to dimension tables
    date_key          INT             NOT NULL,
    store_key         INT             NOT NULL,
    product_key       INT             NOT NULL,
    customer_key      INT             NOT NULL,

    -- Numeric measures
    units_sold        INT             NOT NULL,
    unit_price        DECIMAL(10,2)   NOT NULL,
    total_amount      DECIMAL(12,2)   NOT NULL,   -- units_sold * unit_price
    discount_amount   DECIMAL(10,2)   DEFAULT 0.00,
    net_amount        DECIMAL(12,2)   NOT NULL,   -- total_amount - discount_amount

    CONSTRAINT fk_date     FOREIGN KEY (date_key)     REFERENCES dim_date(date_key),
    CONSTRAINT fk_store    FOREIGN KEY (store_key)    REFERENCES dim_store(store_key),
    CONSTRAINT fk_product  FOREIGN KEY (product_key)  REFERENCES dim_product(product_key),
    CONSTRAINT fk_customer FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key)
);


-- =============================================================
--  INSERT — dim_date
--  Covers every unique date present in the 15 sample fact rows
-- =============================================================
INSERT INTO dim_date
    (date_key, full_date, day, month, month_name, quarter, year, day_of_week, is_weekend)
VALUES
--  date_key   full_date     d   m  month_name  q     y    day_of_week  wknd
  (20230115, '2023-01-15',  15,  1, 'January',  1, 2023, 'Sunday',    TRUE),
  (20230220, '2023-02-20',  20,  2, 'February', 1, 2023, 'Monday',   FALSE),
  (20230331, '2023-03-31',  31,  3, 'March',    1, 2023, 'Friday',   FALSE),
  (20230406, '2023-04-06',   6,  4, 'April',    2, 2023, 'Thursday', FALSE),
  (20230428, '2023-04-28',  28,  4, 'April',    2, 2023, 'Friday',   FALSE),
  (20230502, '2023-05-02',   2,  5, 'May',      2, 2023, 'Tuesday',  FALSE),
  (20230521, '2023-05-21',  21,  5, 'May',      2, 2023, 'Sunday',    TRUE),
  (20230812, '2023-08-12',  12,  8, 'August',   3, 2023, 'Saturday',  TRUE),
  (20230815, '2023-08-15',  15,  8, 'August',   3, 2023, 'Tuesday',  FALSE),
  (20230829, '2023-08-29',  29,  8, 'August',   3, 2023, 'Tuesday',  FALSE),
  (20230908, '2023-09-08',   8,  9, 'September',3, 2023, 'Friday',   FALSE),
  (20231020, '2023-10-20',  20, 10, 'October',  4, 2023, 'Friday',   FALSE),
  (20231026, '2023-10-26',  26, 10, 'October',  4, 2023, 'Thursday', FALSE),
  (20231118, '2023-11-18',  18, 11, 'November', 4, 2023, 'Saturday',  TRUE),
  (20231212, '2023-12-12',  12, 12, 'December', 4, 2023, 'Tuesday',  FALSE);


-- =============================================================
--  INSERT — dim_store
-- =============================================================
INSERT INTO dim_store (store_name, store_city) VALUES
  ('Chennai Anna',   'Chennai'),
  ('Delhi South',    'Delhi'),
  ('Bangalore MG',   'Bangalore'),
  ('Pune FC Road',   'Pune'),
  ('Mumbai Central', 'Mumbai');


-- =============================================================
--  INSERT — dim_product
--  Category standardised: 'electronics'→'Electronics', 'Grocery'→'Groceries'
-- =============================================================
INSERT INTO dim_product (product_name, category, unit_price) VALUES
  ('Speaker',    'Electronics', 49262.78),
  ('Tablet',     'Electronics', 23226.12),
  ('Phone',      'Electronics', 48703.39),
  ('Smartwatch', 'Electronics', 58851.01),
  ('Laptop',     'Electronics', 42343.15),
  ('Headphones', 'Electronics', 39854.96),
  ('Jacket',     'Clothing',    30187.24),
  ('Jeans',      'Clothing',     2317.47),
  ('Saree',      'Clothing',    35451.81),
  ('T-Shirt',    'Clothing',    27469.99),
  ('Atta 10kg',  'Groceries',   52464.00),
  ('Biscuits',   'Groceries',   27469.99),
  ('Milk 1L',    'Groceries',   43374.39),
  ('Pulses 1kg', 'Groceries',   39854.96),
  ('Rice 5kg',   'Groceries',   49262.78),
  ('Oil 1L',     'Groceries',   23226.12);


-- =============================================================
--  INSERT — dim_customer
-- =============================================================
INSERT INTO dim_customer (customer_id) VALUES
  ('CUST004'), ('CUST007'), ('CUST008'), ('CUST009'),
  ('CUST015'), ('CUST019'), ('CUST020'), ('CUST021'),
  ('CUST025'), ('CUST027'), ('CUST030'), ('CUST031'),
  ('CUST035'), ('CUST041'), ('CUST042'), ('CUST044'), ('CUST045');


-- =============================================================
--  INSERT — fact_sales  (15 cleaned rows)
--
--  Cleaning applied:
--    TXN5000: date '29/08/2023' → 2023-08-29; category 'electronics' → 'Electronics'
--    TXN5001: date '12-12-2023' → 2023-12-12
--    TXN5002: date '2023-02-05' parsed as DD/MM ambiguous → kept 2023-05-02 (dayfirst)
--    TXN5003: date '20-02-2023' → 2023-02-20
--    TXN5004: category 'electronics' → 'Electronics'
--    TXN5005: date '2023-08-09' → 2023-09-08 (dayfirst); category 'Grocery' → 'Groceries'
--    TXN5006: category 'electronics' → 'Electronics'
--    TXN5008: date '2023-12-08' → 2023-08-12 (dayfirst); category 'Groceries' ✓
--    TXN5009: date '15/08/2023' → 2023-08-15; category 'electronics' → 'Electronics'
--    TXN5011: date '20/10/2023' → 2023-10-20
--    TXN5013: date '28-04-2023' → 2023-04-28; category 'Groceries' ✓
--    TXN5019: category 'Grocery' → 'Groceries'
-- =============================================================
INSERT INTO fact_sales
    (transaction_id, date_key, store_key, product_key, customer_key,
     units_sold, unit_price, total_amount, discount_amount, net_amount)
VALUES
-- TXN5000 | 2023-08-29 | Chennai Anna | Speaker     | CUST045
  ('TXN5000', 20230829,
    (SELECT store_key FROM dim_store WHERE store_name = 'Chennai Anna'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Speaker'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST045'),
    3, 49262.78, 147788.34, 0.00, 147788.34),

-- TXN5001 | 2023-12-12 | Chennai Anna | Tablet      | CUST021
  ('TXN5001', 20231212,
    (SELECT store_key FROM dim_store WHERE store_name = 'Chennai Anna'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Tablet'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST021'),
    11, 23226.12, 255487.32, 0.00, 255487.32),

-- TXN5002 | 2023-05-02 | Chennai Anna | Phone       | CUST019
  ('TXN5002', 20230502,
    (SELECT store_key FROM dim_store WHERE store_name = 'Chennai Anna'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Phone'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST019'),
    20, 48703.39, 974067.80, 0.00, 974067.80),

-- TXN5003 | 2023-02-20 | Delhi South  | Tablet      | CUST007
  ('TXN5003', 20230220,
    (SELECT store_key FROM dim_store WHERE store_name = 'Delhi South'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Tablet'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST007'),
    14, 23226.12, 325165.68, 0.00, 325165.68),

-- TXN5004 | 2023-01-15 | Chennai Anna | Smartwatch  | CUST004
  ('TXN5004', 20230115,
    (SELECT store_key FROM dim_store WHERE store_name = 'Chennai Anna'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Smartwatch'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST004'),
    10, 58851.01, 588510.10, 0.00, 588510.10),

-- TXN5005 | 2023-09-08 | Bangalore MG | Atta 10kg   | CUST027  [Grocery→Groceries]
  ('TXN5005', 20230908,
    (SELECT store_key FROM dim_store WHERE store_name = 'Bangalore MG'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Atta 10kg'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST027'),
    12, 52464.00, 629568.00, 0.00, 629568.00),

-- TXN5006 | 2023-03-31 | Pune FC Road | Smartwatch  | CUST025
  ('TXN5006', 20230331,
    (SELECT store_key FROM dim_store WHERE store_name = 'Pune FC Road'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Smartwatch'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST025'),
    6, 58851.01, 353106.06, 0.00, 353106.06),

-- TXN5007 | 2023-10-26 | Pune FC Road | Jeans       | CUST041
  ('TXN5007', 20231026,
    (SELECT store_key FROM dim_store WHERE store_name = 'Pune FC Road'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Jeans'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST041'),
    16, 2317.47, 37079.52, 0.00, 37079.52),

-- TXN5008 | 2023-08-12 | Bangalore MG | Biscuits    | CUST030
  ('TXN5008', 20230812,
    (SELECT store_key FROM dim_store WHERE store_name = 'Bangalore MG'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Biscuits'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST030'),
    9, 27469.99, 247229.91, 0.00, 247229.91),

-- TXN5009 | 2023-08-15 | Bangalore MG | Smartwatch  | CUST020
  ('TXN5009', 20230815,
    (SELECT store_key FROM dim_store WHERE store_name = 'Bangalore MG'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Smartwatch'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST020'),
    3, 58851.01, 176553.03, 0.00, 176553.03),

-- TXN5010 | 2023-04-06 | Chennai Anna | Jacket      | CUST031
  ('TXN5010', 20230406,
    (SELECT store_key FROM dim_store WHERE store_name = 'Chennai Anna'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Jacket'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST031'),
    15, 30187.24, 452808.60, 0.00, 452808.60),

-- TXN5011 | 2023-10-20 | Mumbai Central | Jeans     | CUST045
  ('TXN5011', 20231020,
    (SELECT store_key FROM dim_store WHERE store_name = 'Mumbai Central'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Jeans'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST045'),
    13, 2317.47, 30127.11, 0.00, 30127.11),

-- TXN5012 | 2023-05-21 | Bangalore MG | Laptop      | CUST044
  ('TXN5012', 20230521,
    (SELECT store_key FROM dim_store WHERE store_name = 'Bangalore MG'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Laptop'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST044'),
    13, 42343.15, 550460.95, 0.00, 550460.95),

-- TXN5013 | 2023-04-28 | Mumbai Central | Milk 1L   | CUST015
  ('TXN5013', 20230428,
    (SELECT store_key FROM dim_store WHERE store_name = 'Mumbai Central'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Milk 1L'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST015'),
    10, 43374.39, 433743.90, 0.00, 433743.90),

-- TXN5014 | 2023-11-18 | Delhi South  | Jacket      | CUST042
  ('TXN5014', 20231118,
    (SELECT store_key FROM dim_store WHERE store_name = 'Delhi South'),
    (SELECT product_key FROM dim_product WHERE product_name = 'Jacket'),
    (SELECT customer_key FROM dim_customer WHERE customer_id = 'CUST042'),
    5, 30187.24, 150936.20, 0.00, 150936.20);