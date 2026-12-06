SHOP-150 Always export order totals with two decimal places

Since prices moved to cents, the finance CSV export divided by 100 and wrote totals like 19.9, which the finance team's spreadsheet import rejected. Totals are now formatted from the integer cents as a string with exactly two decimal places, e.g. 19.90.
