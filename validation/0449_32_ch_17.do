* ----------------------------------------------------------------------------
* Validation script 0449: 32_ch_17
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 450 (Chapter 8)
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

* -- setup for this block
clear
capture program drop roi_at
program define roi_at, rclass
    args gain cost years disc
    local pv = 0
    local yr = round(`years')
    forvalues t = 1/`yr' {
        local pv = `pv' + `gain'/(1+`disc')^`t'
    }
    return scalar roi = (`pv' - `cost')/`cost'
end

* plausible low/high bounds per input (roughly the 10th/90th pct of each draw)
* gain:  1850 .. 4150   cost: 3690 .. 4710   years: 3 .. 5   disc: .025 .. .065
roi_at 1850 4200 4 0.045
scalar gain_lo = r(roi)
roi_at 4150 4200 4 0.045
scalar gain_hi = r(roi)
roi_at 3000 3690 4 0.045
scalar cost_hi = r(roi)
roi_at 3000 4710 4 0.045
scalar cost_lo = r(roi)
roi_at 3000 4200 3 0.045
scalar yr_lo = r(roi)
roi_at 3000 4200 5 0.045
scalar yr_hi = r(roi)
roi_at 3000 4200 4 0.025
scalar disc_hi = r(roi)
roi_at 3000 4200 4 0.065
scalar disc_lo = r(roi)

clear
set obs 4
gen str18 input = ""
gen swing = .
replace input = "Earnings gain"       in 1
replace swing = abs(gain_hi - gain_lo) in 1
replace input = "Persistence (yrs)"    in 2
replace swing = abs(yr_hi - yr_lo)     in 2
replace input = "Per-seat cost"        in 3
replace swing = abs(cost_hi - cost_lo) in 3
replace input = "Discount rate"        in 4
replace swing = abs(disc_hi - disc_lo) in 4
gsort -swing
di "---TORNADO SWINGS (ROI range per input)---"
list input swing, noobs
* the chapter's two graph commands start from this file
save "$clean/ch08_tornado_swings", replace
clear

* ==================== The block as printed =========================
use "$clean/ch08_tornado_swings", clear
graph hbar (asis) swing, over(input, sort(1) descending) ///
    title("Tornado: what moves the ROI")

* ==================== Checks on what the text says =================
graph describe Graph
assert input[1] == "Earnings gain" & input[2] == "Persistence (yrs)"
assert swing[2] > 1.5*swing[3]
assert input[4] == "Discount rate" & swing[4] < 0.25*swing[1]

display as result "VALIDATION PASSED: 32_ch_17"
