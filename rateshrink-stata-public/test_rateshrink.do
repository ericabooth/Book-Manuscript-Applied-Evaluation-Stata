* ==========================================================================
* test_rateshrink.do: test battery for rateshrink v0.1.3
* Run from any scratch directory:  stata-mp -b do test_rateshrink.do "<package folder>"
* All paths are set in globals below; nothing else is hard-coded.
* ==========================================================================
* pkgroot: argument 1 if given, else an existing $pkgroot, else the
* current folder when it holds rateshrink.ado (a repo clone), else the folder
* of the rateshrink.ado that findfile locates on the adopath.
if `"`1'"' != "" global pkgroot `"`1'"'
if `"$pkgroot"' == "" {
    capture confirm file `"`c(pwd)'/rateshrink.ado"'
    if !_rc global pkgroot `"`c(pwd)'"'
    else {
        findfile rateshrink.ado
        local _fn `"`r(fn)'"'
        global pkgroot = substr(`"`_fn'"', 1, strlen(`"`_fn'"') - strlen("/rateshrink.ado"))
    }
}

version 16.0
clear all
set more off
set seed 20260706
adopath ++ "$pkgroot"
which rateshrink

* --------------------------------------------------------------------------
* Test 1: ebbeta (default) -- book-style setup: sites with caseloads 5-500,
* true completion rates near 0.20.  Checks returns, labels, and the two
* core shrinkage properties.
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "TEST 1: ebbeta basics + shrinkage geometry"
clear
set obs 25
gen site  = _n
gen n     = 5 + int(495*runiform()^2)
gen ptrue = rbeta(8, 32)
gen y     = rbinomial(n, ptrue)
* force one small-n zero-success site (the book's site-26 pattern)
replace n = 7 in 1
replace y = 0 in 1

rateshrink, success(y) denominator(n) generate(pshrunk) id(site)

assert "`r(type)'" == "ebbeta"
assert r(alpha) > 0 & r(alpha) < .
assert r(beta)  > 0 & r(beta)  < .
assert r(N) == 25
scalar pbar    = r(mean)
scalar maxmove = r(maxmove)
assert pbar > 0 & pbar < 1
assert !missing(pshrunk)

gen double praw = y/n
* (a) shrunken rate lies between the raw rate and the grand (prior) mean:
*     same side, and never further from the mean than the raw rate
assert (praw - pbar)*(praw - pshrunk) >= -1e-10
assert abs(pshrunk - pbar) <= abs(praw - pbar) + 1e-10
* r(maxmove) matches the data and the most-moved unit was identified
local mu `"`r(maxunit)'"'
assert `"`mu'"' != ""
assert strpos(`"`mu'"', "= .") == 0     // unit label resolved, not missing
gen double amove = abs(pshrunk - praw)
summarize amove, meanonly
assert reldif(r(max), maxmove) < 1e-12

* (b) book qualitative behavior: the small-n zero-success site is pulled
*     up hard, well off zero and toward the pack
assert pshrunk[1] > praw[1]
assert pshrunk[1] > 0.5*pbar
assert amove[1]   > 0.05
drop praw amove

* --------------------------------------------------------------------------
* Test 2: small-n units move more than large-n units at the SAME raw rate
* (ebbeta), plus ci() posterior interval checks.
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "TEST 2: ebbeta small-n vs large-n + ci()"
clear
set obs 22
gen unit = _n
gen n    = 20 + int(180*runiform())
gen y    = rbinomial(n, 0.2)
* two crafted units with identical raw rate 0.60 but very different n
replace n = 5   in 21
replace y = 3   in 21
replace n = 200 in 22
replace y = 120 in 22

rateshrink, success(y) denominator(n) generate(ps) ci(95) id(unit)

gen double praw = y/n
gen double move = abs(ps - praw)
assert reldif(praw[21], praw[22]) < 1e-12   // same raw rate by construction
assert move[21] > move[22]                  // small n pulled harder
* ci() sanity: bounds bracket the posterior mean and live in [0,1]
assert !missing(ps_lb) & !missing(ps_ub)
assert ps_lb <= ps & ps <= ps_ub
assert ps_lb >= 0 & ps_ub <= 1
assert ps_ub > ps_lb
* wider level => wider interval
rateshrink, success(y) denominator(n) generate(ps2) ci(50)
assert ps2_lb >= ps_lb - 1e-12 & ps2_ub <= ps_ub + 1e-12

* --------------------------------------------------------------------------
* Test 3: ebgamma -- event counts with exposure denominators; rates may
* exceed 1.  Same geometry checks against the exposure-weighted grand rate.
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "TEST 3: ebgamma basics + geometry + ci()"
clear
set obs 20
gen unit    = _n
gen expos   = 10 + int(990*runiform()^2)
gen mu_true = rgamma(4, .05)          // mean event rate ~ 0.20
gen y       = rpoisson(expos*mu_true)
* crafted pair: identical raw rate, exposures 10 vs 800
replace expos = 10  in 19
replace y     = 8   in 19             // raw rate 0.80
replace expos = 800 in 20
replace y     = 640 in 20             // raw rate 0.80

rateshrink, success(y) denominator(expos) generate(rs) type(ebgamma) ci(90) id(unit)

assert "`r(type)'" == "ebgamma"
assert r(alpha) > 0 & r(beta) > 0
scalar rbar = r(mean)
* exposure-weighted grand rate = total events / total exposure
summarize y, meanonly
scalar sumy = r(sum)
summarize expos, meanonly
assert reldif(rbar, sumy/r(sum)) < 1e-10

gen double rraw = y/expos
assert (rraw - rbar)*(rraw - rs) >= -1e-10
assert abs(rs - rbar) <= abs(rraw - rbar) + 1e-10
gen double gmove = abs(rs - rraw)
assert gmove[19] > gmove[20]          // small exposure pulled harder
* ci() sanity for the gamma posterior
assert !missing(rs_lb) & !missing(rs_ub)
assert rs_lb <= rs & rs <= rs_ub
assert rs_lb >= 0
assert rs_ub > rs_lb

* --------------------------------------------------------------------------
* Test 4: if/in restrictions and missing handling
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "TEST 4: if/in + missings"
clear
set obs 30
gen unit = _n
gen n    = 10 + int(100*runiform())
gen y    = rbinomial(n, 0.25)
replace y = . in 30                   // missing numerator ignored

rateshrink if unit <= 20, success(y) denominator(n) generate(psub)
assert r(N) == 20
assert !missing(psub) if unit <= 20
assert  missing(psub) if unit >  20

rateshrink in 5/25, success(y) denominator(n) generate(pin)
assert r(N) == 21
assert missing(pin[1]) & missing(pin[30])

* --------------------------------------------------------------------------
* Test 5: deliberate error cases -- capture and assert the exit codes
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "TEST 5: error handling"
clear
set obs 10
gen n = 10
gen y = 5
replace y = 12 in 1                   // success > denominator

* (a) success > denominator under ebbeta -> 459
capture noisily rateshrink, success(y) denominator(n) generate(zz)
assert _rc == 459
capture confirm variable zz
assert _rc != 0                       // nothing generated on error

* (b) ...but the same data are legal under ebgamma
replace y = 5 in 1
replace y = 12 in 2
rateshrink, success(y) denominator(n) generate(zz) type(ebgamma)
drop zz
* (0.1.3) put row 2 back, so each case below has exactly one bad value and
* its own check is the one that stops the command
replace y = 5 in 2

* (c) invalid type() -> 198
capture rateshrink, success(y) denominator(n) generate(zz) type(bogus)
assert _rc == 198

* (d) invalid ci() level -> 198
capture rateshrink, success(y) denominator(n) generate(zz) ci(150)
assert _rc == 198

* (e) existing generate() variable -> 110
gen taken = 1
capture rateshrink, success(y) denominator(n) generate(taken)
assert _rc == 110

* (f) negative success -> 459
replace y = -2 in 3
capture rateshrink, success(y) denominator(n) generate(zz)
assert _rc == 459
replace y = 5 in 3

* (g) nonpositive denominator -> 459 (success is 0 there too, so only the
*     denominator check can stop it)
replace n = 0 in 4
replace y = 0 in 4
capture rateshrink, success(y) denominator(n) generate(zz)
assert _rc == 459
capture confirm variable zz
assert _rc != 0

* --------------------------------------------------------------------------
* Test 6: rel() -- Beta-binomial reliability n/(n + alpha + beta)
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "TEST 6: rel() reliability"
clear
set obs 25
gen site = _n
gen n    = 5 + int(495*runiform()^2)
gen y    = rbinomial(n, rbeta(8, 32))

rateshrink, success(y) denominator(n) generate(pr) rel(reliab) id(site)

* (a) reliability exists, is labeled, and lies in (0, 1]
assert !missing(reliab)
assert reliab > 0 & reliab <= 1
local rlab : variable label reliab
assert `"`rlab'"' != ""

* (b) reliability matches the formula from the stored prior
scalar a = r(alpha)
scalar b = r(beta)
gen double relcheck = n/(n + a + b)
assert reldif(reliab, relcheck) < 1e-12

* (c) r(meanrel) matches the data
scalar mr = r(meanrel)
assert mr > 0 & mr <= 1
summarize reliab, meanonly
assert reldif(r(mean), mr) < 1e-12

* (d) larger-n units have (weakly) higher reliability at the same prior
sort n
assert reliab >= reliab[_n-1] in 2/L

* (e) reliability equals the shrinkage weight on the unit's own data:
*     pshrunk = reliab*praw + (1 - reliab)*priormean
gen double praw6  = y/n
gen double blend6 = reliab*praw6 + (1 - reliab)*(a/(a + b))
assert reldif(pr, blend6) < 1e-10

* (f) rel() with type(ebgamma) -> 198
capture rateshrink, success(y) denominator(n) generate(zz6) type(ebgamma) rel(r6)
assert _rc == 198
capture confirm variable zz6
assert _rc != 0
capture confirm variable r6
assert _rc != 0

* --------------------------------------------------------------------------
* Test 7 (0.1.2): ci(0) is an error, like ci(100); no ci() means no bounds
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "Test 7: ci() bounds"
clear
set obs 20
gen n = 10 + _n
gen y = mod(_n, 7)
capture noisily rateshrink, success(y) denominator(n) generate(c7) ci(0)
assert _rc == 198
capture confirm variable c7
assert _rc != 0
capture noisily rateshrink, success(y) denominator(n) generate(c7) ci(100)
assert _rc == 198
capture noisily rateshrink, success(y) denominator(n) generate(c7) ci(abc)
assert _rc == 198
rateshrink, success(y) denominator(n) generate(c7)
capture confirm variable c7_lb
assert _rc != 0
rateshrink, success(y) denominator(n) generate(c7b) ci(0.5)
confirm variable c7b_lb c7b_ub

* --------------------------------------------------------------------------
* Test 8 (0.1.3): reference values from an independent calculation.
* The numbers below were computed in Python from the method-of-moments
* formulas in the help file, outside Stata, and are frozen here. A change
* to the arithmetic in the .ado that moves any of them fails this block.
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "Test 8: reference values (ebbeta and ebgamma)"
clear
input y n
 4  40
30 100
50 100
40 200
end
gen unit = _n
rateshrink, success(y) denominator(n) generate(p8) rel(r8)
assert reldif(r(alpha), 1.78045250415) < 1e-9
assert reldif(r(beta),  4.69392023821) < 1e-9
assert reldif(r(mean),  0.275)         < 1e-12
assert reldif(p8[1], 0.124379354966) < 1e-9
assert reldif(p8[2], 0.298479828391) < 1e-9
assert reldif(p8[3], 0.486318455516) < 1e-9
assert reldif(p8[4], 0.202351758958) < 1e-9
assert reldif(r8[1], 0.860689400194) < 1e-9
assert reldif(r8[4], 0.968643213894) < 1e-9
clear
input y expos
 2  10
30 100
 5  50
80 200
end
rateshrink, success(y) denominator(expos) generate(g8) type(ebgamma)
assert reldif(r(alpha), 14.7669902913) < 1e-9
assert reldif(r(beta),  45.4368932039) < 1e-9
assert reldif(r(mean),  0.325)         < 1e-12
assert reldif(g8[1], 0.302451838879) < 1e-9
assert reldif(g8[2], 0.307810413885) < 1e-9
assert reldif(g8[3], 0.207121057986) < 1e-9
assert reldif(g8[4], 0.386115506329) < 1e-9

* --------------------------------------------------------------------------
* Test 9 (0.1.3): interval bounds are the posterior percentiles. The check
* runs the distribution function (ibeta, gammap) on each bound, the reverse
* of the inverse functions the .ado uses.
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "Test 9: posterior percentiles"
clear
input y n
 4  40
30 100
50 100
40 200
end
rateshrink, success(y) denominator(n) generate(p9) ci(95)
scalar a = r(alpha)
scalar b = r(beta)
assert reldif(ibeta(y + a, n - y + b, p9_lb), 0.025) < 1e-8
assert reldif(ibeta(y + a, n - y + b, p9_ub), 0.975) < 1e-8
rateshrink, success(y) denominator(n) generate(g9) type(ebgamma) ci(90)
scalar a = r(alpha)
scalar b = r(beta)
assert reldif(gammap(y + a, g9_lb*(n + b)), 0.05) < 1e-8
assert reldif(gammap(y + a, g9_ub*(n + b)), 0.95) < 1e-8

* --------------------------------------------------------------------------
* Test 10 (0.1.3): each input check on clean data with one bad value, and
* the boundary values the checks must allow
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "Test 10: input checks and their boundaries"
clear
set obs 6
gen n = 10*_n
gen y = _n
* success equal to the denominator is a legal proportion of 1
replace y = n in 6
rateshrink, success(y) denominator(n) generate(ok10)
assert r(N) == 6
drop ok10
* exactly two units is enough; one is not
rateshrink in 1/2, success(y) denominator(n) generate(two10)
assert r(N) == 2
capture noisily rateshrink in 1, success(y) denominator(n) generate(one10)
assert _rc == 2001
capture confirm variable one10, exact
assert _rc != 0
* ebgamma with no events at all
replace y = 0
capture noisily rateshrink, success(y) denominator(n) generate(z10) type(ebgamma)
assert _rc == 459
capture confirm variable z10, exact
assert _rc != 0

* --------------------------------------------------------------------------
* Test 11 (0.1.3): missing values with no if or in, and the stored labels
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "Test 11: missing values, r(maxunit), r(generate)"
clear
input str8 name y n
"alpha"   1  50
"bravo"   9  50
"charlie" 0   5
"delta"   .  40
"echo"    6   .
"fox"     4  30
end
gen code = 100 + _n
rateshrink, success(y) denominator(n) generate(p11) id(name)
assert r(N) == 4
assert missing(p11) if inlist(name, "delta", "echo")
assert !missing(p11) if !inlist(name, "delta", "echo")
assert "`r(generate)'" == "p11"
* the unit that moves most is the small zero, named by its id
assert `"`r(maxunit)'"' == "name = charlie"
rateshrink, success(y) denominator(n) generate(q11) id(code)
assert `"`r(maxunit)'"' == "code = 103"
rateshrink, success(y) denominator(n) generate(s11)
assert `"`r(maxunit)'"' == "observation 3"
* with if, the most-moved unit comes from the units in the sample
rateshrink if name != "charlie", success(y) denominator(n) generate(t11) id(name)
assert `"`r(maxunit)'"' != "name = charlie"
assert `"`r(maxunit)'"' != "name = delta"
assert `"`r(maxunit)'"' != "name = echo"

* --------------------------------------------------------------------------
* Test 12 (0.1.3): fallback priors, and names that are already taken
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as text "Test 12: fallbacks and taken names"
* rates spread so widely that no Beta prior has that mean and variance:
* the command falls back to Beta(1, 1)
clear
input y n
 0 100
100 100
 0 100
100 100
end
rateshrink, success(y) denominator(n) generate(u12)
assert r(alpha) == 1 & r(beta) == 1
* identical rates: no variance between units, so tau2 is set to 1e-6
clear
input y expos
 2  10
 4  20
 6  30
end
rateshrink, success(y) denominator(expos) generate(v12) type(ebgamma)
assert reldif(r(beta), 0.2/1e-6) < 1e-9
assert r(alpha) > 0
* a taken name in ci() or rel() stops the command before it creates anything
gen w12_lb = 1
capture rateshrink, success(y) denominator(expos) generate(w12) ci(95)
assert _rc == 110
capture confirm variable w12, exact
assert _rc != 0
drop w12_lb
gen w12_ub = 1
capture rateshrink, success(y) denominator(expos) generate(w12) ci(95)
assert _rc == 110
capture confirm variable w12, exact
assert _rc != 0
drop w12_ub
gen taken12 = 1
capture rateshrink, success(y) denominator(expos) generate(w12) rel(taken12)
assert _rc == 110
capture confirm variable w12, exact
assert _rc != 0
* rel() may not reuse a name the command is about to create
capture noisily rateshrink, success(y) denominator(expos) generate(w12) rel(w12)
assert _rc == 198
capture confirm variable w12, exact
assert _rc != 0
capture noisily rateshrink, success(y) denominator(expos) generate(w12) ci(95) rel(w12_lb)
assert _rc == 198
capture confirm variable w12, exact
assert _rc != 0
* ...while ci() with any other rel() name works
rateshrink, success(y) denominator(expos) generate(w12) ci(95) rel(r12)
confirm variable w12 w12_lb w12_ub r12, exact

* --------------------------------------------------------------------------
* Test 13 (0.2.0): options from the published paper: adams(), threshold()
* with pbelow(), minrel()
* --------------------------------------------------------------------------
display as text "Test 13: adams(), threshold() with pbelow(), minrel()"
* 60 sites with true rates near 0.10 and caseloads 7 to about 400; site 1
* has 0 successes in 7 cases, the small zero-rate unit of the paper
clear
set seed 20261211
set obs 60
gen long n = 7 + int(393*runiform()^2)
gen long y = rbinomial(n, rbeta(8, 72))
replace n = 7 in 1
replace y = 0 in 1
rateshrink, success(y) denominator(n) generate(e13) rel(r13) adams(a13) ///
    threshold(0.05) pbelow(p13) minrel(0.7)
local a = r(alpha)
local b = r(beta)
local M = `a' + `b'
* adams() is the Adams (2009) formula, rebuilt here from the returned prior
gen double vt13 = `a'*`b'/((`a' + `b')^2*(`a' + `b' + 1))
gen double chk13 = vt13/(vt13 + (y/n)*(1 - y/n)/n)
assert reldif(a13, chk13) < 1e-12
* the paper's point: a raw rate of 0 or 1 gets Adams reliability 1 at any n,
* while rel() stays n/(n + M), far below 1 for a 7-case unit
assert `M' > 7
assert a13 == 1 if y == 0 | y == n
assert r13[1] < 0.5 & reldif(r13[1], 7/(7 + `M')) < 1e-12

quietly summarize a13, meanonly
assert reldif(r(mean), 0) != 0
* pbelow() is the posterior Beta(y + a, n - y + b) cdf at the threshold
gen double chkp13 = ibeta(y + `a', n - y + `b', 0.05)
assert reldif(p13, chkp13) < 1e-12
* ...which is one half at each unit's own posterior median
rateshrink, success(y) denominator(n) generate(m13) threshold(0.05) pbelow(q13)
assert reldif(q13, p13) < 1e-12
forvalues i = 1/`=_N' {
    local med = invibeta(y[`i'] + `a', n[`i'] - y[`i'] + `b', 0.5)
    assert reldif(ibeta(y[`i'] + `a', n[`i'] - y[`i'] + `b', `med'), 0.5) < 1e-9
}
* a higher threshold can only raise the probability of being below it
rateshrink, success(y) denominator(n) generate(h13) threshold(0.10) pbelow(ph13)
assert ph13 >= p13
* minrel(): the reported caseload is the first whole n that reaches the target
rateshrink, success(y) denominator(n) generate(k13) minrel(0.7)
local minn = r(minn)
assert r(minrel) == 0.7
assert `minn'/(`minn' + `M') >= 0.7
assert (`minn' - 1)/(`minn' - 1 + `M') < 0.7
* reliability 0.5 needs exactly the prior sample size, rounded up
rateshrink, success(y) denominator(n) generate(k13b) minrel(0.5)
assert r(minn) == ceil(`M' - 1e-9)
* input checks, one at a time; nothing is created when a check fails
capture noisily rateshrink, success(y) denominator(n) generate(x13) pbelow(z13)
assert _rc == 198
capture noisily rateshrink, success(y) denominator(n) generate(x13) threshold(0.2)
assert _rc == 198
foreach t in 0 1 1.5 -0.1 abc . {
    capture noisily rateshrink, success(y) denominator(n) generate(x13) ///
        threshold(`t') pbelow(z13)
    assert _rc == 198
}
foreach t in 0 1 2 abc . {
    capture noisily rateshrink, success(y) denominator(n) generate(x13) minrel(`t')
    assert _rc == 198
}
capture noisily rateshrink, success(y) denominator(n) generate(x13) adams(x13)
assert _rc == 198
capture noisily rateshrink, success(y) denominator(n) generate(x13) rel(z13) adams(z13)
assert _rc == 198
capture noisily rateshrink, success(y) denominator(n) generate(x13) ci(95) ///
    threshold(0.2) pbelow(x13_ub)
assert _rc == 198
capture noisily rateshrink, success(y) denominator(n) generate(x13) adams(a13)
assert _rc == 110
foreach o in "adams(z13)" "threshold(0.2) pbelow(z13)" "minrel(0.7)" {
    capture noisily rateshrink, success(y) denominator(n) generate(x13) ///
        type(ebgamma) `o'
    assert _rc == 198
}
capture confirm variable x13, exact
assert _rc != 0
capture confirm variable z13, exact
assert _rc != 0

* --------------------------------------------------------------------------
* Done
* --------------------------------------------------------------------------
display as text "{hline 70}"
display as result "ALL rateshrink TESTS PASSED"
display as text "{hline 70}"
