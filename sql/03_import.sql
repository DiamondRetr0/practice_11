SET NAMES utf8mb4 COLLATE utf8mb4_bin;
SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ZERO_DATE,NO_ZERO_IN_DATE,ERROR_FOR_DIVISION_BY_ZERO';
DELIMITER //
CREATE PROCEDURE import_checked()
SQL SECURITY INVOKER
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  IF EXISTS(SELECT 1 FROM v_control WHERE models+labels+items+clients+orders+lines_count>0)
    OR EXISTS(SELECT 1 FROM category) OR EXISTS(SELECT 1 FROM subcategory)
    OR EXISTS(SELECT 1 FROM manufacturer) OR EXISTS(SELECT 1 FROM app_role) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Target must be empty';
  END IF;
  DELETE FROM import_issue WHERE disposition='rejected';
  -- Проверка полноты и формата до приведений и предметных вставок.
  IF (SELECT COUNT(*) FROM stg_products)<>5 OR
     (SELECT MIN(source_row) FROM stg_products)<>2 OR (SELECT MAX(source_row) FROM stg_products)<>6 THEN
    INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value)
    SELECT 'products.csv',1,'ROW_COUNT','Проверить файл и нумерацию. Ожидается записей: 5','rejected',COUNT(*) FROM stg_products;
  END IF;
  IF (SELECT COUNT(*) FROM stg_sizes)<>2 OR
     (SELECT MIN(source_row) FROM stg_sizes)<>2 OR (SELECT MAX(source_row) FROM stg_sizes)<>3 THEN
    INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value)
    SELECT 'sizes.csv',1,'ROW_COUNT','Проверить файл и нумерацию. Ожидается записей: 2','rejected',COUNT(*) FROM stg_sizes;
  END IF;
  IF (SELECT COUNT(*) FROM stg_stock)<>10 OR
     (SELECT MIN(source_row) FROM stg_stock)<>2 OR (SELECT MAX(source_row) FROM stg_stock)<>11 THEN
    INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value)
    SELECT 'stock.csv',1,'ROW_COUNT','Проверить файл и нумерацию. Ожидается записей: 10','rejected',COUNT(*) FROM stg_stock;
  END IF;
  IF (SELECT COUNT(*) FROM stg_users)<>2 OR
     (SELECT MIN(source_row) FROM stg_users)<>2 OR (SELECT MAX(source_row) FROM stg_users)<>3 THEN
    INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value)
    SELECT 'users.csv',1,'ROW_COUNT','Проверить файл и нумерацию. Ожидается записей: 2','rejected',COUNT(*) FROM stg_users;
  END IF;
  IF (SELECT COUNT(*) FROM stg_orders)<>1 OR
     (SELECT MIN(source_row) FROM stg_orders)<>2 OR (SELECT MAX(source_row) FROM stg_orders)<>2 THEN
    INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value)
    SELECT 'orders.csv',1,'ROW_COUNT','Проверить файл и нумерацию. Ожидается записей: 1','rejected',COUNT(*) FROM stg_orders;
  END IF;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_category','Пустое обязательное поле или превышение длины category','rejected',a.`category`
  FROM stg_products a WHERE CHAR_LENGTH(a.`category`)>100 OR TRIM(a.`category`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_subcategory','Пустое обязательное поле или превышение длины subcategory','rejected',a.`subcategory`
  FROM stg_products a WHERE CHAR_LENGTH(a.`subcategory`)>120 OR TRIM(a.`subcategory`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_image_path','Пустое обязательное поле или превышение длины image_path','rejected',a.`image_path`
  FROM stg_products a WHERE CHAR_LENGTH(a.`image_path`)>255;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_name','Пустое обязательное поле или превышение длины name','rejected',a.`name`
  FROM stg_products a WHERE CHAR_LENGTH(a.`name`)>220 OR TRIM(a.`name`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_manufacturer','Пустое обязательное поле или превышение длины manufacturer','rejected',a.`manufacturer`
  FROM stg_products a WHERE CHAR_LENGTH(a.`manufacturer`)>150 OR TRIM(a.`manufacturer`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'BAD_PRICE','Цена должна быть положительной с точностью до сотых','rejected',a.`price`
  FROM stg_products a WHERE CASE WHEN a.`price` REGEXP '^[0-9]{1,10}([.][0-9]{1,2})?$' THEN NOT (CAST(a.`price` AS DECIMAL(12,2))>0) ELSE TRUE END;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'DUPLICATE','Повтор ключа name, manufacturer','rejected',CONCAT_WS(' / ',a.name,a.manufacturer)
  FROM stg_products a WHERE EXISTS(SELECT 1 FROM stg_products b WHERE b.source_row<>a.source_row AND a.name=b.name AND a.manufacturer=b.manufacturer);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_label','Пустое обязательное поле или превышение длины label','rejected',a.`label`
  FROM stg_sizes a WHERE CHAR_LENGTH(a.`label`)>30 OR TRIM(a.`label`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'DUPLICATE','Повтор ключа label','rejected',CONCAT_WS(' / ',a.label)
  FROM stg_sizes a WHERE EXISTS(SELECT 1 FROM stg_sizes b WHERE b.source_row<>a.source_row AND a.label=b.label);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_name','Пустое обязательное поле или превышение длины name','rejected',a.`name`
  FROM stg_stock a WHERE CHAR_LENGTH(a.`name`)>220 OR TRIM(a.`name`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_manufacturer','Пустое обязательное поле или превышение длины manufacturer','rejected',a.`manufacturer`
  FROM stg_stock a WHERE CHAR_LENGTH(a.`manufacturer`)>150 OR TRIM(a.`manufacturer`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_size','Пустое обязательное поле или превышение длины size','rejected',a.`size`
  FROM stg_stock a WHERE CHAR_LENGTH(a.`size`)>30 OR TRIM(a.`size`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'BAD_AVAILABLE','Ожидается целое число от нуля','rejected',a.`available`
  FROM stg_stock a WHERE CASE WHEN a.`available` REGEXP '^(0|[1-9][0-9]{0,9})$' THEN NOT (CAST(a.`available` AS UNSIGNED) BETWEEN 0 AND 2147483647) ELSE TRUE END;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'DUPLICATE','Повтор ключа name, manufacturer, size','rejected',CONCAT_WS(' / ',a.name,a.manufacturer,a.size)
  FROM stg_stock a WHERE EXISTS(SELECT 1 FROM stg_stock b WHERE b.source_row<>a.source_row AND a.name=b.name AND a.manufacturer=b.manufacturer AND a.size=b.size);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_last_name','Пустое обязательное поле или превышение длины last_name','rejected',a.`last_name`
  FROM stg_users a WHERE CHAR_LENGTH(a.`last_name`)>100 OR TRIM(a.`last_name`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_first_name','Пустое обязательное поле или превышение длины first_name','rejected',a.`first_name`
  FROM stg_users a WHERE CHAR_LENGTH(a.`first_name`)>100 OR TRIM(a.`first_name`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_patronymic','Пустое обязательное поле или превышение длины patronymic','rejected',a.`patronymic`
  FROM stg_users a WHERE CHAR_LENGTH(a.`patronymic`)>100;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_login','Пустое обязательное поле или превышение длины login','rejected',a.`login`
  FROM stg_users a WHERE CHAR_LENGTH(a.`login`)>100 OR TRIM(a.`login`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_role','Пустое обязательное поле или превышение длины role','rejected',a.`role`
  FROM stg_users a WHERE CHAR_LENGTH(a.`role`)>80 OR TRIM(a.`role`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'DUPLICATE','Повтор ключа login','rejected',CONCAT_WS(' / ',a.login)
  FROM stg_users a WHERE EXISTS(SELECT 1 FROM stg_users b WHERE b.source_row<>a.source_row AND a.login=b.login);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'BAD_ORDER_ID','Ожидается целое число больше нуля','rejected',a.`order_id`
  FROM stg_orders a WHERE CASE WHEN a.`order_id` REGEXP '^(0|[1-9][0-9]{0,9})$' THEN NOT (CAST(a.`order_id` AS UNSIGNED) BETWEEN 1 AND 4294967295) ELSE TRUE END;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_category','Пустое обязательное поле или превышение длины category','rejected',a.`category`
  FROM stg_orders a WHERE CHAR_LENGTH(a.`category`)>100 OR TRIM(a.`category`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_name','Пустое обязательное поле или превышение длины name','rejected',a.`name`
  FROM stg_orders a WHERE CHAR_LENGTH(a.`name`)>220 OR TRIM(a.`name`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_manufacturer','Пустое обязательное поле или превышение длины manufacturer','rejected',a.`manufacturer`
  FROM stg_orders a WHERE CHAR_LENGTH(a.`manufacturer`)>150 OR TRIM(a.`manufacturer`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'TEXT_size','Пустое обязательное поле или превышение длины size','rejected',a.`size`
  FROM stg_orders a WHERE CHAR_LENGTH(a.`size`)>30 OR TRIM(a.`size`)='';
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'BAD_QUANTITY','Ожидается целое число больше нуля','rejected',a.`quantity`
  FROM stg_orders a WHERE CASE WHEN a.`quantity` REGEXP '^(0|[1-9][0-9]{0,9})$' THEN NOT (CAST(a.`quantity` AS UNSIGNED) BETWEEN 1 AND 2147483647) ELSE TRUE END;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'BAD_UNIT_PRICE','Цена должна быть положительной с точностью до сотых','rejected',a.`unit_price`
  FROM stg_orders a WHERE CASE WHEN a.`unit_price` REGEXP '^[0-9]{1,10}([.][0-9]{1,2})?$' THEN NOT (CAST(a.`unit_price` AS DECIMAL(12,2))>0) ELSE TRUE END;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'DUPLICATE','Повтор ключа order_id, name, manufacturer, size','rejected',CONCAT_WS(' / ',a.order_id,a.name,a.manufacturer,a.size)
  FROM stg_orders a WHERE EXISTS(SELECT 1 FROM stg_orders b WHERE b.source_row<>a.source_row AND a.order_id=b.order_id AND a.name=b.name AND a.manufacturer=b.manufacturer AND a.size=b.size);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'UNKNOWN_MODEL','Модель и производитель не найдены в products.csv','rejected',a.name
  FROM stg_stock a WHERE NOT EXISTS (SELECT 1 FROM stg_products p WHERE p.name=a.name AND p.manufacturer=a.manufacturer);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'UNKNOWN_SIZE','Нет маркировки в sizes.csv','rejected',a.size
  FROM stg_stock a WHERE NOT EXISTS (SELECT 1 FROM stg_sizes z WHERE z.label=a.size);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'UNKNOWN_ITEM','В stock.csv нет позиции заказа','rejected',CONCAT_WS(' / ',a.name,a.size)
  FROM stg_orders a WHERE NOT EXISTS (SELECT 1 FROM stg_stock s WHERE s.name=a.name AND s.manufacturer=a.manufacturer AND s.size=a.size);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'CATEGORY','Категория заказа не соответствует каталогу','rejected',a.category
  FROM stg_orders a WHERE NOT EXISTS (SELECT 1 FROM stg_products p WHERE p.name=a.name AND p.manufacturer=a.manufacturer AND p.category=a.category);
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'CUSTOMER','ФИО должно определять одного клиента','rejected',a.full_name
  FROM stg_orders a WHERE (SELECT COUNT(*) FROM stg_users u WHERE CONCAT_WS(' ',u.last_name,u.first_name,NULLIF(u.patronymic,''))=a.full_name)<>1;
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'HEADER','Один номер заказа имеет разные даты или клиентов','rejected',a.order_id
  FROM stg_orders a WHERE EXISTS (SELECT 1 FROM stg_orders b WHERE b.order_id=a.order_id AND (a.full_name<>b.full_name OR a.ordered_at<>b.ordered_at));
  INSERT INTO import_issue (source_file,source_row,issue_code,reason,disposition,old_value)
  SELECT a.source_file,a.source_row,'BAD_DATE','Недопустимая календарная дата или время','rejected',a.ordered_at
  FROM stg_orders a WHERE CASE WHEN a.ordered_at REGEXP '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01]) ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$'
    THEN CAST(SUBSTRING(a.ordered_at,9,2) AS UNSIGNED)>DAY(LAST_DAY(CONCAT(LEFT(a.ordered_at,7),'-01'))) ELSE TRUE END;
  IF EXISTS(SELECT 1 FROM import_issue WHERE disposition='rejected') THEN
    -- Сохраняем только диагностику. Предметные таблицы ещё пусты.
    COMMIT;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Import rejected';
  END IF;
  -- Все десять таблиц наполняются в той же единственной транзакции.
  INSERT INTO category(name) SELECT DISTINCT category FROM stg_products ORDER BY category;
  INSERT INTO subcategory(category_id,name)
    SELECT DISTINCT c.category_id,p.subcategory FROM stg_products p
    JOIN category c ON c.name=p.category ORDER BY c.category_id,p.subcategory;
  INSERT INTO manufacturer(name) SELECT DISTINCT manufacturer FROM stg_products ORDER BY manufacturer;
  INSERT INTO app_role(name) SELECT DISTINCT role FROM stg_users ORDER BY role;
  INSERT INTO size(label) SELECT label FROM stg_sizes ORDER BY source_row;
  INSERT INTO product(subcategory_id,manufacturer_id,name,image_path,description,composition,price)
    SELECT sc.subcategory_id,m.manufacturer_id,p.name,NULLIF(p.image_path,''),p.description,p.composition,p.price
    FROM stg_products p JOIN manufacturer m ON m.name=p.manufacturer
    JOIN category c ON c.name=p.category
    JOIN subcategory sc ON sc.category_id=c.category_id AND sc.name=p.subcategory ORDER BY p.source_row;
  INSERT INTO stock_item(product_id,size_id,available)
    SELECT p.product_id,z.size_id,s.available FROM stg_stock s
    JOIN manufacturer m ON m.name=s.manufacturer
    JOIN product p ON p.manufacturer_id=m.manufacturer_id AND p.name=s.name
    JOIN size z ON z.label=s.size ORDER BY s.source_row;
  INSERT INTO customer(role_id,login,last_name,first_name,patronymic)
    SELECT r.role_id,u.login,u.last_name,u.first_name,u.patronymic FROM stg_users u
    JOIN app_role r ON r.name=u.role ORDER BY u.source_row;
  INSERT INTO sales_order(order_id,customer_id,ordered_at)
    SELECT DISTINCT o.order_id,c.customer_id,o.ordered_at FROM stg_orders o
    JOIN customer c ON CONCAT_WS(' ',c.last_name,c.first_name,NULLIF(c.patronymic,''))=o.full_name;
  INSERT INTO order_line(order_id,item_id,quantity,unit_price)
    SELECT o.order_id,i.item_id,o.quantity,o.unit_price FROM stg_orders o
    JOIN manufacturer m ON m.name=o.manufacturer
    JOIN product p ON p.manufacturer_id=m.manufacturer_id AND p.name=o.name
    JOIN size z ON z.label=o.size
    JOIN stock_item i ON i.product_id=p.product_id AND i.size_id=z.size_id;
  IF NOT EXISTS(SELECT 1 FROM v_control
      WHERE models=5 AND labels=2 AND items=10 AND clients=2
      AND orders=(SELECT COUNT(DISTINCT order_id) FROM stg_orders) AND lines_count=1
      AND available=(SELECT SUM(CAST(available AS UNSIGNED)) FROM stg_stock) AND available=19
      AND quantity=(SELECT SUM(CAST(quantity AS UNSIGNED)) FROM stg_orders) AND quantity=1
      AND history_total=(SELECT SUM(CAST(quantity AS UNSIGNED)*CAST(unit_price AS DECIMAL(12,2))) FROM stg_orders)
      AND history_total=114.00) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Control mismatch: rollback';
  END IF;
  COMMIT;
  SELECT 'COMMIT' AS result, v_control.* FROM v_control;
END//
DELIMITER ;
CALL import_checked();
