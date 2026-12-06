SHOP-150 Always show two decimal places for totals in finance export

Since prices moved to cents, the finance export wrote totals like 19.9 instead of 19.90, and the finance team's spreadsheet import rejected those rows. Totals are now built from whole cents with exactly two decimal places, so they no longer go through floating-point division.
