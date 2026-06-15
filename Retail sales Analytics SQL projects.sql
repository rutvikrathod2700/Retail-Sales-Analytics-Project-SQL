CREATE DATABASE RetailSales;
USE RetailSales;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id)
);


CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES Products(product_id)
);


INSERT INTO Customers VALUES
(1,'Rahul','Mumbai','2023-01-15'),
(2,'Priya','Pune','2023-02-20'),
(3,'Amit','Delhi','2023-03-10'),
(4,'Sneha','Mumbai','2023-04-05');

INSERT INTO Products VALUES
(101,'Laptop','Electronics',50000),
(102,'Mobile','Electronics',25000),
(103,'Shoes','Fashion',3000),
(104,'Watch','Fashion',5000);

INSERT INTO Orders VALUES
(1001,1,'2024-01-10'),
(1002,2,'2024-01-15'),
(1003,1,'2024-02-10'),
(1004,3,'2024-02-20');

INSERT INTO Order_Details VALUES
(1,1001,101,1),
(2,1001,103,2),
(3,1002,102,1),
(4,1003,104,3),
(5,1004,101,1);

-- Total sales ---
SELECT
SUM(p.price * od.quantity) AS Total_Sales
FROM Order_Details od
JOIN Products p
ON od.product_id = p.product_id;

-- Top Selling Products --
SELECT
p.product_name,
SUM(od.quantity) AS Total_Quantity
FROM Order_Details od
JOIN Products p
ON od.product_id = p.product_id
GROUP BY p.product_name
ORDER BY Total_Quantity DESC;

-- Revenue by category --
SELECT
p.category,
SUM(p.price * od.quantity) AS Revenue
FROM Order_Details od
JOIN Products p
ON od.product_id = p.product_id
GROUP BY p.category;

-- Top Customers --
SELECT
c.customer_name,
SUM(p.price * od.quantity) AS Total_Spent
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id
GROUP BY c.customer_name
ORDER BY Total_Spent DESC;

-- Monthly Sales Trend--
SELECT
YEAR(o.order_date) AS Year,
MONTH(o.order_date) AS Month,
SUM(p.price * od.quantity) AS Revenue
FROM Orders o
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id
GROUP BY
YEAR(o.order_date),
MONTH(o.order_date)
ORDER BY Year, Month;

-- Rank Customer by spending--

SELECT
c.customer_name,
SUM(p.price * od.quantity) AS Total_Spent,
RANK() OVER(
ORDER BY SUM(p.price * od.quantity) DESC
) AS Customer_Rank
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id
GROUP BY c.customer_name;

-- Running Revenue Total--
SELECT
o.order_date,
SUM(p.price * od.quantity) AS Revenue,
SUM(SUM(p.price * od.quantity))
OVER(
ORDER BY o.order_date
) AS Running_Total
FROM Orders o
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id
GROUP BY o.order_date;

-- Create View--
CREATE VIEW Sales_Report AS
SELECT
c.customer_name,
p.product_name,
od.quantity,
(p.price * od.quantity) AS Amount
FROM Customers c
JOIN Orders o
ON c.customer_id = o.customer_id
JOIN Order_Details od
ON o.order_id = od.order_id
JOIN Products p
ON od.product_id = p.product_id;

SELECT * FROM Sales_Report;
