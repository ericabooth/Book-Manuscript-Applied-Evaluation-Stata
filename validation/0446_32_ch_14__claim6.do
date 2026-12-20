* ----------------------------------------------------------------------------
* Validation script 0446: 32_ch_14__claim6
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 348 (Chapter 8)
* Claim: text: the balance table gives a standardized difference for every
* covariate, and peerpick stability re-picks the list once per covariate
* removed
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
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force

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
sysuse auto, clear
peerpick mpg price weight, id(make) focal("Volvo 260") k(3)
matrix Bal = r(balance)
peerpick stability

* ==================== Checks on what the text says =================
matrix Stb = r(dropfactor)
assert rowsof(Bal) == 3 & "`: rownames Bal'" == "mpg price weight"
local c = colnumb(Bal, "stddiff")
assert `c' < .
forvalues i = 1/3 {
    assert !missing(Bal[`i', `c'])
}
assert abs(Bal[1, `c'] + .3457) < .0005
* one re-pick per covariate removed, each a full list of three twins
assert rowsof(Stb) == 3
local t = colnumb(Stb, "npeers")
local o = colnumb(Stb, "jaccard")
forvalues i = 1/3 {
    assert Stb[`i', `t'] == 3 & inrange(Stb[`i', `o'], 0, 1)
}

display as result "VALIDATION PASSED: 32_ch_14__claim6"
