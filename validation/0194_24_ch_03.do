* ----------------------------------------------------------------------------
* Validation script 0194: 24_ch_03
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 108 (Chapter 6)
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
ssc install nearmrg, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"

* -- setup for this block
clear
input id str9 s
1 "05jan2026"
1 "10jan2026"
2 "02feb2026"
2 "20mar2026"
3 "11jun2026"
3 "02jul2026"
end
gen startdate = date(s, "DMY")
format startdate %td
drop s
save spells, replace

clear
input id str9 p
1 "09jan2026"
2 "24mar2026"
3 "30jun2026"
end
gen paydate = date(p, "DMY")
format paydate %td
drop p

* ==================== The block as printed =========================
nearmrg id using spells, nearvar(paydate=startdate) ///
    lower genmatch(spellstart) keep(match)
format spellstart %td
gen days = paydate - spellstart
list id paydate spellstart days, noobs abbreviate(10)

* ==================== Checks on what the text says =================
assert _N == 3
assert days == 4 in 1
assert days == 4 in 2
assert days == 19 in 3
assert spellstart == td(05jan2026) in 1
assert spellstart == td(11jun2026) in 3

display as result "VALIDATION PASSED: 24_ch_03"
