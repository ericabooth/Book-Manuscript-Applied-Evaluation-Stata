* ----------------------------------------------------------------------------
* Validation script 0019: 12_ch_01__claim5
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 55 (Chapter 2)
* Claim: margin: stashing every file of the gtools package (not gtools.ado
* alone) keeps gcollapse working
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
ssc install gtools, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"

* ==================== The block as printed =========================
* every file stata.trk lists for gtools, copied into a project stash
mata:
T = cat(c("sysdir_plus") + "stata.trk")
k = select(1::rows(T), T :== "N gtools.pkg")
assert(rows(k) == 1)
F = J(0, 1, "")
for (i = k[1] + 1; i <= rows(T) & T[i] != "e"; i++) {
    if (substr(T[i], 1, 2) == "f ") F = F \ substr(T[i], 3, .)
}
st_local("nf", strofreal(rows(F)))
end
mkdir "$VALDIR/stash"
mkdir "$VALDIR/emptyplus"
mata: for (i = 1; i <= rows(F); i++) stata(`"copy ""' + c("sysdir_plus") + F[i] + `"" "$VALDIR/stash/"' + pathbasename(F[i]) + `"""')
sysdir set PLUS "$VALDIR/emptyplus/"
adopath ++ "$VALDIR/stash"
mata: mata mlib index
discard
sysuse auto, clear
gcollapse (mean) price, by(foreign)

* ==================== Checks on what the text says =================
assert `nf' >= 20
assert _N == 2

display as result "VALIDATION PASSED: 12_ch_01__claim5"
