SHOP-150 Always write two decimal places for totals in finance export

The finance CSV export wrote totals like 19.9 instead of 19.90 after prices moved to cents, and the finance team's spreadsheet import rejected those rows. Totals are now formatted directly from integer cents, so they always have exactly two decimal places.
