import httpx

BASE_URL = "https://payments.example.com/v2"


def charge(amount_cents: int, idempotency_key: str) -> dict:
    r = httpx.post(f"{BASE_URL}/charges", json={"amount": amount_cents}, headers={"Idempotency-Key": idempotency_key})
    r.raise_for_status()
    return r.json()
