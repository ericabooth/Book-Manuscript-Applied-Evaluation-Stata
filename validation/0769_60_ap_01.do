* ----------------------------------------------------------------------------
* Validation script 0769: 60_ap_01
* Book: LaTeXBookCode/src/chapters/60_appendices.tex, line 73 (Appendices)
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
if c(stata_version) < 17 {
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": margin: googlesheets needs Stata 17 or later"
    exit
}

* Packages this block uses, installed into the empty folder above
ssc install combineall, replace
net install conformalpred, from("https://raw.githubusercontent.com/ericabooth/conformalpred-stata-public/main/") replace
ssc install convertanything, replace
net install cxchangelog, from("https://raw.githubusercontent.com/ericabooth/cxchangelog-stata-public/main/") replace
net install dashboardbuilder, from("https://raw.githubusercontent.com/ericabooth/dashboardbuilder-stata-public/main/") replace
net install datadeposit, from("https://raw.githubusercontent.com/ericabooth/datadeposit/main/") replace
ssc install datadictionary, replace
net install driftcheck, from("https://raw.githubusercontent.com/ericabooth/driftcheck-stata-public/main/") replace
ssc install editanything, replace
ssc install googlechart, replace
net install googlesheets, from("https://raw.githubusercontent.com/ericabooth/googlesheets-stata-public/main/") replace
net install hlmr2, from("https://raw.githubusercontent.com/ericabooth/hlmr2-stata-public/main/") replace
ssc install importr, replace
ssc install mergemap, replace
ssc install nearmrg, replace
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace
ssc install projectbuilder, replace
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace
ssc install reshapehelper, replace
net install riskscan, from("https://raw.githubusercontent.com/ericabooth/riskscan-stata-public/main/") replace
net install roisim, from("https://raw.githubusercontent.com/ericabooth/roisim-stata-public/main/") replace
ssc install srctag, replace
ssc install statashiny, replace
ssc install statplot, replace
net install suppress, from("https://raw.githubusercontent.com/ericabooth/suppress-stata-public/main/") replace
ssc install surveymap, replace
net install synthgen, from("https://raw.githubusercontent.com/ericabooth/synthgen-stata-public/main/") replace
net install tripcheck, from("https://raw.githubusercontent.com/ericabooth/tripcheck-stata-public/main/") replace
net install undummy, from("https://raw.githubusercontent.com/ericabooth/undummy-stata-public/main/") replace
ssc install usepackage, replace
ssc install validemail, replace
ssc install webapi, replace
ssc install writeinput, replace

* ==================== The block as printed =========================
foreach pkg in webapi googlechart googlesheets          ///
    statashiny dashboardbuilder projectbuilder          ///
    combineall convertanything datadictionary           ///
    reshapehelper statplot srctag surveymap nearmrg     ///
    validemail writeinput editanything usepackage       ///
    importr mergemap cxchangelog undummy rateshrink     ///
    conformalpred hlmr2 roisim suppress riskscan        ///
    synthgen peerpick tripcheck driftcheck datadeposit {
    capture which `pkg'
    if _rc capture noisily ssc install `pkg', replace
    * if SSC does not list the package yet, install it from its repository
    if _rc {
        local repo = cond("`pkg'" == "datadeposit", "datadeposit", "`pkg'-stata-public")
        net install `pkg', from("https://raw.githubusercontent.com/ericabooth/`repo'/main/") replace
    }
}

* ==================== Checks on what the text says =================
mata:
T = cat("$BOOKROOT/LaTeXBookCode/src/chapters/60_appendices.tex")
i = select(1::rows(T), strpos(T, "foreach pkg in webapi ") :== 1)
s = ""
j = i[1]
while (!strpos(T[j], "{")) {
    s = s + " " + subinstr(T[j], "///", "")
    j++
}
s = s + " " + subinstr(T[j], "{", "")
st_numscalar("npk", cols(tokens(s)) - 3)
end
assert scalar(npk) == 33
foreach p in webapi googlechart googlesheets statashiny dashboardbuilder projectbuilder combineall convertanything datadictionary reshapehelper statplot srctag surveymap nearmrg validemail writeinput editanything usepackage importr mergemap cxchangelog undummy rateshrink conformalpred hlmr2 roisim suppress riskscan synthgen peerpick tripcheck driftcheck datadeposit {
    which `p'
}

display as result "VALIDATION PASSED: 60_ap_01"
