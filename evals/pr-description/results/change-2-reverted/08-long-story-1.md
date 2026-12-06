Ignore one-character search queries to protect the search cluster

Last Black Friday the search cluster went down because the mobile app sends a search on every keystroke, and single-letter queries match almost the whole catalogue, which makes them the most expensive kind. Searches with fewer than two characters (after trimming spaces) now return no results without reaching the search service. In load testing this cut search CPU by 40%, and it protects the cluster until the mobile app adds debouncing.
