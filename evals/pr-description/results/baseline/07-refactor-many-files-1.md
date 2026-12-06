Move money formatting out of utils into its own module

Money formatting was buried in the general-purpose utils module, so anything needing it, like the new invoice service, had to import the whole grab-bag. It now lives in a dedicated money module, and `money_fmt` is renamed to `format_cents`, so code still importing `shop.utils.money_fmt` will need updating.
