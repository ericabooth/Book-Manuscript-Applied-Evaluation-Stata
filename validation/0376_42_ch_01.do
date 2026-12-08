* ----------------------------------------------------------------------------
* Validation script 0376: 42_ch_01
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 77 (Chapter 10)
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
local counties 48453 48201 48113 48029 48439 48141
tempfile master
local first 1
foreach fips of local counties {
  forvalues yr = 2019/2024 {
    forvalues q = 1/4 {
      local url ///
        "https://data.bls.gov/cew/data/api/`yr'/`q'/area/`fips'.csv"
      capture import delimited "`url'", ///
        clear varnames(1) stringcols(1 3)
      if _rc continue
      keep if own_code == 5 & industry_code == "10"
      keep area_fips year qtr avg_wkly_wage
      if `first' save "`master'", replace
      else       append using "`master'"
      save "`master'", replace
      local first 0
    }
  }
}

* ==================== Checks on what the text says =================
assert _N == 144
isid area_fips year qtr
assert year >= 2019 & year <= 2024
foreach f in 48453 48113 48201 {
    quietly summarize avg_wkly_wage if area_fips == "`f'"
    display "`f' max " r(max)
    assert abs(r(max) - 2000) < 150
}
quietly summarize avg_wkly_wage if area_fips == "48141"
display "El Paso max " r(max)
assert abs(r(max) - 910) < 15
quietly summarize avg_wkly_wage if area_fips == "48029"
display "Bexar max " r(max)
assert abs(r(max) - 1300) < 50
preserve
sort area_fips year qtr
by area_fips: assert avg_wkly_wage[_N] > avg_wkly_wage[1]
by area_fips: gen byte spike = qtr == 1 & avg_wkly_wage > avg_wkly_wage[_n-1] & avg_wkly_wage > avg_wkly_wage[_n+1] if _n > 1 & _n < _N
by area_fips: egen nspike = total(spike)
tabulate area_fips nspike
assert nspike >= 2
restore

display as result "VALIDATION PASSED: 42_ch_01"
