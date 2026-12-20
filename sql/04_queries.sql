SET NAMES utf8mb4 COLLATE utf8mb4_bin;
SELECT * FROM v_sources;
SELECT * FROM v_links;
SELECT source_file,source_row,issue_code,reason,disposition,old_value,new_value
FROM import_issue ORDER BY source_file,source_row,issue_code;
SELECT COUNT(DISTINCT source_file,source_row) AS rejected_rows
FROM import_issue WHERE disposition='rejected';
SELECT * FROM v_control;
SELECT q.file_name,q.total AS source_rows,
  (SELECT COUNT(DISTINCT i.source_row) FROM import_issue i
   WHERE i.source_file=q.file_name AND i.disposition='rejected' AND i.source_row>1) AS rejected_rows,
  CASE q.file_name WHEN 'products.csv' THEN c.models WHEN 'sizes.csv' THEN c.labels
    WHEN 'stock.csv' THEN c.items WHEN 'users.csv' THEN c.clients WHEN 'orders.csv' THEN c.lines_count END AS transferred
FROM v_sources q CROSS JOIN v_control c;
SELECT COUNT(DISTINCT order_id) AS source_headers,
 SUM(CAST(quantity AS UNSIGNED)) AS source_quantity,
 SUM(CAST(quantity AS UNSIGNED)*CAST(unit_price AS DECIMAL(12,2))) AS source_history FROM stg_orders;
SELECT COUNT(*) AS actual_headers FROM sales_order;
SELECT SUM(quantity) AS actual_quantity,SUM(quantity*unit_price) AS actual_history FROM order_line;
SELECT SUM(CAST(available AS UNSIGNED)) AS source_stock, (SELECT SUM(available) FROM stock_item) AS actual_stock FROM stg_stock;
-- Обе выборки ниже должны быть пустыми.
SELECT s.source_file,s.source_row,s.available,i.available AS actual_stock
FROM stg_stock s LEFT JOIN manufacturer m ON m.name=s.manufacturer
LEFT JOIN product p ON p.manufacturer_id=m.manufacturer_id AND p.name=s.name
LEFT JOIN size z ON z.label=s.size
LEFT JOIN stock_item i ON i.product_id=p.product_id AND i.size_id=z.size_id
WHERE i.item_id IS NULL OR i.available<>CAST(s.available AS UNSIGNED);
SELECT o.source_file,o.source_row,o.quantity,l.quantity,o.unit_price,l.unit_price
FROM stg_orders o LEFT JOIN manufacturer m ON m.name=o.manufacturer
LEFT JOIN product p ON p.manufacturer_id=m.manufacturer_id AND p.name=o.name
LEFT JOIN size z ON z.label=o.size
LEFT JOIN stock_item i ON i.product_id=p.product_id AND i.size_id=z.size_id
LEFT JOIN order_line l ON l.order_id=o.order_id AND l.item_id=i.item_id
WHERE l.order_id IS NULL OR l.quantity<>CAST(o.quantity AS UNSIGNED)
 OR l.unit_price<>CAST(o.unit_price AS DECIMAL(12,2));
SELECT o.order_id,o.ordered_at,c.login,p.name,z.label,l.quantity,l.unit_price,l.quantity*l.unit_price AS amount
FROM order_line l JOIN sales_order o USING(order_id) JOIN customer c USING(customer_id)
JOIN stock_item i USING(item_id) JOIN product p USING(product_id) JOIN size z USING(size_id);
