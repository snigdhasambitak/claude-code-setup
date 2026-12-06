Skip search for queries shorter than two characters

Single-letter queries match almost the whole catalogue, and the mobile app sending one on every keystroke took down the search cluster last Black Friday. Queries under two characters (after trimming whitespace) now return no results without hitting the cluster, which cut search CPU by 40% in load testing.
