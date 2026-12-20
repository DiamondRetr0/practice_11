-- Отдельная пустая pm11_rollback_v14 после 01, 02 и 02b. Затем выполнить 03_import.sql.
UPDATE stg_orders SET quantity='2' WHERE DATABASE()='pm11_rollback_v14' AND source_row=2;
-- Целое число допустимо, но итог 228 не совпадает с 114.00.
-- После ошибки запросить SELECT * FROM v_control и SELECT COUNT(*) FROM category.
