Move money formatting out of utils into its own module

Money formatting lived in the catch-all utils module, so importing it pulled in unrelated code. It now has a dedicated module that the invoice service and other callers can import on its own, and the function is renamed to say it formats cents.
