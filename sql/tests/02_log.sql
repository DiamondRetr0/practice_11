SELECT source_file,source_row,issue_code,reason,disposition,old_value,new_value
FROM import_issue ORDER BY source_file,source_row,issue_code;
SELECT COUNT(*) AS reasons,COUNT(DISTINCT source_file,source_row) AS rejected_rows
FROM import_issue WHERE disposition='rejected';
SELECT * FROM v_control;
SELECT (SELECT COUNT(*) FROM category) AS categories,(SELECT COUNT(*) FROM subcategory) AS subcategories,
       (SELECT COUNT(*) FROM manufacturer) AS makers,(SELECT COUNT(*) FROM app_role) AS roles;
