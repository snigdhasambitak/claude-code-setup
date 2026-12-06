Make the search timeout configurable through an environment variable

The search timeout was fixed in code, so raising it during the yearly sale needed a release. Ops can now set SEARCH_TIMEOUT_SECONDS in the environment, and the timeout stays at 2 seconds when it isn't set.
