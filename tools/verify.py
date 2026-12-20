"""Контроль комплекта до импорта, Python 3.9+, только стандартная библиотека."""
import csv
import hashlib
import json
from decimal import Decimal
from pathlib import Path

root = Path(__file__).resolve().parents[1]
data = root / "data/variant-14"
for line in (root / "checks/sources.sha256").read_text(encoding="utf8").splitlines():
    expected, name = line.split("  ", 1)
    if hashlib.sha256((root / name).read_bytes()).hexdigest() != expected:
        raise SystemExit("Файл изменён: " + name)
context = json.loads((data / "context.json").read_text(encoding="utf-8-sig"))
imported = {}
for name, n in context["rows"].items():
    with (data / (name + ".csv")).open(encoding="utf-8-sig", newline="") as f:
        imported[name] = list(csv.DictReader(f))
    if len(imported[name]) != n:
        raise SystemExit("Расхождение количества записей: " + name)
stock = sum(int(r["available"]) for r in imported["stock"])
qty = sum(int(r["quantity"]) for r in imported["orders"])
total = sum(int(r["quantity"]) * Decimal(r["unit_price"]) for r in imported["orders"])
if total != context["historical_order_total"] or stock != 19 or qty != 1:
    raise SystemExit("Расхождение итогов")
print(context["subject"], "— исходные файлы совпадают по SHA-256")
print("Записей:", sum(context["rows"].values()), "Остаток:", stock,
      "Продано:", qty, "Сумма:", format(total, ".2f"))
