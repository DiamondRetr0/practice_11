START TRANSACTION;
DELETE FROM sales_order WHERE DATABASE()='pm11_check_v14' AND order_id=1;
SELECT * FROM v_control;
ROLLBACK;
SELECT * FROM v_control;
