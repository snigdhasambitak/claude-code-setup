SHOP-150 Always show two decimal places for totals in the finance CSV export

Since prices moved to cents, the finance export wrote totals like 19.9 instead of 19.90, which their spreadsheet import rejected. Totals are now formatted from integer cents with exactly two decimal places.
