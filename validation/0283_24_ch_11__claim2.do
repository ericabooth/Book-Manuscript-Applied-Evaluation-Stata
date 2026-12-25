* ----------------------------------------------------------------------------
* Validation script 0283: 24_ch_11__claim2
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 308 (Chapter 6)
* Claim: text: with warn(.05) stop(.35) each step that loses 5 percent or more
* passes and counts as a warning (the 10_stack drop, the county merge, the
* cohort filter)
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
ssc install ftools, replace
ssc install mergemap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 24_ch_10 (24_ch06.tex:238)
clear
foreach d in raw build {
    capture mkdir "`d'"
}
* Start from a clean build folder.  A scan reads the folder it is given, and
* re-running this file over the datasets the previous run saved there is a
* different scan from the one the chapter prints.
foreach f in annual_earnings analysis estimation {
    capture erase "build/`f'.dta"
}

* ---- 0a. the three raw files a workforce program hands you -----------------
set seed 20260829
quietly {
    * enrollment roster: one row per participant
    set obs 2400
    generate long  pid    = 700000 + _n
    generate str5  county = string(48000 + 1 + 2*int(254*runiform()), "%05.0f")
    generate int   cohort = 2022 + int(3*runiform())
    save raw/roster.dta, replace

    * quarterly wage records: several rows per participant, some blank
    clear
    set obs 9100
    generate long  pid = 700000 + 1 + int(2400*runiform())
    generate int   qtr = 1 + int(4*runiform())
    generate float earnings = round(exp(rnormal(8.6, .6)), 1)
    replace earnings = . if runiform() < 0.07
    save raw/wages.dta, replace

    * county lookup: covers 210 counties, and Texas has 254
    clear
    set obs 210
    generate str5 county = string(48000 + 1 + 2*_n, "%05.0f")
    generate byte rural  = runiform() < 0.45
    save raw/county_key.dta, replace
}

* ---- 0b. the build, as three numbered do-files -----------------------------
tempname fh
file open `fh' using "build/10_stack.do", write text replace
file write `fh' "* 10_stack.do -- one row per participant" _n ///
    `"use "raw/wages.dta", clear"' _n ///
    "drop if missing(earnings)" _n ///
    "collapse (sum) earnings, by(pid)" _n ///
    `"save "build/annual_earnings.dta", replace"' _n
file close `fh'
file open `fh' using "build/20_link.do", write text replace
file write `fh' "* 20_link.do -- attach earnings and county traits" _n ///
    `"use "raw/roster.dta", clear"' _n ///
    `"merge 1:1 pid using "build/annual_earnings.dta", keep(1 3) nogenerate"' _n ///
    `"merge m:1 county using "raw/county_key.dta", keep(match) nogenerate"' _n ///
    `"save "build/analysis.dta", replace"' _n
file close `fh'
file open `fh' using "build/30_analyze.do", write text replace
file write `fh' "* 30_analyze.do -- the estimation sample" _n ///
    `"use "build/analysis.dta", clear"' _n ///
    "drop if missing(earnings)" _n ///
    "keep if cohort >= 2023" _n ///
    `"save "build/estimation.dta", replace"' _n
file close `fh'
mergemap build/

* -- setup for this block
capture log close mmwarn
log using "mmwarn.log", text replace name(mmwarn)

* ==================== The block as printed =========================
mergemap run build/, warn(.05) stop(.35)

* ==================== Checks on what the text says =================
local nw = r(N_warn)
local ns = r(N_stop)
capture log close mmwarn
mata: _ll = cat("mmwarn.log"); _lt = ""
mata: for (_i = 1; _i <= rows(_ll); _i++) _lt = _lt + (substr(_ll[_i], 1, 2) == "> " ? substr(_ll[_i], 3, .) : " " + _ll[_i])
mata: _lt = stritrim(_lt)
mata: st_local("_ok0", strofreal(strpos(_lt, `"mergemap run: 3 warn"') > 0))
assert `_ok0'
capture frame drop _jr
frame create _jr
frame _jr {
import delimited journal.tsv, delimiters(tab) varnames(1) stringcols(_all) clear
replace severity = strtrim(severity)
replace class = strtrim(class)
assert severity == "warn" if inlist(strtrim(seq), "2", "7", "11")
assert severity == "note" if !inlist(strtrim(seq), "2", "7", "11")
count if strtrim(cmd) == "collapse" & n_in == "8464" & n_out == "2327" & severity == "note"
assert r(N) == 1
assert inlist(class, "join", "filter") if severity == "warn"
}
frame drop _jr
assert `ns' == 0
assert `nw' == 3
* text: 'each step that loses 5 percent or more of its rows passes and
* counts as a warning, and the run ends with an error if ... dropping 35 percent
* or more': the boundaries are inclusive, checked on mergemap's own grading program
global MM_R_WARN ".05"
global MM_R_STOP ".35"
_mm_sev 35 100
assert "$MM_R_SEV" == "stop"
_mm_sev 34 100
assert "$MM_R_SEV" == "warn"
_mm_sev 5 100
assert "$MM_R_SEV" == "warn"
_mm_sev 4 100
assert "$MM_R_SEV" == "note"
macro drop MM_R_WARN MM_R_STOP MM_R_SEV

display as result "VALIDATION PASSED: 24_ch_11__claim2"
