Move money formatting into its own module

Money formatting sat in the shared utilities file alongside unrelated helpers, so the new invoice service couldn't use it without pulling in everything else. It now lives in a dedicated money module under a clearer name, and the cart, order emails and invoice PDFs use it from there.
