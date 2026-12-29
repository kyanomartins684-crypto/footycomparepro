#!/usr/bin/env python3
import sys, struct

ICNS = "/tmp/footycompare-dd/Build/Products/Debug/FootyComparePro.app/Contents/Resources/AppIcon.icns"

data = open(ICNS, "rb").read()
print("file bytes", len(data))

off = 0
magic_at = None
for i in range(0, min(len(data), 4096), 4):
    if data[i:i+4] == b"ICNS":
        magic_at = i
        break
if magic_at is None:
    print("no ICNS magic found in first 4KB")
    sys.exit(2)
data = data[magic_at:]
assert data[:4] == b"ICNS"

pos = 4
entries = []
while pos + 8 <= len(data):
    hdr = struct.unpack(">I", data[pos:pos+4])[0]
    kind = struct.unpack(">I", data[pos+4:pos+8])[0]
    entries.append((kind, hdr))
    pos += 8 + hdr
    if pos > len(data):
        break

print("entry count", len(entries))
for k, s in entries:
    print("  kind", hex(k), "size", s)

# Find largest single-image entry (real pixel cache)
largest = 0
for k, s in entries:
    # skip container families that are not pixel data
    if k in (0x6963,):  # 'icns'
        continue
    largest = max(largest, s)
print("largest image entry bytes", largest)
print("OK: layered icon built into app bundle" if entries else "empty icns")
