Make the search timeout configurable through an environment variable

Ops had no way to raise the search timeout during the yearly sale without a release. The timeout can now be set with the SEARCH_TIMEOUT_SECONDS environment variable. If it isn't set, the timeout stays at 2 seconds.
