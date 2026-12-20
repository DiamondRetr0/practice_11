-- Только для pm11_check_v14 после загрузки CSV и до 03_import.sql.
SELECT source_row,name FROM stg_stock WHERE source_row=2;
SELECT source_row,quantity FROM stg_orders WHERE source_row=2;
UPDATE stg_stock SET name='Несуществующая модель' WHERE DATABASE()='pm11_check_v14' AND source_row=2;
UPDATE stg_orders SET quantity='0' WHERE DATABASE()='pm11_check_v14' AND source_row=2;
-- Теперь выполнить 03_import.sql. После ожидаемой ошибки 1644 перейти к 02_log.sql.
