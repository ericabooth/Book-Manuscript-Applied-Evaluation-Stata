* ----------------------------------------------------------------------------
* Validation script 0274: 24_ch_09__rerun_over_png
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 245 (Chapter 6)
* Variant: the block runs again over an existing pipeline.png and replaces it
* (a text stub stands in for the earlier file, so the check sees the rewrite)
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

* -- setup for this block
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
file open _zzs using "pipeline.png", write text replace
file write _zzs "stub" _n
file close _zzs

* ==================== The block as printed =========================
mergemap build/                    // scan: executes nothing
mergemap build/10_stack.do build/20_link.do build/30_analyze.do
mergemap run build/                // run: the same build, instrumented
mergemap draw, export(png) saving("pipeline") replace
mergemap detail 7                  // one join, in full

* ==================== Checks on what the text says =================
mata: _zzf = fopen("pipeline.png", "r"); _zzb = fread(_zzf, 4); fclose(_zzf); st_local("_zzpng", strofreal(_zzb == char(137) + "PNG"))
assert `_zzpng'

display as result "VALIDATION PASSED: 24_ch_09__rerun_over_png"
