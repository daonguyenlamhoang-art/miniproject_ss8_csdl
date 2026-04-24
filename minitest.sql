-- Tạo database
CREATE DATABASE SalesManagement;
USE SalesManagement;

-- Bảng Customer
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    gender INT, -- 0: Nữ, 1: Nam
    birthdate DATE
);

-- Bảng Category
CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

-- Bảng Product
CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

-- Bảng Orders
CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

-- Bảng Order_Detail
CREATE TABLE Order_Detail (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

-- Customer
INSERT INTO Customer(full_name, email, gender, birthdate) VALUES
('Nguyen Van A', 'a@gmail.com', 1, '2000-01-01'),
('Tran Thi B', 'b@gmail.com', 0, '2002-05-10'),
('Le Van C', 'c@gmail.com', 1, '1998-07-15'),
('Pham Thi D', 'd@gmail.com', 0, '2005-03-20'),
('Hoang Van E', 'e@gmail.com', 1, '2001-09-09');

-- Category
INSERT INTO Category(category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thể thao');

-- Product
INSERT INTO Product(product_name, price, category_id) VALUES
('iPhone 15', 25000000, 1),
('Samsung S23', 20000000, 1),
('Áo sơ mi', 500000, 2),
('Nồi cơm điện', 1500000, 3),
('Giày thể thao', 1200000, 5);

-- Orders
INSERT INTO Orders(customer_id) VALUES
(1),(2),(1),(3),(4);

-- Order Detail
INSERT INTO Order_Detail(order_id, product_id, quantity, price) VALUES
(1,1,1,25000000),
(2,3,2,500000),
(3,2,1,20000000),
(4,4,1,1500000),
(5,5,1,1200000);

-- Cập nhật giá sản phẩm
UPDATE Product
SET price = 27000000
WHERE product_id = 1;

-- Cập nhật email khách hàng
UPDATE Customer
SET email = 'newemail@gmail.com'
WHERE customer_id = 1;

-- Xóa 1 chi tiết đơn hàng
DELETE FROM Order_Detail
WHERE order_detail_id = 5;

SELECT 
    full_name AS 'Họ tên',
    email AS 'Email',
    CASE 
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS 'Giới tính'
FROM Customer;

SELECT *, YEAR(NOW()) - YEAR(birthdate) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT o.order_id, c.full_name
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT category_id, COUNT(*) AS total_product
FROM Product
GROUP BY category_id
HAVING COUNT(*) >= 2;

SELECT *
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

SELECT *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id FROM Orders
);

SELECT c.category_name, SUM(od.quantity * od.price) AS revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id
HAVING revenue > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(od.quantity * od.price) AS total_revenue
        FROM Order_Detail od
    ) AS temp
);

SELECT *
FROM Product p
WHERE price = (
    SELECT MAX(price)
    FROM Product
    WHERE category_id = p.category_id
);

SELECT full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id IN (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện tử'
            )
        )
    )
);