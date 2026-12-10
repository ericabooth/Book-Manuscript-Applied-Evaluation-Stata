# ----------------------------------------------------------------------------
# Validation script 0596: 51_ch_01
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The analysis checklist. Its numbers and steps are checked against Stata:
# nlsw88 has 2,246 rows; 757 have wage < 5; the 200_model regression runs.
# The 120_clean step matches 120_clean.do, the next printed block, and the
# status column lines up.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, errors, stata  # noqa: E402

t = block("51_ch_01")
print(t)
check("loaded 2,246 rows from nlsw88" in t and "asserted N=757" in t
      and "regress wage grade tenure" in t, "the checklist names the three steps")
rc, log = stata("sysuse nlsw88, clear\nassert _N == 2246\ncount if wage < 5\nassert r(N) == 757\n"
                "regress wage grade tenure\ndisplay \"CHECKLIST_OK\"", "checklist")
check("CHECKLIST_OK" in log and not errors(log),
      "nlsw88 has 2,246 rows, 757 with wage < 5, and regress wage grade tenure runs")
b3 = block("51_ch_03")
check("wage < 5" in b3 and "assert r(N) == 757" in b3 and "120_clean.do" in b3,
      "the 120_clean step matches 120_clean.do in the next block")
cols = {l.find("DONE") if "DONE" in l else l.find("PENDING") for l in t.split("\n")
        if "DONE" in l or "PENDING" in l}
check(len(cols) == 1, "the status column lines up")
print("VALIDATION PASSED: 51_ch_01")
