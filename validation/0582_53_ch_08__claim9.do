* ----------------------------------------------------------------------------
* Validation script 0582: 53_ch_08__claim9
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 359 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): Exercise 8: rerun the setup script,
* "Confirm with describe that your label arrived", and "datadeposit verify now
* reports a problem with the folder". Validated 19.5.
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
* -- earlier block 53_ch_08 (53_ch15.tex:359)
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
* The text says this block stops with r(9).
capture noisily {
import delimited using "nlsw88_deposit/metadata/nlsw88_variables.csv", varnames(1) stringcols(_all) clear bindquote(strict)
replace label = "Hourly wage, 1988 dollars (edited)" if name == "wage"
export delimited using "nlsw88_deposit/metadata/nlsw88_variables.csv", replace quote
cd nlsw88_deposit
do setup/nlsw88_setup.do
cd "$VALDIR"
local L : variable label wage
datadeposit verify nlsw88_deposit
}
assert _rc == 9
global VAL_BLKRC = _rc

* ==================== Checks on what the text says =================
assert "`L'" == "Hourly wage, 1988 dollars (edited)"

display as result "VALIDATION PASSED: 53_ch_08__claim9"
