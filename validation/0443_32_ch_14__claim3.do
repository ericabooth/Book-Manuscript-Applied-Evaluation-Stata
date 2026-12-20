* ----------------------------------------------------------------------------
* Validation script 0443: 32_ch_14__claim3
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 348 (Chapter 8)
* Claim: text: with a ledger folder (capture mkdir ledger creates one),
* ledger(ledger/twins.csv) writes one row for every car: status (focal, peer,
* or candidate not picked), the reason, rank and distance, and the settings of
* the call, including the covariates, the method, and the date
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
net install peerpick, from("https://raw.githubusercontent.com/ericabooth/peerpick-stata-public/main/") replace force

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
capture mkdir ledger
sysuse auto, clear
peerpick mpg price weight, id(make) focal("Volvo 260") k(3) ledger(ledger/twins.csv)

* ==================== Checks on what the text says =================
import delimited using ledger/twins.csv, clear varnames(1)
list make pp_status_text pp_rank pp_dist if pp_rank < ., noobs
assert _N == 74
confirm variable pp_status pp_status_text pp_reason pp_rank pp_dist pp_factors pp_method pp_date
assert pp_status_text == "focal" if make == "Volvo 260"
assert make == "Peugeot 604" if pp_rank == 1
assert make == "Linc. Versailles" if pp_rank == 2
assert make == "Audi 5000" if pp_rank == 3
count if pp_status_text == "peer"
assert r(N) == 3
count if pp_status_text == "candidate, not picked"
assert r(N) == 70
assert pp_method == "knn" & pp_factors == "mpg price weight"
assert strtrim(pp_date) == strtrim("`c(current_date)'")

display as result "VALIDATION PASSED: 32_ch_14__claim3"
