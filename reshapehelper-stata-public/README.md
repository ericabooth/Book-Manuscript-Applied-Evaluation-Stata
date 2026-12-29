# ReshapeHelper: Stata program to auto build and diagnose -reshape- syntax

`reshapehelper` looks at the shape of the dataset in memory and suggests the
likely `reshape` command. You can run it with no options or give it a few hints. It
never modifies or reshapes your data, so you run the suggested command yourself.

`reshape` is the Stata command analysts most often ask about on
discussion boards: is this wide or long, which variables are `i` and `j`,
where does `string` go, why `r(9)`, why "no xij variables found"?
`reshapehelper` answers these questions before you reshape anything.

<img width="1214" height="640" alt="reshapehelper" src="assets/reshapehelper.png" />


## What it does

1. It scans variable names for wide patterns: numeric suffixes
   (`inc80 inc81`, or `q01 q02`, for which the suggestion uses a string j),
   string suffixes (`bp_before bp_after`), a j in the middle of a
   name (`inc80r`, the `@` notation), a j in the *prefix*
   (`qld_p nsw_p vic_p`), and doubly-wide names containing two indices
   (`ht_k1_t2`).
2. It looks for i and j. It starts with declared structure (`xtset`/`tsset` panel
   and time variables, the `svyset` PSU), then runs `isid` tests on variables with
   id-like names, then tries a limited set of single variables and pairs. The pairs
   are how it finds a compound i such as *(household, year)*.
3. It writes the command and runs it on a sample inside `preserve`/`restore`. If
   that dry run fails, it uses reshape's error to try again: `r(109)`/`r(498)` add
   `string`, `r(110)` renames a colliding j, and `r(9)` when going wide leads to a
   check for duplicates and one attempt to extend `i()`.
4. It prints the result:
   - an ASCII before/after diagram in the style of the reshape help file, with
     your variable names and values. The AFTER box is the result of the dry run;
   - the suggested syntax with the dry-run outcome (`dry-run PASSED` / `FAILED
     r(#)`) and any notes and cautions. When the design cannot be determined, you
     get a numbered checklist of what to fix or supply;
   - links in the Results window that run the command or open it in the Viewer. The
     command is also in `r(cmd)` (and `r(cmd2)` for chained pairs), the global
     `$reshapehelper_cmd`, and an unwrapped SMCL file.

For a doubly-wide layout it suggests and tests the two chained reshapes.

When the layout needs a transpose (observations stored as columns), it tells you
to use `xpose` (`sxpose` for strings).

## Install

The package installs the command and its help file. It requires Stata 16.0 or newer
and no other packages.

From SSC:

```stata
ssc install reshapehelper
```

From GitHub (version 1.0.5, the latest):

```stata
net install reshapehelper, from("https://raw.githubusercontent.com/ericabooth/reshapehelper-stata-public/main/") replace
help reshapehelper
```

To get a copy of the worked examples, use `net get` for the ancillary do-file:

```stata
net get reshapehelper, from("https://raw.githubusercontent.com/ericabooth/reshapehelper-stata-public/main/")
```

## Quick start

Each block below loads its own data, so you can paste and run them separately.

```stata
* just ask -- suggests and dry-runs, then run the suggestion:
sysuse bpwide, clear
reshapehelper
* -> reshape long bp_, i(patient) j(period) string
$reshapehelper_cmd
```

```stata
* tell it what you know; the dry run figures out the rest (here it discovers
* the string option by iterating on reshape's r(498)):
clear
input id kids incm incf
1 0 5000 5500
2 1 2000 2200
end
reshapehelper, to(long) stubs(inc) i(id) j(sex)
$reshapehelper_cmd
```

```stata
* going wide, with a messy string j ("New York"): the pre-clean line is
* written for you and returned in r(preclean):
clear
input year str12 state pop
2020 "New York" 20.2
2020 "Texas" 29.1
2021 "New York" 19.8
2021 "Texas" 29.5
end
reshapehelper, to(wide) j(state)
`r(preclean)'
$reshapehelper_cmd
```

```stata
* doubly wide (ht_k1_t1 ... ht_k2_t2): two chained commands, both tested:
clear
input famid ht_k1_t1 ht_k1_t2 ht_k2_t1 ht_k2_t2
1 3.1 3.6 4.0 4.4
2 3.3 3.8 4.1 4.6
end
reshapehelper
$reshapehelper_cmd
$reshapehelper_cmd2
```

## Syntax

```
reshapehelper [long|wide] [varlist] [, to(long|wide) i(varlist)
    j(name|varname) stubs(names) sample(#) notest
    smcl(filename) replace global(name) detail]
```

Everything is optional. With no arguments, `reshapehelper` diagnoses the data in
memory. See `help reshapehelper` for every option. `example_reshapehelper.do` has
worked examples: the textbook case, inconsistent stubs, the `inc2` trap, prefix-j
names, crossed factors, duplicate (i, j) pairs, wide-long panels, doubly-wide
names, long-long → wide-wide, and the transpose case.

The globals always refer to the last run. A run with no second step clears
`$reshapehelper_cmd2`, and a run that ends in the checklist clears both, so you do
not run a command suggested for an earlier dataset by mistake.

## Stored results

| Result | Meaning |
| ------ | ------- |
| `r(status)` | `ok`, `blocked` (dry run failed; see `r(diagnosis)`), or `needinfo` (checklist shown) |
| `r(direction)` | `wide2long`, `long2wide`, `doubly`, `unknown` |
| `r(cmd)`, `r(cmd2)` | the suggested command(s); also `$reshapehelper_cmd`(`2`) |
| `r(preclean)` | a cleaning line to run first (e.g., strip spaces from a string j) |
| `r(i)`, `r(j)`, `r(stubs)` | the pieces the suggestion uses |
| `r(icands)`, `r(jcands)` | the i and j candidate lists considered |
| `r(note)`, `r(caution)`, `r(diagnosis)` | the annotations printed under the suggestion |
| `r(tested)`, `r(rc)` | dry-run verdict and final return code |
| `r(smcl)` | path of the unwrapped-suggestion SMCL file |
| `r(xpose)` | 1 when the layout looks like a transpose job |
| `r(sparse)` | a would-be identifier set aside as too sparse (returned only when that is why no command was found) |

## Design limits

- A dry run shows only that the command runs on a sample. You still have to decide
  whether the result means what you need. Cautions flag known problems that
  `reshape` runs without an error: small numeric suffixes (none above 12) that may be item
  numbers, and mixed suffix widths (a stray `inc2` beside `inc80` to `inc82`),
  where reshape builds a mostly-missing j group.
- Names such as `incm`/`incf`, with a string suffix and no separator, are handled
  only through `stubs()`. Splitting them automatically is the greedy matching the
  reshape manual warns about (stub `age`, j `nda`, courtesy of a variable named
  `agenda`).
- Each run handles one dimension. Doubly-wide names get the two-step chain. For
  anything deeper, run the chain and then `reshapehelper` again on the intermediate
  result, until it prints no further note.
- Probes and the dry run use the first `sample(#)` rows (default 500). Sort
  long data by the identifier first, or raise `sample()`. A
  pathology that first appears deep in a tall dataset can escape the
  diagnosis. After your own failed attempt, `reshape error` lists the
  offending observations.

## Changes

- **1.0.5** (2026-12-27): an id-like variable that identifies the rows with any
  possible j is suggested as `i()` before other variables. `notest` adds
  `string` when the suffixes of `stubs()` are text.
- **1.0.4** (2026-12-27): `j()` lists its values when another variable also
  fits a stub (`quality` beside `q01 q02`). Variables with id-like names are
  tried first as `i()`. `to(long)` gives both steps for doubly-wide names.
- **1.0.3** (2026-12-27): mid-name stubs (`inc80r`, `ue80r`) and doubly-wide
  names that share an index go in one suggestion. Suffixes with leading zeros
  get a string j. `j()` names the new variable of the first step in a
  doubly-wide layout.
- **1.0.2** (2026-11-14): `quietly reshapehelper` prints nothing. The help
  file covers option abbreviations, the `.smcl` extension that `smcl()` adds,
  which returned macros appear only when they apply, and the 60-value ceiling
  on j candidates.
- **1.0.1** (2026-11-09): documentation update.
- **1.0.0** (2026-07-15): first public release.

## Companion book

`reshapehelper` is used in Chapter 6 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author and license

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com).

MIT. See [LICENSE](LICENSE). Copyright (c) 2026 Eric A. Booth.
