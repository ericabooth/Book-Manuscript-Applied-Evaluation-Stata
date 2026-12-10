* ----------------------------------------------------------------------------
* Validation script 0419: 32_ch_07__claim6
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 199 (Chapter 8)
* Claim: exercise 2, a reader who changes every set seed 20260704 in the file:
* with freeze 0 the file still runs to the end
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
ssc install csdid, replace
ssc install drdid, replace
ssc install ftools, replace
net install peermatch, from("https://raw.githubusercontent.com/ericabooth/peermatch-stata-public/main/") replace force
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force
ssc install reghdfe, replace
ssc install require, replace
net install roisim, from("https://raw.githubusercontent.com/ericabooth/roisim-stata-public/main/") replace force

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
filefilter "$BOOKROOT/code/ch08_did.do" "ch08_did_seed.do", from("set seed 20260704") to("set seed 12345") replace
filefilter "ch08_did_seed.do" "ch08_did_seed2.do", from("local freeze 1") to("local freeze 0") replace
do "ch08_did_seed2.do"

* ==================== Checks on what the text says =================
display "twfe " twfe_b " (" twfe_se ")  csdid " cs_b " (" cs_se ")"

display as result "VALIDATION PASSED: 32_ch_07__claim6"
