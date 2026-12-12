# ----------------------------------------------------------------------------
# Validation script 0712: 53_ch_02
# Book: LaTeXBookCode/src/chapters/53_ch15.tex (Chapter 15)
# The help file dsload.sthlp. Written beside dsload.ado (the block before
# it), it renders with its title, syntax, and example; its three example
# lines, run as printed in a folder without data.dta, make data.dta and load
# it with verify. The abbreviations it shows, c:ontrols() and v:erify, match
# the syntax line of dsload.ado.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, errors, stata  # noqa: E402

text = block("53_ch_02")
print(text)
ado = block("53_ch_01")
open("dsload.sthlp", "w").write(text + "\n")
open("dsload.ado", "w").write(ado + "\n")
example = re.findall(r"^\{p\}\{cmd:\. (.+)\}\{p_end\}$", text, re.M)
check(len(example) == 3, f"the help prints three example lines: {example}")
code = ('translate dsload.sthlp dsload.txt, translator(smcl2log) replace\n'
        'clear\nadopath ++ "`c(pwd)\'"\n'
        'capture confirm file data.dta\nassert _rc == 601\n'
        + "\n".join(example) + '\nassert _N == 74\ndisplay "SMCL_OK"')
rc, log = stata(code, "help")
check("SMCL_OK" in log and not errors(log),
      "its example lines, run as printed in a folder without data.dta, make data.dta and load it with verify")
txt = re.sub(r"\s+", " ", open("dsload.txt", errors="replace").read()) if os.path.exists("dsload.txt") else ""
for w in ["dsload -- load project controls, verify", "dsload using datafile", "controls(file)",
          "sysuse auto, clear", "save data.dta, replace", "dsload using data.dta, verify"]:
    check(w in txt, f"the rendered help shows: {w}")
syn = next((l for l in ado.split("\n") if l.strip().startswith("syntax ")), "")
check("{cmdab:c:ontrols(}" in text and re.search(r"\bControls\(string\)", syn)
      and "{cmdab:v:erify}" in text and re.search(r"\bVerify\b", syn),
      "c:ontrols() and v:erify match Controls(string) and Verify in the syntax line")
print("VALIDATION PASSED: 53_ch_02")
