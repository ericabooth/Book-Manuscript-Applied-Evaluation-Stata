* ----------------------------------------------------------------------------
* Validation script 0107: 21_ch_08__claim1
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 217 (Chapter 3)
* Claim: text: read as numbers, FIPS codes lose their leading zeros and no
* longer merge with a string crosswalk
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
if c(os) != "Windows" {
    capture mkdir "~/.local"
    capture mkdir "~/.local/share"
}
global figures "$VALDIR/figures"
capture mkdir "$figures"
local _ck : env CENSUSKEY
if `"$censuskey"' == "" global censuskey `"`_ck'"'
global API_TOKEN "test_token_123"

* ==================== The block as printed =========================
clear
input str5 area_fips
"06037"
"01001"
end
export delimited using "fips.csv", replace
import delimited using "fips.csv", clear

* ==================== Checks on what the text says =================
confirm numeric variable area_fips
assert area_fips[1] == 6037 & area_fips[2] == 1001
preserve
clear
input str5 area_fips
"01001"
end
tempfile xw
save "`xw'"
restore
capture noisily merge 1:1 area_fips using "`xw'"
assert _rc == 106
* read as a string, the code keeps its zero
import delimited using "fips.csv", clear stringcols(1)
assert area_fips[1] == "06037"

display as result "VALIDATION PASSED: 21_ch_08__claim1"
