# ----------------------------------------------------------------------------
# Validation script 0753: 53_ch_13
# Book: LaTeXBookCode/src/chapters/53_ch15.tex (Chapter 15)
# The four Python lines, run from inside the deposit folder the datadeposit
# block writes. The data load (2,246 rows, 9 columns), the third line returns
# the union question's wording, and the fourth returns
# {0: 'Nonunion', 1: 'Union', '.d': "Don't know"}, as the text says (in
# lowercase on releases before Stata 18, whose nlsw88 has lowercase labels).
# Needs a Python 3 with pandas: PANDAS_PYTHON if set, else the first of
# VALIDATION_PYTHON and python3 that can import pandas.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import subprocess
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, run_script, stata_version  # noqa: E402

code = block("53_ch_13").strip().split("\n")
print("\n".join(code))
def has_pandas(exe):
    try:
        return subprocess.run([exe, "-I", "-c", "import pandas"], capture_output=True).returncode == 0
    except OSError:
        return False


# sys.executable is the Python running this script ("python" on Windows, where
# a python3 command may be missing or only the Microsoft Store stub)
tries = [x for x in (os.environ.get("PANDAS_PYTHON"), os.environ.get("VALIDATION_PYTHON"),
                     sys.executable, "python3") if x]
if os.environ.get("PANDAS_PYTHON"):
    tries = tries[:1]
py = next((x for x in tries if has_pandas(x)), None)
check(py is not None, "a Python that can import pandas (set PANDAS_PYTHON); tried " + ", ".join(tries))
print(f"Python with pandas: {py}")
run_script("53_ch_08")
dep = "dep_53_ch_08/nlsw88_deposit"
script = "\n".join(code[:2] + ["print(len(df), df.shape[1])", f"print(repr({code[2]}))", f"print({code[3]})"])
open(os.path.join(dep, "_check.py"), "w").write(script + "\n")
p = subprocess.run([py, "-I", "_check.py"], cwd=dep, capture_output=True, text=True)
print(p.stdout)
out = p.stdout.strip().split("\n")
check(p.returncode == 0 and len(out) >= 3, "the lines run without error " + p.stderr[-300:])
check(out[-3].strip() == "2246 9", "the data load: 2,246 rows, 9 columns")
check("Are you covered by a union contract at work?" in out[-2], "the third line returns the union question's wording")
want = "{0: 'Nonunion', 1: 'Union', '.d': \"Don't know\"}"
if stata_version() < 18:
    want = want.replace("Nonunion", "nonunion").replace("'Union'", "'union'")
check(out[-1].strip() == want, f"the fourth line returns {want}")
print("VALIDATION PASSED: 53_ch_13")
