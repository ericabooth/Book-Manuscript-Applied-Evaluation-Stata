# ----------------------------------------------------------------------------
# Validation script 0477: 51_ch_04
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The one-line batch run of 120_clean.do. With 120_clean.do written from the
# block before it, the line runs as printed (stata-se starts the Stata being
# validated), writes 120_clean.log, and the log shows STEP 120 PASSED with no
# error. It runs again in the same folder, and from a folder whose path has a
# space and an accent.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import bash_syntax, block, check, errors, sh  # noqa: E402

line = block("51_ch_04").strip()
print(line)
ok, e = bash_syntax(line)
check(ok, "the line is valid shell " + e)
clean = block("51_ch_03") + "\n"
for folder in ("run", "run", "spaced path é"):
    os.makedirs(folder, exist_ok=True)
    open(os.path.join(folder, "120_clean.do"), "w").write(clean)
    rc, out, err = sh(line, cwd=folder)
    lf = os.path.join(folder, "120_clean.log")
    log = open(lf, errors="replace").read() if os.path.exists(lf) else ""
    check(rc == 0 and "STEP 120 PASSED" in log and not errors(log),
          f"in '{folder}': exit {rc}, 120_clean.log written, STEP 120 PASSED, no error")
print("VALIDATION PASSED: 51_ch_04")
