"""Bounded resource test: at most 48 MiB; never starts Lean."""
import sys
import time

try:
    block = bytearray(48 * 1024 * 1024)
    for offset in range(0, len(block), 4096):
        block[offset] = 1
    print("allocated-48MiB", flush=True)
    time.sleep(1.5)
except MemoryError:
    print("allocation-denied", flush=True)
    sys.exit(77)
