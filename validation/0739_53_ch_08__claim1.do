* ----------------------------------------------------------------------------
* Validation script 0739: 53_ch_08__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 396 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L465): "In this example, it
* reports files: 17 checked, 0 problems." Validated 19.5.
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
net install datadeposit, from("https://raw.githubusercontent.com/ericabooth/datadeposit/main/") replace force

* ==================== Setup the block relies on ====================
* -- earlier block 53_ch_08 (53_ch15.tex:396)
sysuse nlsw88, clear
keep idcode age race married collgrad union wage hours tenure
char union[question] "Are you covered by a union contract at work?"
char wage[question]  "What is your hourly pay, before taxes?"
notes wage: Hourly wage in 1988 dollars.
replace union = .d if missing(union) & mod(idcode, 3) == 0
label define unionlbl .d "Don't know", modify

datadeposit, to(nlsw88_deposit) authors("Evaluation team") replace ///
    title("NLSW 1988 extract for the wage team")

* ==================== The block as printed =========================
capture log close vlog
log using verify.log, text replace name(vlog)
datadeposit verify nlsw88_deposit
log close vlog

* ==================== Checks on what the text says =================
mata: st_numscalar("ok", any(strpos(cat("verify.log"), "files: 17 checked, 0 problems") :> 0))
assert ok == 1

display as result "VALIDATION PASSED: 53_ch_08__claim1"
