* ----------------------------------------------------------------------------
* Validation script 0510: 51_ch_22
* Book: LaTeXBookCode/src/chapters/51_ch13.tex, line 582 (Chapter 13)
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
* -- earlier block 51_ch_21 (51_ch13.tex:547)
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

* ==================== The block as printed =========================
mata:
s1 = "Barrier: transportation, no bus route"
s2 = "Barrier: transportation; no bus route."
d1 = "Barrier: childcare, no daytime coverage"
d2 = "Barrier: scheduling conflict with shifts"
thr = 0.10
printf("stable   delta=%6.4f route=%s\n",
   delta(s1,s2),
   (delta(s1,s2)<=thr ? "ACCEPT" : "HUMAN"))
printf("divergent delta=%6.4f route=%s\n",
   delta(d1,d2),
   (delta(d1,d2)<=thr ? "ACCEPT" : "HUMAN"))
end

* ==================== Checks on what the text says =================
mata: st_local("L", strofreal(lev(s1, s2)))
assert `L' == 2
mata: st_local("M", strofreal(max((strlen(s1), strlen(s2)))))
assert `M' == 38

display as result "VALIDATION PASSED: 51_ch_22"
