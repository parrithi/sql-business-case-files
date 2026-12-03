-- Run in a fresh PostgreSQL schema. Synthetic sample, Jan-Mar 2024.
-- No destructive DROP or TRUNCATE statements.
CREATE TABLE transactions (
    transaction_id INTEGER PRIMARY KEY,
    user_id VARCHAR(10) NOT NULL,
    transaction_date DATE NOT NULL
);
INSERT INTO transactions (transaction_id, user_id, transaction_date) VALUES
    (1, 'U01', '2024-01-03'),
    (2, 'U01', '2024-01-20'),
    (3, 'U02', '2024-01-05'),
    (4, 'U03', '2024-01-12'),
    (5, 'U04', '2024-01-27'),
    (6, 'U01', '2024-02-02'),
    (7, 'U01', '2024-02-18'),
    (8, 'U02', '2024-02-12'),
    (9, 'U05', '2024-02-03'),
    (10, 'U06', '2024-02-07'),
    (11, 'U07', '2024-02-20'),
    (12, 'U03', '2024-03-10'),
    (13, 'U08', '2024-03-05'),
    (14, 'U09', '2024-03-20');
