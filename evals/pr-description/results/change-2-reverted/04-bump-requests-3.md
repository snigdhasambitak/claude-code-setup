Upgrade requests to 2.32.4 to fix credential leak on redirects

A security scanner flagged requests 2.32.2 because it can leak credentials when following redirects. This bumps it to 2.32.4, which contains the fix.
