      
-- HỆ THỐNG QUẢN LÝ BÁN HÀNG (FULL SQL FILE)

-- PHẦN I - TẠO DATABASE

CREATE DATABASE IF NOT EXISTS QuanLyBanHang;
USE QuanLyBanHang;


-- TẠO BẢNG


CREATE TABLE Customer (
CustomerID INT AUTO_INCREMENT PRIMARY KEY,
FullName VARCHAR(100) NOT NULL,
Gender TINYINT NOT NULL COMMENT '1: Nam, 0: Nu',
BirthDate DATE NOT NULL,
Email VARCHAR(100) NOT NULL UNIQUE,
Phone VARCHAR(15) UNIQUE,
CustomerType VARCHAR(20) DEFAULT 'Thuong'
);

CREATE TABLE Category (
CategoryID INT AUTO_INCREMENT PRIMARY KEY,
CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
ProductID INT AUTO_INCREMENT PRIMARY KEY,
ProductName VARCHAR(100) NOT NULL,
Price DECIMAL(12,2) NOT NULL,
Stock INT NOT NULL DEFAULT 0,
CategoryID INT NOT NULL,
FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE Orders (
OrderID INT AUTO_INCREMENT PRIMARY KEY,
CustomerID INT NOT NULL,
OrderDate DATE NOT NULL,
Status VARCHAR(30),
FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
);

CREATE TABLE Order_Detail (
OrderID INT,
ProductID INT,
Quantity INT,
UnitPrice DECIMAL(12,2),
PRIMARY KEY (OrderID, ProductID),
FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);


-- PHẦN II - INSERT DATA


INSERT INTO Customer VALUES
(1,'Nguyen Van An',1,'2002-05-10','[an@gmail.com](mailto:an@gmail.com)','0901','VIP'),
(2,'Tran Thi Bich',0,'2001-08-21','[bich@gmail.com](mailto:bich@gmail.com)','0902','Thuong'),
(3,'Le Hoang Minh',1,'2004-01-15','[minh@gmail.com](mailto:minh@gmail.com)','0903','VIP'),
(4,'Pham Thu Ha',0,'2000-12-09','[ha@gmail.com](mailto:ha@gmail.com)','0904','Thuong'),
(5,'Do Quang Huy',1,'2003-03-30','[huy@gmail.com](mailto:huy@gmail.com)','0905','Thuong');

INSERT INTO Category VALUES
(1,'Dien tu'),
(2,'Gia dung'),
(3,'Thoi trang'),
(4,'Sach'),
(5,'My pham');

INSERT INTO Product VALUES
(1,'Tivi Samsung',12000000,10,1),
(2,'Tai nghe Sony',1500000,30,1),
(3,'Noi chien khong dau',2500000,15,2),
(4,'Ao so mi',450000,50,3),
(5,'Sach SQL',180000,100,4),
(6,'Laptop Dell',22000000,8,1);

INSERT INTO Orders VALUES
(1,1,'2025-09-01','Da giao'),
(2,2,'2025-09-02','Da giao'),
(3,3,'2025-09-03','Dang xu ly'),
(4,1,'2025-09-05','Da giao'),
(5,4,'2025-09-06','Da huy');

INSERT INTO Order_Detail VALUES
(1,1,1,12000000),
(1,2,2,1500000),
(2,3,1,2500000),
(3,6,1,22000000),
(4,5,3,180000),
(5,4,1,450000);

-- PHẦN III - UPDATE

UPDATE Product
SET Price = 1600000
WHERE ProductName = 'Tai nghe Sony';

UPDATE Customer
SET Email = '[bich_new@gmail.com](mailto:bich_new@gmail.com)'
WHERE CustomerID = 2;

-- PHẦN IV - DELETE

DELETE FROM Order_Detail WHERE OrderID = 5;
DELETE FROM Orders WHERE OrderID = 5;

-- PHẦN V - QUERY

-- Câu 1
SELECT
FullName AS HoTen,
Email,
CASE
WHEN Gender = 1 THEN 'Nam'
ELSE 'Nu'
END AS GioiTinh
FROM Customer;

-- Câu 2
SELECT
FullName,
YEAR(NOW()) - YEAR(BirthDate) AS Tuoi
FROM Customer
ORDER BY BirthDate DESC
LIMIT 3;

-- Câu 3
SELECT
o.OrderID,
o.OrderDate,
c.FullName
FROM Orders o
JOIN Customer c ON o.CustomerID = c.CustomerID;

-- Câu 4
SELECT
c.CategoryName,
COUNT(p.ProductID) AS SoLuong
FROM Category c
JOIN Product p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryID
HAVING COUNT(p.ProductID) >= 2;

-- Câu 5
SELECT *
FROM Product
WHERE Price > (SELECT AVG(Price) FROM Product);

-- Câu 6:
SELECT *
FROM Customer
WHERE CustomerID NOT IN (
    SELECT CustomerID
    FROM Orders
);

-- Câu 7:
SELECT 
    c.CategoryName,
    SUM(od.Quantity * od.UnitPrice) AS DoanhThu
FROM Category c
JOIN Product p ON c.CategoryID = p.CategoryID
JOIN Order_Detail od ON p.ProductID = od.ProductID
GROUP BY c.CategoryID
HAVING SUM(od.Quantity * od.UnitPrice) > (
    SELECT AVG(TongDoanhThu)
    FROM (
        SELECT SUM(od2.Quantity * od2.UnitPrice) AS TongDoanhThu
        FROM Category c2
        JOIN Product p2 ON c2.CategoryID = p2.CategoryID
        JOIN Order_Detail od2 ON p2.ProductID = od2.ProductID
        GROUP BY c2.CategoryID
    ) AS temp
) * 1.2;

-- Câu 8:
SELECT *
FROM Product p
WHERE Price = (
    SELECT MAX(p2.Price)
    FROM Product p2
    WHERE p2.CategoryID = p.CategoryID
);

SELECT FullName
FROM Customer
WHERE CustomerType = 'VIP'
AND CustomerID IN (
    SELECT o.CustomerID
    FROM Orders o
    WHERE o.OrderID IN (
        SELECT od.OrderID
        FROM Order_Detail od
        WHERE od.ProductID IN (
            SELECT p.ProductID
            FROM Product p
            WHERE p.CategoryID = (
                SELECT CategoryID
                FROM Category
                WHERE CategoryName = 'Dien tu'
            )
        )
    )
);

-- END FILE