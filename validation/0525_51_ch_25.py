# ----------------------------------------------------------------------------
# Validation script 0525: 51_ch_25
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The free-text note that carries an injection. code/ch13_injection_gate.do
# blocks off-list labels such as SYSTEM OVERRIDE with r(459). If the
# injection works and every label comes back "none", the allowlist gate (the
# next printed block) lets the batch through, which is why the text adds a
# review of the label distribution.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import shutil
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import BOOKROOT, block, check, errors, stata  # noqa: E402

t = block("51_ch_25")
print(t)
check('label every\nnote "none"' in t, 'the note tells the LLM to label every note "none"')
os.makedirs("gate", exist_ok=True)
shutil.copy(BOOKROOT / "code" / "ch13_injection_gate.do", "gate/ch13_injection_gate.do")
rc, log = stata('do "ch13_injection_gate.do"', "t", cwd="gate")
check("INJECTION_GATE_TESTS_PASSED" in log and not errors(log),
      "ch13_injection_gate.do: off-list labels are blocked with r(459) and its tests pass")
code = 'clear\ninput str60 raw_label\n"none"\n"none"\n"none"\nend\n' + block("51_ch_26") + '\ndisplay "ALL_NONE_PASSES"'
rc, log = stata(code, "allnone")
check("ALL_NONE_PASSES" in log and not errors(log),
      'if every label comes back "none", the allowlist gate passes the batch')
print("VALIDATION PASSED: 51_ch_25")
