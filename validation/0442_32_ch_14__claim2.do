* ----------------------------------------------------------------------------
* Validation script 0442: 32_ch_14__claim2
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 348 (Chapter 8)
* Claim: text: 'The command checks the path before doing any work, so without
* the ledger folder it stops with error 603 and names the missing folder'
* Run with _runall.do or run_all.sh, which start this file in a new empty
* folder and set BOOKROOT to the book repository. The script passes only
* if it reaches its last line.
* ----------------------------------------------------------------------------
clear all
set more off
set varabbrev off
local bookroot : env BOOKROOT
if `"`bookroot'"' == "" {
    display as error "set the environment variable BOOKROOT to the book repository folder"
    exit 198
}
global BOOKROOT `"`bookroot'"'
global VALDIR `"`c(pwd)'"'
global VAL_BLKRC 0
* A new, empty package folder for this run only
capture mkdir "$VALDIR/ado"
capture mkdir "$VALDIR/ado/plus"
capture mkdir "$VALDIR/ado/personal"
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
sysdir set OLDPLACE "$VALDIR/ado/"
local py : env VALIDATION_PYTHON
if `"`py'"' != "" & c(stata_version) < 17 capture python set exec `"`py'"'

* Packages this block uses, installed into the empty folder above
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
* The text says this block stops with r(603).
capture noisily {
sysuse auto, clear
peerpick mpg price weight, id(make) focal("Volvo 260") k(3) ledger(ledger/twins.csv)
}
assert _rc == 603
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
capture confirm file ledger/twins.csv
assert _rc == 601
capture confirm variable pp_peer
assert _rc != 0

display as result "VALIDATION PASSED: 32_ch_14__claim2"
