*! version 1.0.2  Eric A. Booth  27dec2026
*! 1.0.1: a respondent who skipped an item stays in; the index averages the
*!   items answered, and only respondents who answered none are left out.
*! likertscale: scale construction in one auditable step: index, alpha, percent-agree
program define likertscale, rclass
    version 16.0
    syntax varlist(min=2 numeric) [if] [in], ///
        [AGree(numlist integer >=1) GENStub(name) INDex(name) noALpha noREPort]

    marksample touse, novarlist
    * keep anyone who answered at least one item
    tempvar nans
    quietly egen `nans' = rownonmiss(`varlist') if `touse'
    quietly replace `touse' = 0 if `nans' == 0
    quietly count if `touse'
    if r(N) == 0 error 2000
    local N = r(N)
    local K : word count `varlist'

    * default agree set: top two points of the observed scale range
    if "`agree'" == "" {
        local hi = .
        local lo = .
        foreach v of local varlist {
            quietly summarize `v' if `touse'
            if r(max) > `hi' | `hi' >= . local hi = r(max)
            if r(min) < `lo' | `lo' >= . local lo = r(min)
        }
        local agree "`=`hi'-1' `hi'"
        if `lo' >= `hi' - 1 {
            di as txt "note: agree = {`agree'} covers every answer in the data," ///
                " so each percent-agree variable is 100;"
            di as txt "      name the values that count as agreement in agree()."
        }
    }

    if "`index'" == "" local index scaleindex
    if "`genstub'" == "" local genstub agree
    * every name is checked before any variable is made
    confirm new variable `index'
    forvalues i = 1/`K' {
        confirm new variable `genstub'`i'
        if "`genstub'`i'" == "`index'" {
            di as error "likertscale: index() and genstub() both name `index'"
            exit 110
        }
    }

    * reliability
    local a = .
    if "`alpha'" != "noalpha" {
        quietly alpha `varlist' if `touse'
        local a = r(alpha)
    }

    * row-wise index
    quietly egen `index' = rowmean(`varlist') if `touse'
    label variable `index' "Row-mean index of `K' items"

    * top-box percent-agree companions
    local made ""
    local i = 0
    foreach v of local varlist {
        local ++i
        quietly gen byte `genstub'`i' = 0 if `touse' & !missing(`v')
        foreach a1 of local agree {
            * decimal codes such as .5 or 1.7 are matched within float precision
            quietly replace `genstub'`i' = 100 if `touse' & (`v' == `a1' ///
                | (`v' != int(`v') & reldif(`v', `a1') < 1e-6))
        }
        * the label keeps to the 80 characters that Stata allows
        mata: _ls_label("`v'", "`genstub'`i'")
        local made "`made' `genstub'`i'"
    }

    if "`report'" != "noreport" {
        di as txt _n "likertscale: " as res `K' as txt " items, N = " ///
            as res `N' as txt ", agree = {" as res "`agree'" as txt "}"
        if `a' < . {
            di as txt "  Cronbach's alpha " as res %5.3f `a'
            if `a' < 0.70 di as txt "  below the 0.70 research floor:" ///
                " inspect item-rest correlations before averaging."
            if `a' > 0.95 di as txt "  above 0.95: items may be redundant" ///
                " rather than reliable."
        }
        quietly summarize `index' if `touse'
        di as txt "  index {bf:`index'}: mean " as res %5.2f r(mean) ///
            as txt ", sd " as res %5.2f r(sd)
        di as txt "  built:`made'"
    }

    return scalar N     = `N'
    return scalar items = `K'
    return scalar alpha = `a'
    return local  agree  "`agree'"
    return local  index  "`index'"
    return local  agreevars "`made'"
end

version 16.0
mata:
void _ls_label(string scalar from, string scalar to)
{
    string scalar s
    s = st_varlabel(from)
    if (s == "") s = from
    st_varlabel(to, usubstr("% agree: " + s, 1, 80))
}
end
