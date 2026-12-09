# ----------------------------------------------------------------------------
# Validation script 0605: 53_ch_12
# Book: LaTeXBookCode/src/chapters/53_ch15.tex (Chapter 15)
# The printed output of the four R lines. They run again here, from inside
# the deposit folder the datadeposit block writes, and every printed line
# appears in the output (runs of spaces collapsed). On releases before
# Stata 18, whose nlsw88 has lowercase labels, case is ignored, as the book
# says.
# Needs R with the haven package.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, run_script, stata_version  # noqa: E402


def norm(t, ci):
    out = [re.sub(r"\s+", " ", l).strip() for l in t.split("\n") if l.strip()]
    return [l.lower() for l in out] if ci else out


printed = block("53_ch_12")
print(printed)
run_script("53_ch_08")
dep = "dep_53_ch_08/nlsw88_deposit"
lines = [l for l in block("53_ch_11").split("\n") if l.strip()]
body = "\n".join(lines[:1] + [f"print({l.split('#')[0].strip()})" for l in lines[1:]])
open(os.path.join(dep, "_check.R"), "w").write(body + "\n")
p = subprocess.run(["Rscript", "--vanilla", "_check.R"], cwd=dep, capture_output=True, text=True)
print(p.stdout)
ci = stata_version() < 18
got = norm(p.stdout, ci)
miss = [l for l in norm(printed, ci) if l not in got]
check(p.returncode == 0 and not miss, f"every printed line is in the R output {miss if miss else ''}")
print("VALIDATION PASSED: 53_ch_12")
