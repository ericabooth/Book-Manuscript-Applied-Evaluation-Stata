# rateshrink

Empirical-Bayes shrinkage for noisy small-denominator rates in Stata.
Current version: 0.2.0.

Rates computed on tiny denominators are wild by construction. A single
failure at a five-person clinic can drop it to the bottom of a ranking that
decides its budget, even though one failure among five people is weak evidence
about the clinic.
`rateshrink` fixes this by pulling each unit's raw rate toward the overall
mean in proportion to how little data supports it: a site with 5 cases is
nudged hard toward the average, a site with 500 barely moves. The data
still speaks, but it stops shouting where it has nothing to say.

Two models are built in. The default, `type(ebbeta)`, is Beta-binomial
shrinkage for proportions (successes out of trials). `type(ebgamma)` is
Poisson-gamma shrinkage for event rates with exposure denominators
(events per person-year, per 1,000 residents, and so on), where the count
may exceed the denominator. In both cases the prior is estimated from the
data by the method of moments, each shrunken rate is the posterior mean (an
exact precision-weighted blend of the unit's raw rate and the grand mean),
and `ci(#)` adds equal-tailed posterior interval variables. With
`type(ebbeta)`, `rel(newvar)` also generates each unit's Beta-binomial
reliability, n/(n + alpha + beta), which is the weight the posterior mean
places on the unit's own data. Three more `type(ebbeta)` options follow
the published methods paper (Field et al. 2026, below): `adams(newvar)`
writes the Adams (2009) signal-to-noise reliability for comparison,
`threshold(#)` with `pbelow(newvar)` writes each unit's posterior
probability that its true rate is below a benchmark, and `minrel(#)`
reports the caseload a unit needs to reach a target reliability. After running, the command prints the estimated
prior and a one-line summary of the largest move and which unit moved
most.

Typical uses: stabilizing county or campus rates for public dashboards,
ranking program sites fairly when caseloads vary by two orders of
magnitude, and benchmarking clinics against a regional mean without letting
small-N noise drive the ordering.

## Install

From GitHub:

```stata
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace force
help rateshrink
```

It requires Stata 16.0 or newer and no other packages.

## Quick start

```stata
* 50 simulated sites, caseloads 5-500, completion rates near 0.20
clear
set seed 20260706
set obs 50
gen site  = _n
gen n     = 5 + int(495*runiform()^2)
gen ptrue = rbeta(8, 32)
gen y     = rbinomial(n, ptrue)

rateshrink, success(y) denominator(n) generate(pshrunk) ci(95) id(site)
return list
```

The output reports the estimated Beta prior, then a summary line such as
`largest move: site = 6, raw  0.0000 -> shrunken  0.1688`. Small
denominators with extreme raw rates move the most; large sites barely
change. For event rates against exposure, use
`type(ebgamma)`:

```stata
rateshrink, success(events) denominator(pyears) generate(rshrunk) type(ebgamma)
```

## Stored results

`rateshrink` is r-class:

| Result         | Meaning                                        |
| -------------- | ---------------------------------------------- |
| `r(N)`         | number of units used                           |
| `r(alpha)`     | estimated prior alpha                          |
| `r(beta)`      | estimated prior beta                           |
| `r(mean)`      | prior mean (the shrinkage target)              |
| `r(maxmove)`   | max \|raw - shrunken\| across units            |
| `r(meanrel)`   | mean Beta-binomial reliability (with `rel()`)  |
| `r(meanadams)` | mean Adams (2009) reliability (with `adams()`) |
| `r(threshold)` | the `threshold()` rate (with `pbelow()`)       |
| `r(minrel)`    | target reliability (with `minrel()`)           |
| `r(minn)`      | caseload that reaches `r(minrel)`              |
| `r(type)`      | shrinkage model used (`ebbeta` or `ebgamma`)   |
| `r(maxunit)`   | label of the unit that moved most              |
| `r(generate)`  | name of the generated variable                 |

## Notes and limits

The prior is estimated from the same data being shrunk, so with very few
units (under about 10) the prior itself is noisy. Weights and
covariate-adjusted (regression-based) shrinkage are not supported in this
version; for known structure, shrink within groups using `if`, or fit a
multilevel model. `rel()`, `adams()`, `threshold()` with `pbelow()`, and
`minrel()` are defined for the Beta-binomial model only; combining any of
them with `type(ebgamma)` exits with error 198.

## Testing

`test_rateshrink.do` checks the shrinkage geometry, the intervals, the
reliability identity, every error code, and reference values for both
models, computed in Python from the formulas in the help file. Run it in
batch from any scratch directory and pass the package folder as the
argument (`stata-mp -b do test_rateshrink.do "<package folder>"`). Stata
names the batch log after the last argument, so read `<package folder>.log`
(for a clone, `rateshrink-stata-public.log`).

`rateshrink_faults.txt` lists five faults for
[`tripcheck`](https://github.com/ericabooth/tripcheck-stata-public) to plant
in `rateshrink.ado` one at a time, to check that the tests catch them:

```stata
tripcheck code using rateshrink.ado, tests(test_rateshrink.do) faults(rateshrink_faults.txt)
```

## Changelog

- 0.2.0 (2026-12-11): three new options from the published methods paper,
  so the middle digit of the version moves.
  `adams(newvar)` writes the Adams (2009) signal-to-noise reliability, so
  you can see where it departs from `rel()` (small units, and rates near 0
  or 1). `threshold(#)` with `pbelow(newvar)` writes each unit's posterior
  probability that its true rate is below `#`. `minrel(#)` reports the
  caseload at which reliability reaches `#`, in `r(minn)`. Results of
  earlier options are unchanged. Test 13 checks the three options against
  their formulas and tests each new input check.
- 0.1.3 (2026-12-09): `rel()` may not reuse the `generate()` name or its
  `_lb` and `_ub` names; before, the command stopped partway and left the
  `generate()` variable behind. Results are unchanged. The test battery
  gained Tests 8 to 12 after a `tripcheck` run showed faults that the tests
  missed:
  - Test 8 compares both models with reference values computed in Python.
  - Test 9 checks the interval bounds as posterior percentiles.
  - Test 10 tests each input check on data with only one bad value. Two of
    the old error tests could not fail: with their own check broken, a
    different check stopped the command with the same error.
  - Test 11 checks missing values with no `if` or `in`, and `r(maxunit)`
    and `r(generate)`.
  - Test 12 checks both fallback priors and the new `rel()` name check.
- 0.1.2 (2026-11-09): `ci(0)` is now an error, like `ci(100)`; before,
  it silently meant "no interval". Omit `ci()` for no interval. The help
  plot example now runs on the proportions data it needs, and the test
  battery finds the package folder itself.
- 0.1.1 (2026-07-06): first public release.

## References

Field, S., Malone, P., Dong, F., Booth, E., and Hastings, P. (2026).
"Rethinking 'signal-to-noise': a coherent beta-binomial reliability
formulation for assessing quality measures." *Health Services and Outcomes
Research Methodology*. <https://doi.org/10.1007/s10742-026-00403-x>.
Replication materials:
<https://github.com/ericabooth/BetaBinomialPaperMaterials>. The paper
shows that its CTT-coherent reliability statistic for a unit with
denominator n equals the empirical-Bayes shrinkage factor
n/(n + alpha + beta) under the Beta-binomial model (the quantity
`rel()` reports), and argues it is a more stable alternative to the
Adams (2009) signal-to-noise approach used in provider profiling
(`adams()` computes the Adams version for comparison).

## License

MIT. See [LICENSE](LICENSE). Copyright (c) 2026 Eric A. Booth.

## Authors

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).
