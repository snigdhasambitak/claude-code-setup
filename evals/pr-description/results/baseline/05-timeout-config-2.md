Make search timeout configurable via environment variable

The search timeout was hardcoded at 2 seconds, so ops couldn't raise it during the yearly sale without a release. It's now read from `SEARCH_TIMEOUT_SECONDS` in the environment, defaulting to 2.
