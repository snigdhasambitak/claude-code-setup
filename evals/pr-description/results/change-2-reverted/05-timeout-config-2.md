Make the search timeout configurable without a release

During the yearly sale, ops had no way to raise the search timeout without shipping a new release. It can now be set through an environment variable and still defaults to two seconds.
