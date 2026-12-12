* ----------------------------------------------------------------------------
* Validation script 0488: 42_ch_04__claim3
* Book: LaTeXBookCode/src/chapters/42_ch10.tex, line 153 (Chapter 10)
* Claim: margin: a numeric id() of 1001 is written as the five-digit 01001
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
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'You need Stata 17 or newer' (sparkta2 box)"
    exit
}

* Packages this block uses, installed into the empty folder above
net install sparkta2, from("https://raw.githubusercontent.com/ericabooth/sparkta2-stata-public/main/") replace force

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
clear
input id str10 cname v
1001 "Autauga" 5
48001 "Anderson" 7
end
sparkta2 v, id(id) name(cname) type(choropleth) offline noopen export("pad.html")

* ==================== Checks on what the text says =================
confirm numeric variable id
scalar _s = fileread("pad.html")
assert strpos(_s, `""id":"01001","name":"Autauga""') > 0
assert strpos(_s, `""id":"48001","name":"Anderson""') > 0
assert strpos(_s, `""id":"1001","') == 0

display as result "VALIDATION PASSED: 42_ch_04__claim3"
