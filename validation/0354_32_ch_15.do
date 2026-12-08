* ----------------------------------------------------------------------------
* Validation script 0354: 32_ch_15
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 394 (Chapter 8)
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
clear
set seed 20260704
local reps 10000
set obs `reps'
gen roi = .
forvalues i = 1/`reps' {
    local gain  = rnormal(3000, 900)    // annual $ gain
    local cost  = rnormal(4200, 400)    // $ per seat
    local years = 3 + int(3*runiform()) // 3-5 yr persistence
    local disc  = 0.02 + 0.05*runiform()
    local pv = 0
    forvalues t = 1/`years' {
        local pv = `pv' + `gain'/(1+`disc')^`t'
    }
    quietly replace roi = (`pv'-`cost')/`cost' in `i'
}
summarize roi, detail

* ==================== Checks on what the text says =================
assert _N == 10000
assert abs(r(p50) - 1.47) < 0.005
assert abs(r(p10) - 0.40) < 0.005
assert abs(r(p90) - 2.9) < 0.05
assert r(p10) > 0 & r(p1) < 0

display as result "VALIDATION PASSED: 32_ch_15"
