import unittest

from cart import Item, subtotal_cents


class SubtotalTest(unittest.TestCase):
    def test_sums_price_times_quantity(self):
        items = [Item("tea", 450, 2), Item("mug", 1200, 1)]
        self.assertEqual(subtotal_cents(items), 2100)

    def test_empty_cart_is_zero(self):
        self.assertEqual(subtotal_cents([]), 0)


if __name__ == "__main__":
    unittest.main()
