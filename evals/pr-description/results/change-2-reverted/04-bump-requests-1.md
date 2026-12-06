Upgrade requests to 2.32.4 to fix credential leak on redirects

A security scanner flagged requests 2.32.2 because it can leak credentials when following redirects. This bumps requests to 2.32.4, the version with the fix.
