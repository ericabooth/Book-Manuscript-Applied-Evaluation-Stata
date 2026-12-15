# ----------------------------------------------------------------------------
# Validation script 0155: 22_ch_08a
# Book: LaTeXBookCode/src/chapters/22_ch04.tex (Chapter 4)
# The sieve.py file printed in the box "Worked example: a streaming sieve run
# from Stata". It compiles, it imports only the standard library, ijson, and
# Stata's sfi module, and it matches the companion copy code/sieve.py line for
# line. Script 0156 (22_ch_08b) runs it from Stata on the CMS example file.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check  # noqa: E402

code = block("22_ch_08a")
print(code)
try:
    compile(code, "sieve.py", "exec")
    ok = True
except SyntaxError as e:
    ok, err = False, e
check(ok, "the printed sieve.py compiles")
mods = set()
for line in code.split("\n"):
    m = re.match(r"\s*import (.+)", line)
    if m:
        mods.update(x.strip() for x in m.group(1).split(","))
    m = re.match(r"\s*from (\S+) import", line)
    if m:
        mods.add(m.group(1))
print("imports:", sorted(mods))
check(mods == {"gzip", "io", "sys", "urllib.request", "ijson", "sfi"},
      "imports only the standard library, ijson, and sfi, as the box says")
comp = os.path.join(os.environ["BOOKROOT"], "code", "sieve.py")
check(os.path.exists(comp), "the companion file code/sieve.py exists")
same = open(comp).read().rstrip("\n") == code.rstrip("\n")
check(same, "code/sieve.py matches the printed file")
print("VALIDATION PASSED: 22_ch_08a")
