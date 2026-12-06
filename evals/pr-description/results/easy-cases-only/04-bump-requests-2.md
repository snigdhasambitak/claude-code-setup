Upgrade requests to 2.32.4 to fix credential leak on redirects

requests 2.32.2 could leak credentials when following redirects, which a security scanner flagged. Bumping to 2.32.4 picks up the upstream fix.
