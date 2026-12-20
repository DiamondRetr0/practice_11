UPDATE stock_item SET available=-1
WHERE DATABASE()='pm11_check_v14' ORDER BY item_id LIMIT 1;
