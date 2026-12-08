* ----------------------------------------------------------------------------
* Validation script 0026: 12_ch_06
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 234 (Chapter 2)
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

* Packages this block uses, installed into the empty folder above
ssc install combineall, replace
ssc install convertanything, replace
ssc install projectbuilder, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* -- setup for this block
local demo "$VALDIR"
capture mkdir "`demo'/drop"
clear
input str12 dept double total_spend
"Health"      1250000
"Parks"        640000
"Libraries"    410000
"Transport"   2300000
end
gen int fy = 2024
export delimited using "`demo'/drop/budget_fy2024.csv", replace
replace fy = 2025
replace total_spend = round(total_spend*1.03)
export delimited using "`demo'/drop/budget_fy2025.csv", replace
clear

* ==================== The block as printed =========================
projectbuilder CountyBudgets,                 ///
    data("drop")                              ///
    description("County budget CSVs, one per FY") ///
    outcomes(total_spend) over(dept)          ///
    publicfacing(unsure)

* ==================== Checks on what the text says =================
preserve
capture noisily {
* the shared checks hold only when the block ran (pass 2 stops with r(602), as the text says)
if "$VAL_BLKRC" == "0" {
assert r(nraw) == 2 & r(nconverted) == 2 & r(rebuilt) == 0
local p "`r(path)'"
mata: st_numscalar("x", pathisabs(st_local("p")))
assert x == 1
foreach d in 01_raw 02_cleaned 03_output _code _documentation {
    mata: st_numscalar("x", direxists("CountyBudgets/`d'/_archive"))
    assert x == 1
}
confirm file "CountyBudgets/_documentation/index.do"
confirm file "CountyBudgets/_documentation/_runall.do"
* prose claim (audit 2026-12-05): Text: r(nraw) r(nconverted) r(rebuilt) r(path); every folder gets _archive
}
}
local _zz_rc = _rc
restore
if `_zz_rc' exit `_zz_rc'
tempname f
file open `f' using "CountyBudgets/_code/000_control.do", read
local hit 0
file read `f' line
while r(eof) == 0 {
    if strpos(`"`macval(line)'"', "version 16.0") == 1 local hit 1
    file read `f' line
}
file close `f'
assert `hit'

display as result "VALIDATION PASSED: 12_ch_06"
