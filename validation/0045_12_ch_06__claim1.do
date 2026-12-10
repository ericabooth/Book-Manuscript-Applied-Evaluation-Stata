* ----------------------------------------------------------------------------
* Validation script 0045: 12_ch_06__claim1
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 237 (Chapter 2)
* Claim: text: rebuild keeps an edited do-file and regenerates the
* documentation; rebuild with replace overwrites the edited do-file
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
ssc install combineall, replace
ssc install convertanything, replace
ssc install projectbuilder, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global output "$root/output"
global figures "$root/figures"
capture mkdir "$output"
capture mkdir "$figures"
* -- earlier block 12_ch_06 (12_ch02.tex:237)
local demo "$VALDIR"
capture mkdir "`demo'/drop"
clear
input str12 dept double total_spend
"Health"      1250000
"Parks"        640000
"Libraries"    410000
"Transport"   2300000
end
gen int fy = 2024
export delimited using "`demo'/drop/budget_fy2024.csv", replace
replace fy = 2025
replace total_spend = round(total_spend*1.03)
export delimited using "`demo'/drop/budget_fy2025.csv", replace
clear
projectbuilder CountyBudgets,                 ///
    data("drop")                              ///
    description("County budget CSVs, one per FY") ///
    outcomes(total_spend) over(dept)          ///
    publicfacing(unsure)

* -- setup for this block
capture program drop _zz_countline
program define _zz_countline, rclass
    args file text
    tempname f
    local n 0
    file open `f' using `"`file'"', read
    file read `f' line
    while r(eof) == 0 {
        if `"`macval(line)'"' == `"`macval(text)'"' local ++n
        file read `f' line
    }
    file close `f'
    return scalar n = `n'
end


* ==================== The block as printed =========================
file open fh using "CountyBudgets/_code/600_analysis.do", write append
file write fh "* my edit" _n
file close fh
file open fh using "CountyBudgets/_documentation/website/index.html", write append
file write fh "<!-- my note -->" _n
file close fh
projectbuilder CountyBudgets, rebuild
_zz_countline "CountyBudgets/_code/600_analysis.do" "* my edit"
assert r(n) == 1
_zz_countline "CountyBudgets/_documentation/website/index.html" "<!-- my note -->"
assert r(n) == 0
projectbuilder CountyBudgets, rebuild replace

* ==================== Checks on what the text says =================
_zz_countline "CountyBudgets/_code/600_analysis.do" "* my edit"
assert r(n) == 0

display as result "VALIDATION PASSED: 12_ch_06__claim1"
