/*M!999999\- enable the sandbox mode */ 
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `category` (`category_id`, `name`) VALUES (1,'Прогулочные'),
(2,'Хоккейные');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `subcategory` (`subcategory_id`, `category_id`, `name`) VALUES (1,1,'Основной ассортимент'),
(2,2,'Основной ассортимент');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `manufacturer` (`manufacturer_id`, `name`) VALUES (1,'Учебная фабрика');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `size` (`size_id`, `label`) VALUES (1,'40'),
(2,'41');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `app_role` (`role_id`, `name`) VALUES (1,'Клиент');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `product` (`product_id`, `subcategory_id`, `manufacturer_id`, `name`, `image_path`, `description`, `composition`, `price`) VALUES (1,1,1,'Коньки прогулочные',NULL,'Водостойкий материал, модель для ежедневного использования.','Текстиль и полимер',114.00),
(2,2,1,'Коньки хоккейные',NULL,'Базовая модель для регулярного использования.','Текстиль и полимер',34.00),
(3,1,1,'Коньки прогулочные — облегчённая модель',NULL,'Водостойкий материал, модель для ежедневного использования.','Текстиль и полимер',23.00),
(4,2,1,'Коньки хоккейные — усиленная модель',NULL,'Базовая модель для регулярного использования.','Текстиль и полимер',234.00),
(5,1,1,'Коньки прогулочные — резервная модель',NULL,'Базовая модель для регулярного использования.','Текстиль и полимер',64.00);
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `stock_item` (`item_id`, `product_id`, `size_id`, `available`) VALUES (1,1,1,5),
(2,1,2,3),
(3,2,1,2),
(4,2,2,1),
(5,3,1,2),
(6,3,2,1),
(7,4,1,2),
(8,4,2,1),
(9,5,1,2),
(10,5,2,0);
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `customer` (`customer_id`, `role_id`, `login`, `last_name`, `first_name`, `patronymic`) VALUES (1,1,'client','Иванов','Иван','Иванович'),
(2,1,'buyer','Петрова','Анна','Сергеевна');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `sales_order` (`order_id`, `customer_id`, `ordered_at`) VALUES (1,1,'2026-09-01 10:00:00');
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
INSERT INTO `order_line` (`order_id`, `item_id`, `quantity`, `unit_price`) VALUES (1,1,1,114.00);
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
