-- ==========================================
-- 1. CREATE TABLES & RELATIONSHIPS
-- ==========================================
CREATE TABLE Customers (
  customer_id SERIAL PRIMARY KEY,
  first_name VARCHAR(50),
  last_name VARCHAR(50),
  email VARCHAR(100),
  city VARCHAR(50)
);

CREATE TABLE Orders (
  order_id SERIAL PRIMARY KEY,
  order_date DATE NOT NULL,
  customer_id INT NOT NULL
);

CREATE TABLE Products (
  product_id SERIAL PRIMARY KEY,
  product_name VARCHAR(100) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  category_id INT NOT NULL
);

CREATE TABLE Categories (
  category_id SERIAL PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Payments (
  payment_id SERIAL PRIMARY KEY,
  order_id INT UNIQUE,
  payment_method VARCHAR(50),
  payment_date DATE,
  amount DECIMAL(10,2)
);

CREATE TABLE OrderItems (
  order_item_id SERIAL PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  item_price DECIMAL(10,2) NOT NULL
);

CREATE TABLE Tags (
  tag_id SERIAL PRIMARY KEY,
  tag_name VARCHAR(50) NOT NULL
);

CREATE TABLE ProductTags (
  product_id INT NOT NULL,
  tag_id INT NOT NULL,
  PRIMARY KEY (product_id, tag_id)
);

ALTER TABLE Orders ADD FOREIGN KEY (customer_id) REFERENCES Customers (customer_id);
ALTER TABLE Products ADD FOREIGN KEY (category_id) REFERENCES Categories (category_id);
ALTER TABLE Payments ADD FOREIGN KEY (order_id) REFERENCES Orders (order_id);
ALTER TABLE OrderItems ADD FOREIGN KEY (order_id) REFERENCES Orders (order_id);
ALTER TABLE OrderItems ADD FOREIGN KEY (product_id) REFERENCES Products (product_id);
ALTER TABLE ProductTags ADD FOREIGN KEY (product_id) REFERENCES Products (product_id);
ALTER TABLE ProductTags ADD FOREIGN KEY (tag_id) REFERENCES Tags (tag_id);


-- ==========================================
-- 2. INSERT SAMPLE DATA
-- ==========================================

-- categories
INSERT INTO categories (category_name) VALUES
('Electronics'),
('Books'),
('Clothing');

-- products
INSERT INTO products (product_name, price, category_id) VALUES
('Laptop', 1499.99, 1),
('Wireless Headphones', 199.99, 1),
('Fiction Novel', 24.99, 2),
('T-Shirt', 19.99, 3);

-- customers
INSERT INTO customers (first_name, last_name, email, city) VALUES
('John', 'Snow', 'john.snow@example.com', 'New York'),
('Emma', 'Watson', 'emma.watson@example.com', 'Los Angeles'),
('Christopher ', 'Nolan', 'christopher.nolan@example.com', 'Chicago');

-- orders
INSERT INTO orders (order_date, customer_id) VALUES
('2025-08-01', 1),
('2025-08-02', 2),
('2025-08-03', 1);

-- payments
INSERT INTO payments (order_id, payment_method, payment_date, amount) VALUES
(1, 'Credit Card', '2025-08-01', 1699.98),
(2, 'Bank Transfer', '2025-08-02', 24.99),
(3, 'Cash on Delivery', '2025-08-03', 19.99);

-- orderitems
INSERT INTO orderitems (order_id, product_id, quantity, item_price) VALUES
(1, 1, 1, 1499.99),     -- Laptop
(1, 2, 1, 199.99),      -- Wireless Headphones
(2, 3, 1, 24.99),       -- Fiction Novel
(3, 4, 1, 19.99);       -- T-Shirt

-- tags
INSERT INTO tags (tag_name) VALUES
('New Arrival'),
('On Sale'),
('Premium'),
('Bestseller');

-- producttags
INSERT INTO producttags (product_id, tag_id) VALUES
(1, 1), -- Laptop -> New Arrival
(1, 3), -- Laptop -> Premium
(2, 2), -- Headphones -> On Sale
(3, 4), -- Novel -> Bestseller
(4, 2); -- T-Shirt -> On Sale


-- ==========================================
-- 3. BASIC SELECT QUERIES
-- ==========================================

SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM products;
SELECT * FROM categories;
SELECT * FROM payments;
SELECT * FROM orderitems;
SELECT * FROM tags;
SELECT * FROM producttags;


-- ==========================================
-- 4. JOIN QUERIES
-- ==========================================

-- Customer ↔ Orders (1:M)
SELECT o.order_id, o.order_date, c.first_name, c.last_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Products ↔ Categories (1:M)
SELECT oi.order_id, p.product_name, cat.category_name, oi.quantity
FROM orderitems oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id;

-- Orders ↔ Payments (1:1)
SELECT o.order_id, c.first_name, pay.payment_method, pay.amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN payments pay ON o.order_id = pay.order_id;

-- Products ↔ Tags (M:N)
SELECT p.product_name, t.tag_name
FROM products p
JOIN producttags pt ON p.product_id = pt.product_id
JOIN tags t ON pt.tag_id = t.tag_id;


-- ==========================================
-- 5. FULL JOIN
-- ==========================================

SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_id,
    o.order_date,
    p.product_name,
    cat.category_name,
    oi.quantity,
    pay.payment_method,
    pay.amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN orderitems oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
JOIN payments pay ON o.order_id = pay.order_id;