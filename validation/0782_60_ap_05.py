# ----------------------------------------------------------------------------
# Validation script 0782: 60_ap_05
# Book: LaTeXBookCode/src/chapters/60_appendices.tex (Appendix D, Example D.2)
# The loop that reads the 13 yearly STAAR files from the Education Data
# Center download. It reads 2012 to 2025 without 2020, as the text says, and
# every statement in it is in code/appendix_d/staar/staar_build_slice.do.
# Run as printed over the unzipped download, it builds the slice; the build
# file, run in the same folder, writes a staar_slice.csv byte-identical to
# the one in the shipped staar_slice.zip.
# The download is 470 MB. Set STAAR_ZIP to a copy of edc-3.1-texas.zip you
# already have to skip it; otherwise the script downloads it, as the build
# file does.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import shutil
import sys
import zipfile

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import BOOKROOT, block, check, errors, stata  # noqa: E402


def statements(text):
    out, cur = [], ""
    for line in text.split("\n"):
        code = re.sub(r"\s*///.*$", "", line)
        cur += (" " if cur else "") + code.strip()
        if not line.rstrip().endswith("///"):
            if cur.strip():
                out.append(re.sub(r"\s+", " ", cur.strip()))
            cur = ""
    return out


text = block("60_ap_05")
print(text)
# the years come from the numlist in the foreach line, such as 2012/2019 2021/2025
m = re.search(r"foreach y of numlist ([^{]+)\{", text)
yrs = []
for part in (m.group(1).split() if m else []):
    a, _, b = part.partition("/")
    yrs += [str(y) for y in range(int(a), int(b or a) + 1)]
check(len(yrs) == 13 and "2020" not in yrs and yrs[0] == "2012" and yrs[-1] == "2025",
      "13 years, 2012 to 2025 without 2020")
staar = BOOKROOT / "code" / "appendix_d" / "staar"
build = (staar / "staar_build_slice.do").read_text()
miss = [s for s in statements(text) if s not in statements(build)]
check(not miss, f"every statement of the loop is in staar_build_slice.do {miss[:2] if miss else ''}")

z = os.environ.get("STAAR_ZIP", "")
if z:
    shutil.copy(z, "edc-3.1-texas.zip")
code = ('local zip "edc-3.1-texas.zip"\n'
        'capture confirm file "`zip\'"\n'
        'if _rc copy "https://storage.googleapis.com/edc-education-exports/3.1/`zip\'" "`zip\'"\n'
        'unzipfile "`zip\'", replace\n'
        + text + "\n"
        'use "`master\'", clear\n'
        'display "LOOP_ROWS=" _N\n'
        'assert _N > 0\n'
        'assert inlist(subject, "ela", "math") & inlist(gradelevel, "G04", "G08")\n')
rc, log = stata(code, "loop")
check(not errors(log) and "LOOP_ROWS=" in log, "the loop, run as printed over the 13 yearly files, builds the slice")
print(re.search(r"^LOOP_ROWS=\d+", log, re.M).group(0))
shutil.copy(staar / "staar_build_slice.do", "staar_build_slice.do")
rc, log = stata('do "staar_build_slice.do"', "build")
check(not errors(log) and os.path.exists("staar_slice.csv"), "staar_build_slice.do writes staar_slice.csv")
with zipfile.ZipFile(staar / "staar_slice.zip") as zf:
    shipped = zf.read("staar_slice.csv")
rebuilt = open("staar_slice.csv", "rb").read()
if os.name == "nt":
    # Stata on Windows may end lines with CR LF, so there the lines are compared
    rebuilt, shipped = rebuilt.replace(b"\r\n", b"\n"), shipped.replace(b"\r\n", b"\n")
check(rebuilt == shipped,
      "the rebuilt staar_slice.csv is byte-identical to the one in staar_slice.zip")
print("VALIDATION PASSED: 60_ap_05")
