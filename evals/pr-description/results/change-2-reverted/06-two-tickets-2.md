SHOP-150 Always show two decimal places for totals in the finance export

Order totals in the finance export dropped trailing zeros after prices moved to cents, so 19.90 showed as 19.9 and the finance spreadsheet import rejected it. Totals are now built straight from the cent amount and always have two decimal places.
