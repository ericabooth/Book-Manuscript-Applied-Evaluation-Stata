* ----------------------------------------------------------------------------
* Validation script 0573: 53_ch_08
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 359 (Chapter 15)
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
net install datadeposit, from("https://raw.githubusercontent.com/ericabooth/datadeposit/main/") replace force

* ==================== The block as printed =========================
sysuse nlsw88, clear
keep idcode age race married collgrad union wage hours tenure
char union[question] "Are you covered by a union contract at work?"
char wage[question]  "What is your hourly pay, before taxes?"
notes wage: Hourly wage in 1988 dollars.
replace union = .d if missing(union) & mod(idcode, 3) == 0
label define unionlbl .d "Don't know", modify

datadeposit, to(nlsw88_deposit) authors("Evaluation team") replace ///
    title("NLSW 1988 extract for the wage team")

* ==================== Checks on what the text says =================
confirm file "nlsw88_deposit/README.md"
confirm file "nlsw88_deposit/data/nlsw88.csv"
confirm file "nlsw88_deposit/setup/nlsw88_setup.R"
count if union == .d
assert r(N) == 134
count if union == .
assert r(N) == 234
count if union == 0
assert r(N) == 1417
count if union == 1
assert r(N) == 461

display as result "VALIDATION PASSED: 53_ch_08"
