INSERT INTO stock_item(product_id,size_id,available)
SELECT 999999,size_id,1 FROM size
WHERE DATABASE()='pm11_check_v14' ORDER BY size_id LIMIT 1;
