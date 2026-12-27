"""Stands in for last night's export from the shop: one million orders."""
with open("/tmp/orders.csv", "w") as export:
    for number in range(1_000_000):
        export.write(f"{number},{number % 90 + 10}\n")
