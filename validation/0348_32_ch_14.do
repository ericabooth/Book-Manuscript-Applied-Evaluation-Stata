* ----------------------------------------------------------------------------
* Validation script 0348: 32_ch_14
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 350 (Chapter 8)
* Runs the block as printed, then checks the text's claims about it.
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
net install peermatch, from("https://raw.githubusercontent.com/ericabooth/peermatch-stata-public/main/") replace force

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
sysuse auto, clear
peermatch mpg price weight, id(make) ///
    treated("Volvo 260") ntwins(3) gen(d260)
* the colon runs an extended macro function: take word 1
local nearest : word 1 of `r(twins)'
display "nearest twin: `nearest'"

* ==================== Checks on what the text says =================
return list
local t1 : word 1 of `r(twins)'
local t2 : word 2 of `r(twins)'
local t3 : word 3 of `r(twins)'
assert `"`t1'"' == "Peugeot 604" & `"`t2'"' == "Linc. Versailles" & `"`t3'"' == "Audi 5000"
local d1 : word 1 of `r(dists)'
local d2 : word 2 of `r(dists)'
local d3 : word 3 of `r(dists)'
assert abs(`d1' - 0.57) < 0.005 & abs(`d2' - 0.90) < 0.005 & abs(`d3' - 1.01) < 0.005
confirm variable d260

display as result "VALIDATION PASSED: 32_ch_14"
