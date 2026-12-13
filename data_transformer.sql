-- Create the database
CREATE DATABASE IF NOT EXISTS DataTransformer;
USE DataTransformer;

-- Remove old tables so the script can be run again
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Customers;

-- Create the Customers table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100),
    RegistrationDate DATE
);

-- Create the Orders table
CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT NULL,
    OrderDate DATE,
    TotalAmount DECIMAL(10,2)
);

-- Create the Employees table
CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Department VARCHAR(50),
    HireDate DATE,
    Salary DECIMAL(10,2)
);

-- Add sample customers
INSERT INTO Customers VALUES
(1, 'John', 'Doe', 'john.doe@email.com', '2022-03-15'),
(2, 'Jane', 'Smith', 'jane.smith@email.com', '2021-11-02');

-- Add sample orders
-- Order 105 has no CustomerID, so it can be used to show an unmatched order
INSERT INTO Orders VALUES
(101, 1, '2023-07-01', 150.50),
(102, 2, '2023-07-03', 200.75);

-- Add sample employees
INSERT INTO Employees VALUES
(1, 'Mark', 'Johnson', 'Sales', '2020-01-15', 50000.00),
(2, 'Susan', 'Lee', 'HR', '2021-03-20', 55000.00);

-- 1. Show orders that have a matching customer
SELECT Orders.OrderID, Orders.OrderDate, Orders.TotalAmount,
       Customers.FirstName, Customers.LastName
FROM Orders
INNER JOIN Customers
ON Orders.CustomerID = Customers.CustomerID;

-- 2. Show all customers and their orders, if they have any
SELECT Customers.CustomerID, Customers.FirstName, Customers.LastName,
       Orders.OrderID, Orders.TotalAmount
FROM Customers
LEFT JOIN Orders
ON Customers.CustomerID = Orders.CustomerID;

-- 3. Show all orders and their matching customers, if any
SELECT Orders.OrderID, Orders.OrderDate, Orders.TotalAmount,
       Customers.FirstName, Customers.LastName
FROM Customers
RIGHT JOIN Orders
ON Customers.CustomerID = Orders.CustomerID;

-- 4. Show all customers and all orders
-- MySQL does not directly support FULL OUTER JOIN.
-- Use LEFT JOIN and RIGHT JOIN together with UNION ALL.
SELECT Customers.CustomerID, Customers.FirstName, Customers.LastName,
       Orders.OrderID, Orders.OrderDate, Orders.TotalAmount
FROM Customers
LEFT JOIN Orders
ON Customers.CustomerID = Orders.CustomerID

UNION ALL

SELECT Customers.CustomerID, Customers.FirstName, Customers.LastName,
       Orders.OrderID, Orders.OrderDate, Orders.TotalAmount
FROM Customers
RIGHT JOIN Orders
ON Customers.CustomerID = Orders.CustomerID
WHERE Customers.CustomerID IS NULL;

-- 5. Find customers who have an order above the average order amount
SELECT Customers.CustomerID, Customers.FirstName, Customers.LastName
FROM Customers
WHERE EXISTS (
    SELECT 1
    FROM Orders
    WHERE Orders.CustomerID = Customers.CustomerID
      AND Orders.TotalAmount > (
          SELECT AVG(TotalAmount)
          FROM Orders
      )
);

-- 6. Find employees whose salaries are above the average salary
SELECT EmployeeID, FirstName, LastName, Salary
FROM Employees
WHERE Salary > (
    SELECT AVG(Salary)
    FROM Employees
);

-- 7. Get the year and month from each order date
SELECT OrderID,
       YEAR(OrderDate) AS OrderYear,
       MONTH(OrderDate) AS OrderMonth
FROM Orders;

-- 8. Find the number of days between the order date and today
SELECT OrderID, OrderDate,
       DATEDIFF(CURDATE(), OrderDate) AS DaysSinceOrder
FROM Orders;

-- 9. Display order dates in a readable format
SELECT OrderID,
       DATE_FORMAT(OrderDate, '%d-%b-%Y') AS FormattedOrderDate
FROM Orders;

-- 10. Combine first name and last name to make a full name
SELECT CustomerID,
       CONCAT(FirstName, ' ', LastName) AS FullName
FROM Customers;

-- 11. Replace John with Jonathan in the first name
SELECT CustomerID,
       REPLACE(FirstName, 'John', 'Jonathan') AS UpdatedFirstName
FROM Customers;

-- 12. Convert first names to uppercase and last names to lowercase
SELECT CustomerID,
       UPPER(FirstName) AS UppercaseFirstName,
       LOWER(LastName) AS LowercaseLastName
FROM Customers;

-- 13. Remove extra spaces from customer email addresses
SELECT CustomerID,
       TRIM(Email) AS CleanEmail
FROM Customers;

-- 14. Calculate the running total of order amounts
SELECT OrderID, OrderDate, TotalAmount,
       SUM(TotalAmount) OVER (
           ORDER BY OrderDate, OrderID
       ) AS RunningTotal
FROM Orders;

-- 15. Rank orders by their total amount
SELECT OrderID, TotalAmount,
       RANK() OVER (
           ORDER BY TotalAmount DESC
       ) AS OrderRank
FROM Orders;

-- 16. Give a discount based on the order amount
SELECT OrderID, TotalAmount,
       CASE
           WHEN TotalAmount > 1000 THEN '10% Discount'
           WHEN TotalAmount > 500 THEN '5% Discount'
           ELSE 'No Discount'
       END AS Discount
FROM Orders;

-- 17. Categorize employee salaries as high, medium, or low
SELECT EmployeeID, FirstName, LastName, Salary,
       CASE
           WHEN Salary >= 70000 THEN 'High'
           WHEN Salary >= 50000 THEN 'Medium'
           ELSE 'Low'
       END AS SalaryCategory
FROM Employees;