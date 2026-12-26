*! version 1.0.3  Eric A. Booth  27dec2026
*! 1.0.3: phone numbers written (512)555-1234, and SSNs and dates typed against a word
*! 1.0.2: a class counts a row once even when several variables match
*! 1.0.1: a note after masking says to work on a copy of the data
*! ai_privacy_gate: scan string variables for likely PII before text leaves for a hosted LLM
program define ai_privacy_gate, rclass
    version 16.0
    syntax varlist(string) [if] [in], [Action(string) GENflag(name) noREPort]

    if "`action'" == "" local action report
    if !inlist("`action'", "report", "mask", "stop") {
        di as error "ai_privacy_gate: action() must be report, mask, or stop"
        exit 198
    }

    marksample touse, novarlist

    * PII pattern classes (Unicode regex, case-insensitive where it matters)
    local c_ssn     "(?<![0-9])[0-9]{3}-[0-9]{2}-[0-9]{4}(?![0-9])"
    local c_phone   "(\+?1[-\. ])?(\(?[0-9]{3}\)?[-\. ]|\([0-9]{3}\))[0-9]{3}[-\. ][0-9]{4}"
    local c_email   "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}"
    local c_date    "(?<![0-9])(0?[1-9]|1[0-2])[/-](0?[1-9]|[12][0-9]|3[01])[/-](19|20)[0-9]{2}(?![0-9])"
    local c_address "(?i)\b[0-9]{1,5} [A-Za-z]+( [A-Za-z]+)? (Street|St|Avenue|Ave|Road|Rd|Drive|Dr|Lane|Ln|Boulevard|Blvd|Court|Ct)\b"
    local c_idnum   "(?i)\b(MRN|SSN|ID|Case)[#: ]+[0-9]{4,}\b"
    local classes ssn phone email date address idnum

    if "`genflag'" != "" {
        confirm new variable `genflag'
        quietly gen byte `genflag' = 0 if `touse'
        label variable `genflag' "ai_privacy_gate: row contains likely PII"
    }

    tempvar anyhit
    quietly gen byte `anyhit' = 0

    * per class, mark rows with at least one hit in any variable of the
    * varlist, so a row with an email in two variables counts once
    foreach cl of local classes {
        tempvar row_`cl'
        quietly gen byte `row_`cl'' = 0
    }
    local nvars : word count `varlist'

    foreach v of local varlist {
        foreach cl of local classes {
            quietly replace `row_`cl'' = 1 ///
                if `touse' & ustrregexm(`v', "`c_`cl''") == 1
        }
        if "`action'" == "mask" {
            * a tag can uncover a match beside it, so repeat until none is left
            local left = 1
            while `left' {
                local left = 0
                foreach cl of local classes {
                    quietly count if `touse' & ustrregexm(`v', "`c_`cl''") == 1
                    if r(N) == 0 continue
                    local left = 1
                    quietly replace `v' = ///
                        ustrregexra(`v', "`c_`cl''", "[REDACTED-`=upper("`cl'")']") ///
                        if `touse' & ustrregexm(`v', "`c_`cl''") == 1
                }
            }
        }
    }

    local total = 0
    foreach cl of local classes {
        quietly count if `row_`cl'' == 1
        local n_`cl' = r(N)
        local total = `total' + r(N)
        quietly replace `anyhit' = 1 if `row_`cl'' == 1
    }
    quietly count if `anyhit' == 1
    local nrows = r(N)
    if "`genflag'" != "" {
        quietly replace `genflag' = 1 if `anyhit' == 1
    }

    if "`report'" != "noreport" {
        di as txt _n "AI privacy gate: " as res `nvars' as txt ///
            " text variable(s) scanned, action = " as res "`action'"
        di as txt "{hline 58}"
        di as txt %-14s "class" %12s "flagged rows"
        di as txt "{hline 58}"
        foreach cl of local classes {
            di as txt %-14s "`cl'" as res %12.0fc `n_`cl''
        }
        di as txt "{hline 58}"
        di as txt %-14s "any class" as res %12.0fc `nrows'
        if "`action'" == "mask" {
            di as txt _n "Matches replaced in place with [REDACTED-CLASS] tags."
            di as txt "The data in memory changed: mask a copy (preserve " ///
                "first) and re-run the gate."
        }
    }

    return scalar rows  = `nrows'
    return scalar total = `total'
    foreach cl of local classes {
        return scalar `cl' = `n_`cl''
    }
    return local action "`action'"

    if "`action'" == "stop" & `nrows' > 0 {
        di as error _n "ai_privacy_gate: `nrows' row(s) contain likely PII; " ///
            "nothing should leave for a hosted LLM."
        di as error "Mask first (action(mask) on a copy) or route these " ///
            "rows to local-only handling."
        exit 459
    }
end
