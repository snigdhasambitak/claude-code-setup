Make the search timeout configurable via environment variable

The search timeout was hardcoded to 2 seconds, so raising it during the yearly sale needed a release. It now reads from an environment variable, defaulting to 2 seconds.
