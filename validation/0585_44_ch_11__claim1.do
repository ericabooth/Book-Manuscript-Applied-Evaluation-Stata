* ----------------------------------------------------------------------------
* Validation script 0585: 44_ch_11__claim1
* Book: LaTeXBookCode/src/chapters/44_ch12.tex, line 297 (Chapter 12)
* Claim: text: the webdoc2 embed is one wdiframe line with height(720),
* without title or loading attributes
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
ssc install webdoc, replace
net install webdoc2, from("https://raw.githubusercontent.com/ericabooth/webdoc2-stata-public/main/") replace force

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
capture mkdir "p11"
capture mkdir "p11/charts"
file open f using "embed.do", write replace
file write f `"wdinit "p11/index", replace"' _n
file write f `"wdiframe "charts/state_explorer.html", height(720)"' _n
file write f "webdoc close" _n
file close f
webdoc2 embed.do

* ==================== Checks on what the text says =================
confirm file "p11/index.html"
mata: L = cat("p11/index.html")
mata: st_local("f", strofreal(sum(strpos(L, `"<iframe src="charts/state_explorer.html""') :> 0)))
mata: st_local("h", strofreal(sum(strpos(L, "720") :> 0 :& strpos(L, "<iframe") :> 0)))
display "`f' `h'"
assert `f' > 0 & `h' > 0
mata: st_local("ta", strofreal(sum(strpos(L, "<iframe") :> 0 :& (strpos(L, " title=") :> 0 :| strpos(L, " loading=") :> 0))))
display "iframe lines with title or loading: `ta'"
assert `ta' == 0

display as result "VALIDATION PASSED: 44_ch_11__claim1"
