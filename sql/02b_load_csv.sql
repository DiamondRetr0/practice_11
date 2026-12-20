-- Только для консольного клиента с --local-infile=1. Пуск из корня проекта.
SET NAMES utf8mb4 COLLATE utf8mb4_bin;

LOAD DATA LOCAL INFILE 'data/variant-14/products.csv'
INTO TABLE stg_products CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(`category`,`subcategory`,`image_path`,`name`,`manufacturer`,`description`,`composition`,`price`);

LOAD DATA LOCAL INFILE 'data/variant-14/sizes.csv'
INTO TABLE stg_sizes CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(`label`);

LOAD DATA LOCAL INFILE 'data/variant-14/stock.csv'
INTO TABLE stg_stock CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(`name`,`manufacturer`,`size`,`available`);

LOAD DATA LOCAL INFILE 'data/variant-14/users.csv'
INTO TABLE stg_users CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(`last_name`,`first_name`,`patronymic`,`login`,`role`);

LOAD DATA LOCAL INFILE 'data/variant-14/orders.csv'
INTO TABLE stg_orders CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(`order_id`,`ordered_at`,`full_name`,`category`,`name`,`manufacturer`,`size`,`quantity`,`unit_price`);

SELECT * FROM v_sources;
