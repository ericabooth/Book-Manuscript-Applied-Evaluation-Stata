* ----------------------------------------------------------------------------
* Validation script 0085: 21_ch_01__claim2
* Book: LaTeXBookCode/src/chapters/21_ch03.tex, line 71 (Chapter 3)
* Claim: text: without ~/.local/share the first getcensus call stops with
* r(603); after mkdir it runs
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
ssc install getcensus, replace
ssc install jsonio, replace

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
* console Stata (c(os) "Unix") with no ~/.local/share in its home folder
local h : env HOME
capture rmdir "`h'/.local/share"
capture rmdir "`h'/.local"
mata: st_local("fresh", strofreal(!direxists(st_local("h") + "/.local/share")))
if c(os) == "Unix" & `fresh' {
    capture noisily getcensus B19013, years(2023) sample(5) geography(county) statefips(48) clear
    assert _rc == 603
    * the fix the text gives: make ~/.local/share, then try again
    mkdir "`h'/.local"
    mkdir "`h'/.local/share"
    getcensus B19013, years(2023) sample(5) geography(county) statefips(48) clear
    assert _N == 254
    * getcensus made only the last folder, getcensus itself
    mata: st_local("made", strofreal(direxists(st_local("h") + "/.local/share/getcensus")))
    assert `made'
}
else display "not checked here: the text describes console Stata with an empty ~/.local"

display as result "VALIDATION PASSED: 21_ch_01__claim2"
