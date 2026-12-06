Move money formatting into its own module

The general utilities file had become a dumping ground, so the new invoice service couldn't use money formatting without pulling in everything else. Money formatting now lives in its own module, and every caller imports it from there.
