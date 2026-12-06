Move money formatting out of the shared utilities into its own module

The general utilities module had become a dumping ground, so anything that needed money formatting also pulled in unrelated helpers. Money formatting now lives in its own module under a clearer name, so the new invoice service can import only that.
