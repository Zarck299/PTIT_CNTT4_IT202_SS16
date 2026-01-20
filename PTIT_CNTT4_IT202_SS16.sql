CREATE DATABASE quanlybanhang;
USE quanlybanhang;
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    address VARCHAR(255)
);

CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    category VARCHAR(50) NOT NULL
);

CREATE TABLE Employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    birthday DATE,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    revenue DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    employee_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE OrderDetails (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);
-- Câu 3:
ALTER TABLE Customers
ADD email VARCHAR(100) NOT NULL UNIQUE;

ALTER TABLE Employees
DROP COLUMN birthday;
-- Câu 4:
INSERT INTO Customers (customer_name, phone, address, email) VALUES
('An', '0901', 'HN', 'an@gmail.com'),
('Binh', '0902', 'HN', 'binh@gmail.com'),
('Chi', '0903', 'DN', 'chi@gmail.com'),
('Dung', '0904', 'HCM', 'dung@gmail.com'),
('Ha', '0905', 'HN', 'ha@gmail.com');

INSERT INTO Products VALUES
(NULL,'Laptop',1000,200,'Electronics'),
(NULL,'Phone',800,300,'Electronics'),
(NULL,'Mouse',20,500,'Accessory'),
(NULL,'Keyboard',50,400,'Accessory'),
(NULL,'Monitor',200,150,'Electronics');

INSERT INTO Employees (employee_name, position, salary) VALUES
('Nam','Manager',1500),
('Hoa','Staff',900),
('Minh','Staff',950),
('Lan','Staff',920),
('Tuan','Staff',980);

INSERT INTO Orders (customer_id, employee_id) VALUES
(1,1),(2,2),(3,3),(1,4),(2,5);

INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price) VALUES
(1,1,2,1000),
(1,3,5,20),
(2,2,1,800),
(3,4,3,50),
(4,5,2,200);
-- Câu 5:
SELECT customer_id, customer_name, email, phone, address
FROM Customers; -- 5.1
UPDATE Products
SET product_name='Laptop Dell XPS', price=99.99
WHERE product_id=1; -- 5.2
SELECT o.order_id, c.customer_name, e.employee_name,
       o.total_amount, o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Employees e ON o.employee_id = e.employee_id; -- 5.3
-- Câu 6:
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id; -- 6.1
SELECT e.employee_id, e.employee_name,
       SUM(o.total_amount) AS revenue
FROM Employees e
JOIN Orders o ON e.employee_id = o.employee_id
WHERE YEAR(o.order_date)=YEAR(CURDATE())
GROUP BY e.employee_id; -- 6.2
SELECT p.product_id, p.product_name,
       SUM(od.quantity) AS total_quantity
FROM OrderDetails od
JOIN Products p ON od.product_id=p.product_id
JOIN Orders o ON od.order_id=o.order_id
WHERE MONTH(o.order_date)=MONTH(CURDATE())
GROUP BY p.product_id
HAVING total_quantity > 100
ORDER BY total_quantity DESC; -- 6.3
-- Câu 7:
SELECT c.customer_id, c.customer_name
FROM Customers c
LEFT JOIN Orders o ON c.customer_id=o.customer_id
WHERE o.order_id IS NULL; -- 7.1
SELECT *
FROM Products
WHERE price > (SELECT AVG(price) FROM Products); -- 7.2
SELECT c.customer_id, c.customer_name,
       SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id=o.customer_id
GROUP BY c.customer_id
HAVING total_spent = (
    SELECT MAX(t)
    FROM (
        SELECT SUM(total_amount) t
        FROM Orders
        GROUP BY customer_id
    ) x
); -- 7.3
-- Câu 8:
CREATE VIEW view_order_list AS
SELECT o.order_id, c.customer_name, e.employee_name,
       o.total_amount, o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id=c.customer_id
JOIN Employees e ON o.employee_id=e.employee_id
ORDER BY o.order_date DESC;

CREATE VIEW view_order_detail_product AS
SELECT od.order_detail_id, p.product_name,
       od.quantity, od.unit_price
FROM OrderDetails od
JOIN Products p ON od.product_id=p.product_id
ORDER BY od.quantity DESC;
-- Câu 9:
DELIMITER $$
CREATE PROCEDURE proc_insert_employee(
    IN p_name VARCHAR(100),
    IN p_position VARCHAR(50),
    IN p_salary DECIMAL(10,2),
    OUT p_emp_id INT
)
BEGIN
    INSERT INTO Employees(employee_name,position,salary)
    VALUES(p_name,p_position,p_salary);
    SET p_emp_id = LAST_INSERT_ID();
END$$
DELIMITER ; -- 9.1
CREATE PROCEDURE proc_cal_total_amount_by_order(
    IN p_order_id INT,
    OUT total_products INT
)
SELECT COUNT(*) INTO total_products
FROM OrderDetails WHERE order_id=p_order_id; -- 9.2
