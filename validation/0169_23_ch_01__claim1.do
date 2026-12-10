* ----------------------------------------------------------------------------
* Validation script 0169: 23_ch_01__claim1
* Book: LaTeXBookCode/src/chapters/23_ch05.tex, line 22 (Chapter 5)
* Claim: text: encoding("utf-8") keeps accented answers intact (local UTF-8
* stand-in file)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"


* ==================== The block as printed =========================
file open fh using "accents.csv", write replace
file write fh "name,answer" _n
file write fh "Jos" _char(195) _char(169) ",S" _char(195) _char(173) _n
file close fh
import delimited "accents.csv", varnames(1) encoding("utf-8") clear

* ==================== Checks on what the text says =================
assert name[1] == "José" & answer[1] == "Sí"

display as result "VALIDATION PASSED: 23_ch_01__claim1"
