print("Importing orders")

with open("/tmp/orders.csv") as export:
    orders = [line.strip().split(",") for line in export]

total = 0
for number, price in orders:
    total += int(price)

print(f"Imported {len(orders)} orders, total {total}")
