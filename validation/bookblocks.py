"""Helpers for the validation scripts written in Python.

block(id)     the text of a printed block, read from the book source. The id is
              the first five characters of the chapter file name and the
              block's place in that file: "51_ch_04" is the fourth verbatim
              block of 51_ch13.tex. A block added later carries its own id
              in a "% blockid: 51_ch_05a" comment just above it and is not
              counted, so the numbers of the other blocks do not change.
stata(code)   runs Stata code in batch mode in the current folder, with HOME
              set to that folder, and returns (exit status, log text).
errors(log)   the r(#) codes in a log, in order.
check(ok, msg) prints msg and stops with VALIDATION FAILED when ok is false.
sh(cmd)       runs a shell command line as printed, with a stata-se on PATH
              that starts $STATA, and returns (exit status, stdout, stderr).
              On Windows, sh() and bash_syntax() end the script with
              VALIDATION SKIPPED, since the book's shell blocks are for macOS
              and Linux.
run_script(id) runs another validation do-file (the one for block id) in a
              folder of its own and returns its log, for checks that need the
              output of an earlier block.
"""
import os
import pathlib
import re
import subprocess
import sys

BOOKROOT = pathlib.Path(os.environ.get("BOOKROOT", ""))
if not (BOOKROOT / "LaTeXBookCode").is_dir():
    print("VALIDATION FAILED: set BOOKROOT to the book repository folder")
    sys.exit(1)
CHAPTERS = BOOKROOT / "LaTeXBookCode" / "src" / "chapters"
STATA = os.environ.get("STATA", "stata-mp")
# batch mode: -b on macOS and Linux, /e on Windows ([GSW] B.5)
BATCH = "/e" if os.name == "nt" else "-b"
# Stata's package folders, moved into the folder the code runs in. On macOS and
# Linux, HOME already moves them; Stata for Windows does not take them from HOME.
SYSDIR = ('sysdir set PLUS "`c(pwd)\'/ado/plus/"\n'
          'sysdir set PERSONAL "`c(pwd)\'/ado/personal/"\n'
          'sysdir set OLDPLACE "`c(pwd)\'/ado/"\n')


def _empty_profiles(d):
    # an empty profile.do and sysprofile.do, so that no personal one runs there
    for n in ("profile.do", "sysprofile.do"):
        if not (d / n).exists():
            (d / n).touch()


def _blocks(stem):
    lines = (CHAPTERS / f"{stem}.tex").read_text().split("\n")
    out, i, k = {}, 0, 0
    while i < len(lines):
        if lines[i].strip().startswith("\\begin{verbatim}"):
            j = i + 1
            while not lines[j].strip().startswith("\\end{verbatim}"):
                j += 1
            mark = [m.group(1) for l in lines[max(0, i - 4):i]
                    for m in [re.search(r"%\s*blockid:\s*(\S+)", l)] if m]
            if mark:
                bid = mark[-1]
            else:
                k += 1
                bid = f"{stem[:5]}_{k:02d}"
            out[bid] = "\n".join(lines[i + 1:j])
            i = j
        i += 1
    return out


def block(bid):
    prefix = bid[:5]
    stems = [p.stem for p in CHAPTERS.glob(prefix + "*.tex")]
    if len(stems) != 1:
        check(False, f"no single chapter file for {bid}: {stems}")
    blocks = _blocks(stems[0])
    if bid not in blocks:
        check(False, f"no printed block {bid} in {stems[0]}.tex")
    return blocks[bid]


def stata(code, name="t", cwd="."):
    cwd = pathlib.Path(cwd).resolve()
    for sub in ("ado/plus", "ado/personal"):
        (cwd / sub).mkdir(parents=True, exist_ok=True)
    (cwd / f"{name}.do").write_text(SYSDIR + code + "\n")
    _empty_profiles(cwd)
    env = dict(os.environ, HOME=str(cwd))
    r = subprocess.run([STATA, BATCH, "do", f"{name}.do"], cwd=cwd, env=env,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    log = cwd / f"{name}.log"
    return r.returncode, (log.read_text(errors="replace") if log.exists() else "")


def errors(log):
    return [int(x) for x in re.findall(r"^r\((\d+)\);", log, re.M)]


def check(ok, msg):
    print(("ok:   " if ok else "FAIL: ") + msg)
    if not ok:
        print("VALIDATION FAILED")
        sys.exit(1)


def stata_version():
    rc, log = stata('display "VER=" c(stata_version)', "ver")
    m = re.search(r"^VER=([\d.]+)", log, re.M)
    return float(m.group(1)) if m else 0.0


def shim_path():
    """A folder holding a stata-se that starts $STATA, put first on PATH.
    The book's shell blocks call stata-se, the edition it assumes."""
    d = pathlib.Path("shim").resolve()
    d.mkdir(exist_ok=True)
    f = d / "stata-se"
    f.write_text('#!/bin/bash\nexec "%s" "$@"\n' % STATA)
    f.chmod(0o755)
    return f"{d}{os.pathsep}{os.environ.get('PATH', '')}"


def _unix_only():
    if os.name == "nt":
        print("VALIDATION SKIPPED: the block is a shell command line for macOS and Linux")
        sys.exit(0)


def sh(cmd, cwd=".", env=None, timeout=3600):
    _unix_only()
    e = dict(os.environ, PATH=shim_path())
    e.update(env or {})
    # the folder a block may start Stata in gets an empty profile.do
    if pathlib.Path(cwd).is_dir():
        _empty_profiles(pathlib.Path(cwd))
    p = subprocess.run(["bash", "-c", cmd], cwd=cwd, env=e, capture_output=True,
                       text=True, timeout=timeout)
    return p.returncode, p.stdout, p.stderr


def bash_syntax(text):
    _unix_only()
    p = subprocess.run(["bash", "-n"], input=text + "\n", capture_output=True, text=True)
    return p.returncode == 0, p.stderr.strip()


def run_script(bid):
    here = pathlib.Path(__file__).resolve().parent
    f = [x for x in here.glob(f"[0-9][0-9][0-9][0-9]_{bid}.do")]
    if len(f) != 1:
        check(False, f"no validation script for {bid}")
    d = pathlib.Path(f"dep_{bid}").resolve()
    d.mkdir(exist_ok=True)
    (d / f[0].name).write_text(f[0].read_text())
    for c in here.glob(f[0].stem + ".*.txt"):  # expected output, earlier blocks
        (d / c.name).write_text(c.read_text())
    _empty_profiles(d)
    subprocess.run([STATA, BATCH, "do", f[0].name], cwd=d, env=dict(os.environ, HOME=str(d)),
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    log = d / (f[0].stem + ".log")
    txt = log.read_text(errors="replace") if log.exists() else ""
    check(re.search(r"^VALIDATION PASSED", txt, re.M) is not None, f"the validation script for {bid} passes")
    return txt
