* ----------------------------------------------------------------------------
* Validation script 0486: 42_ch_04__claim1
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 153 (Chapter 10)
* Claim: box: 'run net get sparkta2 with the GitHub address from the install
* line' to get the drawing code and boundary files for an offline machine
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'You need Stata 17 or newer' (sparkta2 box)"
    exit
}

* Packages this block uses, installed into the empty folder above
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force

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
local gh "https://raw.githubusercontent.com/ericabooth"
net get sparkta2, from("`gh'/sparkta2-stata-public/main/")

* ==================== Checks on what the text says =================
foreach f in d3.min.js sparkta2_engine.js topojson-client.min.js texas_counties.topojson texas_districts.geojson {
    confirm file "`f'"
}

display as result "VALIDATION PASSED: 42_ch_04__claim1"
