Bump requests to 2.32.4 to fix credential leak on redirects

The security scanner flagged requests 2.32.2 because it can leak credentials when it follows redirects. Upgrading to 2.32.4, which contains the fix, resolves the finding.
