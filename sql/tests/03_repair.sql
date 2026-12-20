-- Значения из записи № 2 каждого исходного CSV, проверены до опыта.
START TRANSACTION;
INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value,new_value)
SELECT source_file,source_row,'RESTORE_NAME','Модель восстановлена из stock.csv','corrected',name,'Коньки прогулочные'
FROM stg_stock WHERE DATABASE()='pm11_check_v14' AND source_row=2 AND name='Несуществующая модель';
INSERT INTO import_issue(source_file,source_row,issue_code,reason,disposition,old_value,new_value)
SELECT source_file,source_row,'RESTORE_QTY','Количество восстановлено из orders.csv','corrected',quantity,'1'
FROM stg_orders WHERE DATABASE()='pm11_check_v14' AND source_row=2 AND quantity='0';
UPDATE stg_stock SET name='Коньки прогулочные' WHERE DATABASE()='pm11_check_v14' AND source_row=2 AND name='Несуществующая модель';
UPDATE stg_orders SET quantity='1' WHERE DATABASE()='pm11_check_v14' AND source_row=2 AND quantity='0';
COMMIT;
CALL import_checked();
