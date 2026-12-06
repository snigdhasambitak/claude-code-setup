Make the search timeout configurable via environment variable

Ops needed to raise the search timeout during the yearly sale but it was hardcoded, so changing it required a release. The timeout is now read from `SEARCH_TIMEOUT_SECONDS`, defaulting to 2 seconds when unset.
