CREATE DATABASE BookStoreDB;
GO

USE BookStoreDB;
GO

CREATE TABLE Categories
(
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Authors
(
    AuthorID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(150) NOT NULL
);

CREATE TABLE Books
(
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK(Price > 0),
    Stock INT NOT NULL CHECK(Stock >= 0),
    CategoryID INT NOT NULL,
    AuthorID INT NOT NULL,
    FOREIGN KEY(CategoryID) REFERENCES Categories(CategoryID),
    FOREIGN KEY(AuthorID) REFERENCES Authors(AuthorID)
);

CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(150) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    City VARCHAR(100) NOT NULL
);

CREATE TABLE Orders
(
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY(CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderDetails
(
    OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    BookID INT NOT NULL,
    Quantity INT NOT NULL CHECK(Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK(UnitPrice > 0),
    FOREIGN KEY(OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY(BookID) REFERENCES Books(BookID)
);

INSERT INTO Categories(CategoryName)
VALUES
('Programming'),
('Science'),
('History'),
('Novel'),
('Business'),
('Technology');

INSERT INTO Authors(FullName)
VALUES
('Robert Martin'),
('Martin Fowler'),
('James Clear'),
('Stephen Hawking'),
('George Orwell'),
('J.K. Rowling');

INSERT INTO Books(Title,Price,Stock,CategoryID,AuthorID)
VALUES
('Clean Code',500,15,1,1),
('Clean Architecture',550,12,1,1),
('Refactoring',650,8,1,2),
('Patterns of Enterprise Application Architecture',700,6,1,2),
('Atomic Habits',420,20,5,3),
('The 7 Habits',450,15,5,3),
('A Brief History of Time',380,12,2,4),
('The Universe in a Nutshell',430,10,2,4),
('1984',300,25,4,5),
('Animal Farm',250,18,4,5),
('Harry Potter 1',550,18,4,6),
('Harry Potter 2',600,14,4,6);

INSERT INTO Customers(FullName,Email,City)
VALUES
('Ahmed Hassan','ahmed@gmail.com','Cairo'),
('Mohamed Ali','mohamed@gmail.com','Giza'),
('Sara Ahmed','sara@gmail.com','Alexandria'),
('Omar Khaled','omar@gmail.com','Cairo'),
('Mona Samy','mona@gmail.com','Mansoura'),
('Youssef Adel','youssef@gmail.com','Cairo'),
('Ali Mostafa','ali@gmail.com','Giza');

INSERT INTO Orders(CustomerID,OrderDate)
VALUES
(1,'2025-01-10'),
(2,'2025-02-15'),
(1,'2025-03-20'),
(3,'2025-04-05'),
(4,'2025-05-18'),
(1,'2025-06-01');

INSERT INTO OrderDetails(OrderID,BookID,Quantity,UnitPrice)
VALUES
(1,1,2,500),
(1,5,1,420),
(2,3,1,650),
(2,9,2,300),
(3,11,1,550),
(4,7,2,380),
(5,1,1,500),
(5,10,1,250),
(6,2,1,550),
(6,4,1,700);
SELECT *
FROM Books
ORDER BY Price DESC;

SELECT
UPPER(B.Title) AS BookTitle,
LOWER(A.FullName) AS AuthorName
FROM Books B
JOIN Authors A
ON B.AuthorID = A.AuthorID;

SELECT
B.Title,
C.CategoryName,
A.FullName AS Author
FROM Books B
JOIN Categories C
ON B.CategoryID = C.CategoryID
JOIN Authors A
ON B.AuthorID = A.AuthorID;

SELECT
C.FullName,
COUNT(O.OrderID) AS NumberOfPurchases
FROM Customers C
LEFT JOIN Orders O
ON C.CustomerID = O.CustomerID
GROUP BY C.FullName;

SELECT TOP 5
B.Title,
SUM(OD.Quantity) AS TotalSold
FROM Books B
JOIN OrderDetails OD
ON B.BookID = OD.BookID
GROUP BY B.Title
ORDER BY TotalSold DESC;

SELECT TOP 1
City,
COUNT(CustomerID) AS NumberOfCustomers
FROM Customers
GROUP BY City
ORDER BY NumberOfCustomers DESC;

SELECT
C.CategoryName,
COUNT(B.BookID) AS NumberOfBooks
FROM Categories C
JOIN Books B
ON C.CategoryID = B.CategoryID
GROUP BY C.CategoryName
HAVING COUNT(B.BookID) > 1;

SELECT *
FROM Books
WHERE Price >
(
SELECT AVG(Price)
FROM Books
);

SELECT
C.FullName
FROM Customers C
LEFT JOIN Orders O
ON C.CustomerID = O.CustomerID
WHERE O.OrderID IS NULL;

SELECT
YEAR(O.OrderDate) AS OrderYear,
MONTH(O.OrderDate) AS OrderMonth,
SUM(OD.Quantity * OD.UnitPrice) AS TotalRevenue
FROM Orders O
JOIN OrderDetails OD
ON O.OrderID = OD.OrderID
GROUP BY YEAR(O.OrderDate), MONTH(O.OrderDate)
ORDER BY OrderYear, OrderMonth;

CREATE VIEW BookDetails AS
SELECT
B.Title,
C.CategoryName,
A.FullName AS Author,
B.Price
FROM Books B
JOIN Categories C
ON B.CategoryID = C.CategoryID
JOIN Authors A
ON B.AuthorID = A.AuthorID;
GO

CREATE PROCEDURE GetCustomerPurchases
    @CustomerID INT
AS
BEGIN
    SELECT
        O.OrderID,
        O.OrderDate,
        B.Title,
        OD.Quantity,
        OD.UnitPrice,
        (OD.Quantity * OD.UnitPrice) AS Total
    FROM Orders O
    JOIN OrderDetails OD
        ON O.OrderID = OD.OrderID
    JOIN Books B
        ON OD.BookID = B.BookID
    WHERE O.CustomerID = @CustomerID;
END;