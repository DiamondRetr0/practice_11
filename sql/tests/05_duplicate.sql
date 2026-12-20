INSERT INTO stock_item(product_id,size_id,available)
SELECT product_id,size_id,1 FROM stock_item
WHERE DATABASE()='pm11_check_v14' ORDER BY item_id LIMIT 1;
