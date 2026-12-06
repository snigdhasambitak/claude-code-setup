from dataclasses import dataclass


@dataclass
class Item:
    sku: str
    unit_price_cents: int
    quantity: int


def subtotal_cents(items: list[Item]) -> int:
    return sum(i.unit_price_cents * i.quantity for i in items)
