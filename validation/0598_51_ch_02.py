# ----------------------------------------------------------------------------
# Validation script 0598: 51_ch_02
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The traps log. Each of its three entries is run:
#   batch exit code: stata-se -b exits 0 even after an error, and the log
#                    shows the r(#); line;
#   tempfile scope:  a tempfile made inside a program is gone when the
#                    program ends; one made by the caller and passed down
#                    survives;
#   option names:    syntax option PLOT2STyle accepts plot2style on Stata 19
#                    and stops with r(198) on Stata 16.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import block, check, errors, sh, stata, stata_version  # noqa: E402

t = block("51_ch_02")
print(t)
ver = stata_version()

# batch exit code
open("err.do", "w").write('display "before"\nthis_is_not_a_command\ndisplay "after"\n')
rc, out, err = sh("stata-se -b do err.do")
log = open("err.log").read() if os.path.exists("err.log") else ""
check(rc == 0 and 199 in errors(log) and "after" not in log.split("this_is_not_a_command")[-1],
      f"stata-se -b exits {rc} after r(199); only the log shows the error")

# tempfile scope
code = ("capture program drop mk\nprogram define mk, rclass\n    tempfile f\n"
        "    sysuse auto, clear\n    save \"`f'\"\n    return local f \"`f'\"\nend\n"
        "mk\nlocal f \"`r(f)'\"\ncapture confirm file \"`f'\"\nassert _rc == 601\n"
        "capture program drop mk2\nprogram define mk2\n    args path\n    sysuse auto, clear\n"
        "    save \"`path'\"\nend\ntempfile g\nmk2 \"`g'\"\nconfirm file \"`g'\"\n"
        "display \"TEMPFILE_SCOPE_OK\"")
rc, log = stata(code, "tmpscope")
check("TEMPFILE_SCOPE_OK" in log and not errors(log),
      "a program's tempfile is erased when it ends; the caller's tempfile survives")

# option names
code = ("capture program drop optdemo\nprogram define optdemo\n    syntax , [PLOT2STyle]\n"
        "    display as text \"option accepted\"\nend\ncapture noisily optdemo, plot2style\n"
        "display \"RC=\" _rc")
rc, log = stata(code, "optname")
m = re.search(r"^RC=(\d+)", log, re.M)
got = int(m.group(1)) if m else None
if ver >= 19:
    check(got == 0, f"Stata {ver}: PLOT2STyle accepts plot2style (rc {got})")
elif ver < 17:
    check(got == 198, f"Stata {ver}: PLOT2STyle does not accept plot2style, r(198) (rc {got})")
else:
    print(f"note: Stata {ver} gives rc {got} for plot2style")
print("VALIDATION PASSED: 51_ch_02")
