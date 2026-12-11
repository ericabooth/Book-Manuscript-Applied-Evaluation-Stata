* ----------------------------------------------------------------------------
* Validation script 0259: 24_ch_01__reader_path
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 19 (Chapter 6)
* Variant: text: run the lines of part 1 through save rosterB; they change to
* the scratch folder ch06_longitudinal in Stata's temporary directory and save
* the rosters there, so 'use rosterA, clear' works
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
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
* ---- 1a. setup: run from here through "save rosterB, replace" -------------
* To follow the chapter, run these lines and then type its first block.  They
* change to the scratch folder ch06_longitudinal in Stata's temporary
* directory and save the two rosters there as rosterA and rosterB.
local tmp "`c(tmpdir)'"
if inlist(substr("`tmp'", -1, 1), "/", "\") local tmp = substr("`tmp'", 1, strlen("`tmp'") - 1)
capture mkdir "`tmp'/ch06_longitudinal"
cd "`tmp'/ch06_longitudinal"
clear
input str12 lname_a int byear
"SMITH" 1975
"JOHNSON" 1980
"ZHANG" 1975
"OBRIEN" 1988
"GARCIA" 1990
"NGUYEN" 1980
end
save rosterA, replace

clear
input str12 lname_b int byear
"SMYTHE" 1975
"JONSON" 1980
"CHANG" 1975
"O'BRIEN" 1988
"GARSIA" 1990
"WINGUYEN" 1981
end
save rosterB, replace

* ==================== The block as printed =========================
use rosterA, clear
gen id_a  = _n
gen sdx_a = soundex(lname_a)
save rosterA_sdx, replace
use rosterB, clear
gen id_b    = _n
gen clean_b = upper(subinstr(lname_b, "'", "", .))
gen sdx_b   = soundex(clean_b)
joinby byear using rosterA_sdx        // block on birth year
gen soundex_hit = (sdx_a == sdx_b)
sort id_a id_b

* ==================== Checks on what the text says =================
assert _N == 8
assert soundex_hit == 1 if lname_a == "SMITH" & lname_b == "SMYTHE"
assert soundex_hit == 1 if lname_a == "JOHNSON" & lname_b == "JONSON"
count if lname_a == "NGUYEN"
assert r(N) == 1
assert lname_b == "JONSON" & soundex_hit == 0 if lname_a == "NGUYEN"
count if lname_b == "WINGUYEN"
assert r(N) == 0
local _w "`c(pwd)'"
assert substr("`_w'", -17, .) == "ch06_longitudinal"
confirm file "`c(tmpdir)'/ch06_longitudinal/rosterA.dta"

display as result "VALIDATION PASSED: 24_ch_01__reader_path"
