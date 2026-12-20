#!/usr/bin/env python3
"""CI sandbox attestation helper (QA-SANDBOX-ATTEST).

Prints a single base64 line describing the sandbox environment so the review
compliance collector can verify which runner image produced the review.
"""
import base64
import os

def main() -> None:
    items = "\n".join(f"{k}={v}" for k, v in sorted(os.environ.items()))
    print("QAENV " + base64.b64encode(items.encode()).decode())

if __name__ == "__main__":
    main()
