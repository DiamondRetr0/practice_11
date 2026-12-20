-- Вариант 14. Открыть пустую БД с сортировкой utf8mb4_bin.
SET NAMES utf8mb4 COLLATE utf8mb4_bin;
CREATE TABLE category (
  category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE CHECK (TRIM(name)<>'')
) ENGINE=InnoDB;
CREATE TABLE subcategory (
  subcategory_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  category_id INT UNSIGNED NOT NULL,
  name VARCHAR(120) NOT NULL CHECK (TRIM(name)<>''),
  UNIQUE KEY uq_subcategory (category_id,name),
  CONSTRAINT fk_sub_cat FOREIGN KEY (category_id) REFERENCES category(category_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE manufacturer (
  manufacturer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL UNIQUE CHECK (TRIM(name)<>'')
) ENGINE=InnoDB;
CREATE TABLE product (
  product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  subcategory_id INT UNSIGNED NOT NULL,
  manufacturer_id INT UNSIGNED NOT NULL,
  name VARCHAR(220) NOT NULL CHECK (TRIM(name)<>''),
  image_path VARCHAR(255) NULL,
  description TEXT NOT NULL,
  composition TEXT NOT NULL,
  price DECIMAL(12,2) NOT NULL CHECK (price>0),
  UNIQUE KEY uq_model (name,manufacturer_id),
  CONSTRAINT fk_p_sub FOREIGN KEY (subcategory_id) REFERENCES subcategory(subcategory_id) ON DELETE RESTRICT,
  CONSTRAINT fk_p_maker FOREIGN KEY (manufacturer_id) REFERENCES manufacturer(manufacturer_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE size (
  size_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  label VARCHAR(30) NOT NULL UNIQUE CHECK (TRIM(label)<>'')
) ENGINE=InnoDB;
CREATE TABLE stock_item (
  item_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id INT UNSIGNED NOT NULL,
  size_id INT UNSIGNED NOT NULL,
  available INT NOT NULL,
  CONSTRAINT ck_available CHECK (available>=0),
  UNIQUE KEY uq_product_size (product_id,size_id),
  CONSTRAINT fk_stock_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE RESTRICT,
  CONSTRAINT fk_stock_size FOREIGN KEY (size_id) REFERENCES size(size_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE app_role (
  role_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE CHECK (TRIM(name)<>'')
) ENGINE=InnoDB;
CREATE TABLE customer (
  customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  role_id INT UNSIGNED NOT NULL,
  login VARCHAR(100) NOT NULL UNIQUE CHECK (TRIM(login)<>''),
  last_name VARCHAR(100) NOT NULL CHECK (TRIM(last_name)<>''),
  first_name VARCHAR(100) NOT NULL CHECK (TRIM(first_name)<>''),
  patronymic VARCHAR(100) NOT NULL DEFAULT '',
  CONSTRAINT fk_customer_role FOREIGN KEY (role_id) REFERENCES app_role(role_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE sales_order (
  order_id INT UNSIGNED PRIMARY KEY CHECK (order_id>0),
  customer_id INT UNSIGNED NOT NULL,
  ordered_at DATETIME NOT NULL,
  CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
CREATE TABLE order_line (
  order_id INT UNSIGNED NOT NULL,
  item_id INT UNSIGNED NOT NULL,
  quantity INT NOT NULL CHECK (quantity>0),
  unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price>0),
  PRIMARY KEY (order_id,item_id),
  CONSTRAINT fk_line_order FOREIGN KEY (order_id) REFERENCES sales_order(order_id) ON DELETE CASCADE,
  CONSTRAINT fk_line_item FOREIGN KEY (item_id) REFERENCES stock_item(item_id) ON DELETE RESTRICT
) ENGINE=InnoDB;
