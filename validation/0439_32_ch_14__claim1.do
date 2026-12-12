* ----------------------------------------------------------------------------
* Validation script 0439: 32_ch_14__claim1
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 354 (Chapter 8)
* Claim: text: returns firms 2, 3, and 4; stddiff on market value -2.2, every
* pre-period investment year below -1.2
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
net install peermatch, from("https://raw.githubusercontent.com/ericabooth/peermatch-stata-public/main/") replace force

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
webuse grunfeld, clear
peermatch mvalue kstock, id(company) treated(1) time(year) outcome(invest) window(1935 1944) balance

* ==================== Checks on what the text says =================
return list
matrix B = r(balance)
matrix list B
local w1 : word 1 of `r(twins)'
local w2 : word 2 of `r(twins)'
local w3 : word 3 of `r(twins)'
local w4 : word 4 of `r(twins)'
assert "`w1' `w2' `w3'" == "2 3 4" & "`w4'" == ""
local c = colnumb(B, "stddiff")
if `c' == . local c = colsof(B)
assert abs(B[rownumb(B, "mvalue"), `c'] + 2.2) < 0.05
* every pre-period investment year, 1935 to 1944, is below -1.2
local nin 0
forvalues i = 1/`=rowsof(B)' {
    local rn : word `i' of `: rownames B'
    if strpos("`rn'", "invest") {
        assert B[`i', `c'] < -1.2
        local ++nin
    }
}
assert `nin' == 10

display as result "VALIDATION PASSED: 32_ch_14__claim1"
