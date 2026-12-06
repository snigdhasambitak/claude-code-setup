Upgrade requests to 2.32.4 to fix credential leak on redirects

requests 2.32.2 can leak credentials when following redirects, which our security scanner flagged. Bumping to 2.32.4 picks up the upstream fix.
