#!/usr/bin/env python3
"""Generate DES test vectors using PyCryptodome as the reference model.

Run from the repository root:  python3 py/gen_vectors.py
Each line of vectors/des_vectors.txt is: key plaintext ciphertext (hex).
"""
import random
from Crypto.Cipher import DES

COUNT = 100
rng = random.Random(2026)  # fixed seed, so the file is reproducible
cases = [(0x133457799BBCDFF1, 0x0123456789ABCDEF)]
cases += [(rng.getrandbits(64), rng.getrandbits(64)) for _ in range(COUNT - 1)]

with open("vectors/des_vectors.txt", "w", newline="\n") as f:
    for key, pt in cases:
        cipher = DES.new(key.to_bytes(8, "big"), DES.MODE_ECB)
        ct = cipher.encrypt(pt.to_bytes(8, "big")).hex()
        f.write(f"{key:016x} {pt:016x} {ct}\n")
print(f"wrote {len(cases)} vectors")
