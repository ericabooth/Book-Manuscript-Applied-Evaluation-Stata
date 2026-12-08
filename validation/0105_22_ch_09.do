* ----------------------------------------------------------------------------
* Validation script 0105: 22_ch_09
* Book: LaTeXBookCode/src/chapters/22_ch04.tex, line 274 (Chapter 4)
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
ssc install convertanything, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
global raw "$VALDIR/raw"
global figures "$VALDIR/figures"
capture mkdir "$raw"
capture mkdir "$figures"

* -- setup for this block
*--- 1. The practice drop: three formats, two subfolders ----------------------*
capture mkdir "$raw"
capture mkdir "$raw/partner_drop"
capture mkdir "$raw/partner_drop/2023"
capture mkdir "$raw/partner_drop/2024"
capture mkdir "$raw/partner_drop/2024/agencyA"
* a CSV with a dollar amount stored as text
file open fh using "$raw/partner_drop/2023/enroll.csv", write replace
file write fh "District Name,Enrolled,Budget USD" _n
file write fh `"North ISD,1200,"$1,200""' _n
file write fh `"South ISD,950,"$3,400""' _n
file close fh
* a workbook with two worksheets and mixed-case headers
sysuse auto, clear
keep make price mpg
rename (make price mpg) (Make Price MPG)
export excel using "$raw/partner_drop/2024/agencyA/budget.xlsx", ///
    sheet("cars") firstrow(variables) replace
keep in 1/3
export excel using "$raw/partner_drop/2024/agencyA/budget.xlsx", ///
    sheet("notes", modify) firstrow(variables)
* a .dta with uppercase names and a variable stored larger than it needs
sysuse census, clear
keep state pop
rename (state pop) (STATE POP)
gen double SMALL = 1
save "$raw/partner_drop/legacy.dta", replace
clear

* ==================== The block as printed =========================
ssc install convertanything

convertanything using "$raw/partner_drop", recursive ///
    saving("$raw/_converted") replace clear         ///
    cleannames compress

* ==================== Checks on what the text says =================
confirm file "$raw/_converted/2023/enroll.dta"
confirm file "$raw/_converted/2024/agencyA/budget.dta"
confirm file "$raw/_converted/legacy.dta"
use "$raw/_converted/legacy.dta", clear
confirm variable state pop small
assert "`: type small'" == "byte"
use "$raw/_converted/2024/agencyA/budget.dta", clear
confirm variable make price mpg
assert _N == 74
use "$raw/_converted/2023/enroll.dta", clear
assert _N == 2
confirm string variable budgetusd

display as result "VALIDATION PASSED: 22_ch_09"
