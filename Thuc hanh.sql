CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    gender ENUM('Male', 'Female', 'Other'),
    date_of_birth DATE
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    category_id INT NOT NULL,
    
    FOREIGN KEY (category_id) 
    REFERENCES Category(category_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE `Order` (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (customer_id) 
    REFERENCES Customer(customer_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    
    PRIMARY KEY (order_id, product_id),
    
    FOREIGN KEY (order_id) 
    REFERENCES `Order`(order_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
    
    FOREIGN KEY (product_id) 
    REFERENCES Product(product_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

INSERT INTO Category (category_name) VALUES
('Điện thoại'),
('Laptop'),
('Phụ kiện'),
('Tablet'),
('Đồng hồ thông minh');

INSERT INTO Customer (name, email, gender, date_of_birth) VALUES
('Nguyen Van A', 'a@gmail.com', 'Male', '2000-01-01'),
('Tran Thi B', 'b@gmail.com', 'Female', '1999-05-12'),
('Le Van C', 'c@gmail.com', 'Male', '2001-03-20'),
('Pham Thi D', 'd@gmail.com', 'Female', '1998-07-25'),
('Hoang Van E', 'e@gmail.com', 'Other', '2002-11-30');

INSERT INTO Product (product_name, price, category_id) VALUES
('iPhone 13', 20000000, 1),
('Samsung Galaxy S22', 18000000, 1),
('MacBook Air M1', 25000000, 2),
('Chuột Logitech', 500000, 3),
('iPad Gen 9', 12000000, 4);

INSERT INTO `Order` (customer_id, order_date) VALUES
(1, '2024-01-01 10:00:00'),
(2, '2024-01-02 11:30:00'),
(3, '2024-01-03 09:15:00'),
(4, '2024-01-04 14:45:00'),
(5, '2024-01-05 16:20:00');

INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 20000000),
(1, 4, 2, 500000),
(2, 2, 1, 18000000),
(2, 5, 1, 12000000),
(3, 3, 1, 25000000),
(4, 4, 3, 500000),
(5, 5, 2, 12000000);

update Produt set price = 20009900
where product_id = 1;	

UPDATE Customer
SET email = 'nva@gmail.com'
WHERE customer_id = 1;

DELETE FROM `Order`
WHERE order_id = 1;

SELECT 
    name AS ho_ten,
    email AS email,
    CASE 
        WHEN gender = 'Male' THEN 'Nam'
        WHEN gender = 'Female' THEN 'Nữ'
        ELSE 'Khác'
    END AS gioi_tinh
FROM Customer;

SELECT 
    name AS ho_ten,
    email,
    YEAR(NOW()) - YEAR(date_of_birth) AS tuoi
FROM Customer
ORDER BY tuoi ASC
LIMIT 3;

SELECT 
    o.order_id,
    o.order_date,
    c.name AS customer_name
FROM `Order` o
INNER JOIN Customer c 
ON o.customer_id = c.customer_id;

SELECT 
    c.category_name,
    COUNT(p.product_id) AS total_products
FROM Category c
INNER JOIN Product p 
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT 
    product_name,
    price
FROM Product
WHERE price > (
    SELECT AVG(price) FROM Product
);

SELECT 
    name,
    email
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id FROM `Order`
);

SELECT 
    c.category_name,
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM Category c
JOIN Product p ON c.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.unit_price) > 
(
    SELECT AVG(category_revenue)
    FROM (
        SELECT 
            SUM(od.quantity * od.unit_price) AS category_revenue
        FROM Category c
        JOIN Product p ON c.category_id = p.category_id
        JOIN Order_Detail od ON p.product_id = od.product_id
        GROUP BY c.category_id
    ) AS temp
) * 1.2;


SELECT 
    p.product_name,
    p.price,
    p.category_id
FROM Product p
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p.category_id
);

SELECT name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM `Order`
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Điện thoại'
            )
        )
    )
);