* ----------------------------------------------------------------------------
* Validation script 0305: 24_ch_20
* Book: LaTeXBookCode/src/chapters/24_ch06.tex, line 506 (Chapter 6)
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
ssc install combineall, replace
ssc install convertanything, replace
ssc install datadictionary, replace
ssc install projectbuilder, replace
ssc install srctag, replace

* ==================== Setup the block relies on ====================
* -- chapter setup
sysdir set PLUS "$VALDIR/ado/plus/"
sysdir set PERSONAL "$VALDIR/ado/personal/"
* -- earlier block 24_ch_13 (24_ch06.tex:411)
capture mkdir "drop"
set seed 20260808
quietly {
    clear
    set obs 40
    generate int  id    = _n
    generate wage  = round(18 + 6 * runiform(), .01)
    generate hours = round(28 + 14 * runiform())
    export delimited using "drop/wages_2019.csv", replace
    replace wage  = round(wage  * 1.03, .01)
    replace hours = min(hours + 1, 40)
    export excel using "drop/wages_2020.xlsx", firstrow(variables) replace
    replace wage = round(wage * 1.04, .01)
    rename hours hrs_weekly            // the 2021 release renames the column
    save "drop/wages_2021.dta", replace
}
projectbuilder TWCwages, data("drop")                        ///
    description("TWC annual wage extracts, one row per worker per year") ///
    topic("wages") publicfacing(no) timeline("annual")       ///
    outcomes(wage hours) over(year)
* -- earlier block 24_ch_14 (24_ch06.tex:421)
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
count if missing(hours)
* -- earlier block 24_ch_15 (24_ch06.tex:430)
tempname mh
file open `mh' using "renames.csv", write text replace
file write `mh' "oldname,newname,firstyear,lastyear" _n
file write `mh' "hrs_weekly,hours,2021,2021" _n
file close `mh'
type renames.csv
combineall using "TWCwages/02_cleaned/TWCwages_analytic",   ///
      cmethod(append) directory("TWCwages/01_raw/_converted") ///
      filetype(dta) map("renames.csv") replace
* -- earlier block 24_ch_16 (24_ch06.tex:458)
use "TWCwages/02_cleaned/TWCwages_analytic.dta", clear
srctag wage hours, agency(TWC) dataset(annual wage extract) vintage(2019-2021)
srctag id, source(assigned at intake) notes(stable across years)
srctag year, source(derived by combineall from the filenames)
srctag sign
save, replace
* -- earlier block 24_ch_17 (24_ch06.tex:470)
datadictionary, excel("TWCwages/_documentation/TWCwages_codebook.xlsx") replace
datadictionary, dofile("TWCwages/_code/310_relabel.do") replace
* -- earlier block 24_ch_18 (24_ch06.tex:480)
srcfind , all noreport saving("TWCwages/_documentation/lineage.dta", replace)
* the reviewer's fix: the four vintage rows name the quarters
preserve
use "TWCwages/_documentation/lineage.dta", clear
replace value = "2019q1-2021q4" ///
    if inlist(charname, "source_vintage", "src_vintage")
save "TWCwages/_documentation/lineage.dta", replace
restore
* -- earlier block 24_ch_19 (24_ch06.tex:494)
srctag apply using "TWCwages/_documentation/lineage.dta", replace

* ==================== The block as printed =========================
srctag sign
save, replace
datadictionary, excel("TWCwages/_documentation/TWCwages_codebook.xlsx") replace
datadictionary, dofile("TWCwages/_code/310_relabel.do") replace

* ==================== Checks on what the text says =================
capture frame drop _zzcb
frame create _zzcb
frame _zzcb {
import excel using "TWCwages/_documentation/TWCwages_codebook.xlsx", sheet("Variables") firstrow clear allstring
confirm variable name srctag chars
count if name == "id" & srctag == "assigned at intake"
assert r(N) == 1
count if name == "year" & srctag == "derived by combineall from the filenames"
assert r(N) == 1
count if name == "wage" & strpos(chars, "source_vintage=2019q1-2021q4") & strpos(chars, "src_agency=TWC")
assert r(N) == 1
}
frame drop _zzcb
srctag verify
assert r(match) == 1
mata: st_local("_fh", strofreal(strpos(invtokens(cat("TWCwages/_code/310_relabel.do")', " "), `"2019q1-2021q4"') > 0))
assert `_fh'

display as result "VALIDATION PASSED: 24_ch_20"
