# Applied Program Evaluation Using Stata
### A Practical Workflow from Data to Deliverables

**Eric A. Booth and Elizabeth Teas**

**Edition:** first edition (version 1.0), [Applied Evidence Press](https://appliedevidencepress.org), publication date 19 January 2027. 420 pages: 15 chapters in five parts, seven appendices, 75 figures, and 33 tables. The PDF is free; the paperback (ISBN 979-8-234-33243-1) goes on sale on the publication date. Corrections after publication are listed on the companion website.

**Read it:** [`StataBook_main.pdf`](StataBook_main.pdf), the free PDF of the book.

**Companion website:** <https://ericabooth.github.io/applied-evaluation-stata/>, with a page for each chapter, worked answers and hints for every exercise, notes on the packages the book installs, and corrections. Its source is in [`ericabooth/applied-evaluation-stata`](https://github.com/ericabooth/applied-evaluation-stata).

---
<img width="460" alt="Front cover of Applied Program Evaluation Using Stata" src="assets/book_cover_front.jpg" />

## What the book covers

This book provides an applied Stata-centric workflow for an analyst who works with a nonprofit, foundation, school district, or public agency, from an empty project folder to a result the client can open and trust. Most statistics texts start after the data are clean. This one starts before the data arrive and continues after the estimates are in.

You learn to do each stage of an evaluation in Stata:

- pull public data from APIs and from agencies that offer only a download button;
- link records that share no identifier, and build a documented panel that can answer "where did this number come from?";
- make a claim at the level of rigor the data support, from a careful descriptive comparison to the newer difference-in-differences estimators;
- deliver the result in the form the client already uses: a formatted workbook, a live Google Sheet, or a self-contained HTML report or dashboard that opens without a server;
- work with an AI assistant iteratively, approving each piece of code before it runs and checking every reported number and reference against its evidence.

The book extends J. Scott Long's *The Workflow of Data Analysis Using Stata* into the parts of an evaluation that arrive messy: data releases whose columns change between years, metadata that must stay intact through years of merges, and reviewers who need to trace every number. Four principles run through it, and each chapter tests its deliverables against them: **replicable, extensible, accessible, and actionable**.

## Who it is for

- **Evaluators and practitioner-researchers** doing monitoring, evaluation, and learning work in nonprofits, foundations, school districts, and government agencies.
- **Applied data analysts** who want APIs, web data, and interactive deliverables without moving the project out of Stata.
- **Implementation scientists** monitoring programs and fidelity while a study runs.

The book assumes basic-to-intermediate Stata: you know what a do-file is, can merge datasets, and can run a regression. It does not assume a background in web development or advanced econometrics.

## How the book is organized

| Part | Chapters |
|---|---|
| **I. The embedded evaluator workflow** | 1. The embedded evaluator · 2. Setting up a project that survives deadlines |
| **II. Getting the data** | 3. Downloading public data through APIs · 4. Harvesting data when there is no API · 5. Working with survey platforms · 6. Building longitudinal data you can trust |
| **III. Turning data into evidence** | 7. Making numbers trustworthy · 8. From differences to defensible claims |
| **IV. Communicating results** | 9. Graphing for busy readers · 10. Building interactive charts and infographics · 11. Delivering through spreadsheets · 12. Publishing self-contained reports and portals |
| **V. Sustaining the practice** | 13. Using AI in a replicable evaluation workflow · 14. Sharing data and results safely · 15. Turning scripts into shared tools |
| **Appendices** | A. The setup guide · B. The causal quick-reference toolbox · C. The book's toolkit · D. Hands-on worked examples · E. One complete project, from download to finished report · F. Checking LLM answers against a saved reference · G. Data used in this book |

## Every printed number comes from a do-file

Each chapter's worked examples, and the complete project in Appendix E, are do-files in [`code/`](code/), and those do-files produced the chapters' figures, tables, and printed results. (The two longer examples of Appendix D run from their own example folders, which the appendix describes.) The examples use public downloads, example datasets that come with Stata, or data the do-file simulates with a fixed seed, so you can rerun any of them and get the numbers on the page; timings and live downloads can differ from run to run. [`code/README.md`](code/README.md) lists each file and the setup it needs; a few examples need a free API key, an account, or a community-contributed package.

To run the examples:

1. Open `code/00_control.do` and set the one `global root` line to the folder that contains `code/`.
2. Run `code/01_install.do` once to install the packages the book uses. The companion code was run on Stata 19 (StataNow 19.5); each do-file's `version` line names the release it was written for (16 to 18). `00_control.do` is written for Stata 18 or later; Chapter 2 gives the two changes it needs on Stata 16 or 17.
3. Start Stata in `code/` (or `cd` there first), because the do-files look in that folder for the data and helper commands that come with the repository. Run `00_control.do`, then any chapter do-file, or set `local run_all 1` in `00_control.do` to rebuild the main pipeline in order (the file lists the few do-files that run on their own).

Every code block printed in the book also has its own check in [`validation/`](validation/): one script per block, in book order, that runs the block in a new, empty Stata session and compares the result with what the book prints and says. Run them all with `do _runall.do` from that folder (or `run_all.sh`); [`validation/README.md`](validation/README.md) explains the settings. They pass on StataNow 19.5 and on Stata 16.1, where the blocks the book ties to a newer release report a skip.

## The companion Stata packages

The workflow runs on free, open-source packages the authors wrote. Eric A. Booth wrote them; Elizabeth Teas is a co-author of `combineall`, `datadictionary`, `editanything`, `projectbuilder`, `srctag` (with `srcfind`), and `synthgen`, and `statplot` is joint work with Nicholas J. Cox. Twenty were on SSC in December 2026 and install in one line each; others may have been added since. For two of them, `googlesheets` (Chapter 11) and `dashboardbuilder` (Chapter 12), the book prints the GitHub lines that `code/01_install.do` uses. This loop, run from a do-file, installs the other 18 and, like `code/01_install.do`, skips any package that Stata already finds. (`01_install.do` installs every package in this loop except `validemail`, which no companion do-file calls.)

```stata
foreach pkg in webapi googlechart statashiny ///
    projectbuilder combineall convertanything datadictionary reshapehelper ///
    statplot srctag surveymap nearmrg validemail writeinput ///
    editanything usepackage importr mergemap {
    capture which `pkg'
    if _rc ssc install `pkg', replace
}
```

The 13 packages built alongside the book are in the `*-stata-public/` folders of this repository, each with its ado-file, help file, and test battery: `combineall`, `conformalpred`, `cxchangelog`, `datadictionary`, `hlmr2`, `projectbuilder`, `rateshrink`, `reshapehelper`, `riskscan`, `roisim`, `suppress`, `synthgen`, and `undummy`. Four of them (`combineall`, `datadictionary`, `projectbuilder`, and `reshapehelper`) are among the 20 on SSC; the other nine install from GitHub with one line each, for example:

```stata
net install rateshrink, from("https://raw.githubusercontent.com/ericabooth/rateshrink-stata-public/main/") replace
```

Other packages, such as `sparkta2`, `webdoc2`, `peerpick`, `tripcheck`, `driftcheck`, `datadeposit`, `googlesheets`, and `dashboardbuilder`, install the same way from their own repositories on [github.com/ericabooth](https://github.com/ericabooth), with the exceptions Appendix C lists: the `datadeposit` repository has no `-stata-public` suffix, because it also contains the R and Python packages, and `webdoc2` needs `ssc install webdoc` first. [`code/01_install.do`](code/01_install.do) installs every package the companion do-files call. Appendix C of the book lists the authors' packages and the other utilities the book relies on, with the chapter that teaches each.

## Repository layout

| Path | Contents |
|---|---|
| `StataBook_main.pdf`, `StataBook_main.docx` | The compiled book and its Word copy, rebuilt from the source on every update |
| `LaTeXBookCode/src/` | The manuscript source: one `.tex` file per chapter in `src/chapters/`, the preamble, and the assembly script |
| `LaTeXBookCode/images/` | The book's figures, produced by the companion do-files, and its screenshots |
| `code/` | The companion do-files and the commands that ship with them |
| `validation/` | One check script per printed code block, and the files that run them |
| `*-stata-public/` | Packages built for the book, each with tests and a help file |

## Building the PDF

The book uses the [`kaobook`](https://github.com/fmarotta/kaobook) LaTeX class, whose files are included in `LaTeXBookCode/`. Assemble the chapters into `main.tex`, then compile with pdfLaTeX, biber, and makeindex:

```bash
cd LaTeXBookCode/src && bash assemble.sh && cp main_assembled.tex ../main.tex && cd ..
pdflatex main && biber main && makeindex main.idx && pdflatex main && pdflatex main
```

If biber will not run on your machine, see [`LaTeXBookCode/BUILD.md`](LaTeXBookCode/BUILD.md) for the build without it and the checks to run after any build.

## Acknowledgments

We thank Chris Cheng, Ph.D., Senior Econometrician, Educational Services, StataCorp LLC, for his desk review of the manuscript and its companion code and for his careful edits, and Marshall W. Garland and Chen Samulsion for their bug reports on the Google suite of tools (`googlesheets`, `googlechart`, and `webapi`).

## Feedback

We welcome comments on the book, especially from evaluators who try the workflow on their own projects. Please open an issue in this repository or write to Eric A. Booth at eric.a.booth@gmail.com.

## Suggested citation

Booth, Eric A., and Elizabeth Teas. 2027. *Applied Program Evaluation Using Stata: A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press. <https://ericabooth.github.io/applied-evaluation-stata/>

The DOI is [10.5281/zenodo.25078576](https://doi.org/10.5281/zenodo.25078576). It resolves from the publication date, 19 January 2027.

## License

The code in this repository (do-files, ado-files, help files, and scripts) is released under the MIT License; see [LICENSE](LICENSE). The manuscript itself, meaning the text and figures of the book (the source in `LaTeXBookCode/`, including `main.tex` and `src/`, and the compiled `StataBook_main.pdf` and `StataBook_main.docx`), is copyright © 2027 Eric A. Booth and Elizabeth Teas and is licensed under the [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License](https://creativecommons.org/licenses/by-nc-sa/4.0/) (CC BY-NC-SA 4.0) instead of the MIT License. You may copy and adapt the text and figures for noncommercial purposes if you credit the authors and share adaptations under the same license. Each package in the `*-stata-public` folders has its own MIT license.
