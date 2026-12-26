*! undummy -- recombine a set of dummy/indicator variables into one categorical variable
*! version 1.1.4  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com)
* 1.1.4  27dec2026  the default label name may follow a long accented generate()
*                   name; a label used in any label language is kept
* 1.1.3  27dec2026  every missing value (. and .a-.z) counts as off in an all-numeric
*                   set; valuelab() and newvaluelab() names are checked first;
*                   an if or in that leaves out observations needs keepdummies
* 1.1.2  26dec2026  error 459 leaves the dataset unchanged
* 1.1.1  09nov2026  with ignoretype, missing numeric dummies (. and .a-.z) count as
*                   off
* 1.1.0  06jul2026  public release
* 1.0.0  09apr2017  first version
program define undummy, rclass sortpreserve
	version 16.0
	syntax varlist [if] [in] ///
		[, Generate(name) VALuelab(name) VARNames ///
		   NEWVALuelab(name) IGNORETYPE KEEPdummies CHECKdummies ]

	marksample touse, novarlist
	qui count if `touse'
	if r(N) == 0 {
		error 2000
	}
	if `"`keepdummies'`checkdummies'"' == "" {
		qui count if !`touse'
		if r(N) {
			di as err "undummy: {bf:if} or {bf:in} leaves out " r(N) " observations; add {bf:keepdummies}, because dropping the"
			di as err "dummies would lose their values in those observations"
			exit 198
		}
	}

	* -- check the label names before anything is changed ----------------
	if `"`generate'"' == "" local mz undummy
	else local mz `generate'
	local fl
	if `"`checkdummies'"' == "" {
		if `"`valuelab'"' != "" {
			capture label list `valuelab'
			if _rc {
				di as err "undummy: value label {bf:`valuelab'} not found; define it before you name it in {bf:valuelab()}"
				exit 111
			}
		}
		else if `"`varnames'"' != "" | `"`newvaluelab'"' != "" {
			if `"`newvaluelab'"' != "" local fl `newvaluelab'
			else local fl = usubstr("undummylab_`mz'", 1, 32)
			capture label list `fl'
			if !_rc {
				* a default-named label that no variable uses is left over
				* from an earlier run and may be replaced
				qui ds, has(vallabel `fl')
				local inuse `r(varlist)'
				* a variable may also use it in another label language
				qui label language
				local langs `r(languages)'
				qui ds
				foreach v in `r(varlist)' {
					foreach l of local langs {
						local vl : char `v'[_lang_l_`l']
						if "`vl'" == "`fl'" local inuse `inuse' `v'
					}
				}
				if `"`newvaluelab'"' != "" | "`inuse'" != "" {
					di as err "undummy: value label {bf:`fl'} already exists; specify a new name in {bf:newvaluelab()}"
					exit 110
				}
			}
		}
	}

	* -- confirm there is room to add a working copy of each dummy ------
	local cc : word count `varlist'
	qui ds
	local cc0 : word count `r(varlist)'
	if `c(maxvar)' - (`cc' + `cc0') <= 0 {
		di as err "undummy: not enough room to add `cc' temporary working variables; increase {help maxvar:maxvar} and rerun"
		exit 900
	}

	* -- work on temporary clones so the originals are untouched on error
	local varlistoriginal `"`varlist'"'
	local varlist
	local i 0
	foreach a of local varlistoriginal {
		local ++i
		tempvar tv`i'
		qui clonevar `tv`i'' = `a'
		local varlist `varlist' `tv`i''
	}

	* -- detect variable types: dummies must be all numeric or all string
	local base : word 1 of `varlist'
	local baseformat = cond(substr("`:type `base''", 1, 3) == "str", 1, 0)
	local mixed 0
	local nv : word count `varlist'
	forvalues i = 2/`nv' {
		local j : word `i' of `varlist'
		local jformat = cond(substr("`:type `j''", 1, 3) == "str", 1, 0)
		if `jformat' != `baseformat' {
			local mixed 1
			if `"`ignoretype'"' == "" {
				local firstorig : word 1 of `varlistoriginal'
				local jorig : word `i' of `varlistoriginal'
				di as err "undummy: variable types in varlist are not consistent: {bf:`firstorig'} is `:type `base'' but {bf:`jorig'} is `:type `j''; see {stata describe `varlistoriginal'} or specify {bf:ignoretype}"
				exit 109
			}
		}
	}
	if `"`ignoretype'"' != "" & `mixed' {
		* numeric missing (. and .a-.z) is "off"; tostring would turn it
		* into the string ".", which would then count as "on"
		local numclones
		foreach v of local varlist {
			capture confirm numeric variable `v'
			if !_rc {
				qui replace `v' = . if missing(`v')
				local numclones `numclones' `v'
			}
		}
		qui tostring `varlist', force replace
		foreach v of local numclones {
			qui replace `v' = "" if `v' == "."
		}
		local baseformat 1
	}

	* -- treat 0 (numeric) or "0"/" " (string) as "not in this category" -
	if `baseformat' == 0 {
		foreach v of local varlist {
			qui replace `v' = . if (`v' == 0 | missing(`v')) & `touse'
		}
	}
	else {
		foreach v of local varlist {
			qui replace `v' = "" if inlist(`v', "0", " ") & `touse'
		}
	}

	* -- every observation may have at most one dummy switched on -------
	tempvar check
	qui egen `check' = rownonmiss(`varlist') if `touse', strok
	qui su `check' if `touse', meanonly
	if r(max) > 1 {
		di as err "undummy: dummies are not mutually exclusive: at least one observation has more than one non-zero, non-missing value across varlist; see {stata describe `varlistoriginal'}"
		exit 459
	}
	if r(max) == 0 {
		di as err "undummy: no non-zero, non-missing values found in varlist within the sample"
		exit 2000
	}
	if `"`checkdummies'"' != "" {
		di as txt "undummy: check passed -- the dummies are mutually exclusive and can be combined into one categorical variable"
		exit
	}

	* -- combine the dummies into one categorical variable --------------
	cap confirm new variable `mz'
	if _rc {
		di as err "undummy: variable {bf:`mz'} already exists; specify a new name in {bf:generate()}"
		exit 110
	}
	qui egen `mz' = group(`varlist') if `touse', missing
	qui lab var `mz' "`mz'"
	local first : word 1 of `varlistoriginal'
	mata: st_varlabel("`mz'", st_varlabel("`first'") != "" ? st_varlabel("`first'") : "`mz'")

	* -- attach value labels ---------------------------------------------
	if `"`valuelab'"' != "" {
		lab val `mz' `valuelab'
		if `"`varnames'"' != "" | `"`newvaluelab'"' != "" {
			di as err "undummy: only one of {bf:valuelab()} or ({bf:varnames} / {bf:newvaluelab()}) may be specified; {bf:valuelab()} was applied"
		}
	}
	else if `"`varnames'"' != "" | `"`newvaluelab'"' != "" {
		local q 1
		local forlab
		foreach j of local varlist {
			local jorig : word `q' of `varlistoriginal'
			qui levelsof `mz' if !mi(`j') & `touse', local(jlev)
			if `:word count `jlev'' > 1 {
				di as err "undummy: dummy variable {bf:`jorig'} takes more than one non-zero value; values within each dummy must be constant to label the result"
				drop `mz'
				exit 459
			}
			if `"`jlev'"' != "" {
				if `"`varnames'"' != "" local yy `"`jorig'"'
				else local yy `"`jlev'"'
				local forlab `"`forlab' `jlev' `"`yy'"' "'
			}
			else {
				di as txt "undummy: note: {bf:`jorig'} is never switched on in the sample; no category or label was created for it"
			}
			local ++q
		}
		cap lab def `fl' `forlab', replace
		if _rc {
			local rc = _rc
			di as err "undummy: could not define value label {bf:`fl'}"
			drop `mz'
			exit `rc'
		}
		lab val `mz' `fl'
	}

	* -- cleanup and stored results --------------------------------------
	if `"`keepdummies'"' == "" drop `varlistoriginal'
	qui su `mz' if `touse', meanonly
	return scalar k = r(max)
	return local generate `"`mz'"'
	return local base : word 1 of `varlistoriginal'
end
