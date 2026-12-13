

Ecommerce-SQL-Data-analyst/
│
├── README.md
│
├── sql/
│   ├── 01_database_schema.sql
│   ├── 02_data_quality_checks.sql
│   ├── 03_duplicate_records.sql
│   ├── 04_customer_analysis.sql
│   ├── 05_product_revenue_analysis.sql
│   ├── 06_payment_analysis.sql
│   └── 07_seller_analysis.sql
│
└── screenshots/
    └── query_results.png



SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'customer'
ORDER BY ordinal_position;

SELECT
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
WHERE tc.table_name = 'customer';


SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'orders'
ORDER BY ordinal_position;

SELECT
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
WHERE tc.table_name = 'orders';

SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'products'
ORDER BY ordinal_position;



SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.constraint_schema = kcu.constraint_schema
JOIN information_schema.constraint_column_usage AS ccu
    ON tc.constraint_name = ccu.constraint_name
   AND tc.constraint_schema = ccu.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
ORDER BY tc.table_name;

SELECT customer_id FROM orders;

SELECT o.customer_id
FROM orders AS o
LEFT JOIN customer AS c
    ON o.customer_id::integer = c.customer_id
WHERE c.customer_id IS NULL;


ALTER TABLE orders
ALTER COLUMN customer_id TYPE INTEGER
USING customer_id::INTEGER;

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customer
FOREIGN KEY (customer_id)
REFERENCES customer(customer_id);

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'order_items'
ORDER BY ordinal_position;

SELECT * FROM ORDER_ITEMS


-- ADD KRNA KE LIYA
ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_order_items_products
FOREIGN KEY (product_id)
REFERENCES products(product_id);

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'payments'
ORDER BY ordinal_position;

ALTER TABLE payments
ADD CONSTRAINT fk_payments_orders
FOREIGN KEY (order_id)
REFERENCES orders(order_id);

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'sellers'
ORDER BY ordinal_position;

SELECT product_id, name, category, price
FROM products
ORDER BY product_id;

ALTER TABLE products
ADD COLUMN sellers_id INTEGER;

SELECT * FROM PRODUCTS

ALTER TABLE products
ADD CONSTRAINT fk_products_sellers
FOREIGN KEY (sellers_id)
REFERENCES sellers(sellers_id);


SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column,
    tc.constraint_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage AS ccu
    ON tc.constraint_name = ccu.constraint_name
   AND tc.table_schema = ccu.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
  AND tc.table_schema = 'public'
ORDER BY tc.table_name;

SELECT *
FROM sellers
ORDER BY sellers_id;

UPDATE products
SET sellers_id = product_id;


SELECT
    p.product_id,
    p.name,
    p.price,
    s.sellers_id,
    s.seller_name,
    s.city
FROM products AS p
JOIN sellers AS s
    ON p.sellers_id = s.sellers_id
ORDER BY p.product_id;

SELECT
    COUNT(*) AS total_products,
    COUNT(sellers_id) AS assigned_products,
    COUNT(*) - COUNT(sellers_id) AS unassigned_products
FROM products;

SELECT
    COUNT(*) AS total_orders,
    COUNT(customer_id) AS orders_with_customer,
    COUNT(*) - COUNT(customer_id) AS missing_customer_id
FROM orders;

SELECT
    COUNT(*) AS total_payments,
    COUNT(order_id) AS payments_with_order,
    COUNT(*) - COUNT(order_id) AS missing_order_id,
    COUNT(amount) AS payments_with_amount,
    COUNT(*) - COUNT(amount) AS missing_amount
FROM payments;



SELECT PAYMENT_METHOD,
 SUM(AMOUNT) AS PAYMENT_AMOUNT
FROM PAYMENTS
GROUP BY PAYMENT_METHOD
ORDER BY PAYMENT_AMOUNT DESC

WITH ALL_DATA AS (
SELECT C.CUSTOMER_ID,C.CUSTOMER_NAME,
COUNT (O.*)AS TOTAL_ORDERS
FROM CUSTOMER C
JOIN ORDERS O
ON C.CUSTOMER_ID = O.CUSTOMER_ID
GROUP BY C.CUSTOMER_ID,C.CUSTOMER_NAME
)
SELECT CUSTOMER_ID,CUSTOMER_NAME, TOTAL_ORDERS
FROM ALL_DATA
ORDER BY TOTAL_ORDERS DESC

WITH ALL_DATA AS (
SELECT P.PRODUCT_ID,P.NAME,
SUM (O.QUANTITY*O.ITEM_PRICE) AS TOTAL_AMOUNT
FROM PRODUCTS P
JOIN ORDER_ITEMS O
ON P.PRODUCT_ID = O.PRODUCT_ID
GROUP BY P.PRODUCT_ID,P.NAME
)
SELECT PRODUCT_ID,NAME,TOTAL_AMOUNT
FROM ALL_DATA
ORDER BY TOTAL_AMOUNT DESC

with TOTAL_DATA As (
SELECT PAYMENT_METHOD, SUM (AMOUNT) AS TOTAL_AMOUNT
FROM PAYMENTS
GROUP BY PAYMENT_METHOD
)
SELECT PAYMENT_METHOD,TOTAL_AMOUNT
FROM TOTAL_DATA
ORDER BY TOTAL_AMOUNT DESC 


WITH TOTAL_DATA AS (
    SELECT
        C.CUSTOMER_ID,
        C.CUSTOMER_NAME,
        SUM(P.AMOUNT) AS TOTAL_AMOUNT
    FROM CUSTOMER C
    JOIN ORDERS O
        ON C.CUSTOMER_ID = O.CUSTOMER_ID
    JOIN PAYMENTS P
        ON O.ORDER_ID = P.ORDER_ID
    GROUP BY
        C.CUSTOMER_ID,
        C.CUSTOMER_NAME
)
SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    TOTAL_AMOUNT
FROM TOTAL_DATA
ORDER BY TOTAL_AMOUNT DESC


WITH TOTAL_DATA AS (
    SELECT
        P.CATEGORY,
        SUM(O.QUANTITY * O.ITEM_PRICE) AS TOTAL_REVENUE
    FROM PRODUCTS P
    JOIN ORDER_ITEMS O
        ON P.PRODUCT_ID = O.PRODUCT_ID
    GROUP BY P.CATEGORY
)
SELECT
    CATEGORY,
    TOTAL_REVENUE
FROM TOTAL_DATA
ORDER BY TOTAL_REVENUE DESC


WITH TOTAL_DATA AS (
    SELECT
        C.CUSTOMER_ID,
        C.CUSTOMER_NAME,
        COUNT(DISTINCT OI.PRODUCT_ID) AS TOTAL_PRODUCTS
    FROM CUSTOMER C
    JOIN ORDERS O
        ON C.CUSTOMER_ID = O.CUSTOMER_ID
    JOIN ORDER_ITEMS OI
        ON O.ORDER_ID = OI.ORDER_ID
    GROUP BY
        C.CUSTOMER_ID,
        C.CUSTOMER_NAME
)
SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    TOTAL_PRODUCTS
FROM TOTAL_DATA
ORDER BY TOTAL_PRODUCTS DESC

WITH TOTAL_DATA AS (
SELECT S.SELLERS_ID,S.SELLER_NAME,
COUNT (P.*) TOTAL_PRODUCTS
FROM SELLERS S
JOIN PRODUCTS P
ON S.SELLERS_ID = P.SELLERS_ID
GROUP BY S.SELLERS_ID,S.SELLER_NAME
)
SELECT SELLERS_ID,SELLER_NAME,TOTAL_PRODUCTS
FROM TOTAL_DATA
ORDER BY TOTAL_PRODUCTS DESC

WITH TOTAL_DATA AS (
SELECT PAYMENT_METHOD,
SUM (AMOUNT) AS PAYMENT_AMOUNT
FROM PAYMENTS
GROUP BY PAYMENT_METHOD
)
SELECT PAYMENT_METHOD, PAYMENT_AMOUNT
FROM TOTAL_DATA
ORDER BY PAYMENT_AMOUNT DESC


WITH TOTAL_DATA AS (
    SELECT
        C.CUSTOMER_ID,
        C.CUSTOMER_NAME,
        SUM(P.AMOUNT) AS TOTAL_AMOUNT
    FROM CUSTOMER C
    JOIN ORDERS O
        ON C.CUSTOMER_ID = O.CUSTOMER_ID
    JOIN PAYMENTS P
        ON O.ORDER_ID = P.ORDER_ID
    GROUP BY
        C.CUSTOMER_ID,
        C.CUSTOMER_NAME
)
SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    TOTAL_AMOUNT
FROM TOTAL_DATA
ORDER BY TOTAL_AMOUNT DESC;

SELECT
    'customer' AS table_name, COUNT(*) AS total_rows FROM customer
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers

-- DUPLICT
WITH TOTAL_DATA AS (
SELECT CUSTOMER_ID,CUSTOMER_NAME,EMAIL,
COUNT (*) AS TOTAL_CUSTOMER_TABLE
FROM CUSTOMER
GROUP BY CUSTOMER_ID,CUSTOMER_NAME,EMAIL
HAVING COUNT(*) > 1
)
SELECT CUSTOMER_ID,CUSTOMER_NAME,EMAIL,CUSTOMER_ID,CUSTOMER_NAME
FROM TOTAL_DATA

WITH ORDERS_DATA AS (
SELECT ORDER_ID,COUNT (*) AS TOTAL_ORDERS
FROM ORDERS
GROUP BY ORDER_ID
HAVING COUNT(*) > 1
)
SELECT ORDER_ID,TOTAL_ORDERS
FROM ORDERS_DATA

WITH PRODUCTS_DATA AS (
SELECT PRODUCT_ID,NAME,COUNT(*) AS TOTAL_PRODUCTS
FROM PRODUCTS
GROUP BY PRODUCT_ID,NAME
HAVING COUNT(*) >1
)
SELECT PRODUCT_ID,NAME,TOTAL_PRODUCTS
FROM PRODUCTS_DATA

WITH SELLERS_DATA AS (
SELECT SELLER_NAME,COUNT(*) AS ALL_SELLERS
FROM SELLERS
GROUP BY SELLER_NAME
HAVING COUNT (*) > 1
)
SELECT SELLER_NAME,ALL_SELLERS
FROM SELLERS_DATA

WITH ORDERS_DATA AS (
SELECT O.ORDER_ID ,P.PRODUCT_ID,
COUNT (O.*,P.*) AS TOTAL_ORDER
FROM ORDERS O
JOIN PRODUCTS P
ON O.ORDER_ID = P.PRODUCT_ID
GROUP BY O.OEDERS_ID ,P.PRODUCT_ID
HAVING COUNT (O.*,P.*) > 1
)
SELECT ORDER_ID ,PRODUCT_ID,TOTAL_ORDER
FROM ORDERS_DATA


WITH ORDERS_DATA AS (
    SELECT
        ORDER_ID,
        PRODUCT_ID,
        COUNT(*) AS TOTAL_ORDERS
    FROM ORDER_ITEMS
    GROUP BY ORDER_ID, PRODUCT_ID
    HAVING COUNT(*) > 1
)

SELECT
    ORDER_ID,
    PRODUCT_ID,
    TOTAL_ORDERS
FROM ORDERS_DATA
ORDER BY TOTAL_ORDERS DESC


SELECT
    COUNT(*) AS total_payments,
    COUNT(amount) AS valid_amounts,
    COUNT(*) - COUNT(amount) AS null_amounts,
    SUM(amount) AS total_revenue
FROM payments

SELECT
    payment_id,
    amount,
    CASE
        WHEN amount >= 5000 THEN 'High Payment'
        WHEN amount >= 1000 THEN 'Medium Payment'
        ELSE 'Low Payment'
    END AS payment_category
FROM payments