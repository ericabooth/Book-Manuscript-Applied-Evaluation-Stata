# ----------------------------------------------------------------------------
# Validation script 0563: 53_ch_04
# Book: LaTeXBookCode/src/chapters/53_ch15.tex (Chapter 15)
# The two package files, stata.toc and dsload.pkg. In a folder with these two
# files, dsload.ado, and dsload.sthlp, net describe shows the d lines, and
# net install copies the ado-file and its help into an empty PLUS folder.
# Without stata.toc, the same install stops with r(601) ("is not a Stata
# download directory"), as the text says Stata first looks for it.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, errors, stata  # noqa: E402

text = block("53_ch_04")
print(text)
toc = text.split("* --- dsload.pkg ---")[0].replace("* --- stata.toc ---\n", "").strip()
pkg = text.split("* --- dsload.pkg ---\n")[1].strip()
check(re.findall(r"^f (\S+)", pkg, re.M) == ["dsload.ado", "dsload.sthlp"],
      "the f lines name the ado-file and its help")
here = os.path.abspath(".")
for repo, with_toc in (("repo", True), ("repo_notoc", False)):
    os.makedirs(repo, exist_ok=True)
    if with_toc:
        open(f"{repo}/stata.toc", "w").write(toc + "\n")
    open(f"{repo}/dsload.pkg", "w").write(pkg + "\n")
    open(f"{repo}/dsload.ado", "w").write(block("53_ch_01") + "\n")
    open(f"{repo}/dsload.sthlp", "w").write(block("53_ch_02") + "\n")
    os.makedirs(f"plus_{repo}", exist_ok=True)
code = (f'sysdir set PLUS "{here}/plus_repo/"\n'
        f'net describe dsload, from("{here}/repo")\n'
        f'net install dsload, from("{here}/repo") replace\n'
        'which dsload\nconfirm file "`c(sysdir_plus)\'d/dsload.sthlp"\ndisplay "PKG_OK"')
rc, log = stata(code, "install")
check("PKG_OK" in log and not errors(log), "net install copies dsload.ado and dsload.sthlp into PLUS")
check("Distribution-Date: 20260704" in log and "load project controls and verify paths" in log,
      "net describe shows the d lines: the title and Distribution-Date")
code = (f'sysdir set PLUS "{here}/plus_repo_notoc/"\n'
        f'capture noisily net install dsload, from("{here}/repo_notoc") replace\n'
        'display "NOTOC_RC=" _rc')
rc, log = stata(code, "notoc")
check("NOTOC_RC=601" in log and "is not a Stata download directory" in log.replace("\n> ", ""),
      "without stata.toc the install stops with r(601), 'is not a Stata download directory'")
print("VALIDATION PASSED: 53_ch_04")
