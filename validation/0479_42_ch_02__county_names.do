* ----------------------------------------------------------------------------
* Validation script 0479: 42_ch_02__county_names
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 104 (Chapter 10)
* Variant: text: the do-file's county lines, then by(county, ...) for
* county-name headers; the FIPS-to-county mapping the text gives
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
* -- earlier block 42_ch_01 (42_ch10.tex:76)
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

* -- setup for this block
gen county = ""
replace county = "Travis (Austin)"      if area_fips=="48453"
replace county = "Harris (Houston)"     if area_fips=="48201"
replace county = "Dallas"               if area_fips=="48113"
replace county = "Bexar (San Antonio)"  if area_fips=="48029"
replace county = "Tarrant (Ft. Worth)"  if area_fips=="48439"
replace county = "El Paso"              if area_fips=="48141"
* A county added to the counties local without a name line above keeps its
* FIPS code as its panel header.
replace county = area_fips if county == ""

* ==================== The block as printed =========================
gen tq = yq(year, qtr)
format tq %tq
twoway line avg_wkly_wage tq, ///
    lcolor(navy) lwidth(medthin) ///
    by(county, legend(off) rows(2) ///
       note("Source: BLS QCEW")) ///
    ytitle("") xtitle("") ///
    ylabel(, nogrid labsize(vsmall)) ///
    xlabel(, nogrid labsize(vsmall))
graph export "$figures/ch10_sparkwall.png", ///
    replace width(2400)

* ==================== Checks on what the text says =================
confirm file "$figures/ch10_sparkwall.png"
quietly levelsof county
assert r(r) == 6
assert _N == 144
local names Travis Harris Dallas Bexar Tarrant El_Paso
local i 0
foreach f in 48453 48201 48113 48029 48439 48141 {
    local ++i
    local nm : word `i' of `names'
    local nm = subinstr("`nm'", "_", " ", .)
    assert strpos(county, "`nm'") == 1 if area_fips == "`f'"
}

display as result "VALIDATION PASSED: 42_ch_02__county_names"
