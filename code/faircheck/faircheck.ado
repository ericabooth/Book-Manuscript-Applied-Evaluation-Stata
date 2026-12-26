*! version 1.0.2  Eric A. Booth  27dec2026
*! 1.0.1: closing note that TPR, FPR, and precision cannot all be equal when
*!        base rates differ
*! faircheck: group-wise error audit of a binary prediction against observed truth
program define faircheck, rclass
    version 16.0
    syntax varlist(min=2 max=2 numeric) [if] [in], by(varname numeric) [RATio(real 0.8) noREPort]

    marksample touse
    markout `touse' `by'
    quietly count if `touse'
    if r(N) == 0 error 2000
    local N = r(N)

    tokenize `varlist'
    local truth `1'
    local pred  `2'
    foreach v in `truth' `pred' {
        capture assert inlist(`v', 0, 1) if `touse'
        if _rc {
            di as error "faircheck: `v' must be 0/1"
            exit 198
        }
    }

    quietly levelsof `by' if `touse', local(groups)
    local G : word count `groups'
    tempname T
    matrix `T' = J(`G', 6, .)
    matrix colnames `T' = N base_rate sel_rate tpr fpr precision
    local vlab : value label `by'
    local rn ""
    local mintpr = 1
    local maxtpr = 0
    local minfpr = 1
    local maxfpr = 0
    local ntpr = 0
    local nfpr = 0
    local g = 0
    foreach lev of local groups {
        local ++g
        tempvar in
        quietly gen byte `in' = `touse' & (`by' == `lev' | (`by' != int(`by') & reldif(`by', `lev') < 1e-14))
        quietly count if `in'
        local ng = r(N)
        quietly count if `in' & `truth' == 1
        local npos = r(N)
        quietly count if `in' & `truth' == 1 & `pred' == 1
        local tp = r(N)
        quietly count if `in' & `truth' == 0 & `pred' == 1
        local fp = r(N)
        quietly count if `in' & `pred' == 1
        local ppos = r(N)
        local tpr = cond(`npos' > 0, `tp'/`npos', .)
        local fpr = cond(`ng' - `npos' > 0, `fp'/(`ng' - `npos'), .)
        local prec = cond(`ppos' > 0, `tp'/`ppos', .)
        matrix `T'[`g',1] = `ng'
        matrix `T'[`g',2] = `npos'/`ng'
        matrix `T'[`g',3] = `ppos'/`ng'
        matrix `T'[`g',4] = `tpr'
        matrix `T'[`g',5] = `fpr'
        matrix `T'[`g',6] = `prec'
        if `tpr' < . {
            local ++ntpr
            if `tpr' < `mintpr' local mintpr = `tpr'
            if `tpr' > `maxtpr' local maxtpr = `tpr'
        }
        if `fpr' < . {
            local ++nfpr
            if `fpr' < `minfpr' local minfpr = `fpr'
            if `fpr' > `maxfpr' local maxfpr = `fpr'
        }
        mata: _fc_label("`vlab'", "`lev'", "", "`g'", 12)
        local rn `"`rn' "`name`g''""'
    }
    matrix rownames `T' = `rn'
    * a gap needs the rate in at least two groups (one, when there is one group)
    local tprgap = cond(`ntpr' >= min(2, `G'), `maxtpr' - `mintpr', .)
    local fprgap = cond(`nfpr' >= min(2, `G'), `maxfpr' - `minfpr', .)
    local minsel = 1
    local maxsel = 0
    forvalues i = 1/`G' {
        if `T'[`i',3] < `minsel' local minsel = `T'[`i',3]
        if `T'[`i',3] > `maxsel' local maxsel = `T'[`i',3]
    }
    local parity = cond(`maxsel' > 0, `minsel'/`maxsel', .)
    * the small allowance keeps a ratio that equals ratio() from being flagged
    local below = cond(`parity' < ., `parity' < `ratio' - 1e-12, .)
    local rtxt = cond(reldif(`ratio', round(`ratio', .01)) < 1e-12, ///
        strofreal(`ratio', "%4.2f"), strofreal(`ratio', "%9.0g"))

    if "`report'" != "noreport" {
        di as txt _n "faircheck: {bf:`pred'} against {bf:`truth'}, by {bf:`by'}" ///
            " (N = " as res `N' as txt ")"
        di as txt "{hline 64}"
        di as txt %-13s "group" %7s "N" %8s "base" %8s "select" %8s "TPR" %8s "FPR" %8s "prec"
        di as txt "{hline 64}"
        forvalues i = 1/`G' {
            di as txt %-13s `"`macval(cell`i')'"' as res %7.0fc `T'[`i',1] ///
                %8.3f `T'[`i',2] %8.3f `T'[`i',3] %8.3f `T'[`i',4] ///
                %8.3f `T'[`i',5] %8.3f `T'[`i',6]
        }
        di as txt "{hline 64}"
        if `parity' >= . {
            di as txt "selection-rate parity ratio undefined: no row is selected"
        }
        else {
            di as txt "selection-rate parity ratio " as res %5.3f `parity' ///
                as txt cond(`below', " {bf:below the `rtxt' line}", " (clears `rtxt')")
        }
        di as txt "largest gaps across groups: TPR " as res %5.3f `tprgap' ///
            as txt ", FPR " as res %5.3f `fprgap'
        if `ntpr' < `G' | `nfpr' < `G' {
            di as txt "note: TPR is undefined in " as res `G' - `ntpr' ///
                as txt " group(s) and FPR in " as res `G' - `nfpr' ///
                as txt "; the gaps use the other groups."
        }
        di as txt "unequal base rates: an imperfect score cannot equalize TPR, FPR,"
        di as txt "and precision at once; decide which error matters and defend it."
    }

    return matrix table = `T'
    return scalar N      = `N'
    return scalar groups = `G'
    return scalar tpr_gap = `tprgap'
    return scalar fpr_gap = `fprgap'
    return scalar parity_ratio = `parity'
    return scalar parity_flag  = `below'
end

version 16.0
mata:
// one category of a table: its printed cell and a legal matrix row name
void _fc_label(string scalar vlab, string scalar lev, string scalar pre,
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
