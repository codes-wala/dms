-- EXP 2: Fact and Dimension Tables (Star Schema) - GlobalGadgets
-- Works on online SQL compilers (SQLite) and MySQL. Run the whole file.

-- Drop old tables (fact first because it depends on the dimensions)
DROP TABLE IF EXISTS Fact_Sales;
DROP TABLE IF EXISTS Dim_Time;
DROP TABLE IF EXISTS Dim_Product;
DROP TABLE IF EXISTS Dim_Customer;
DROP TABLE IF EXISTS Dim_Location;

-- ---------- Dimension tables ----------
CREATE TABLE Dim_Time (
    time_id   INT PRIMARY KEY,
    full_date DATE,
    month     VARCHAR(15),
    quarter   VARCHAR(2),
    year      INT
);

CREATE TABLE Dim_Product (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(50),
    category     VARCHAR(30),
    price        DECIMAL(10,2)
);

CREATE TABLE Dim_Customer (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50)
);

CREATE TABLE Dim_Location (
    location_id INT PRIMARY KEY,
    city        VARCHAR(30),
    region      VARCHAR(20)
);

-- ---------- Fact table ----------
CREATE TABLE Fact_Sales (
    sale_id     INT PRIMARY KEY,
    time_id     INT,
    product_id  INT,
    customer_id INT,
    location_id INT,
    quantity    INT,
    amount      DECIMAL(12,2),
    FOREIGN KEY (time_id)     REFERENCES Dim_Time(time_id),
    FOREIGN KEY (product_id)  REFERENCES Dim_Product(product_id),
    FOREIGN KEY (customer_id) REFERENCES Dim_Customer(customer_id),
    FOREIGN KEY (location_id) REFERENCES Dim_Location(location_id)
);

-- ---------- Insert data ----------
INSERT INTO Dim_Time VALUES
(1, '2024-01-15', 'Jan', 'Q1', 2024),
(2, '2024-02-20', 'Feb', 'Q1', 2024),
(3, '2024-04-10', 'Apr', 'Q2', 2024),
(4, '2024-05-18', 'May', 'Q2', 2024),
(5, '2023-12-12', 'Dec', 'Q4', 2023),
(6, '2024-07-22', 'Jul', 'Q3', 2024);

INSERT INTO Dim_Product VALUES
(1, 'Smartphone', 'Mobiles',   30000),
(2, 'Laptop',     'Computers', 60000),
(3, 'Earbuds',    'Audio',      3000),
(4, 'Smart Watch','Wearables',  8000);

INSERT INTO Dim_Customer VALUES
(1, 'Aarav Sharma'),
(2, 'Priya Patel'),
(3, 'Rohan Mehta');

INSERT INTO Dim_Location VALUES
(1, 'Mumbai',  'West'),
(2, 'Delhi',   'North'),
(3, 'Chennai', 'South');

-- (sale_id, time_id, product_id, customer_id, location_id, quantity, amount)
INSERT INTO Fact_Sales VALUES
(1,  1, 1, 1, 1, 2,  60000),
(2,  1, 3, 2, 2, 5,  15000),
(3,  2, 2, 3, 3, 1,  60000),
(4,  2, 4, 1, 1, 3,  24000),
(5,  3, 1, 2, 3, 1,  30000),
(6,  3, 3, 3, 1, 4,  12000),
(7,  4, 2, 1, 2, 2, 120000),
(8,  4, 4, 2, 3, 2,  16000),
(9,  5, 1, 3, 2, 1,  30000),
(10, 6, 3, 1, 1, 6,  18000);

-- ---------- Display tables ----------
SELECT * FROM Dim_Time;
SELECT * FROM Dim_Product;
SELECT * FROM Dim_Customer;
SELECT * FROM Dim_Location;
SELECT * FROM Fact_Sales;

-- Star join: fact table combined with all dimensions
SELECT f.sale_id, t.full_date, p.product_name, c.customer_name,
       l.city, f.quantity, f.amount
FROM Fact_Sales f
JOIN Dim_Time     t ON f.time_id     = t.time_id
JOIN Dim_Product  p ON f.product_id  = p.product_id
JOIN Dim_Customer c ON f.customer_id = c.customer_id
JOIN Dim_Location l ON f.location_id = l.location_id;
