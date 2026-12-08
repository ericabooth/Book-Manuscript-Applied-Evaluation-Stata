* ----------------------------------------------------------------------------
* Validation script 0110: 22_ch_10
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 288 (Chapter 4)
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
ssc install importr, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* -- setup for this block
capture erase "$raw/partner_model_frame.Rdata"
local start "`c(pwd)'"
cd "$raw"
shell Rscript -e "partner_model_frame <- data.frame(id = 1:5, score = c(2.5, 3, 4.5, 1, 5), site = c('A','B','A','C','B')); save(partner_model_frame, file = 'partner_model_frame.Rdata')"
cd "`start'"

* ==================== The block as printed =========================
ssc install importr
importr using "$raw/partner_model_frame.Rdata", clear

* ==================== Checks on what the text says =================
assert _N == 5
confirm numeric variable id score
confirm string variable site
assert score[3] == 4.5

display as result "VALIDATION PASSED: 22_ch_10"
