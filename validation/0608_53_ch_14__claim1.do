* ----------------------------------------------------------------------------
* Validation script 0608: 53_ch_14__claim1
* Book: LaTeXBookCode/src/chapters/53_ch15.tex, line 500 (Chapter 15)
* Claim: prose claim (audit 2026-12-05): text (L465): "marks the new folder as
* version 2 ... and records the parent deposit's folder, version, and hash in
* its MANIFEST.json". Validated 19.5.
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
* -- earlier block 53_ch_08 (53_ch15.tex:395)
sysuse nlsw88, clear
keep idcode age race married collgrad union wage hours tenure
char union[question] "Are you covered by a union contract at work?"
char wage[question]  "What is your hourly pay, before taxes?"
notes wage: Hourly wage in 1988 dollars.
replace union = .d if missing(union) & mod(idcode, 3) == 0
label define unionlbl .d "Don't know", modify

datadeposit, to(nlsw88_deposit) authors("Evaluation team") replace ///
    title("NLSW 1988 extract for the wage team")
* -- earlier block 53_ch_14 (53_ch15.tex:500)
datadeposit use nlsw88_deposit, clear
replace wage = . if wage > 40
datadeposit, changes("Wages above 40 dollars an hour set to missing")

* ==================== The block as printed =========================
mata: st_strscalar("man", invtokens(cat("nlsw88_deposit_v2/MANIFEST.json")', " "))

* ==================== Checks on what the text says =================
assert strpos(man, `""version": "2""') > 0
assert strpos(man, `""derived_from""') > 0
assert strpos(man, "nlsw88_deposit" + char(34)) > 0
assert strpos(man, `""version": "1""') > 0
assert strpos(man, `""manifest_sha256""') > 0

display as result "VALIDATION PASSED: 53_ch_14__claim1"
