Make search timeout configurable via environment variable

Ops needed to raise the search timeout during the yearly sale but it was hardcoded, requiring a release to change. The timeout now reads from the SEARCH_TIMEOUT_SECONDS environment variable and still defaults to 2 seconds.
