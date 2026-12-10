* ----------------------------------------------------------------------------
* Validation script 0450: 32_ch_19
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 479 (Chapter 8)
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
net install roisim, from("https://raw.githubusercontent.com/ericabooth/roisim-stata-public/main/") replace force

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
roisim, effect(3000) se(900)      ///
    costlow(3800) costhigh(4600)  ///
    discountrange(0.02 0.07)      ///
    horizonrange(3 5)             ///
    reps(10000) seed(20260706)
display "median ROI = " r(p50)
display "Pr(ROI>0)  = " r(prpos)

* ==================== Checks on what the text says =================
return list
matrix T = r(tornado)
matrix list T
assert abs(r(p50) - 1.48) < 0.005
assert abs(r(prpos) - 0.97) < 0.005
assert r(reps) == 10000
assert "`: rownames T'" == "effect horizon cost discount"
local s = colnumb(T, "swing")
assert T[1,`s'] > T[2,`s'] & T[2,`s'] > T[3,`s'] & T[3,`s'] > T[4,`s']
assert T[3,`s'] < .5*T[2,`s'] & T[4,`s'] < .5*T[2,`s']
assert abs(T[1,1] - (3000 - 1.96*900)) < 0.5 & abs(T[1,3] - (3000 + 1.96*900)) < 0.5
assert T[3,1] == 3800 & T[3,3] == 4600 & reldif(T[4,1], .02) < 1e-9 & reldif(T[4,3], .07) < 1e-9

display as result "VALIDATION PASSED: 32_ch_19"
