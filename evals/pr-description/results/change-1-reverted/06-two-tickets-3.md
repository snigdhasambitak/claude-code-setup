SHOP-150 Always show two decimal places for totals in the finance CSV export

The finance export dropped trailing zeros from order totals, for example 19.9 instead of 19.90, and finance's spreadsheet import rejected those rows. This came from the earlier switch to storing prices in cents. Totals are now built from the whole cents and always written with exactly two decimal places.
