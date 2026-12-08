* ----------------------------------------------------------------------------
* Validation script 0546: 52_ch_11
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 325 (Chapter 14)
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
net install synthgen, from("https://raw.githubusercontent.com/ericabooth/synthgen-stata-public/main/") replace force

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
sysuse nlsw88, clear
synthgen race married collgrad industry wage, ///
    frame(synth) seed(20260730)

* ==================== Checks on what the text says =================
return list
assert r(dupes) == 421
assert abs(r(maxdmean) - 0.040) < 0.0005
assert abs(r(maxdrho) - 0.103) < 0.0005
local sg_dupes = r(dupes)
frame synth: quietly count
assert r(N) == 2246
preserve
keep race married collgrad industry wage
bysort race married collgrad industry wage: gen long source_n = _N
bysort race married collgrad industry wage: keep if _n == 1
capture frame drop sg_source_cells
frame put race married collgrad industry wage source_n, into(sg_source_cells)
restore
frame synth: frlink m:1 race married collgrad industry wage, ///
    frame(sg_source_cells) generate(_source_match)
frame synth: frget source_n, from(_source_match)
frame synth: quietly count if source_n == 1
local sg_unique_matches = r(N)
frame synth: quietly count if inrange(source_n, 1, 4)
local sg_rare_matches = r(N)
display `sg_unique_matches' " " `sg_rare_matches'
assert `sg_unique_matches' == 286 & `sg_rare_matches' == 409

display as result "VALIDATION PASSED: 52_ch_11"
