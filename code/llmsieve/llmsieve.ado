*! version 1.0.3  Eric A. Booth  27dec2026
*! 1.0.2: gendelta() and genflag() abbreviate to gend() and genf()
*! 1.0.1: closing note on what a low delta measures
*! llmsieve: convergence delta between two LLM passes; route unstable rows to humans
program define llmsieve, rclass
    version 16.0
    syntax varlist(min=2 max=2 string) [if] [in], ///
        [THREShold(real 0.15) GENDelta(name) GENFlag(name) noREPort]

    if "`gendelta'" != "" confirm new variable `gendelta'
    if "`genflag'" != "" {
        confirm new variable `genflag'
        if "`genflag'" == "`gendelta'" {
            di as error "llmsieve: gendelta() and genflag() both name `genflag'"
            exit 110
        }
    }

    marksample touse, novarlist
    quietly count if `touse'
    if r(N) == 0 error 2000
    local N = r(N)

    tokenize `varlist'
    local v1 `1'
    local v2 `2'

    tempvar delta
    quietly gen double `delta' = .
    mata: _llmsieve_delta("`v1'", "`v2'", "`delta'", "`touse'")

    tempvar flag
    quietly gen byte `flag' = `delta' > `threshold' if `touse' & !missing(`delta')
    quietly count if `flag' == 1
    local nflag = r(N)
    quietly summarize `delta' if `touse'
    local mean = r(mean)
    local max  = r(max)

    if "`report'" != "noreport" {
        di as txt _n "llmsieve: convergence delta between {bf:`v1'} and {bf:`v2'}" ///
            " (N = " as res `N' as txt ")"
        di as txt "  mean delta " as res %6.3f `mean' ///
            as txt ", max " as res %6.3f `max'
        local ttxt = cond(reldif(`threshold', round(`threshold', .01)) < 1e-12, ///
            strofreal(`threshold', "%4.2f"), strofreal(`threshold', "%9.0g"))
        di as txt "  rows above threshold(" as res "`ttxt'" ///
            as txt "), routed to human review: " as res `nflag' ///
            as txt " of " as res `N'
        di as txt "  a low delta measures stability, not correctness;"
        di as txt "  keep the gold-standard kappa."
    }

    if "`gendelta'" != "" {
        quietly gen double `gendelta' = `delta'
        label variable `gendelta' "llmsieve: normalized edit distance"
    }
    if "`genflag'" != "" {
        quietly gen byte `genflag' = `flag'
        label variable `genflag' "llmsieve: route to human review"
    }

    return scalar N       = `N'
    return scalar flagged = `nflag'
    return scalar mean    = `mean'
    return scalar max     = `max'
    return scalar threshold = `threshold'
end

version 16.0
mata:
void _llmsieve_delta(string scalar v1, string scalar v2,
                     string scalar dv, string scalar touse)
{
    real colvector use
    string colvector a, b
    real scalar i, n, la, lb, m
    real colvector d

    a = st_sdata(., v1, touse)
    b = st_sdata(., v2, touse)
    n = rows(a)
    d = J(n, 1, .)
    for (i = 1; i <= n; i++) {
        la = ustrlen(a[i]); lb = ustrlen(b[i])
        m = max((la, lb))
        if (m == 0) d[i] = 0
        else d[i] = _llmsieve_lev(a[i], b[i]) / m
    }
    st_store(., dv, touse, d)
}

real scalar _llmsieve_lev(string scalar s, string scalar t)
{
    real scalar n, m, i, j, cost
    real rowvector prev, curr
    string rowvector sc, tc
    n = ustrlen(s); m = ustrlen(t)
    if (n == 0) return(m)
    if (m == 0) return(n)
    sc = J(1, n, "")
    for (i = 1; i <= n; i++) sc[i] = usubstr(s, i, 1)
    tc = J(1, m, "")
    for (j = 1; j <= m; j++) tc[j] = usubstr(t, j, 1)
    prev = 0..m
    for (i = 1; i <= n; i++) {
        curr = J(1, m + 1, .)
        curr[1] = i
        for (j = 1; j <= m; j++) {
            cost = (sc[i] == tc[j]) ? 0 : 1
            curr[j + 1] = min((prev[j + 1] + 1, curr[j] + 1, prev[j] + cost))
        }
        prev = curr
    }
    return(prev[m + 1])
}
end
