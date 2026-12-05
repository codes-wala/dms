-- TEMPLATE - EXP 2: Fact and Dimension Tables (Star Schema)
-- Replace every name marked "CHANGE" with your topic's names.
-- Example (Hospital): Dim_Item -> Dim_Treatment, Dim_Party -> Dim_Patient,
--                     Dim_Place -> Dim_Department, Fact_Table -> Fact_Visits

DROP TABLE IF EXISTS Fact_Table;
DROP TABLE IF EXISTS Dim_Date;
DROP TABLE IF EXISTS Dim_Item;
DROP TABLE IF EXISTS Dim_Party;
DROP TABLE IF EXISTS Dim_Place;

-- ---------- Dimension tables ----------
-- Time is almost always a dimension (keep it)
CREATE TABLE Dim_Date (
    time_id   INT PRIMARY KEY,
    full_date DATE,
    month     VARCHAR(15),
    quarter   VARCHAR(2),
    year      INT
);

-- What was sold / treated / borrowed (product, course, book ...)   CHANGE
CREATE TABLE Dim_Item (
    item_id   INT PRIMARY KEY,
    item_name VARCHAR(50),
    category  VARCHAR(30)          -- higher level of the hierarchy
);

-- Who was involved (customer, patient, student, member ...)        CHANGE
CREATE TABLE Dim_Party (
    party_id   INT PRIMARY KEY,
    party_name VARCHAR(50)
);

-- Where it happened (store, branch, city, department ...)         CHANGE
CREATE TABLE Dim_Place (
    place_id INT PRIMARY KEY,
    city     VARCHAR(30),
    region   VARCHAR(20)           -- higher level of the hierarchy
);

-- ---------- Fact table ----------
-- Contains foreign keys to every dimension + numeric measures
CREATE TABLE Fact_Table (
    fact_id  INT PRIMARY KEY,
    time_id  INT,
    item_id  INT,
    party_id INT,
    place_id INT,
    quantity INT,                  -- measure 1   CHANGE
    amount   DECIMAL(12,2),        -- measure 2   CHANGE
    FOREIGN KEY (time_id)  REFERENCES Dim_Date(time_id),
    FOREIGN KEY (item_id)  REFERENCES Dim_Item(item_id),
    FOREIGN KEY (party_id) REFERENCES Dim_Party(party_id),
    FOREIGN KEY (place_id) REFERENCES Dim_Place(place_id)
);

-- ---------- Sample data (replace with your own values) ----------
INSERT INTO Dim_Date VALUES
(1, '2024-01-10', 'Jan', 'Q1', 2024),
(2, '2024-04-15', 'Apr', 'Q2', 2024),
(3, '2023-12-05', 'Dec', 'Q4', 2023);

INSERT INTO Dim_Item VALUES
(1, 'Item A', 'Category 1'),
(2, 'Item B', 'Category 2');

INSERT INTO Dim_Party VALUES
(1, 'Party A'),
(2, 'Party B');

INSERT INTO Dim_Place VALUES
(1, 'City A', 'Region 1'),
(2, 'City B', 'Region 2');

-- (fact_id, time_id, item_id, party_id, place_id, quantity, amount)
INSERT INTO Fact_Table VALUES
(1, 1, 1, 1, 1, 2, 2000),
(2, 1, 2, 2, 2, 1, 1500),
(3, 2, 1, 2, 1, 3, 3000),
(4, 2, 2, 1, 2, 2, 3000),
(5, 3, 1, 1, 2, 1, 1000),
(6, 3, 2, 2, 1, 4, 6000);

-- ---------- Display ----------
SELECT * FROM Dim_Date;
SELECT * FROM Dim_Item;
SELECT * FROM Dim_Party;
SELECT * FROM Dim_Place;
SELECT * FROM Fact_Table;

-- Star join
SELECT f.fact_id, t.full_date, i.item_name, p.party_name, pl.city,
       f.quantity, f.amount
FROM Fact_Table f
JOIN Dim_Date  t  ON f.time_id  = t.time_id
JOIN Dim_Item  i  ON f.item_id  = i.item_id
JOIN Dim_Party p  ON f.party_id = p.party_id
JOIN Dim_Place pl ON f.place_id = pl.place_id;
