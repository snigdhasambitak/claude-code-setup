Reject search queries shorter than two characters

The mobile app sends a search on every keystroke, and single-letter queries match almost the whole catalogue. Last Black Friday they took down the search cluster. Queries shorter than two characters, ignoring surrounding whitespace, now return no results without reaching the search service, which cut search CPU by 40% in load testing.
