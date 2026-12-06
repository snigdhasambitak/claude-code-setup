SHOP-150 Always show two decimal places for order totals in the finance CSV export

The finance CSV export showed totals like 19.9 instead of 19.90, so the finance team's spreadsheet import rejected the file. This started when prices moved to cents. Totals are now written as exact amounts with two decimal places, without converting through floating point.
