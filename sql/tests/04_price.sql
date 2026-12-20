START TRANSACTION;
SET @pid=(SELECT s.product_id FROM stock_item s JOIN order_line l USING(item_id)
          ORDER BY l.order_id,l.item_id LIMIT 1);
SELECT 'before' AS phase,price AS current_price,(SELECT unit_price FROM order_line LIMIT 1) AS unit_price,
       (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total FROM product WHERE product_id=@pid;
UPDATE product SET price=price+17 WHERE product_id=@pid AND DATABASE()='pm11_check_v14';
SELECT 'after' AS phase,price AS current_price,(SELECT unit_price FROM order_line LIMIT 1) AS unit_price,
       (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total FROM product WHERE product_id=@pid;
ROLLBACK;
SELECT 'restored' AS phase,price AS current_price,(SELECT unit_price FROM order_line LIMIT 1) AS unit_price,
       (SELECT SUM(quantity*unit_price) FROM order_line) AS history_total FROM product WHERE product_id=@pid;
