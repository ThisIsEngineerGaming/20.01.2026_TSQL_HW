CREATE TABLE Country (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(50) NOT NULL
);

CREATE TABLE Category (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(50) NOT NULL
);

CREATE TABLE Producer (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    city NVARCHAR(50) NOT NULL,
    street NVARCHAR(100) NOT NULL,
    country_id INT NOT NULL,
    FOREIGN KEY (country_id) REFERENCES Country(id)
);

CREATE TABLE Supplier (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    id INT IDENTITY PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    producer_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Category(id),
    FOREIGN KEY (producer_id) REFERENCES Producer(id)
);

CREATE TABLE Supply (
    id INT IDENTITY PRIMARY KEY,
    product_id INT NOT NULL,
    supplier_id INT NOT NULL,
    supply_date DATE NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES Product(id),
    FOREIGN KEY (supplier_id) REFERENCES Supplier(id)
);

CREATE TABLE Sale (
    id INT IDENTITY PRIMARY KEY,
    product_id INT NOT NULL,
    sale_date DATE NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (product_id) REFERENCES Product(id)
);

INSERT INTO Country (name) VALUES
(N'Україна'), (N'Польща'), (N'Італія'), (N'Франція');

INSERT INTO Category (name) VALUES
(N'Крупи'), (N'Кондитерські'), (N'Безалкогольні'), (N'Молочні');

INSERT INTO Producer (name, city, street, country_id) VALUES
(N'ООО Паньки', N'Київ', N'Хрещатик 1', 1),
(N'ООО Які люди', N'Львів', N'Шевченка 5', 1),
(N'ООО Нлі Ю', N'Рим', N'Roma 10', 3),
(N'Vendor FR', N'Paris', N'Rue 7', 4);

INSERT INTO Supplier (name) VALUES
(N'ООО Паньки'),
(N'ООО Які люди'),
(N'ООО Три Ведмеді');

INSERT INTO Product (name, category_id, producer_id) VALUES
(N'Цукерки', 2, 1),
(N'Сік', 3, 2),
(N'Макарони', 1, 3),
(N'Молоко', 4, 4);

INSERT INTO Supply (product_id, supplier_id, supply_date, price, quantity) VALUES
(1, 1, '2025-02-15', 40, 200),
(2, 2, '2025-03-01', 30, 150),
(3, 3, '2025-01-20', 55, 50),
(4, 1, '2025-02-20', 45, 120);

INSERT INTO Sale (product_id, sale_date, price, quantity) VALUES
(1, '2025-03-10', 50, 120),
(2, '2025-03-11', 35, 80),
(4, '2025-03-12', 60, 200);

SELECT DISTINCT p.name, c.name
FROM Product p
INNER JOIN Category c ON p.category_id = c.id
INNER JOIN Supply s ON s.product_id = p.id
INNER JOIN Supplier sup ON sup.id = s.supplier_id
WHERE sup.name IN (N'ООО Паньки', N'ООО Які люди');

SELECT DISTINCT p.name, sup.name
FROM Product p
INNER JOIN Category c ON p.category_id = c.id
INNER JOIN Producer pr ON p.producer_id = pr.id
INNER JOIN Supply s ON s.product_id = p.id
INNER JOIN Supplier sup ON sup.id = s.supplier_id
WHERE pr.name NOT LIKE N'%А%'
  AND pr.name NOT LIKE N'%К%'
  AND pr.name NOT LIKE N'%М%'
  AND c.name <> N'Крупи';

SELECT DISTINCT p.name, c.name, sup.name, co.name
FROM Product p
INNER JOIN Category c ON p.category_id = c.id
INNER JOIN Producer pr ON p.producer_id = pr.id
INNER JOIN Country co ON pr.country_id = co.id
INNER JOIN Supply s ON s.product_id = p.id
INNER JOIN Supplier sup ON sup.id = s.supplier_id
WHERE co.name NOT IN (N'Україна', N'Молдова', N'Польща')
  AND s.price < 50
  AND s.supply_date BETWEEN '2025-02-10' AND GETDATE();

SELECT p.name, sup.name, pr.name, SUM(sa.quantity)
FROM Sale sa
INNER JOIN Product p ON sa.product_id = p.id
INNER JOIN Category c ON p.category_id = c.id
INNER JOIN Producer pr ON p.producer_id = pr.id
INNER JOIN Supply s ON s.product_id = p.id
INNER JOIN Supplier sup ON sup.id = s.supplier_id
WHERE c.name IN (N'Кондитерські', N'Безалкогольні')
GROUP BY p.name, sup.name, pr.name
HAVING SUM(sa.quantity) > 100;

SELECT p.name, sup.name, c.name, s.supply_date, s.price * s.quantity
FROM Supply s
INNER JOIN Product p ON s.product_id = p.id
INNER JOIN Category c ON p.category_id = c.id
INNER JOIN Supplier sup ON s.supplier_id = sup.id
WHERE sup.name IN (N'ООО Паньки', N'ООО Які люди', N'ООО Три Ведмеді')
ORDER BY p.name;

SELECT p.name, pr.name,
       co.name + N', ' + pr.city + N', ' + pr.street,
       c.name, sa.sale_date, sa.price * sa.quantity
FROM Sale sa
INNER JOIN Product p ON sa.product_id = p.id
INNER JOIN Producer pr ON p.producer_id = pr.id
INNER JOIN Country co ON pr.country_id = co.id
INNER JOIN Category c ON p.category_id = c.id
WHERE pr.name NOT IN (N'ООО Паньки', N'ООО Які люди')
ORDER BY sa.price * sa.quantity DESC;

SELECT p.name, pr.name
FROM Producer pr
LEFT JOIN Product p ON p.producer_id = pr.id;

SELECT c.name
FROM Category c
LEFT JOIN Product p ON p.category_id = c.id
WHERE p.id IS NULL;

SELECT p.name, s.supply_date, sup.name
FROM Supplier sup
LEFT JOIN Supply s ON s.supplier_id = sup.id
LEFT JOIN Product p ON s.product_id = p.id;

SELECT name FROM Category
EXCEPT
SELECT c.name
FROM Category c
INNER JOIN Product p ON p.category_id = c.id
INNER JOIN Producer pr ON p.producer_id = pr.id
WHERE pr.name = N'ООО Нлі Ю';

SELECT name FROM Producer
EXCEPT
SELECT pr.name
FROM Producer pr
INNER JOIN Product p ON p.producer_id = pr.id
INNER JOIN Category c ON p.category_id = c.id
WHERE c.name = N'Молочні';
