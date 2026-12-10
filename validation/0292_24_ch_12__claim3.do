* ----------------------------------------------------------------------------
* Validation script 0292: 24_ch_12__claim3
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 342 (Chapter 6)
* Claim: figure caption: 2,400 rows, 97 and 100 percent coverage, 73 kept,
* 1,967 after the county merge at 82 percent, and the flagged line !! 433
* master-only dropped by keep(match) (checked in the SVG that draw writes
* beside the PNG)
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
ssc install mergemap, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 24_ch_10 (24_ch06.tex:257)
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
* -- earlier block 24_ch_11 (24_ch06.tex:298)
mergemap run build/

* ==================== The block as printed =========================
mergemap draw journal.tsv if dofile == "20_link.do", export(png) ///
    layout(horizontal) paths(base) saving("ch06_mergemap_flow") replace

* ==================== Checks on what the text says =================
confirm file "ch06_mergemap_flow.svg"
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"2,400 obs"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"cover 97% master"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"cover 100% using"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"73 master-only kept"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"1,967 obs"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"cover 82% master"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"!! 433 master-only"') > 0))
assert `_fh'
mata: st_local("_fh", strofreal(strpos(invtokens(cat("ch06_mergemap_flow.svg")', " "), `"dropped by keep(match)"') > 0))
assert `_fh'

display as result "VALIDATION PASSED: 24_ch_12__claim3"
