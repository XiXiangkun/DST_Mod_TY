import zipfile
import os
import re
import struct

p = os.path.join(os.path.dirname(__file__), "anim", "ty_folk_houses.zip")
print("path", p, "exists", os.path.exists(p))
z = zipfile.ZipFile(p)
names = z.namelist()
print("TOTAL", len(names))
for n in names:
    print(n)

# Try to pull readable strings that look like symbol/layer names from build.bin / anim.bin
for candidate in names:
    low = candidate.lower()
    if not (low.endswith(".bin") or low.endswith(".build") or "build" in low or "anim" in low):
        continue
    data = z.read(candidate)
    # extract ascii-ish strings
    strings = re.findall(rb"[ -~]{3,64}", data)
    interesting = []
    for s in strings:
        t = s.decode("ascii", errors="ignore")
        if re.search(r"snow|idle|house|folk", t, re.I):
            interesting.append(t)
    print("---", candidate, "size", len(data), "hits", len(interesting))
    for t in interesting[:100]:
        print(" ", t)
