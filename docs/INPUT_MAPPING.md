# Карта полей варианта 14

[Демонстрационные книги и CSV «Пара»](https://olgakraven.github.io/2026-2027-09.02.07-prog-up-pm.11-sem07/downloads/demo-data.zip) сопоставлены с полями [варианта № 14](https://olgakraven.github.io/2026-2027-09.02.07-prog-up-pm.11-sem07/downloads/variant-14.zip). В БД загружены только собственные CSV. Название листа совпадает с именем книги без расширения. В таблице stg_ имена и порядок полей повторяют CSV. Координата 2 соответствует первой логической записи после заголовка. Строки с запятыми внутри кавычек разбираются CSV-парсером.

Сравнение пяти пар файлов охватило 208 записей и 1 021 значение. Даты приведены к YYYY-MM-DD HH:MM:SS, числа сопоставлены по значению, маркировки переданы как строки. В шести ячейках Products_import внешние пробелы или переносы убраны при преобразовании образца. Различий после сверки нет. Результаты по книгам приведены в checks/mapping-check.json. Ошибки в связях образца не переносились в рабочий набор.

## Products_import.xlsx и products.csv

В образце 31 записей. В stg_products варианта 14 загружено 5. Номера записей: 2–6.

| Заголовок книги | CSV и stg_products | Назначение |
|---|---|---|
| Категория | category | category.name |
| Подкатегория | subcategory | subcategory.name |
| Изображение | image_path | product.image_path, пустая строка становится NULL |
| Наименование товара | name | product.name |
| Производство | manufacturer | manufacturer.name |
| Описание | description | product.description |
| Состав | composition | product.composition |
| Цена | price | product.price |

## Sizes_import.xlsx и sizes.csv

В образце 35 записей. В stg_sizes варианта 14 загружено 2. Номера записей: 2–3.

| Заголовок книги | CSV и stg_sizes | Назначение |
|---|---|---|
| Размер | label | size.label, строка |

## Stock_Items_import.xlsx и stock.csv

В образце 92 записей. В stg_stock варианта 14 загружено 10. Номера записей: 2–11.

| Заголовок книги | CSV и stg_stock | Назначение |
|---|---|---|
| Наименование товара | name | product.name |
| Производство | manufacturer | manufacturer.name |
| Размер | size | size.label |
| Количество доступное для заказа | available | stock_item.available |

## Users_import.xlsx и users.csv

В образце 20 записей. В stg_users варианта 14 загружено 2. Номера записей: 2–3.

| Заголовок книги | CSV и stg_users | Назначение |
|---|---|---|
| Фамилия | last_name | customer.last_name |
| Имя | first_name | customer.first_name |
| Отчетсво | patronymic | customer.patronymic |
| Логин | login | customer.login |
| Роль | role | app_role.name |

## Orders_import.xlsx и orders.csv

В образце 30 записей. В stg_orders варианта 14 загружено 1. Номера записей: 2.

| Заголовок книги | CSV и stg_orders | Назначение |
|---|---|---|
| Номер заказа | order_id | sales_order.order_id и order_line.order_id |
| Дата заказа | ordered_at | sales_order.ordered_at |
| ФИО | full_name | sales_order.customer_id через ФИО |
| Категория | category | проверка category.name |
| Наименование товара | name | поиск product.name |
| Производство | manufacturer | поиск manufacturer.name |
| Размер | size | поиск size.label и stock_item.item_id |
| Количество | quantity | order_line.quantity |
| Цена за единицу | unit_price | order_line.unit_price |

Написание «Отчетсво» воспроизводит заголовок книги. ФИО сопоставляется по фамилии, имени и непустому отчеству ровно одного клиента. В заказе № 1 строка 2 указывает на размер 40 базовой прогулочной модели, найденной по производителю «Учебная фабрика». Заказ создаёт один заголовок и одну позицию. Пять моделей и два размера дают десять фактических позиций с остатком 19 пар. Количество и сумма покупки составляют 1 и 114,00.
