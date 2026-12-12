# ----------------------------------------------------------------------------
# Validation script 0628: 51_ch_13
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The numbers file the claims ledger writes. code/ch13_claims.do, run in an
# empty folder, writes numbers.tex identical to the printed lines. Each value
# rounds the value the ledger table computes, and a LaTeX file that inputs
# numbers.tex prints the five numbers (checked when pdflatex is available).
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import BOOKROOT, block, check, errors, stata  # noqa: E402

printed = block("51_ch_13").strip()
print(printed)
os.makedirs("run", exist_ok=True)
shutil.copy(BOOKROOT / "code" / "ch13_claims.do", "run/ch13_claims.do")
rc, log = stata('do "ch13_claims.do"', "t", cwd="run")
check(not errors(log) and "DONE" in log, "ch13_claims.do runs without error")
got = open("run/numbers.tex").read().strip() if os.path.exists("run/numbers.tex") else ""
check(got == printed, "the numbers.tex it writes is identical to the printed lines")
ledger = block("51_ch_12")
for v in ("2246.0000", "7.7669", "0.2455", "0.7043", "0.1471"):
    check(v in ledger, f"the ledger table computes {v}, which the file rounds")
if shutil.which("pdflatex") and shutil.which("pdftotext"):
    os.makedirs("latex", exist_ok=True)
    open("latex/numbers.tex", "w").write(printed + "\n")
    open("latex/t.tex", "w").write(
        "\\documentclass{article}\\begin{document}\\input{numbers.tex}"
        "N=\\numNworkers; mean=\\numwagemean; union=\\numunionshare; "
        "grade=\\numbgrade; tenure=\\numbtenure.\\end{document}\n")
    subprocess.run(["pdflatex", "-interaction=nonstopmode", "t.tex"], cwd="latex", capture_output=True)
    txt = subprocess.run(["pdftotext", "t.pdf", "-"], cwd="latex", capture_output=True, text=True).stdout
    check("N=2,246; mean=7.77; union=0.25; grade=0.70; tenure=0.15" in txt.replace("\n", " "),
          "a LaTeX file that inputs it prints N=2,246; mean=7.77; union=0.25; grade=0.70; tenure=0.15")
else:
    print("note: pdflatex or pdftotext not found; the LaTeX compile check did not run")
print("VALIDATION PASSED: 51_ch_13")
