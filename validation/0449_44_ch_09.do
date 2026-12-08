* ----------------------------------------------------------------------------
* Validation script 0449: 44_ch_09
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 224 (Chapter 12)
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
net install dashboardbuilder, from("https://raw.githubusercontent.com/ericabooth/dashboardbuilder-stata-public/main/") replace force

* ==================== Setup the block relies on ====================
* -- chapter setup
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* ==================== The block as printed =========================
sysuse auto, clear
collapse (mean) price mpg weight, by(foreign)

dashboardbuilder init , title("Auto quick look") ///
    subtitle("mean price, mileage, and weight by origin")
dashboardbuilder panel bar , x(foreign) y(price) ///
    title("Domestic cars cost less on average") ///
    ytitle("mean price (USD)")
dashboardbuilder panel table , ///
    title("The numbers behind the chart")
capture mkdir "dashboards"
dashboardbuilder build using ///
    "dashboards/auto_quick.html", replace noopen
di "built: " r(file) " (" r(bytes) " bytes)"

* ==================== Checks on what the text says =================
return list
confirm file dashboards/auto_quick.html
local bytes1 = r(bytes)
assert `bytes1' > 20000
assert r(npanels) == 2
mata: st_local("hide", strofreal(sum(strpos(cat("dashboards/auto_quick.html"), `"every(k=>k.classList.contains("hide"))"') :> 0)))
assert `hide' > 0
assert _N == 2
mata: L = cat("dashboards/auto_quick.html")
mata: st_local("ext", strofreal(sum(strpos(L, `"src="http"') :> 0) + sum(strpos(L, `"href="http"') :> 0 :& strpos(L, "stylesheet") :> 0)))
display "external script or stylesheet references: `ext'"
assert `ext' == 0
mata: st_local("cp", strofreal(sum(strpos(L, `""csv":true,"png":true"') :> 0)))
assert `cp' > 0

display as result "VALIDATION PASSED: 44_ch_09"
