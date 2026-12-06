Upgrade requests to 2.32.4 to stop leaking credentials on redirects

A security scanner flagged requests 2.32.2 because it can leak credentials when it follows redirects. This bumps it to 2.32.4, which has the fix.
