CREATE DATABASE Thuchanh_08;
USE Thuchanh_08;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    gender ENUM('M','F'),
    birth_date DATE
);

CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Details (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) CHECK (price > 0),
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- THÊM DỮ LIỆU 
INSERT INTO Customers (full_name, email, gender, birth_date) VALUES
('Nguyen Van A', 'a@gmail.com', 'M', '2000-05-10'),
('Tran Thi B', 'b@gmail.com', 'F', '1998-07-21'),
('Le Van C', 'c@gmail.com', 'M', '2002-03-15'),
('Pham Thi D', 'd@gmail.com', 'F', '1995-12-01'),
('Hoang Van E', 'e@gmail.com', 'M', '1999-09-09'); 

INSERT INTO Categories (category_name) VALUES
('Điện tử'),
('Thời trang'),
('Gia dụng'),
('Sách'),
('Thể thao'); 

INSERT INTO Products (product_name, price, category_id) VALUES
('Laptop', 20000000, 1),
('Điện thoại', 15000000, 1),
('Áo thun', 200000, 2),
('Quần jean', 500000, 2),
('Nồi cơm', 1000000, 3),
('Sách SQL', 150000, 4),
('Giày thể thao', 1200000, 5); 

INSERT INTO Orders (customer_id, order_date) VALUES
(1, NOW()),
(2, NOW()),
(3, NOW()),
(4, NOW()),
(5, NOW()); 

INSERT INTO Order_Details (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 20000000),
(1, 3, 2, 200000),
(2, 2, 1, 15000000),
(3, 4, 1, 500000),
(4, 7, 1, 1200000),
(5, 5, 1, 1000000);

-- CẬP NHẬT 
-- Cập nhật giá bán cho một sản phẩm.
UPDATE Products
SET price = 1000000
WHERE product_id = 3;

-- Cập nhật email cho một khách hàng.
UPDATE Customers
SET email = 'anh1@gmail.com'
WHERE customer_id = 1;

-- TRUY VẤN
-- Lấy danh sách khách hàng gồm họ tên, email và sử dụng câu lệnh CASE để hiển thị giới tính dưới dạng văn bản ('Nam' hoặc 'Nữ'). Sử dụng AS để đặt lại tên cột.
SELECT full_name AS 'Họ và tên', email AS 'Email',
      CASE 
         WHEN gender = 'M' THEN 'Nam'
		 WHEN gender = 'F' THEN 'Nữ' 
      END AS 'Giới tính'
FROM Customers; 

-- Lấy thông tin 3 khách hàng trẻ tuổi nhất: Sử dụng hàm YEAR() và NOW() để tính tuổi, kết hợp mệnh đề ORDER BY và LIMIT.
SELECT full_name, YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customers
ORDER BY age ASC
LIMIT 3;

-- Hiển thị danh sách tất cả các đơn hàng kèm theo tên khách hàng tương ứng (Sử dụng INNER JOIN).
SELECT o.order_id, c.full_name
FROM Orders o
INNER JOIN Customers c 
ON o.customer_id = c.customer_id;

-- Đếm số lượng sản phẩm theo từng danh mục. Sử dụng GROUP BY và HAVING để chỉ hiển thị các danh mục có từ 2 sản phẩm trở lên.
SELECT c.category_name, COUNT(p.product_id) AS total_products
FROM Products p
JOIN Categories c 
ON p.category_id = c.category_id
GROUP BY c.category_name
HAVING COUNT(p.product_id) >= 2;

-- (Scalar Subquery) Lấy danh sách các sản phẩm có giá lớn hơn giá trị trung bình (AVG) của tất cả các sản phẩm trong cửa hàng.
SELECT *
FROM Products
WHERE price > (SELECT AVG(price) FROM Products);

-- (Column Subquery) Lấy danh sách thông tin các khách hàng chưa từng đặt bất kỳ đơn hàng nào (Sử dụng toán tử NOT IN kết hợp truy vấn lồng).
SELECT *
FROM Customers
WHERE customer_id NOT IN (SELECT customer_id FROM Orders);

-- (Correlated Subquery) Lấy danh sách các sản phẩm có giá đắt nhất trong từng danh mục (Truy vấn con tham chiếu đến outer query).
SELECT *
FROM Products p
WHERE price = (
    SELECT MAX(p1.price)
    FROM Products p1
    WHERE p1.category_id = p.category_id
);