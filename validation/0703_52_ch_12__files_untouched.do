* ----------------------------------------------------------------------------
* Validation script 0703: 52_ch_12__files_untouched
* Book: LaTeXBookCode/src/chapters/52_ch14.tex, line 351 (Chapter 14)
* Variant: box (52_ch14.tex:336): rawsweep does not delete or edit anything;
* the three intake files are unchanged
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
global root "$VALDIR"
global raw "$root/raw"
global clean "$root/clean"
global output "$root/output"
global figures "$root/figures"
foreach f in raw clean output figures {
    capture mkdir "${`f'}"
}

* -- setup for this block
adopath ++ "$BOOKROOT/code/rawsweep"
capture mkdir "raw"
capture mkdir "raw/intake"
local dir "raw/intake"
foreach f in referrals.csv notes.csv failed.csv {
    capture erase "`dir'/`f'"
}
file open h using "`dir'/referrals.tmp", write replace
file write h "id,site,score" _n "1,3,12" _n "2,5,9" _n
file close h
file open h using "`dir'/notes.tmp", write replace
file write h "id,note" _n `"1,"call 512-555-0173 re: schedule""' _n
file close h
* file write ends lines with CR LF on Windows; Unix line ends keep the byte
* counts the same as in the book on every system
foreach f in referrals notes {
    filefilter "`dir'/`f'.tmp" "`dir'/`f'.csv", from(\W) to(\U) replace
    erase "`dir'/`f'.tmp"
}
file open h using "`dir'/failed.csv", write replace
file close h
local fs : dir "raw/intake" files "*"
global fs0 `"`fs'"'
local i 0
foreach f in referrals.csv notes.csv failed.csv {
    local ++i
    checksum "raw/intake/`f'"
    global ck`i' = r(checksum)
    global len`i' = r(filelen)
}

* ==================== The block as printed =========================
rawsweep, directory("raw/intake") pii clear

* ==================== Checks on what the text says =================
local fs : dir "raw/intake" files "*"
assert `"`fs'"' == `"$fs0"'
local i 0
foreach f in referrals.csv notes.csv failed.csv {
    local ++i
    checksum "raw/intake/`f'"
    assert r(checksum) == ${ck`i'} & r(filelen) == ${len`i'}
}

display as result "VALIDATION PASSED: 52_ch_12__files_untouched"
