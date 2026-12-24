-- ============================================================================
-- File: 01_schema_and_load.sql
-- Project: Bakery & Cafe Analytics (BakeryCafeDB)
-- Purpose: Create database schema, core tables, and initial CSV data load.
-- ============================================================================

IF DB_ID(N'BakeryCafeDB') IS NULL
BEGIN
    CREATE DATABASE BakeryCafeDB;
END
GO

USE BakeryCafeDB;
GO

-- TODO: Add CREATE TABLE statements for the 6 core tables
-- TODO: Add BULK INSERT statements (update local paths before execution)

-- 1. (Parent Table)
CREATE TABLE branches (
    branch_id INT PRIMARY KEY,
    branch_name NVARCHAR(100) NOT NULL,
    city NVARCHAR(50),
    area NVARCHAR(50),
    opening_date DATE,
    seats INT
);

-- 2. (Parent Table)
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    gender CHAR(1),
    phone VARCHAR(20), 
    email VARCHAR(100),
    city NVARCHAR(50),
    birth_date DATE NULL, 
    signup_date DATE
);

-- 3.  (Parent Table)
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name NVARCHAR(100) NOT NULL,
    category NVARCHAR(50),
    price DECIMAL(10, 2),
    cost DECIMAL(10, 2),
    is_active BIT,
    launch_date DATE
);

-- 4. Testing
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    job_title NVARCHAR(100),
    branch_id INT NULL, 
    manager_id INT NULL,
    hire_date DATE,
    monthly_salary DECIMAL(10, 2),
    CONSTRAINT FK_Employees_Branches FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT FK_Employees_Manager FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
);

-- 5. (Fact Header Table)
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    branch_id INT,
    employee_id INT NULL,
    order_date DATETIME,
    channel VARCHAR(30),
    order_status VARCHAR(30),
    payment_method VARCHAR(30),
    total_amount DECIMAL(10, 2),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT FK_Orders_Branches FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT FK_Orders_Employees FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- 6.  (Fact Line-Items Table)
CREATE TABLE order_items (
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10, 2),
    CONSTRAINT PK_OrderItems PRIMARY KEY (order_id, product_id), -- Composite Primary Key
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (product_id) REFERENCES products(product_id)
);



-- Load raw CSV datasets into BakeryCafeDB tables using UTF-8 BULK INSERT.

BULK INSERT branches FROM 'C:\Data\branches.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', CODEPAGE = '65001');

BULK INSERT customers FROM 'C:\Data\customers.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', CODEPAGE = '65001');

BULK INSERT products FROM 'C:\Data\products.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', CODEPAGE = '65001');

BULK INSERT employees FROM 'C:\Data\employees.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', CODEPAGE = '65001');

BULK INSERT orders FROM 'C:\Data\orders.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', CODEPAGE = '65001');

BULK INSERT order_items FROM 'C:\Data\order_items.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, ROWTERMINATOR = '0x0a', CODEPAGE = '65001');

