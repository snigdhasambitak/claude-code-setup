Make search timeout configurable via environment variable

Ops needs to raise the search timeout during the yearly sale, and before this they could only change it by shipping a release. The timeout can now be set with the SEARCH_TIMEOUT_SECONDS environment variable, and it still defaults to 2 seconds when the variable isn't set.
