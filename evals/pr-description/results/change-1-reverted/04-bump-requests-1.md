Upgrade requests to 2.32.4 to fix credential leak on redirects

A security scanner flagged the pinned version of requests for leaking credentials when following redirects. This bumps the HTTP client library to the patched release.
