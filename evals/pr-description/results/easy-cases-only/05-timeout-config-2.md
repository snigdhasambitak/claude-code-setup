Make search timeout configurable via environment variable

Ops could not raise the search timeout during the yearly sale without shipping a release. The timeout now reads from the SEARCH_TIMEOUT_SECONDS environment variable and still defaults to 2 seconds.
