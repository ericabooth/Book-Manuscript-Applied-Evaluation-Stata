# ----------------------------------------------------------------------------
# Validation script 0485: 51_ch_07
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The parallel test harness. In a test folder with one do-file that passes and
# one that fails, the printed loop runs them at once (stata-se starts the
# Stata being validated) and prints "pass a_ok.do" and "FAIL b_bad.do". The
# failing do-file still exits 0, so only its log shows the failure.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import bash_syntax, block, check, sh  # noqa: E402

text = block("51_ch_07")
print(text)
ok, e = bash_syntax(text)
check(ok, "the harness is valid shell " + e)
os.makedirs("tests", exist_ok=True)
open("tests/a_ok.do", "w").write('sysuse auto, clear\nassert _N == 74\ndisplay "fine"\n')
open("tests/b_bad.do", "w").write("sysuse auto, clear\nassert _N == 75\n")
rc, out, err = sh(text, cwd="tests")
print(out)
check(out.split("\n")[:2] == ["pass a_ok.do", "FAIL b_bad.do"],
      "it flags a_ok.do as passing and b_bad.do as failing")
rc, out, err = sh("stata-se -b do b_bad.do", cwd="tests")
check(rc == 0, f"the failing do-file exits {rc}, so only its log shows the failure")
print("VALIDATION PASSED: 51_ch_07")
