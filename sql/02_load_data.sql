-- Load the CSV files into MySQL
-- Files were copied to the folder MySQL allows (check with: SHOW VARIABLES LIKE 'secure_file_priv';)
--
-- NOTE ON orders.csv:
-- The full orders.csv (3.4M rows) crashed MySQL on an 8 GB laptop.
-- Only the "train" orders have product details, so orders.csv was filtered to
-- eval_set = 'train' (131,209 rows) with this PowerShell script, creating orders_train.csv:
--
--   $reader = [System.IO.StreamReader]::new("D:\instacart\orders.csv")
--   $writer = [System.IO.StreamWriter]::new("D:\instacart\orders_train.csv", $false, [System.Text.UTF8Encoding]::new($false))
--   $writer.NewLine = "`n"
--   $writer.WriteLine($reader.ReadLine())
--   while (($line = $reader.ReadLine()) -ne $null) { if ($line.Split(',')[2] -eq 'train') { $writer.WriteLine($line) } }
--   $writer.Close(); $reader.Close()

USE instacart;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/aisles.csv'
INTO TABLE aisles
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/departments.csv'
INTO TABLE departments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/orders_train.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, user_id, eval_set, order_number, order_dow, order_hour_of_day, @dspo)
SET days_since_prior_order = NULLIF(TRIM(@dspo), '');

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/order_products__train.csv'
INTO TABLE order_products_train
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Indexes for faster joins
CREATE INDEX idx_op_product ON order_products_train(product_id);
CREATE INDEX idx_orders_user ON orders(user_id);
CREATE INDEX idx_prod_dept ON products(department_id);

-- Check row counts
SELECT 'aisles' AS tbl, COUNT(*) AS cnt FROM aisles
UNION ALL SELECT 'departments', COUNT(*) FROM departments          -- 21
UNION ALL SELECT 'products', COUNT(*) FROM products                -- 49,688
UNION ALL SELECT 'orders', COUNT(*) FROM orders                    -- 131,209
UNION ALL SELECT 'order_products_train', COUNT(*) FROM order_products_train;  -- 1,384,617
