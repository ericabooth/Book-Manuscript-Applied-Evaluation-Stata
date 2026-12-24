# ----------------------------------------------------------------------------
# Validation script 0761: 53_ch_11
# Book: LaTeXBookCode/src/chapters/53_ch15.tex (Chapter 15)
# The four R lines, run with Rscript from inside the deposit folder that the
# datadeposit block writes (rerun here from its own validation script). They
# run without error and print a build report with the counts the text gives.
# The next script compares their output with the printed output.
# Needs R with the haven package.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import CHAPTERS, block, check, run_script, stata_version  # noqa: E402

code = block("53_ch_11")
print(code)
check(shutil.which("Rscript") is not None, "Rscript is on PATH")
p = subprocess.run(["Rscript", "-e", 'cat(requireNamespace("haven", quietly=TRUE))'], capture_output=True, text=True)
check(p.stdout.strip() == "TRUE", "the haven package, which the last line uses, is installed")
run_script("53_ch_08")
dep = "dep_53_ch_08/nlsw88_deposit"
lines = [l for l in code.split("\n") if l.strip()]
# print each value the way R's console does
body = "\n".join(lines[:1] + [f"print({l.split('#')[0].strip()})" for l in lines[1:]])
open(os.path.join(dep, "_check.R"), "w").write(body + "\n")
p = subprocess.run(["Rscript", "--vanilla", "_check.R"], cwd=dep, capture_output=True, text=True)
print(p.stdout)
check(p.returncode == 0, "the R lines run without error " + p.stderr[-300:])
open("r_output.txt", "w").write(p.stdout + p.stderr)
tex = (CHAPTERS / "53_ch15.tex").read_text()
m = re.search(r"\\texttt\{setup: built nlsw88\}, with the counts behind it: ([\d{},]+) observations, "
              r"(\d+) variables, (\d+) variable labels, (\d+) value labels, and (\d+) characteristics", tex)
check(m is not None, "the text gives the counts of the build report")
report = ("setup: built nlsw88 ({} obs, {} vars, {} variable labels, {} value labels, {} characteristics)"
          .format(*(re.sub(r"\D", "", g) for g in m.groups())))
if stata_version() >= 18:
    check(report in p.stdout + p.stderr, f"the build report has the counts in the text: {report}")
else:
    # older releases ship an older nlsw88 (the book says so): its dataset note
    # adds a characteristic, so only the counts before it must match
    check(report.rsplit(",", 1)[0] in p.stdout + p.stderr,
          f"the build report matches the text up to the characteristics count: {report.rsplit(',', 1)[0]}")
print("VALIDATION PASSED: 53_ch_11")
