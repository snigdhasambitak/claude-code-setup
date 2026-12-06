Upgrade requests to 2.32.4 to fix credential leak on redirects

A security scanner flagged requests 2.32.2 for leaking credentials when following redirects. Bumping to 2.32.4 picks up the upstream fix.
