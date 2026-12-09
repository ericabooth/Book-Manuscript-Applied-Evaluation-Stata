* ----------------------------------------------------------------------------
* Validation script 0503: 51_ch_16
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 461 (Chapter 13)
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

* ==================== Setup the block relies on ====================
* -- chapter setup
foreach t in ai_privacy_gate llmsieve faircheck {
    adopath ++ "$BOOKROOT/code/`t'"
}
* -- earlier block 51_ch_15 (51_ch13.tex:441)
clear
input str244 notes
"Client reports progress on transportation barrier this week."
"Follow up scheduled; SSN 123-45-6789 recorded at intake."
"Call back at (512) 555-1234 after Tuesday."
"Emailed jane.doe@example.org the schedule."
"DOB 03/14/1987 confirmed against roster."
"Lives at 4412 Maple Street since March."
"MRN: 88471 transferred from the clinic."
"No barriers reported; attended all sessions."
"Second contact 512-555-9876 belongs to the sister."
"Prefers morning appointments; no changes."
"Case# 100234 flagged for review by supervisor."
"Discussed goals; nothing identifying shared."
end
gen str60 comments = "clean text here"
replace comments = "reach me at bob@test.io" in 10
ai_privacy_gate notes comments, genflag(pii)

* ==================== The block as printed =========================
preserve
ai_privacy_gate notes comments, action(mask)
* the re-run passes only if the mask held:
ai_privacy_gate notes comments, action(stop)

* ==================== Checks on what the text says =================
assert r(rows) == 0
restore
assert _N == 12
count if pii
assert r(N) == 9

display as result "VALIDATION PASSED: 51_ch_16"
