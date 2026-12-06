SHOP-150 Always show two decimal places for totals in the finance export

Since prices moved to cents, the finance export dropped trailing zeros from order totals, so 19.90 appeared as 19.9 and the finance team's spreadsheet import rejected the file. Totals are now built directly from the cents value and always have exactly two decimal places.
