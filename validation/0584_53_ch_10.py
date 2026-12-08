# ----------------------------------------------------------------------------
# Validation script 0584: 53_ch_10
# Book: LaTeXBookCode/src/chapters/53_ch15.tex (Chapter 15)
# The deposit folder tree. The datadeposit block, rerun here from its own
# validation script, writes every file the tree draws, and the notes beside
# two of them hold: the value-label table has .d "Don't know", and the
# characteristics table has the question wording.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import pathlib
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, run_script  # noqa: E402

printed = block("53_ch_10")
print(printed)
names = [l.split()[0] for l in printed.split("\n")[1:] if l.strip()]
run_script("53_ch_08")
root = pathlib.Path("dep_53_ch_08/nlsw88_deposit")
check(root.is_dir(), "the datadeposit block writes nlsw88_deposit/")
have = {p.name + ("/" if p.is_dir() else "") for p in root.rglob("*")}
miss = [n for n in names if n not in have]
check(not miss, f"every file and folder the tree draws exists {miss if miss else ''}")
extra = sorted(h for h in have if h not in names)
print("not drawn:", extra if extra else "nothing")
vl = (root / "metadata" / "nlsw88_valuelabels.csv").read_text()
ch = (root / "metadata" / "nlsw88_chars.csv").read_text()
check("Don't know" in vl, 'nlsw88_valuelabels.csv has .d "Don\'t know"')
check("Are you covered by a union contract at work?" in ch, "nlsw88_chars.csv has the question wording")
print("VALIDATION PASSED: 53_ch_10")
