* ----------------------------------------------------------------------------
* Validation script 0377: 42_ch_01__ex4_no_capture
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 77 (Chapter 10)
* Variant: exercise 4: 'confirm the loop now aborts on the first missing file
* instead of skipping it'; Stata reports r(603) could not open url at 2026q3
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
* The text says this block stops with r(603).
capture noisily {
local counties 48453
tempfile master
local first 1
foreach fips of local counties {
  forvalues yr = 2026/2027 {
    forvalues q = 1/4 {
      local url ///
        "https://data.bls.gov/cew/data/api/`yr'/`q'/area/`fips'.csv"
      import delimited "`url'", ///
        clear varnames(1) stringcols(1 3)
      keep if own_code == 5 & industry_code == "10"
      keep area_fips year qtr avg_wkly_wage
      if `first' save "`master'", replace
      else       append using "`master'"
      save "`master'", replace
      local first 0
    }
  }
}
}
assert _rc == 603
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 42_ch_01__ex4_no_capture"
