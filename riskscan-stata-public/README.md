# riskscan

`riskscan` counts how many records in a de-identified Stata dataset can still be
singled out (a k-anonymity scan).

You name the quasi-identifiers, such as race, marital status, and industry.
`riskscan` groups the records by every distinct combination of their values and
computes how many people share each combination (the cell size *k*). It reports
the distinct cells, the records that are unique (*k* = 1), the records below a
chosen threshold (default *k* < 5), and a cell-size distribution binned as 1,
2-4, 5-10, and >10. Missing values count as a level, because a group of records
missing on one column is still a findable cell.

Removing names and ID numbers is not de-identification. A record that is unique
on four ordinary columns can still be found by anyone who knows those facts, and
combinations of ordinary columns single people out far more often than intuition
suggests. With `riskscan`, a data steward, an evaluator, and a lawyer can all read
the same counts before they decide whether a file is safe to share.

`sensitive()` adds an l-diversity check. It counts the cells where every member
shares one value of a sensitive attribute, a disclosure that a k-anonymity check
alone does not detect. `flag()` marks the at-risk records so you can coarsen or
suppress them. A do-file can use the returned scalars to test whether a file
meets the release threshold.

The command needs only Stata 16. It reads only the data in memory, makes no
network requests, and adds no variables unless you ask for a flag.

## Install

```stata
ssc install riskscan
```

To install the development version from this repository instead:

```stata
net install riskscan, from("https://raw.githubusercontent.com/ericabooth/riskscan-stata-public/main/") replace
help riskscan
```

## Quick start

```stata
sysuse nlsw88, clear
riskscan race married collgrad industry
* 103 distinct cells; 24 people unique on four ordinary columns

riskscan race married collgrad industry, flag(risky) detail
tabulate industry if risky

riskscan race married collgrad industry, sensitive(union)
* r(l1_cells) = cells where every member shares one union status

if r(below) > 0 di as err "do not release: " r(below) " records below k=5"
```

## Syntax

```stata
riskscan varlist [if] [in] [, k(#) flag(newvar) sensitive(varname) detail]
```

- `k(#)`: threshold; records in cells smaller than `#` count as at risk (default 5)
- `flag(newvar)`: byte variable, 1 when the record's cell is below the threshold
- `sensitive(varname)`: l-diversity check on the distinct values of `varname` per cell; reports l=1 cells
- `detail`: list the smallest cells' quasi-identifier combinations (never sensitive values)

## Stored results

| Result | Meaning |
| --- | --- |
| `r(N)` | records scanned |
| `r(cells)` | distinct quasi-identifier cells |
| `r(k1)` | records unique on the quasi-identifiers (k = 1) |
| `r(below)` | records in cells smaller than the threshold |
| `r(kthreshold)` | the threshold used |
| `r(l1_cells)` | cells with a single sensitive value (only with `sensitive()`) |
| `r(varlist)` | the quasi-identifiers scanned (macro) |

## Changelog

- 0.1.0 (2026-07-06): first release.

## Companion book

`riskscan` is used in Chapter 14 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).

## License

MIT. See [LICENSE](LICENSE).
