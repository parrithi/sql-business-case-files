-- Synthetic extension of the visible challenge example. Run in a fresh schema.
CREATE TABLE sales (
    sale_id INTEGER PRIMARY KEY,
    region VARCHAR(50) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    revenue NUMERIC(12,2) NOT NULL CHECK (revenue >= 0),
    sale_date DATE NOT NULL
);
INSERT INTO sales VALUES
    (1, 'North', 'Laptop', 1000, '2024-01-01'),
    (2, 'North', 'Laptop', 500, '2024-01-02'),
    (3, 'North', 'Monitor', 800, '2024-01-01'),
    (4, 'North', 'Tablet', 800, '2024-01-01'),
    (5, 'North', 'Mouse', 200, '2024-01-01'),
    (6, 'North', 'Keyboard', 100, '2024-01-03'),
    (7, 'South', 'Phone', 900, '2024-01-01'),
    (8, 'South', 'Phone', 300, '2024-01-02'),
    (9, 'South', 'Laptop', 700, '2024-01-03'),
    (10, 'South', 'Monitor', 400, '2024-01-03'),
    (11, 'South', 'Tablet', 400, '2024-01-04'),
    (12, 'South', 'Mouse', 100, '2024-01-04'),
    (13, 'East', 'Camera', 300, '2024-01-01'),
    (14, 'East', 'Speaker', 300, '2024-01-02');
