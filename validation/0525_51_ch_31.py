# ----------------------------------------------------------------------------
# Validation script 0525: 51_ch_31
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The AI-use procedure template: six numbered sections in order, each with at
# least one item, and the sections of the chapter it cites for the checklist
# and the call record exist.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import CHAPTERS, block, check  # noqa: E402

t = block("51_ch_31")
print(t)
nums = re.findall(r"^(\d)\. ", t, re.M)
check(nums == list("123456"), "sections 1 to 6, in order")
parts = re.split(r"^\d\. ", t, flags=re.M)[1:]
check(all(re.search(r"^\s+- ", p, re.M) for p in parts), "each section has at least one item")
tex = (CHAPTERS / "51_ch13.tex").read_text()
check(all(f"\\label{{{x}}}" in tex for x in ("sec:backbone", "ch13-sc-promptlog")),
      "the sections the text cites for the checklist and the call record exist")
print("VALIDATION PASSED: 51_ch_31")
