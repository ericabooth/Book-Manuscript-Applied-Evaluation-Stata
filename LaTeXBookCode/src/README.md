# Manuscript source

The book is written as one file per chapter and assembled into `../main.tex`.
Edit the files here, never `main.tex`: the assemble step overwrites it.

- `chapters/`: one `.tex` file per chapter, plus the front matter, the part openers,
  and the appendices; `ASSEMBLY_ORDER.txt` sets the order
- `00_preamble.tex`: the preamble (packages, `kaobook` styles, TikZ styles)
- `bib_fragments/`: the references of each chapter, merged into `../main.bib`
- `assemble.sh`: joins the files in that order into `main_assembled.tex`
- `bbl_add.py`: adds an entry to `../main.bbl` on a machine where biber does not run

[`../BUILD.md`](../BUILD.md) gives the build commands and the checks to run afterward.
