* ----------------------------------------------------------------------------
* Validation script 0516: 51_ch_21__claim2
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 628 (Chapter 13)
* Claim: llmsieve box: the command computes the chapter's convergence delta
* for every row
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
* -- earlier block 51_ch_21 (51_ch13.tex:628)
mata:
real scalar lev(string scalar a,
                string scalar b) {
    real scalar na, nb, i, j, c
    real matrix d
    na = ustrlen(a) ; nb = ustrlen(b)
    if (na==0) return(nb)
    if (nb==0) return(na)
    d = J(na+1, nb+1, 0)
    for (i=1; i<=na+1; i++) d[i,1] = i-1
    for (j=1; j<=nb+1; j++) d[1,j] = j-1
    for (i=2; i<=na+1; i++) {
      for (j=2; j<=nb+1; j++) {
        c = (usubstr(a,i-1,1)==
             usubstr(b,j-1,1) ? 0 : 1)
        d[i,j] = min((d[i-1,j]+1, d[i,j-1]+1,
                      d[i-1,j-1]+c))
      }
    }
    return(d[na+1,nb+1])
}
real scalar delta(string scalar a,
                  string scalar b) {
    real scalar m
    m = max((ustrlen(a), ustrlen(b)))
    if (m==0) return(0)
    return(lev(a,b)/m)
}
end

* -- setup for this block
clear
input str60 pass1 str60 pass2
"transportation barrier"          "transportation barrier"
"childcare gap on Tuesdays"       "childcare gap on Tuesday"
"no barrier reported"             "no barrier reported"
"schedule conflict with work"     "client lost housing in March"
end
set obs 5
replace pass1 = "niño" in 5
replace pass2 = "nino" in 5

* ==================== The block as printed =========================
llmsieve pass1 pass2, gendelta(dl) noreport

* ==================== Checks on what the text says =================
gen double dm = .
forvalues i = 1/5 {
    mata: st_store(`i', "dm", delta(st_sdata(`i', "pass1"), st_sdata(`i', "pass2")))
}
assert abs(dl - dm) < 1e-12

display as result "VALIDATION PASSED: 51_ch_21__claim2"
