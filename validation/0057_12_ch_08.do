* ----------------------------------------------------------------------------
* Validation script 0057: 12_ch_08
* Book: LaTeXBookCode/src/chapters/12_ch02.tex, line 278 (Chapter 2)
* Printed folder tree: builds the project with the block of the text
* (projectbuilder CountyBudgets, ...) in a new folder, then checks that every
* drawn folder and file exists and that everything not drawn is one of the
* items the text says the tree leaves out (_archive/ folders, the files that
* render the website, the documentation files, the data files).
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

* -- setup for this block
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

* ==================== The block as printed =========================
projectbuilder CountyBudgets,                 ///
    data("drop")                              ///
    description("County budget CSVs, one per FY") ///
    outcomes(total_spend) over(dept)          ///
    publicfacing(unsure)

* ==================== Checks on what the text says =================
* Every folder and file the printed tree draws exists
mata: st_local("ok", strofreal(direxists("CountyBudgets/01_raw")))
assert `ok'   // CountyBudgets/01_raw/
mata: st_local("ok", strofreal(direxists("CountyBudgets/01_raw/_converted")))
assert `ok'   // CountyBudgets/01_raw/_converted/
mata: st_local("ok", strofreal(direxists("CountyBudgets/02_cleaned")))
assert `ok'   // CountyBudgets/02_cleaned/
mata: st_local("ok", strofreal(direxists("CountyBudgets/03_output")))
assert `ok'   // CountyBudgets/03_output/
mata: st_local("ok", strofreal(direxists("CountyBudgets/_code")))
assert `ok'   // CountyBudgets/_code/
confirm file "CountyBudgets/_code/000_control.do"
confirm file "CountyBudgets/_code/100_data_download.do"
confirm file "CountyBudgets/_code/200_data_management.do"
confirm file "CountyBudgets/_code/300_labels.do"
confirm file "CountyBudgets/_code/400_data_profiler.do"
confirm file "CountyBudgets/_code/500_aggregation.do"
confirm file "CountyBudgets/_code/600_analysis.do"
mata: st_local("ok", strofreal(direxists("CountyBudgets/_documentation")))
assert `ok'   // CountyBudgets/_documentation/
mata: st_local("ok", strofreal(direxists("CountyBudgets/_archive")))
assert `ok'   // CountyBudgets/_archive/
* Anything not drawn is something the text says the tree leaves out

* List every file and folder under a folder, recursively (folders end in /)
mata:
string colvector _vtree(string scalar top)
{
    string colvector out, sub
    real scalar i
    out = J(0, 1, "")
    sub = dir(top, "files", "*")
    for (i = 1; i <= rows(sub); i++) out = out \ (top + "/" + sub[i])
    sub = dir(top, "dirs", "*")
    for (i = 1; i <= rows(sub); i++) out = out \ (top + "/" + sub[i] + "/") \ _vtree(top + "/" + sub[i])
    return(out)
}
end

mata:
T = _vtree("CountyBudgets")
D = ("CountyBudgets/01_raw/" \ "CountyBudgets/01_raw/_converted/" \ "CountyBudgets/02_cleaned/" \ "CountyBudgets/03_output/" \ "CountyBudgets/_code/" \ "CountyBudgets/_code/000_control.do" \ "CountyBudgets/_code/100_data_download.do" \ "CountyBudgets/_code/200_data_management.do" \ "CountyBudgets/_code/300_labels.do" \ "CountyBudgets/_code/400_data_profiler.do" \ "CountyBudgets/_code/500_aggregation.do" \ "CountyBudgets/_code/600_analysis.do" \ "CountyBudgets/_documentation/" \ "CountyBudgets/_archive/")
U = J(0, 1, "")
for (i = 1; i <= rows(T); i++) {
    if (!anyof(D, T[i]) & !ustrregexm(T[i], "(_archive/$|_archive/.+|_documentation/index\.do$|_documentation/_runall\.do$|_documentation/header_fallback\.html$|_documentation/(Readme|_project_meta|website)|\.csv$|\.dta$)")) U = U \ T[i]
}
for (i = 1; i <= rows(U); i++) printf("{err}not drawn and not named in the text: %s\n", U[i])
st_local("nund", strofreal(rows(U)))
end
assert `nund' == 0

display as result "VALIDATION PASSED: 12_ch_08"
