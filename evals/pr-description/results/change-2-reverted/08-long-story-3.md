Ignore one-letter searches to protect the search cluster

The mobile app sends a search on every keystroke. One-letter queries match almost the whole catalogue and cost the most to run, and they took down the search cluster last Black Friday. Queries shorter than two characters after trimming whitespace now return no results without calling the search service, which cut search CPU by 40% in load testing.
