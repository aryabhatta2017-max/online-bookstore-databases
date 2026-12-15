-- ============================================================================
-- Online Bookstore & Order Management System
-- Prepared by: Aryaman Bhattacharya
-- Course: Introduction to Databases (First-Semester DSP)
-- File: 01_schema_and_data.sql (Database Creation, DDL Schema & Sample Data)
-- ============================================================================

DROP DATABASE IF EXISTS online_bookstore;
CREATE DATABASE online_bookstore;
USE online_bookstore;

-- ----------------------------------------------------------------------------
-- 1. MASTER TABLES (3NF)
-- ----------------------------------------------------------------------------

CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    country VARCHAR(60) NOT NULL,
    birth_year INT CHECK (birth_year BETWEEN 1800 AND 2010)
);

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn CHAR(13) NOT NULL UNIQUE,
    title VARCHAR(150) NOT NULL,
    genre VARCHAR(50) NOT NULL,
    price DECIMAL(8, 2) NOT NULL CHECK (price > 0),
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    author_id INT NOT NULL,
    CONSTRAINT fk_books_author FOREIGN KEY (author_id)
        REFERENCES authors(author_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL,
    city VARCHAR(60) NOT NULL,
    created_at DATE NOT NULL DEFAULT (CURRENT_DATE)
);

-- ----------------------------------------------------------------------------
-- 2. TRANSACTION & JUNCTION TABLES (3NF)
-- ----------------------------------------------------------------------------

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    shipping_address VARCHAR(200) NOT NULL,
    CONSTRAINT chk_order_status
        CHECK (status IN ('Pending', 'Paid', 'Shipped', 'Cancelled')),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(8, 2) NOT NULL CHECK (unit_price > 0),
    CONSTRAINT uq_order_book UNIQUE (order_id, book_id),
    CONSTRAINT fk_items_order FOREIGN KEY (order_id)
        REFERENCES orders(order_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_items_book FOREIGN KEY (book_id)
        REFERENCES books(book_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ----------------------------------------------------------------------------
-- 3. SAMPLE DATA POPULATION
-- ----------------------------------------------------------------------------

-- Master: Authors (6 rows)
INSERT INTO authors (full_name, country, birth_year) VALUES
('Joshua Bloch', 'United States', 1961),
('Robert Martin', 'United States', 1952),
('Martin Kleppmann', 'Germany', 1981),
('Arundhati Roy', 'India', 1961),
('Yuval Noah Harari', 'Israel', 1976),
('Jhumpa Lahiri', 'United Kingdom', 1967);

-- Master: Books (7 rows)
INSERT INTO books (isbn, title, genre, price, stock_quantity, author_id) VALUES
('9780134685991', 'Effective Java', 'Technology', 45.00, 20, 1),
('9780132350884', 'Clean Code', 'Technology', 40.00, 25, 2),
('9781449373320', 'Designing Data-Intensive Applications', 'Technology', 55.00, 15, 3),
('9780006550686', 'The God of Small Things', 'Fiction', 18.00, 30, 4),
('9780062316097', 'Sapiens: A Brief History of Humankind', 'History', 24.00, 22, 5),
('9780395927212', 'Interpreter of Maladies', 'Fiction', 16.00, 18, 6),
('9780137081073', 'The Clean Coder', 'Technology', 38.00, 10, 2);

-- Master: Customers (6 rows - Customer #6 Ananya Rao has 0 orders for LEFT JOIN testing)
INSERT INTO customers (full_name, email, phone, city, created_at) VALUES
('Aarav Shah', 'aarav.shah@example.com', '9820111222', 'Mumbai', '2026-09-01'),
('Priya Nair', 'priya.nair@example.com', '9820333444', 'Bengaluru', '2026-09-05'),
('Rohan Verma', 'rohan.verma@example.com', '9820555666', 'Delhi', '2026-09-10'),
('Sneha Kulkarni', 'sneha.kulkarni@example.com', '9820777888', 'Pune', '2026-09-15'),
('Vikram Mehta', 'vikram.mehta@example.com', '9820999111', 'Hyderabad', '2026-09-20'),
('Ananya Rao', 'ananya.rao@example.com', '9820222333', 'Kolkata', '2026-09-25');

-- Transaction: Orders (10 rows across Oct 2026 covering all 4 statuses)
INSERT INTO orders (customer_id, order_date, status, shipping_address) VALUES
(1, '2026-10-01 10:15:00', 'Shipped', '102 Marine Drive, Mumbai'),
(1, '2026-10-03 14:30:00', 'Paid', '102 Marine Drive, Mumbai'),
(2, '2026-10-04 09:45:00', 'Shipped', '45 Indiranagar, Bengaluru'),
(3, '2026-10-06 16:20:00', 'Cancelled', '78 Connaught Place, Delhi'),
(4, '2026-10-08 11:00:00', 'Paid', '12 Koregaon Park, Pune'),
(5, '2026-10-10 18:10:00', 'Pending', '88 Jubilee Hills, Hyderabad'),
(2, '2026-10-12 12:40:00', 'Shipped', '45 Indiranagar, Bengaluru'),
(3, '2026-10-14 15:55:00', 'Paid', '78 Connaught Place, Delhi'),
(4, '2026-10-16 17:25:00', 'Pending', '12 Koregaon Park, Pune'),
(1, '2026-10-18 20:05:00', 'Shipped', '102 Marine Drive, Mumbai');

-- Transaction: Order Items (14 rows capturing quantity and historical unit_price)
INSERT INTO order_items (order_id, book_id, quantity, unit_price) VALUES
(1, 1, 1, 45.00),
(1, 2, 2, 40.00),
(2, 1, 1, 45.00),
(3, 3, 1, 55.00),
(3, 4, 2, 18.00),
(4, 5, 1, 24.00),
(5, 6, 3, 16.00),
(5, 2, 1, 40.00),
(6, 3, 1, 55.00),
(7, 7, 2, 38.00),
(8, 4, 1, 18.00),
(8, 5, 1, 24.00),
(9, 6, 2, 16.00),
(10, 7, 1, 38.00);
