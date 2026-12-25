# Validation scripts for the book's code

This folder has one script for every code block in the book, in book order,
plus scripts for the claims the text makes about what a block does. Each
script runs on its own, in a new empty folder, with nothing left over from
any other run: no packages, no data, no settings. A script passes only if
the block runs without error and every check after it holds.

## What each script does

A script is named `NNNN_<block>.<ext>`, where `NNNN` is its place in the book
and `<block>` names the chapter and block (`23_ch_10` is the tenth block of
the chapter in `23_ch05.tex`). The script header names the chapter file and
line. Names ending in `__claim1`, `__claim2`, and so on check a statement in
the text; other suffixes check a variant the text describes (for example, the
same block on an older release).

A Stata script

1. starts from `clear all` in an empty folder and points `PLUS`,
   `PERSONAL`, and `OLDPLACE` at empty folders inside it;
2. installs the community-contributed packages the block calls, from SSC or
   from the authors' GitHub, as the book says;
3. runs any earlier block the block relies on, then the block as printed;
4. compares the printed output with the run's log when the book prints
   output (the file `NNNN_<block>.expected.txt`), and runs the checks on what
   the text says about the result.

A few claim scripts run an earlier block saved as a do-file, as the text
describes; that block is saved beside the script as `NNNN_<block>.blk00.txt`.

Blocks that are not Stata (shell lines, R, Python, LaTeX, a help file, a
cron line, a printed folder tree) have scripts of their own (`.sh` or `.py`)
that do the same thing: they read the block from the book source, run it the
way the text says to, and check what the text says about it. Where a shell
block calls `stata-se`, the edition the book assumes, the script puts a
`stata-se` on `PATH` that starts the Stata given in `STATA`. The Python
scripts share the helpers in `bookblocks.py`. The R and Python blocks of
Chapter 15 need R with the `haven` package and a Python 3 with `pandas`, and
the Chapter 4 `importr` block needs R. The Chapter 4 streaming sieve needs the
`ijson` package in the Python that Stata uses (`pip install ijson`). Each script
runs with an empty home folder, so the runners link the user's Python package
folders (`~/Library/Python` on macOS, `~/.local/lib` on Linux) into it; packages
installed with `pip install --user` are then found as they are outside the test.

## Running them

From Stata, change to this folder and run `_runall.do`:

```stata
cd ".../validation"
do _runall.do                // every script
do _runall.do 0113 0188      // scripts 0113 to 0188 only
```

It starts a new batch session of the same Stata for each script, goes on past
any script that fails, and ends with a count of passes, skips, and failures,
the names of the failing scripts, and the path to each failing script's log
(it keeps those folders). If it cannot find the Stata executable, set the
environment variable `STATA` to its path before starting Stata. The Python,
shell, and R scripts need `python3`, `bash`, and `Rscript` on the `PATH`.

From a shell, `run_all.sh` does the same and stops at the first failure:

```bash
cd validation
STATA=/path/to/stata-mp ./run_all.sh
```

To run part of the book, give the first and last script numbers:

```bash
STATA=/path/to/stata-mp ./run_all.sh 0113 0188
```

Both copy each script into a new folder under the temporary folder, give it
an empty `profile.do` and `sysprofile.do`, set `HOME` to that folder, and run
it in batch mode. So packages and data do not carry over, and a `profile.do`
in your home folder does not run (one in Stata's own folder still would). A
passing script's folder is removed; set `KEEP=1` to keep it.

On macOS, the Stata executable is inside the application bundle, for example
`/Applications/StataNow/StataMP.app/Contents/MacOS/stata-mp`.

### On Windows

Use `_runall.do` from Stata; `run_all.sh` is for macOS and Linux. On Windows:

- The runner starts the Stata it runs in (`StataMP-64.exe`, `StataSE-64.exe`,
  or `StataBE-64.exe`; `StataIC-64.exe` on Stata 16) with `/e`. If it cannot
  find it, set `STATA` to the full path, without quotes, in System Properties
  or with `setx`, then restart Stata.
- The Python scripts run with `python`, which must be a Python 3 on the
  `PATH` and not the Microsoft Store stub. The `webapi` package also calls
  `python` on Windows.
- The R installer does not put `Rscript` on the `PATH`. Add R's `bin` folder
  (for example `C:\Program Files\R\R-x.y.z\bin`) to the `PATH` before you
  start Stata.
- The shell script (`.sh`) is listed as not run, and the Python scripts that
  run one of the book's shell blocks skip, because those blocks are for macOS
  and Linux.
- The runner starts the local stand-in API for the Chapter 3 examples
  (`mock_api.py`, on port 8765) and stops it at the end.
- Setting `HOME` does not move Windows' home folder, so the `getcensus`
  scripts leave the package's cache in `%LOCALAPPDATA%\getcensus`.
- A Command Prompt window opens briefly for each script.
- Use a temporary folder whose path has no spaces. When it has one (as when
  the Windows user name has a space), Stata's Python link and R do not start,
  so the scripts for the streaming sieve (Chapter 4), `dashboardbuilder`
  (Chapter 12), and `driftcheck` (Chapter 13 and Appendix F) fail, as do the R
  scripts in Chapters 4 and 15. `getcensus` (Chapter 3) and `statplot`
  (Chapter 9) stop at a path without quotes. Point `TEMP` at a folder such as
  `C:\statatemp` before you start Stata. Spaces in the book's own folder are
  fine.

### Optional settings

| Variable | Used for |
|---|---|
| `CENSUSKEY` | Census API key, for the `getcensus` blocks in Chapter 3 |
| `BLSKEY` | BLS v2 key, used only when the keyless daily limit is spent |
| `VALIDATION_PYTHON` | Python executable for Stata 16 (`python set exec`) |
| `PANDAS_PYTHON` | a Python 3 with `pandas`, for the Chapter 15 Python block, if `VALIDATION_PYTHON` and `python3` lack it |
| `GS_CLIENT`, `GS_TOKEN` | your `googlesheets` OAuth client file and its token file, for the Chapter 11 Google Sheets blocks |
| `GS_SHEET` | the ID of a scratch spreadsheet those blocks may write to (they add and replace tabs in it) |
| `STAAR_ZIP` | a copy of the 470 MB `edc-3.1-texas.zip` you already have, so the Appendix D.2 script does not download it again |
| `KEEP=1` | keep each script's folder after it passes |

The scripts need an internet connection: they install packages and download
the public data the book uses. Run one release at a time. Two runs at once
can send Crossref enough requests that it refuses one, and the Chapter 13
reference check then prints `unreached` where the book prints `MISMATCH`.

## What pass and skip mean

A script passes when its log has a line starting `VALIDATION PASSED`. It is
skipped, with a line starting `VALIDATION SKIPPED` and the reason, in three
cases only: the book itself says the block needs a newer Stata than the one
running it; the block writes to Google Sheets and `GS_CLIENT`, `GS_TOKEN`,
and `GS_SHEET` are not set; or the script runs on Windows and the block is a
shell command line, or a claim the book makes for macOS and Linux only. On
Windows the runner also lists the shell script as not run. Everything else
counts as a failure. The scripts
copy the sign-in files into their own folder, so a token refresh never
changes your originals.

The comparison collapses runs of spaces, skips rule lines and the book's
`(output omitted)` marker, reads a printed `.../` as the start of a path the
book shortens, and lets a printed date and time (such as `26 Nov 2026
08:15:28`) match any date and time.

On Stata releases before 19, it also allows for the differences the book
describes: older releases include an older `nlsw88` whose labels are in
lowercase, and they lay out and spell some table headers differently (for
example `Coef.` and `Std. Err.` for `Coefficient` and `std. err.`, and `Ho:`
for `H0:`). So on those releases case is ignored, the older spellings match,
and a printed header line with no numbers in it is reported rather than
failed. Names and numbers must still match.

## Tested on

StataNow 19.5 (MP) and Stata 16.1 (MP), macOS, also from a copy with Windows
(CRLF) line endings and spaces in the folder names. With a space in the
temporary folder's path, the scripts that use the tools in the last Windows
note fail, and every other script passes or skips. The Windows steps above
follow Stata's and Microsoft's documentation; they have not yet been
run on Windows.
