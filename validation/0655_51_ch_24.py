# ----------------------------------------------------------------------------
# Validation script 0655: 51_ch_24
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The prompt log. Its numbers come from the chapter's own runs: kap .82 rounds
# the kappa that the kap block prints, and dlt .05 rounds the stable delta
# that the Mata delta block prints (both blocks rerun here from their own
# validation scripts). Row 3 reuses p03.txt with a newer LLM and a lower
# kappa, as the text says, and the columns line up under the header.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, run_script  # noqa: E402

t = block("51_ch_24")
print(t)
k = re.search(r"\s(0\.\d{4})\s+\d\.\d{4}\s+[\d.]+\s+0\.0000", run_script("51_ch_17"))
dl = re.search(r"stable\s+delta=(0\.\d+)", run_script("51_ch_22"))
check(k is not None and round(float(k.group(1)), 2) == 0.82, f"kap .82 rounds the chapter's kappa {k.group(1) if k else None}")
check(dl is not None and round(float(dl.group(1)), 2) == 0.05, f"dlt .05 rounds the stable delta {dl.group(1) if dl else None}")
rows = [l.split() for l in t.split("\n")[2:] if l.strip()]
check(rows[0][2] == rows[2][2] and rows[0][1] != rows[2][1] and float(rows[2][5]) < float(rows[0][5]),
      "row 3 reuses p03.txt with a newer LLM and a lower kappa")
hdr = t.split("\n")[1]
check(all(hdr.find(h) == t.split("\n")[2].find(rows[0][i]) for i, h in enumerate(["date", "llm", "prompt", "output"])),
      "the columns line up under the header")
print("VALIDATION PASSED: 51_ch_24")
