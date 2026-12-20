SET NAMES utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE stg_products (
  source_row INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(50) NOT NULL DEFAULT 'products.csv' CHECK (source_file='products.csv'),
  `category` TEXT NOT NULL,
  `subcategory` TEXT NOT NULL,
  `image_path` TEXT NOT NULL,
  `name` TEXT NOT NULL,
  `manufacturer` TEXT NOT NULL,
  `description` TEXT NOT NULL,
  `composition` TEXT NOT NULL,
  `price` TEXT NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=2;

CREATE TABLE stg_sizes (
  source_row INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(50) NOT NULL DEFAULT 'sizes.csv' CHECK (source_file='sizes.csv'),
  `label` TEXT NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=2;

CREATE TABLE stg_stock (
  source_row INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(50) NOT NULL DEFAULT 'stock.csv' CHECK (source_file='stock.csv'),
  `name` TEXT NOT NULL,
  `manufacturer` TEXT NOT NULL,
  `size` TEXT NOT NULL,
  `available` TEXT NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=2;

CREATE TABLE stg_users (
  source_row INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(50) NOT NULL DEFAULT 'users.csv' CHECK (source_file='users.csv'),
  `last_name` TEXT NOT NULL,
  `first_name` TEXT NOT NULL,
  `patronymic` TEXT NOT NULL,
  `login` TEXT NOT NULL,
  `role` TEXT NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=2;

CREATE TABLE stg_orders (
  source_row INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(50) NOT NULL DEFAULT 'orders.csv' CHECK (source_file='orders.csv'),
  `order_id` TEXT NOT NULL,
  `ordered_at` TEXT NOT NULL,
  `full_name` TEXT NOT NULL,
  `category` TEXT NOT NULL,
  `name` TEXT NOT NULL,
  `manufacturer` TEXT NOT NULL,
  `size` TEXT NOT NULL,
  `quantity` TEXT NOT NULL,
  `unit_price` TEXT NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=2;

CREATE TABLE import_issue (
  issue_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  source_file VARCHAR(50) NOT NULL, source_row INT UNSIGNED NOT NULL,
  issue_code VARCHAR(50) NOT NULL, reason VARCHAR(255) NOT NULL,
  disposition ENUM('rejected','corrected') NOT NULL,
  old_value TEXT, new_value TEXT
) ENGINE=InnoDB;
CREATE VIEW v_sources AS
SELECT 'products.csv' AS file_name,COUNT(*) AS total,MIN(source_row) AS first_row,MAX(source_row) AS last_row FROM stg_products
UNION ALL
SELECT 'sizes.csv' AS file_name,COUNT(*) AS total,MIN(source_row) AS first_row,MAX(source_row) AS last_row FROM stg_sizes
UNION ALL
SELECT 'stock.csv' AS file_name,COUNT(*) AS total,MIN(source_row) AS first_row,MAX(source_row) AS last_row FROM stg_stock
UNION ALL
SELECT 'users.csv' AS file_name,COUNT(*) AS total,MIN(source_row) AS first_row,MAX(source_row) AS last_row FROM stg_users
UNION ALL
SELECT 'orders.csv' AS file_name,COUNT(*) AS total,MIN(source_row) AS first_row,MAX(source_row) AS last_row FROM stg_orders;

CREATE VIEW v_control AS SELECT
  (SELECT COUNT(*) FROM product) AS models,
  (SELECT COUNT(*) FROM size) AS labels,
  (SELECT COUNT(*) FROM stock_item) AS items,
  (SELECT COUNT(*) FROM customer) AS clients,
  (SELECT COUNT(*) FROM sales_order) AS orders,
  (SELECT COUNT(*) FROM order_line) AS lines_count,
  (SELECT COALESCE(SUM(available),0) FROM stock_item) AS available,
  (SELECT COALESCE(SUM(quantity),0) FROM order_line) AS quantity,
  (SELECT COALESCE(SUM(quantity*unit_price),0.00) FROM order_line) AS history_total;
CREATE VIEW v_links AS SELECT
  (SELECT COUNT(*) FROM stg_stock s LEFT JOIN stg_products p
     ON p.name=s.name AND p.manufacturer=s.manufacturer WHERE p.name IS NULL) AS missing_model,
  (SELECT COUNT(*) FROM stg_stock s LEFT JOIN stg_sizes z
     ON z.label=s.size WHERE z.label IS NULL) AS missing_size,
  (SELECT COUNT(*) FROM stg_orders o WHERE
     (SELECT COUNT(*) FROM stg_users u WHERE CONCAT_WS(' ',u.last_name,u.first_name,NULLIF(u.patronymic,''))=o.full_name)<>1) AS bad_customer,
  (SELECT COUNT(*) FROM stg_orders o LEFT JOIN stg_stock s
     ON s.name=o.name AND s.manufacturer=o.manufacturer AND s.size=o.size
     WHERE s.source_row IS NULL) AS missing_item;
