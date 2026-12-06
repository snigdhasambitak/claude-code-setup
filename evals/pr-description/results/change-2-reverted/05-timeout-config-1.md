Make search timeout configurable via environment variable

Ops needs to raise the search timeout during the yearly sale, and doing that used to require a release. The timeout can now be set through an environment variable, and it still defaults to 2 seconds if the variable isn't set.
