drop database SalesManagement;
CREATE DATABASE SalesManagement;
USE SalesManagement;

-- 2. Tạo các bảng
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender TINYINT CHECK (gender IN (0, 1)), -- 0: Nữ, 1: Nam
    birthday DATE
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(15, 2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    customer_id INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(15, 2),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

-- 3. Nhập dữ liệu ban đầu
INSERT INTO Customer (full_name, email, gender, birthday) VALUES
('Nguyen Van A', 'a@gmail.com', 1, '2005-01-01'),
('Le Thi B', 'b@gmail.com', 0, '1998-05-12'),
('Tran Van C', 'c@gmail.com', 1, '2007-10-20'),
('Hoang Thi D', 'd@gmail.com', 0, '2000-03-15'),
('Pham Van E', 'e@gmail.com', 1, '1995-12-30'),
('Khach Hang F', 'f@gmail.com', 1, '1990-01-01');

INSERT INTO Category (category_name) VALUES 
('Điện tử'), ('Gia dụng'), ('Thời trang'), ('Sách');

INSERT INTO Product (product_name, price, category_id) VALUES
('iPhone 15', 25000000, 1),
('Tủ lạnh Samsung', 15000000, 2),
('Áo sơ mi', 500000, 3),
('Sách SQL nâng cao', 150000, 4),
('Macbook M3', 45000000, 1),
('Chuột Gaming', 1200000, 1);

INSERT INTO Orders (customer_id, order_date) VALUES 
(1, '2026-05-01'), (2, '2026-05-02'), (3, '2026-05-03'), (1, '2026-05-04'), (5, '2026-05-05');

INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 25000000), (1, 3, 2, 500000),
(2, 2, 1, 15000000),
(3, 1, 1, 25000000),
(4, 5, 1, 45000000),
(5, 4, 10, 150000);
-- Cập nhật giá bán cho một sản phẩm
UPDATE Product SET price = 24000000 WHERE product_id = 1;

-- Cập nhật email cho một khách hàng
UPDATE Customer SET email = 'thong_new@gmail.com' WHERE customer_id = 1;

-- Xóa một bản ghi chi tiết đơn hàng
DELETE FROM Order_Detail WHERE order_id = 1 AND product_id = 3;
SELECT full_name AS 'Họ tên', email AS 'Email',
       CASE 
           WHEN gender = 1 THEN 'Nam'
           WHEN gender = 0 THEN 'Nữ'
       END AS 'Giới tính'
FROM Customer;
SELECT *, (YEAR(NOW()) - YEAR(birthday)) AS age 
FROM Customer 
ORDER BY birthday DESC 
LIMIT 3;
SELECT o.order_id, o.order_date, c.full_name 
FROM Orders o
INNER JOIN Customer c ON o.customer_id = c.customer_id;
SELECT c.category_name, COUNT(p.product_id) AS product_count
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_id
HAVING product_count >= 2;
SELECT * FROM Product 
WHERE price > (SELECT AVG(price) FROM Product);
SELECT * FROM Customer 
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);
SELECT c.category_name, SUM(od.quantity * od.unit_price) AS total_revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id
HAVING total_revenue > (
    SELECT AVG(revenue_per_cat) * 1.2 
    FROM (
        SELECT SUM(quantity * unit_price) AS revenue_per_cat 
        FROM Order_Detail od2 
        JOIN Product p2 ON od2.product_id = p2.product_id 
        GROUP BY p2.category_id
    ) AS temp
);
SELECT p1.product_name, p1.price, p1.category_id
FROM Product p1
WHERE p1.price = (
    SELECT MAX(p2.price) 
    FROM Product p2 
    WHERE p2.category_id = p1.category_id
);
SELECT full_name FROM Customer 
WHERE customer_id IN (
    SELECT customer_id FROM Orders 
    WHERE order_id IN (
        SELECT order_id FROM Order_Detail 
        WHERE product_id IN (
            SELECT product_id FROM Product 
            WHERE category_id = (SELECT category_id FROM Category WHERE category_name = 'Điện tử')
        )
    )
);