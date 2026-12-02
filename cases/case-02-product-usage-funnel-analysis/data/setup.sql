-- Illustrative synthetic dataset; run in a fresh PostgreSQL schema.
CREATE TABLE users (user_id VARCHAR(10) PRIMARY KEY, signup_date DATE);
CREATE TABLE events (event_id VARCHAR(10) PRIMARY KEY, user_id VARCHAR(10) REFERENCES users(user_id), event_type VARCHAR(20), event_date DATE);
INSERT INTO users VALUES ('U001','2024-01-01'),('U002','2024-01-02'),('U003','2024-01-03'),('U004','2024-01-05');
INSERT INTO events VALUES
('E001','U001','login','2024-01-02'),('E002','U001','view','2024-01-05'),('E003','U001','view','2024-01-08'),('E004','U001','view','2024-01-12'),('E005','U001','purchase','2024-01-20'),
('E006','U002','login','2024-01-03'),('E007','U002','view','2024-01-06'),('E008','U002','view','2024-01-08'),('E009','U002','view','2024-01-10'),('E010','U002','view','2024-01-12'),('E011','U003','purchase','2024-01-07');
