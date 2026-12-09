# ----------------------------------------------------------------------------
# Validation script 0493: 51_ch_10
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The two lines that run test_paths.do with a scratch home folder and a
# temporary folder whose name has a space. test_paths.do comes from part (c)
# of code/ch13_backbone.do, as the text says. Run as printed, the tempfile
# lands in "tmp dir", the save to ~ writes fakehome/test_paths_probe.dta, and
# the log ends with "PASS: test_paths.do finished". Without the mkdir line,
# as the text warns, the save to ~ stops with r(603).
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import pathlib
import re
import shutil
import sys

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import BOOKROOT, bash_syntax, block, check, errors, sh  # noqa: E402

text = block("51_ch_10").strip()
print(text)
ok, e = bash_syntax(text)
check(ok, "the lines are valid shell " + e)
home = os.environ.get("HOME", "")

# test_paths.do, written by part (c) of ch13_backbone.do
os.makedirs("gen/tmp", exist_ok=True)
shutil.copy(BOOKROOT / "code" / "ch13_backbone.do", "gen/ch13_backbone.do")
sh("stata-se -b do ch13_backbone.do", cwd="gen", env={"TMPDIR": str(pathlib.Path("gen/tmp").resolve()) + "/"})
blog = open("gen/ch13_backbone.log", errors="replace").read()
check(not errors(blog) and re.search(r"^DONE$", blog, re.M), "ch13_backbone.do runs without error")
m = re.search(r"^test_paths\.do is in: (.+)$", blog.replace("\n> ", ""), re.M)
check(bool(m), "it prints where test_paths.do is")
test = (pathlib.Path(m.group(1).strip()) / "test_paths.do").read_text()
check("c(tmpdir)" in test and re.search(r"^tempfile t$", test, re.M)
      and re.search(r'^save "~/test_paths_probe\.dta"', test, re.M),
      "test_paths.do prints the temporary folder, saves a tempfile, and saves a file to ~")


def run(folder, cmd):
    os.makedirs(folder, exist_ok=True)
    open(os.path.join(folder, "test_paths.do"), "w").write(test)
    sh(cmd, cwd=folder)
    lf = os.path.join(folder, "test_paths.log")
    log = open(lf, errors="replace").read() if os.path.exists(lf) else ""
    return log, log.replace("\n> ", "")


log, flat = run("as_printed", text)
check(re.search(r"^tempfile: .*tmp dir/", flat, re.M), 'the tempfile lands in "tmp dir"')
check(os.path.exists("as_printed/fakehome/test_paths_probe.dta"), "the save to ~ writes fakehome/test_paths_probe.dta")
check(re.search(r"^PASS: test_paths\.do finished$", log, re.M) and not errors(log), "PASS: test_paths.do finished")
check(not os.path.exists(os.path.join(home, "test_paths_probe.dta")), "the run's own home folder is untouched")

log, flat = run("no_mkdir", text.split("\n")[-1])
check(not re.search(r"^tempfile: .*tmp dir/", flat, re.M) and 603 in errors(log),
      "without the mkdir line, tempfiles go elsewhere and the save to ~ stops with r(603)")
print("VALIDATION PASSED: 51_ch_10")
