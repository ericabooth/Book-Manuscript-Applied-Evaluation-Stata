# roisim

`roisim` runs a Monte Carlo simulation of a program's return on investment (ROI)
in Stata and can export the table for a tornado chart.

A single ROI ratio may depend heavily on one uncertain input. `roisim` reports a
distribution instead, which a board can plan against. You give it an effect
estimate with its standard error, plausible bounds on the program
cost, and a discount rate and horizon. It draws every uncertain input
thousands of times, computes the return on investment for each draw, and
reports the percentile distribution alongside the break-even probability,
Pr(ROI > 0), the share of draws in which discounted benefits exceed the
cost. A median ROI of 1.5 with a tenth percentile of 0.4 means that 9 in 10
draws return at least forty cents net on the dollar, which the single ratio
of 1.5 does not show.

To show which inputs matter most, `roisim` also runs a one-way sensitivity sweep.
It holds every input at its central value, moves one input at a time from the
low to the high end of its plausible range, and records how far the ROI
moves. The `saving()` option writes that table to a CSV file, sorted with the
longest swing first, for a tornado bar chart.

The command does not change the data in memory or use the network, and the package
includes no datasets. Results are stored in `r()`.

## Install

From GitHub:

```stata
net install roisim, from("https://raw.githubusercontent.com/ericabooth/roisim-stata-public/main/") replace
help roisim
```

Requires Stata 16.0 or newer and no other packages.

## Quick start

A job-training program: an estimated earnings gain of $3,000 per participant
per year (SE $900), a total cost between $3,800 and $4,600 for one participant,
benefits persisting 3 to 5 years, discounted at 2 to 7 percent:

```stata
roisim, effect(3000) se(900) costlow(3800) costhigh(4600) ///
    discountrange(0.02 0.07) horizonrange(3 5)            ///
    reps(10000) seed(20260706)                            ///
    saving(tornado.csv, replace)

display "median ROI  = " r(p50)
display "Pr(ROI > 0) = " r(prpos)

* tornado chart, longest bar at the top
import delimited using tornado.csv, clear
graph hbar (asis) swing, over(input, sort(1) descending) ///
    title("Tornado: what moves the ROI")
```

In each replication, effect ~ Normal(effect, se); cost ~
Uniform(costlow, costhigh); annual benefit = njoiners x value x effect draw;
PV of benefits discounts that benefit over the horizon; ROI = (PV − cost) /
cost. ROI is a net return per dollar: 0 means discounted benefits
equal the cost. With `discountrange()` or `horizonrange()`, the rate or the number
of years is drawn each replication too; otherwise they stay fixed and are
omitted from the tornado sweep (`r(n_swept)` records how many inputs were
swept).

See `help roisim` for the full model, all options, and more examples.

## Stored results

| Result | Meaning |
| --- | --- |
| `r(p1)` ... `r(p99)` | percentiles 1, 5, 10, 25, 50, 75, 90, 95, 99 of simulated ROI |
| `r(mean)`, `r(sd)`, `r(min)`, `r(max)` | moments and extremes of simulated ROI |
| `r(prpos)` | Pr(ROI > 0), the break-even probability |
| `r(roi_central)` | ROI with every input at its central value |
| `r(pv_central)`, `r(pvfactor)` | present value of benefits and annuity factor at central values |
| `r(reps)` | number of replications |
| `r(n_swept)` | number of inputs in the tornado sweep |
| `r(effect)`, `r(se)`, `r(costlow)`, `r(costhigh)`, `r(njoiners)`, `r(value)` | inputs as given |
| `r(pct)` | 1 x 9 matrix of the percentiles |
| `r(tornado)` | n_swept x 6 matrix: low, central, high, roi_low, roi_high, swing |
| `r(cmd)`, `r(saving)` | command name; CSV path when `saving()` was given |

## Limitations

The effect is Normal, the cost is Uniform, and draws are independent across
inputs; correlated draws and other distribution families are not supported.
Decide on the accounting perspective (whose costs, whose benefits) before you run
the command, and consider reporting results at more than one discount rate.

## Changelog

- 0.1.3 (2026-12-27): `saving()` keeps a dollar sign in a file or folder name.
- 0.1.2 (2026-12-27): a space separates the columns of the printed tornado table
  at every width.
- 0.1.1 (2026-11-09): `saving()` adds `.csv` when the file name has no
  extension, and accepts a file name in compound quotes.
- 0.1.0 (2026-07-06): first release.

## License

MIT. See [LICENSE](LICENSE). Copyright (c) 2026 Eric A. Booth.

## Companion book

`roisim` is used in Chapter 8 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).
