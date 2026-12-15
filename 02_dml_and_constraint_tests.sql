-- ============================================================================
-- Online Bookstore & Order Management System
-- Prepared by: Aryaman Bhattacharya
-- Course: Introduction to Databases (First-Semester DSP)
-- File: 02_dml_and_constraint_tests.sql (DML Operations & Validation Tests)
-- ============================================================================

USE online_bookstore;

-- ----------------------------------------------------------------------------
-- 1. LIVE DML OPERATIONS (INSERT, UPDATE, DELETE)
-- ----------------------------------------------------------------------------

-- 1. INSERT: Add temporary promotional customer
INSERT INTO customers (full_name, email, phone, city)
VALUES ('Kabir Das', 'kabir.das@example.com', '9820999000', 'Chennai');

-- 2. UPDATE: Move Order #6 from 'Pending' to 'Paid' & update Effective Java catalog price to $47.50
UPDATE orders
SET status = 'Paid'
WHERE order_id = 6;

UPDATE books
SET price = 47.50
WHERE book_id = 1;

-- Verify historical unit_price ($45.00) in past orders remains unchanged
SELECT order_item_id, order_id, book_id, quantity, unit_price
FROM order_items
WHERE book_id = 1;

-- 3. DELETE: Remove temporary customer record
DELETE FROM customers
WHERE email = 'kabir.das@example.com';

-- ----------------------------------------------------------------------------
-- 2. CONSTRAINT VALIDATION: INVALID OPERATION TESTS
-- (Note: Run these statements individually to observe MySQL error rejections)
-- ----------------------------------------------------------------------------

-- Test 1: CHECK Constraint Violation (Negative Stock)
-- Expected Output: ERROR 3819 (HY000): Check constraint 'books_chk_2' is violated.
INSERT INTO books (
    isbn, title, genre, price, stock_quantity, author_id
) VALUES (
    '9781111111111',
    'Invalid Negative Stock Book',
    'Test',
    20.00,
    -5,
    1
);

-- Test 2: UNIQUE Constraint Violation (Duplicate Email)
-- Expected Output: ERROR 1062 (23000): Duplicate entry 'aarav.shah@example.com' for key 'customers.email'.
INSERT INTO customers (
    full_name, email, phone, city
) VALUES (
    'Duplicate Aarav',
    'aarav.shah@example.com',
    '9820000000',
    'Mumbai'
);
