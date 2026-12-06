Make search timeout configurable via environment variable

Ops had no way to raise the search timeout during the yearly sale without shipping a release. The timeout now reads from SEARCH_TIMEOUT_SECONDS in the environment, defaulting to 2 seconds.
