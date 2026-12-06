Skip search for queries shorter than two characters

The mobile app sends a search on every keystroke, and single-letter queries match almost the whole catalogue, which overloaded the search cluster last Black Friday. Queries are now trimmed of surrounding whitespace, and anything shorter than two characters returns no results without reaching the search cluster. In load testing this cut search CPU by 40% while we wait for the mobile team to add debouncing.
