# Companion code — Applied Program Evaluation Using Stata

Each chapter's worked examples, and the Appendix E capstone, are do-files here.
They use public downloads (most with a single `import delimited` from a URL, no
login), datasets shipped with Stata, or data the do-file simulates with a fixed
seed. The chapters' figures are produced by these files.

## Setup (once)

The do-files were run on Stata 19 (StataNow 19.5). Each one opens with a
`version` line naming the Stata release it was written for, from 16 to 19;
run it on that release or a newer one. `00_control.do` needs Stata 18 or later.

1. Put this project folder anywhere on your machine.
2. Open `00_control.do` and edit the single `global root` line to point at the
   project folder. That is the only path you ever edit.
3. Run `01_install.do` once. It installs the community packages and the
   authors' packages that these do-files call, from SSC or from the authors'
   GitHub, including `googlesheets`, `statashiny`, `dashboardbuilder`,
   `webdoc2`, `mergemap`, and (on Stata 17 or later) `sparkta2`.

## The fourteen book packages

Fourteen tools the book teaches were built alongside it, each in its own
`<name>-stata-public/` folder one level up from this one: `projectbuilder`
(scaffold a project, ingest data, rebuild docs on every refresh),
`combineall` (append/merge/convert a whole folder, with vintage-aware
harmonization), `cxchangelog` (cross-wave survey codebooks), `datadictionary`
(over-time codebook: per-wave stats, missingness, value-label diffs,
five-sheet Excel export), `undummy`
(recombine one-hot columns into one categorical), `reshapehelper`
(diagnose the data and suggest the likely `reshape` command, never running
it), `rateshrink`
(empirical-Bayes rate stabilization), `conformalpred` (split-conformal
prediction intervals), `hlmr2` (Nakagawa multilevel R-squared), `peermatch`
(Mahalanobis policy twins), `roisim` (Monte Carlo ROI with tornado export),
`suppress` (small-cell + complementary suppression), `riskscan`
(k-anonymity scan), and `synthgen` (rank-preserving synthetic stand-ins).
Each folder holds the ado, a SMCL help file, a `test_<name>.do` battery that
runs on synthetic or shipped Stata data, and installation files.
`projectbuilder`, `combineall`, `datadictionary`, and `reshapehelper` are on
SSC; the other ten install from the authors' GitHub (`<name>-stata-public`
repositories). `01_install.do` installs all fourteen.

`projectbuilder` composes the others: it calls `convertanything` to turn a
raw drop into `.dta`, then `combineall` to append those into the analytic
file, then writes a documentation site (prettier when `webdoc2` is present).
Each is optional and degrades gracefully if it is not installed.

The folders inside `code/` (`reachcheck`, `surveypull`, `nonresponse`,
`loebias`, `surveytracker`, `likertscale`, `ai_privacy_gate`, `llmsieve`,
`faircheck`, `rawsweep`) hold ten smaller commands, each with a help file and
a test battery; the do-files that use them add their folder to the ado-path.
`code/srctag` holds a copy of `srctag`/`srcfind`, which is also on SSC
(`ssc install srctag`).

## Running an example

Launch Stata in the project folder, then either:

- run `00_control.do` to load the paths, then run any chapter do-file, or
- open `00_control.do`, set `local run_all 1`, and run it to rebuild the main
  pipeline in order. The file lists the few do-files that run on their own.

## Files

| File | Chapter | What it does |
|------|---------|--------------|
| `00_control.do` | 2 | Master control: sets all paths and preferences in one place; can run the whole pipeline in order. |
| `01_install.do` | 2 | One-time install of the packages the book uses. |
| `ch01_reach.do` | 1 | Simulated program enrollment vs. a rural-reach target; the one-page-answer bar figure. |
| `ch02_benchmark.do` | 2 | Expands `nlsw88` to ~2M rows; times `collapse` vs `gcollapse`, `egen` vs `gegen`. |
| `ch02_projectbuilder.do` | 2 | Scaffolds a project two ways with `projectbuilder`: data-on-disk (Method A) and scaffold-now/`rebuild`-on-refresh (Method B); chains `convertanything` -> `combineall` into the analytic file. Creates folders, so run it standalone. |
| `20_ch03_apis.do` | 3 | Downloads BLS QCEW county wages without an API key; builds the wage-comparison figure. |
| `ch03_webapi.do` | 3 | JSON APIs in one line with `webapi` (jsonplaceholder, CDC). Needs standard-library Python and no API key. |
| `ch03_educationdata.do` | 3 | Urban Institute CCD enrollment (no API key needed); Texas state-year enrollment trend. |
| `ch03_getcensus.do` | 3 | Five-year ACS county income panel with `getcensus` (needs a free `censuskey`; skips with a message without one). |
| `ch03_bls_unemployment.do` | 3 | Monthly state unemployment rates from the BLS LAUS API with `webapi`, without an API key; asserts the October 2025 gap. |
| `ch04_chr.do` | 4 | Downloads the County Health Rankings analytic CSV (one `local yr` sets the release); cleans the label row; county scatter. |
| `ch05_monitoring.do` | 5 | Simulated survey response monitoring; control chart + alert list + Likert alpha. |
| `ch05_datadictionary.do` | 5 | The label round-trip across languages: `datadictionary, dofile()` writes a relabel do-file; export `nolabel` → edit elsewhere → re-import → `do` it back with a re-ingestion receipt; also the `dictionary()` infile read. |
| `ch05_surveymap.do` | 5 | Refusal or routing: `surveymap` receipt on a simulated follow-up survey, plus the band chart and flow map figures. Works in a temporary folder, so run it on its own. |
| `ch06_mergemap.do` | 6 | Where the rows went: `mergemap` scans and runs a three-step build (2,400 roster rows to 1,293) and draws the linking step. Needs `mergemap` from SSC. Works in a temporary folder. |
| `ch06_provenance.do` | 6 | The provenance workflow end to end: `projectbuilder`, `combineall` with a rename map, `srctag`/`srcfind`, `datadictionary`, a reviewer's correction folded back with `srctag apply`. Works in a temporary folder. |
| `ch06_frames.do` | 6 | Frames: each woman's wage against her own industry's average in `nlsw88`, without duplicating rows. |
| `ch06_longitudinal.do` | 6 | `nlswork` panel description; percent-missing-by-variable bar chart; wage-quartile transition matrix; fuzzy merge. |
| `ch06_reshapehelper.do` | 6 | `reshapehelper` on a grant file (reproduces the chapter figure), a duplicate-blocked widening, and a doubly-wide two-step reshape; runs each suggestion via `$reshapehelper_cmd`. |
| `ch07_trust.do` | 7 | Reliability alpha; NHANES II weighting; empirical-Bayes shrinkage; power curve; prediction-powered correction of a prevalence built on imperfect labels. |
| `ch08_did.do` | 8 | Simulated staggered adoption; naive TWFE vs `csdid`; event study; ROI Monte Carlo. |
| `ch08_subgroups.do` | 8 | Simulated program with six subgroups: subgroup estimates and their shrinkage toward the pool. |
| `ch08_oaxaca.do` | 8 | Blinder-Oaxaca decomposition of the white-Black wage gap in `nlsw88`; `oaxaca` + `coefplot`; explained vs unexplained with tripwires. |
| `ch09_graphs.do` | 9 | Before/after data-ink pair; three statplot summaries (needs statplot 1.3.3 or later); Likert chart; coefficient plot; annotated run chart. |
| `ch10_smallmult.do` | 10 | QCEW quarterly wage small-multiples ("spark wall") for six Texas counties. |
| `ch10_googlechart.do` | 10 | Six `googlechart` interactive HTML charts (geo, bar, scatter, animated bubble, searchable table, divbar) on CHR&R 2025 state data. Builds offline without an API key. |
| `ch10_sparkta2.do` | 10 | Two `sparkta2` offline maps of the 254 Texas counties (uninsured-rate choropleth, child poverty by uninsured bivariate) from the CHR 2024 file that `ch04_chr.do` saves; needs `sparkta2` installed. |
| `ch11_tables.do` | 11 | Builds a real LaTeX earnings table the manuscript ingests via `\input`; putexcel. |
| `ch12_dashboardbuilder.do` | 12 | Two `dashboardbuilder` KPI dashboards (two-minute build; benchmark explorer with selector/refvalue) into `dashboards/`; self-contained HTML, no CDN; tripwires guard the (rawsum) reference row. |
| `ch12_portal.do` | 12 | Suite capstone: chains webapi/googlesheets → googlechart/statashiny → webdoc2 into one offline portal. |
| `ch11_googlesheets.do` | 11 | `googlesheets` workflow on CHR data (export, format, put matrix, native live charts); display-only (OAuth). |
| `ch13_backbone.do` | 13 | The Stata-as-backbone loop: an LLM-proposed step made trustworthy by `assert` tripwires and a batch log. |
| `ch13_parallel.do` | 13 | Parallel patterns: a 4-way bootstrap split across instances, and a fan-out QC harness (judge by log, not exit code). |
| `ch13_claims.do` | 13 | Evidence ledger: saved results checked against the numbers the prose states, a numbers file the report reads, and DOI-record checks of reference titles (needs internet for that part). |
| `ch13_validation.do` | 13 | Simulated AI validation: kappa, multi-model consensus, and the four-fifths fairness check. |
| `ch13_injection_gate.do` | 13 | Tests the output allowlist: rejected labels stop the checked program, resolved labels pass, and an incorrect allowed label demonstrates the gate's limit. |
| `ch14_kanon.do` | 14 | k-anonymity on `nlsw88` as an admin stand-in; coarsening; small-cell suppression with `suppress` and the coarsened table. |
| `ch15_bench.do` | 15 | Mata vs loop vs vectorized timing benchmark (one processor core, as in Stata/SE). |
| `ch15_deposit.do` | 15 | `datadeposit` on an `nlsw88` extract: a deposit for Stata, R, Python, and Excel users, `verify`, and a version 2 that names its parent. |
| `capstone_chr.do` | App. E | The capstone: County Health Rankings 2024, ingest to deliverable, with an optional `peerpick` peer benchmark. |

Numbering leaves gaps so new steps slot in without renaming the rest. Every
chapter figure built from data is produced by one of these files.

## Data note

A few small data files are committed (in `raw/`, `clean/`, and `data/`) so
that some examples and figures rebuild offline; everything else downloads at run
time from public sources. Census ACS pulls via `getcensus` need a free API key; setup is in Appendix A of the book.
The BLS unemployment pull does not need an API key (without one, the BLS API allows 25 requests a day).
