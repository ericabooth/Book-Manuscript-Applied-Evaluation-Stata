* ----------------------------------------------------------------------------
* Validation script 0624: 51_ch_11__claim2
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 354 (Chapter 13)
* Claim: prose claim (audit 2026-12-05): text: the closing assert turns a
* failing ledger into a stopped pipeline (slice ends at the first, failing
* checkledger; verified r(9))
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
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}

* -- setup for this block
global root "`c(pwd)'"
sysuse nlsw88, clear
tempname h
postfile `h' str12 id double value ///
    using claims_values, replace
quietly count
post `h' ("N_workers") (r(N))
quietly summarize wage
post `h' ("wage_mean") (r(mean))
quietly summarize union          // workers whose union status is recorded
post `h' ("union_share") (r(mean))
quietly regress wage grade tenure
post `h' ("b_grade") (_b[grade])
post `h' ("b_tenure") (_b[tenure])
postclose `h'

*--- (b) The ledger: one row per number the prose states ----------------------*
* The file writes its files (claims_values.dta, claims_ledger.dta,
* numbers.tex, ref1.bib to ref3.bib) to the folder it runs from. The folder
* is kept in a local, so the project's $root from 00_control.do is left alone.
local here "`c(pwd)'"
* Typed exactly as the draft states it. Row 4 has transposed digits that
* still read as plausible in a sentence: 0.07 for a grade coefficient of 0.70.
clear
input str12 id double claimed double tol str40 where
"N_workers"   2246   0     "para 2"
"wage_mean"   7.77   0.005 "para 2"
"union_share" 0.25   0.005 "para 3"
"b_grade"     0.07   0.005 "para 3"
"b_tenure"    0.15   0.005 "para 3"
end
save "`here'/claims_ledger.dta", replace

capture program drop checkledger
program define checkledger
    args ledger values
    use "`ledger'", clear
    merge 1:1 id using "`values'", keep(master match)
    assert _merge == 3        // every claim has a computed source
    gen double gap = abs(claimed - value)
    gen str4 status = cond(gap <= tol, "ok", "FAIL")
    format value gap %9.4f
    list id claimed value status where, noobs abbreviate(12)
    quietly count if status == "FAIL"
    display as result "LEDGER CHECK: " r(N) " of " _N " claims fail"
end

checkledger "`here'/claims_ledger.dta" "`here'/claims_values.dta"

* ==================== The block as printed =========================
* The text says this block stops with r(9).
capture noisily {
assert status == "ok"
}
assert _rc == 9
global VAL_BLKRC = _rc

display as result "VALIDATION PASSED: 51_ch_11__claim2"
