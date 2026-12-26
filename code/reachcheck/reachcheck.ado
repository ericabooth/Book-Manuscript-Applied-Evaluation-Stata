*! version 1.0.1  Eric A. Booth  27dec2026
*! reachcheck: compare a responding sample's composition against target-population margins
program define reachcheck, rclass
    version 16.0
    syntax varname(numeric) [if] [in], TARget(numlist >=0) ///
        [TOLerance(real 5.0) noREPort]

    marksample touse
    quietly count if `touse'
    if r(N) == 0 error 2000
    local N = r(N)

    * levels present in the sample, in value order
    quietly levelsof `varlist' if `touse', local(levels)
    local K : word count `levels'
    local T : word count `target'
    if `K' != `T' {
        di as error "reachcheck: {bf:`varlist'} has `K' categories in the sample " ///
            "but target() lists `T' values"
        di as error "  sample categories: `levels'"
        exit 198
    }

    * auto-detect shares (sum near 1) vs percentages (sum near 100)
    local tsum = 0
    foreach t of local target {
        local tsum = `tsum' + `t'
    }
    local scale = 1
    if `tsum' <= 1.5 local scale = 100
    if !inrange(`tsum'*`scale', 95, 105) {
        di as error "reachcheck: target() sums to " %6.3f `tsum' ///
            "; expected shares summing to 1 or percentages summing to 100"
        exit 198
    }

    tempname table
    matrix `table' = J(`K', 4, .)
    matrix colnames `table' = sample_pct target_pct gap_pp ratio

    local vlab : value label `varlist'
    local maxgap = 0
    local maxi = 0
    local chi2 = 0
    local rn ""
    forvalues i = 1/`K' {
        local lev : word `i' of `levels'
        local tgt : word `i' of `target'
        local tgt = `tgt' * `scale'
        quietly count if `touse' & (`varlist' == `lev' | (`varlist' != int(`varlist') & reldif(`varlist', `lev') < 1e-14))
        local spct = 100 * r(N) / `N'
        local gap = `spct' - `tgt'
        matrix `table'[`i',1] = `spct'
        matrix `table'[`i',2] = `tgt'
        matrix `table'[`i',3] = `gap'
        matrix `table'[`i',4] = cond(`tgt'>0, `spct'/`tgt', .)
        * undefined (missing) when a category with respondents has a zero target
        local chi2 = `chi2' + cond(`tgt'>0, ///
            `N' * (`spct'/100 - `tgt'/100)^2 / (`tgt'/100), .)
        mata: _rc_label("`vlab'", "`lev'", "", "`i'", 19)
        local rn `"`rn' "`name`i''""'
        if abs(`gap') > abs(`maxgap') {
            local maxgap = `gap'
            local maxi = `i'
        }
    }
    matrix rownames `table' = `rn'
    local df = `K' - 1
    local p = chi2tail(`df', `chi2')

    if "`report'" != "noreport" {
        di as txt _n "Reach check: {bf:`varlist'} " ///
            "(N = " as res `N' as txt " respondents)"
        di as txt "{hline 60}"
        di as txt %-20s "category" %10s "sample %" %10s "target %" ///
            %9s "gap pp" %8s "ratio"
        di as txt "{hline 60}"
        forvalues i = 1/`K' {
            di as txt %-20s `"`macval(cell`i')'"' ///
                as res %10.1f `table'[`i',1] %10.1f `table'[`i',2] ///
                %9.1f `table'[`i',3] %8.2f `table'[`i',4]
        }
        di as txt "{hline 60}"
        di as txt "largest gap: " as res %4.1f `maxgap' as txt " pp on " ///
            as res `"`macval(show`maxi')'"'
        di as txt "goodness of fit vs target: chi2(" as res `df' as txt ") = " ///
            as res %6.1f `chi2' as txt ", p = " as res %6.4f `p'
        if abs(`tsum'*`scale' - 100) > .5 {
            di as txt "note: target() sums to " as res %5.1f `tsum'*`scale' ///
                as txt " percent, not 100; the gaps and the test use it as typed."
        }
        if abs(`maxgap') > `tolerance' + 1e-9 {
            di as txt _n "The responding sample is off its target by more than " ///
                as res `tolerance' as txt " pp."
            di as txt "Consider raking to the target margins " ///
                "({stata ssc describe ipfraking:ipfraking}) and, either way,"
            di as txt "report the gap beside the response rate."
        }
        else {
            di as txt _n "All gaps within " as res `tolerance' ///
                as txt " pp of target; report the table and proceed."
        }
    }

    return matrix table = `table'
    return scalar N      = `N'
    return scalar maxgap = `maxgap'
    return scalar chi2   = `chi2'
    return scalar df     = `df'
    return scalar p      = `p'
    return local  maxgap_category `"`macval(show`maxi')'"'
end

version 16.0
mata:
// one category of a table: its printed cell and a legal matrix row name
void _rc_label(string scalar vlab, string scalar lev, string scalar pre,
               string scalar i, real scalar width)
{
    string scalar s, n, one
    s = ""
    if (vlab != "") {
        if (st_vlexists(vlab)) s = st_vlmap(vlab, strtoreal(lev))
    }
    if (s == "") {
        // a stored decimal prints as .1, not .1000000014901161
        s = strofreal(strtoreal(lev), "%9.0g")
        if (!strpos(lev, ".") | floatround(strtoreal(s)) != floatround(strtoreal(lev))) s = lev
    }
    s = pre + s
    st_local("show" + i, s)
    st_local("cell" + i, udstrlen(s) <= width ? s :
        abbrev(subinstr(s, ".", ""), width))
    // quotes and macro characters cannot be part of a row name; 32 is the limit
    n = ustrregexra(s, "[\x22\x60]|\x24(?=[A-Za-z_{])", "")
    n = strtrim(usubstr(n, 1, 32))
    one = st_tempname()
    st_matrix(one, 0)
    if (_stata("matrix rownames " + one + " = " + char(34) + n + char(34), 1)) {
        n = strtrim(subinstr(subinstr(n, ".", ""), ":", ""))
        if (_stata("matrix rownames " + one + " = " + char(34) + n + char(34), 1)) {
            n = "category" + i
        }
    }
    st_local("name" + i, n)
}
end
