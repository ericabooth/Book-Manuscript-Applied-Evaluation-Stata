* ----------------------------------------------------------------------------
* Validation script 0407: 32_ch_06
* Book: LaTeXBookCode/src/chapters/32_ch08.tex, line 185 (Chapter 8)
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
    display "VALIDATION SKIPPED on Stata " c(stata_version) ": text: 'xtdidregress (Stata~17 and later) fits the same regression, and estat bdecomp (Stata~18 and later) splits its estimate ... The block below need"
    exit
}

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
* -- earlier block 32_ch_03 (32_ch08.tex:137)
clear
set seed 20260704
set obs 60
gen unit = _n
gen cohort = cond(unit<=20, 5, cond(unit<=40, 9, 0))
gen unit_fe = rnormal(0, 2)
expand 12
bysort unit: gen period = _n
sort period unit
by period: gen double time_fe = rnormal(0, 1) if _n == 1
by period: replace time_fe = time_fe[1]
sort unit period
gen exposure = cond(cohort==0, ., period - cohort)
gen treated  = cohort>0 & period>=cohort
gen effect   = cond(treated, 2 + exposure, 0)
gen y = 5 + unit_fe + time_fe + effect + rnormal(0, 1)

* ==================== The block as printed =========================
log using "$VALDIR/block_output.log", text replace name(vblock)
xtset unit period
xtdidregress (y) (treated), group(unit) time(period)
estat bdecomp
* keep the block's r() results for the checks below
_return hold _vblock
log close vblock

* ---- the messages the text quotes from this block's output ---------------
* Each line of the .claims.txt file beside this script is a string the text
* quotes from the block's output, and the log must contain each one. A line
* that ends in <EOL> must end a log line. On releases where the text says
* nlsw88 labels are lowercase, case is ignored; on releases before Stata 19,
* runs of spaces are compared as one space (older releases align columns
* differently).
capture program drop _vclaims
program define _vclaims
    args logf clf ci
    if "`ci'" == "" local ci 0
    mata: _vclaims(`"`logf'"', `"`clf'"', `ci')
end
mata:
void _vclaims(string scalar logf, string scalar clf, real scalar ci)
{
    string colvector L, N, C, miss
    string scalar c, sq
    real scalar i, j, ok, eol, older
    L = cat(logf)
    C = cat(clf)
    older = (st_numscalar("c(stata_version)") < 19)
    N = J(0, 1, "")
    for (i = 1; i <= rows(L); i++) {
        if (substr(L[i], 1, 2) == "> " & rows(N)) N[rows(N)] = N[rows(N)] + substr(L[i], 3, .)
        else N = N \ L[i]
    }
    N = N \ L
    if (ci) N = strlower(N)
    miss = J(0, 1, "")
    for (i = 1; i <= rows(C); i++) {
        c = C[i]
        if (strtrim(c) == "") continue
        eol = (substr(c, -5, .) == "<EOL>")
        if (eol) c = substr(c, 1, strlen(c) - 5)
        if (ci) c = strlower(c)
        ok = 0
        for (j = 1; j <= rows(N) & !ok; j++) {
            if (eol) ok = (substr(strrtrim(N[j]), -strlen(strrtrim(c)), .) == strrtrim(c))
            else ok = (strpos(N[j], c) > 0)
            if (!ok & older) {
                sq = ustrregexra(strtrim(c), "\s+", " ")
                if (eol) ok = (substr(ustrregexra(strrtrim(N[j]), "\s+", " "), -strlen(sq), .) == sq)
                else ok = (strpos(ustrregexra(N[j], "\s+", " "), sq) > 0)
            }
        }
        if (!ok) miss = miss \ C[i]
    }
    printf("{txt}quoted messages: %f checked, %f not found in the log\n", rows(C), rows(miss))
    for (i = 1; i <= rows(miss); i++) printf("{err}  not in log: %s\n", miss[i])
    if (rows(miss)) exit(error(9))
}
end
_vclaims "$VALDIR/block_output.log" "$VALDIR/0407_32_ch_06.claims.txt"
_return restore _vblock

* ==================== Checks on what the text says =================
matrix BD = r(atet_comp_b)
matrix BW = r(atet_comp_w)
matrix list BD
matrix list BW
assert abs(BD[1,1] - 4.29) < 0.005 & abs(BW[1,1] - 2/3) < 0.0001
assert abs(BD[1,2] - 3.52) < 0.005 & abs(BW[1,2] - 1/6) < 0.0001
assert abs(BD[1,3] + 0.24) < 0.005 & abs(BW[1,3] - 1/6) < 0.0001
matrix E = e(b)
assert abs(E[1,1] - 3.40) < 0.005
assert reldif(BW[1,1]*BD[1,1] + BW[1,2]*BD[1,2] + BW[1,3]*BD[1,3], E[1,1]) < 1e-6
return list

display as result "VALIDATION PASSED: 32_ch_06"
