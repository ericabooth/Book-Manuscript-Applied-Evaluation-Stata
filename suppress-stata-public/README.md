# suppress

`suppress` blanks small cells in Stata tables before you release them to the
public.

A table cell that counts only a few people is a disclosure risk, because a
reader may identify the individuals behind it. The usual release rule is to
blank any cell with a count below a threshold (often 5 or 10). That is not
enough when a group's total is published and only one cell in the group is
blank, because a reader can subtract the visible cells from the total.

`suppress` works in two steps. Primary suppression blanks every cell with a count
of at least 1 but below the threshold. Complementary suppression (optional)
blanks the next-smallest cell in any group whose total would let a reader
deduce a blanked cell. A reader can do this when the group has a lone blank, or
blanks whose sum reveals their values, such as two blanks summing to 2 under
threshold 5. The command checks again until no hidden small cell can be deduced
from the group total, and it warns about groups that cannot be protected.

The data must be in long form, with one observation per table cell and the
count in a variable, which is what `contract` or `collapse` produce. The raw
counts are never changed. The command prints a per-group report and returns the
suppression counts in `r()`. On request it also writes output variables: a
numeric copy with suppressed cells set to missing, a 0/1/2 audit flag, and a
string for publication that shows `<5`-style markers for primary cells and `*`
for complementary ones.

Zero cells are not suppressed, since an empty cell identifies no one. They are
also never used as complementary cells, since blanking a zero hides nothing. The
help file discusses the edge cases.

## Install

From GitHub:

```stata
net install suppress, from("https://raw.githubusercontent.com/ericabooth/suppress-stata-public/main/") replace
help suppress
```

Requires Stata 16.0 or later and no other packages.

## Quick start

```stata
sysuse nlsw88, clear
contract collgrad industry if industry <= 4, zero freq(n)
suppress n, threshold(5) by(industry) complementary gens(n_pub)
list collgrad industry n_pub, sepby(industry)
```

`n_pub` now contains `<5` where a cell was below the threshold, `*` where a
second cell was blanked to protect an industry total, and the count
everywhere else. The printed report shows, per industry, how many cells
were checked and blanked, and whether the group is protected. In this example
Mining is reported as NOT PROTECTED: its cells are 4 and 0, so the industry
total reveals both, and no cell can be blanked to hide them.

Full syntax:

```stata
suppress countvar [if] [in], threshold(#) [by(varlist) generate(newvar)
    flag(newvar) gens(newvar) complementary]
```

## Stored results

| Result                | Meaning                                        |
| --------------------- | ---------------------------------------------- |
| `r(n_primary)`        | cells blanked for being below the threshold    |
| `r(n_complementary)`  | cells blanked to protect a group total         |
| `r(threshold)`        | the threshold used                             |
| `r(N_cells)`          | cells checked (sample size)                    |
| `r(n_groups)`         | number of `by()` groups                        |
| `r(n_unprotected)`    | groups that could not be protected (warned)    |
| `r(countvar)`         | name of the count variable (macro)             |
| `r(by)`               | the `by()` varlist (macro)                     |

## Notes and limits

- One grouping dimension is protected per run. For a two-way table, publish
  either the row totals or the column totals. If both are published, one run
  in each direction and the union of the blanks do not protect the table: a
  cell blanked to protect a column can be the only blank in its row, and the
  row total then reveals it. Use software that solves the whole table, such
  as the R package `sdcTable` or tau-ARGUS.
- The check assumes a reader who knows the threshold and the marks. A reader
  who also knows that the complementary cell is the smallest eligible one can
  sometimes deduce more. The help file gives an example.
- Suppression protects a single table. A determined analyst can still combine
  many overlapping releases from the same microdata, which is the problem that
  differential privacy addresses.
- Counts must be nonnegative. Cells with missing counts or missing `by()`
  values are excluded from the check. Non-integer (weighted) counts are
  accepted, but the rule is applied as written: a count below 1 (such as
  0.6) is not suppressed, and the deduction check assumes whole counts,
  so its results are approximate for weighted tables.

## Changes

- **0.1.4** (2026-12-27): the report prints group labels character by character.
- **0.1.3** (2026-12-27): `flag()` leaves existing value labels as they are, and
  the sort order of the data is kept. The help file and README describe what
  the check covers in a two-way table.
- **0.1.2** (2026-11-09): `gens()` prints counts without extra digits. The help
  file and README cover non-integer (weighted) counts.
- **0.1.1** (2026-11-09): a group is reported as protected only when no hidden
  primary cell can be deduced from the group total. A zero is not used as a
  complement, and a group with nothing else to blank is reported as NOT
  PROTECTED and counted in `r(n_unprotected)`. Without `complementary`, the same
  test determines which groups are AT RISK. Rerun tables made with 0.1.0.
- **0.1.0** (2026-07-06): first release.

## Companion book

`suppress` is used in Chapter 14 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).

## License

MIT. Copyright (c) 2026 Eric A. Booth. See `LICENSE`.
