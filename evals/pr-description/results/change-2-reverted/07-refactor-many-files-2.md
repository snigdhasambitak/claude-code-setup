Move money formatting into its own module

The shared utilities module had become a dumping ground, so the new invoice service couldn't use money formatting without pulling in everything else. Money formatting now has its own module under a clearer name, and the cart, order email and invoice code import it from there.
