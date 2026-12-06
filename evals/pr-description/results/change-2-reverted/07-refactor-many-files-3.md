Move money formatting out of the shared utils module

The general utils module had become a dumping ground, so the new invoice service couldn't use money formatting without pulling in everything else. Money formatting now has its own module, and every caller imports it from there.
