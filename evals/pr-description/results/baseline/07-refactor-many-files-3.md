Move money formatting into its own module

Money formatting lived in the catch-all utils module, so the invoice service couldn't import it without pulling in unrelated helpers. It now has a dedicated module, the formatter is renamed to make clear it takes cents, and all callers are updated.
