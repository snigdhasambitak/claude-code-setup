SHOP-142 Reject signups without an email instead of crashing

Signups from the mobile app crashed with a KeyError when the email field was missing. Missing or blank emails now fail with a validation error saying the email is required.
