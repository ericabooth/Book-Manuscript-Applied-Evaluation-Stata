* ----------------------------------------------------------------------------
* Validation script 0471: 42_ch_01
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 76 (Chapter 10)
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
preserve
capture noisily {
* audit 2026-12-09: the spike repeats in every panel, faintest in El Paso
sort area_fips year qtr
by area_fips: gen byte _sp = qtr == 1 & avg_wkly_wage > avg_wkly_wage[_n-1] & avg_wkly_wage > avg_wkly_wage[_n+1] if _n > 1 & _n < _N
by area_fips: gen double _ht = avg_wkly_wage / ((avg_wkly_wage[_n-1] + avg_wkly_wage[_n+1]) / 2) - 1 if qtr == 1 & _n > 1 & _n < _N
by area_fips: egen _nsp = total(_sp)
by area_fips: egen _mht = mean(_ht)
tabulate area_fips _nsp
assert _nsp >= 3 if area_fips != "48141"
assert _nsp >= 1 if area_fips == "48141"
quietly summarize _nsp
assert _nsp == r(min) if area_fips == "48141"
quietly summarize _mht
assert _mht == r(min) if area_fips == "48141"
* the gap remained: El Paso is lowest at both ends of the window, and the
* spread between the highest and the lowest county did not shrink
keep if (year == 2019 & qtr == 1) | (year == 2024 & qtr == 4)
assert _N == 12
bysort year (avg_wkly_wage): assert area_fips[1] == "48141"
by year: gen double _gap = avg_wkly_wage[_N] - avg_wkly_wage[1]
quietly summarize _gap if year == 2019
local _g0 = r(mean)
quietly summarize _gap if year == 2024
display "gap 2019q1 `_g0'  2024q4 " r(mean)
assert r(mean) >= `_g0'
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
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
