# ----------------------------------------------------------------------------
# Validation script 0612: 51_ch_06
# Book: LaTeXBookCode/src/chapters/51_ch13.tex (Chapter 13)
# The launcher that runs four bootstrap chunks at once. As the text says:
# run ch13_parallel.do once to write boot_worker.do and boot_combine.do, change
# to the folder it prints, launch the printed loop there (stata-se starts the
# Stata being validated), then run boot_combine.do. Checks: the four workers
# ran at the same time, each chunk log says "chunk <t> done: 250 replicates,
# seed 100<t>", and boot_combine.do prints the result of the sequential run,
# reps=1000 SE=0.019 95%CI=[0.112, 0.187].
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import pathlib
import re
import shutil
import sys
import time

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import BOOKROOT, bash_syntax, block, check, errors, sh  # noqa: E402

text = block("51_ch_06")
print(text)
ok, e = bash_syntax(text)
check(ok, "the loop is valid shell " + e)

tmp = pathlib.Path("tmp").resolve()
tmp.mkdir(exist_ok=True)
env = {"TMPDIR": str(tmp) + "/"}
shutil.copy(BOOKROOT / "code" / "ch13_parallel.do", "ch13_parallel.do")
rc, out, err = sh("stata-se -b do ch13_parallel.do", env=env)
plog = open("ch13_parallel.log", errors="replace").read()
check(not errors(plog) and re.search(r"^DONE$", plog, re.M), "ch13_parallel.do runs without error")
m = re.search(r"^boot_worker\.do and boot_combine\.do are in: (.+)$", plog.replace("\n> ", ""), re.M)
check(bool(m), "it prints the folder that holds the two files")
d = pathlib.Path(m.group(1).strip())
check((d / "boot_worker.do").exists() and (d / "boot_combine.do").exists()
      and not os.path.exists("boot_worker.do"),
      "boot_worker.do and boot_combine.do are in that folder, not the folder it ran from")
# the sequential chunks leave their logs behind; clear them so every log read
# below comes from the parallel launch
for f in list(d.glob("boot_[0-9]*.*")) + [d / "boot_worker.log"]:
    if f.exists():
        f.unlink()

rc, out, err = sh(text, cwd=d, env=env)
opened, closed = [], []
for t in (1, 2, 3, 4):
    lg = d / f"boot_{t}.log"
    txt = lg.read_text(errors="replace") if lg.exists() else ""
    check(re.search(rf"^chunk {t} done: 250 replicates, seed {1000 + t}$", txt, re.M) and not errors(txt),
          f"boot_{t}.log: chunk {t} done: 250 replicates, seed {1000 + t}")
    for lst, lab in ((opened, "opened"), (closed, "closed")):
        mm = re.search(rf"^\s*{lab} on:\s+(.+)$", txt, re.M)
        if mm:
            lst.append(time.mktime(time.strptime(mm.group(1).strip(), "%d %b %Y, %H:%M:%S")))
check(len(opened) == 4 and len(closed) == 4 and max(opened) <= min(closed),
      "the four workers ran at the same time (every chunk log opened before any closed)")

rc, out, err = sh("stata-se -b do boot_combine.do", cwd=d, env=env)
clog = (d / "boot_combine.log").read_text(errors="replace")
mm = re.search(r"^reps=.*$", clog, re.M)
print(mm.group(0) if mm else "no reps= line")
check(re.search(r"^reps=1000\s+SE=0\.019\s+95%CI=\[0\.112, 0\.187\]", clog, re.M) and not errors(clog),
      "boot_combine.do gives the sequential run's result: reps=1000 SE=0.019 95%CI=[0.112, 0.187]")
print("VALIDATION PASSED: 51_ch_06")
