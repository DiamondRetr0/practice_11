# Словарь полей магазина коньков

Схема pm11_v14. Все идентификаторы имеют тип INT UNSIGNED. Они назначаются AUTO_INCREMENT, кроме внешних ключей и номера исходного заказа. Все предметные поля обязательны, кроме image_path. Обозначения PK и FK указывают первичные и внешние ключи.

## category — Категория
category_id — PK; name — уникальное непустое название.

## subcategory — Подкатегория
subcategory_id — PK; category_id — FK category; name — название. Пара category_id,name уникальна.

## manufacturer — Производитель
manufacturer_id — PK; name — уникальное название.

## size — Маркировка
size_id — PK; label — уникальная строковая маркировка, включая буквенные размеры.

## product — Модель
product_id — PK; subcategory_id и manufacturer_id — FK. name — модель; image_path — относительный путь; description — описание; composition — состав; price — текущая положительная цена DECIMAL(12,2). Пара name,manufacturer_id уникальна.

## stock_item — Размерная позиция
item_id — PK; product_id и size_id — FK; available — целый неотрицательный остаток. Пара product_id,size_id уникальна.

## app_role — Роль клиента в исходной системе
role_id — PK; name — уникальное название роли. Не является серверной учётной записью СУБД.

## customer — Клиент
customer_id — PK; login — уникальный логин; last_name,first_name — фамилия и имя; patronymic — отчество или пустая строка; role_id — FK app_role. В исходниках нет пароля клиента.

## sales_order — Исторический заказ
order_id — PK, номер из источника; customer_id — FK; ordered_at — дата и время заказа. Общая сумма вычисляется из строк.

## order_line — Историческая строка
order_id и item_id образуют составной PK и являются FK. quantity — положительное целое; unit_price — положительная цена покупки DECIMAL(12,2), независимая от текущей product.price.

## Промежуточный слой и журнал
Пять stg_таблиц повторяют поля CSV как TEXT до проверки. source_file — имя источника; source_row — номер исходной записи с учётом заголовка, начинается с 2. import_issue хранит source_file, source_row, issue_code, reason, disposition, old_value, new_value. Одна строка может иметь несколько разных причин; число отклонённых записей считают по различным координатам.

## Правила удаления
RESTRICT сохраняет используемые справочники, модели, позиции и клиентов. CASCADE действует только от заголовка заказа к его строкам; он не возвращает остатки. Создание и удаление новых заказов не являются заданием обязательной части.


## Типы и границы полей

| Таблица | Поля и размер |
|---|---|
| category, subcategory | name VARCHAR(100) и VARCHAR(120) соответственно |
| manufacturer, size, app_role | name VARCHAR(150), label VARCHAR(30), name VARCHAR(80) соответственно |
| product | name VARCHAR(220), image_path VARCHAR(255) или NULL, description и composition TEXT, price DECIMAL(12,2) > 0 |
| stock_item | available INT ≥ 0, единица учёта — пара коньков |
| customer | login, last_name, first_name и patronymic имеют тип VARCHAR(100) |
| sales_order | order_id > 0, ordered_at DATETIME |
| order_line | quantity INT > 0, unit_price DECIMAL(12,2) > 0 |

В этом варианте значения size.label равны «40» и «41». Название подкатегории уникально только в пределах категории. Складской ключ по названию и производителю разрешается в product_id. order_line допускает одну строку на позицию в заказе.

## Служебные объекты

source_row INT UNSIGNED — PK, AUTO_INCREMENT от 2. source_file VARCHAR(50) ограничен именем конкретного файла. Поля данных перечислены в INPUT_MAPPING.md. В import_issue ключ issue_id имеет тип INT UNSIGNED. source_file и source_row связывают причину с файлом и записью. issue_code VARCHAR(50) обозначает код, reason VARCHAR(255) поясняет причину, disposition различает rejected и corrected, old_value и new_value типа TEXT хранят значения до и после правки. При ошибке числа записей отметка 1 адресует весь файл. v_sources показывает границы загрузки, v_links — ошибки соответствия, v_control — итоговые счётчики и суммы.
