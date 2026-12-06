Skip search for queries shorter than two characters

The mobile app searches on every keystroke, and single-letter queries match nearly the whole catalogue, which overloaded the search cluster last Black Friday. Queries under two characters (after trimming whitespace) now return no results without hitting the cluster, cutting search CPU by 40% in load testing.
