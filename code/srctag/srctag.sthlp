{smcl}
{* *! version 2.0.8 27dec2026 Eric A. Booth and Elizabeth Teas}{...}
{vieweralsosee "srcfind" "help srcfind"}{...}
{vieweralsosee "[P] char" "help char"}{...}
{vieweralsosee "[D] notes" "help notes"}{...}
{vieweralsosee "[D] datasignature" "help datasignature"}{...}
{viewerjumpto "Syntax"         "srctag##syntax"}{...}
{viewerjumpto "Description"    "srctag##description"}{...}
{viewerjumpto "Options"        "srctag##options"}{...}
{viewerjumpto "Subcommands"    "srctag##subcommands"}{...}
{viewerjumpto "Related packages" "srctag##ecosystem"}{...}
{viewerjumpto "Examples"       "srctag##examples"}{...}
{viewerjumpto "Stored results" "srctag##results"}{...}
{viewerjumpto "Authors"        "srctag##authors"}{...}
{hline}
{pstd}help for {hi:srctag}{p_end}
{hline}

{title:Title}

{p 4 8 2}
{bf:srctag} {hline 2} tag variables with their source lineage. The companion
command {helpb srcfind} searches the tags.{p_end}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:srctag} {varlist}{cmd:,} [{opt so:urce(text)} {opt v:intage(text)}
{opt note:s(text)} {opt ag:ency(text)} {opt dat:aset(text)} {opt url(text)}
{opt cat:egory(text)} {opt key(name)} {opt val:ue(text)} {cmd:replace}]

{p 8 16 2}
{cmd:srctag} {cmd:show} {it:varname} [{it:varname} ...]

{p 8 16 2}
{cmd:srctag} {cmd:apply} {cmd:using} {it:filename} [{cmd:,} {cmd:replace}]

{p 8 16 2}
{cmd:srctag} {cmd:sign}

{p 8 16 2}
{cmd:srctag} {cmd:verify}

{pstd}
At least one tagging option is required. {cmd:profile} is accepted as a
synonym for {cmd:show}.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:srctag} tags variables with where they came from. The tags are stored in
each variable's {help char:characteristics}, the metadata that Stata saves with
the dataset and keeps through every later {cmd:merge} and {cmd:append}. If you
tag the sources once, at import, then months later {cmd:srcfind dealer} lists
the variables that came from the dealer file.{p_end}

{pstd}
{cmd:srctag} has a simple schema and a structured schema, and a call can use
both. The simple schema is {opt source()}, {opt vintage()}, and {opt notes()},
which write the {cmd:source}, {cmd:source_vintage}, and {cmd:source_notes}
characteristics. The structured schema is {opt agency()}, {opt dataset()},
{opt url()}, and {opt category()}, which write {cmd:src_agency},
{cmd:src_dataset}, {cmd:src_url}, and {cmd:src_category}, plus
{opt key()}/{opt value()} for any field the schema does not name. The
structured schema's name for the vintage is {cmd:src_vintage}, and
{opt vintage()} writes it too, with the same value as
{cmd:source_vintage}.{p_end}

{pstd}
Use the simple schema when one line of text is enough to record the source. Add
structured fields when different readers need different pieces, such as the URL
for the analyst and the agency for the client memo. {helpb srcfind} searches
both schemas at once.{p_end}

{pstd}
{cmd:srctag} refuses to change an existing tag unless you specify
{cmd:replace}. Writing an identical tag again does nothing, so you can rerun a
do-file that tags variables.{p_end}

{pstd}
Each distinct {opt source()} value is also added to a dataset-level manifest in
{cmd:_dta[sources]}, which lists every source tagged in this file
({cmd:char list _dta[sources]}). After {cmd:merge} or {cmd:append}, only the
master file's list is kept, and a variable that is in both files keeps the
master file's tags.{p_end}


{marker options}{...}
{title:Options}

{pstd}
To keep quotation marks inside the text of an option, enclose the text in
compound double quotes: {cmd:notes(`"he said "hi" there"')}. Otherwise Stata
removes them.{p_end}

{phang}
{opt source(text)} records the origin in the variable's {cmd:source}
characteristic. {helpb srcfind} searches it by default, the manifest lists its
values, and {helpb datadictionary} copies it to a column of its
codebook.{p_end}

{phang}
{opt vintage(text)} records the data vintage (for example {cmd:2026q2} or
{cmd:FY2025 run 46820}) in {cmd:source_vintage}, and the same value in
{cmd:src_vintage}, the name that codebooks built on the structured schema read.
{helpb srcfind} prints it in parentheses beside each match. The {cmd:replace}
guard applies to {cmd:source_vintage}. {cmd:src_vintage} is always set to the
same value, even if it has a value set another way (a direct {cmd:char}, or
{cmd:srctag} 2.0.0 and 2.0.1, which wrote only {cmd:source_vintage}).
{cmd:key(source_vintage)} behaves the same way.{p_end}

{phang}
{opt notes(text)} records free-text caveats in {cmd:source_notes}, which
{helpb srcfind} searches only with {cmd:char(source_notes)}.{p_end}

{phang}
{opt agency(text)}, {opt dataset(text)}, {opt url(text)}, and
{opt category(text)} record the structured fields {cmd:src_agency},
{cmd:src_dataset}, {cmd:src_url}, and {cmd:src_category}.{p_end}

{phang}
{opt key(name)} and {opt value(text)}, which must be supplied together, write
any additional characteristic, for example
{cmd:key(src_confidence) value(high)}. {cmd:key(src_vintage)} sets only
{cmd:src_vintage} and does not set {cmd:source_vintage}. To set the vintage in
both schemas with one call, use {opt vintage()} or
{cmd:key(source_vintage)}.{p_end}

{phang}
{cmd:replace} permits an existing tag to be changed. Without it, an attempt to
change a nonempty tag to a different value stops with error 110 and names the
variable, the characteristic, and the value it already has.{p_end}


{marker subcommands}{...}
{title:Subcommands}

{phang}
{cmd:srctag show} {it:varname} [{it:varname} ...] prints each variable's
storage type, labels, tags from both schemas, and any other characteristics the
variable has. List the names one by one, because wildcards and ranges are not
expanded. Each tag value is a clickable {helpb srcfind} search, and
{cmd:src_url} is a clickable {cmd:browse} link. To type such a search yourself,
add {cmd:char(source_notes)} for the notes, and put quotes around text that
contains a comma: {cmd:srcfind "}{it:text}{cmd:", char(source_notes)}.{p_end}

{phang}
{cmd:srctag apply using} {it:filename} applies edited tags to the data in
memory. The file has the layout that {helpb srcfind}'s {opt saving()} writes:
string variables {cmd:varname}, {cmd:charname}, and {cmd:value}, with one row
per tag. A {cmd:file} variable, if present, is ignored. You can export the
tags, let a reviewer correct them in the Data Editor or a spreadsheet, and
apply the corrections. See the {help srctag##review:human review} section below
for the steps.{p_end}

{pmore}
A row that would change an existing tag is held back unless {cmd:replace} is
given. With {cmd:replace}, a row whose {cmd:value} is empty removes the tag. A
receipt reports what happened to every row: applied, already current, held, or
skipped (variable not in memory, or an invalid characteristic name). An applied
{cmd:source} value is added to the {cmd:_dta[sources]} manifest.{p_end}

{pmore}
A variable's {cmd:source_vintage} row also sets its {cmd:src_vintage}. If the
variable has a {cmd:src_vintage} row too, that row is discarded. The receipt
counts it as skipped when its value matches the {cmd:source_vintage} row, and
names it in a warning when the values disagree. To change the vintage, edit the
{cmd:source_vintage} row.{p_end}

{pmore}
The stored results are {cmd:r(n_applied)}, {cmd:r(n_same)}, {cmd:r(n_held)},
{cmd:r(n_skipped)}, {cmd:r(n_mirror)}, and {cmd:r(n_mirror_diff)}.{p_end}

{phang}
{cmd:srctag sign} computes the dataset's {helpb datasignature} and stores it,
with a timestamp, in {cmd:_dta[src_signature]} and {cmd:_dta[src_signed]}. Sign
after tagging, so that the stored signature covers the data the tags
describe.{p_end}

{phang}
{cmd:srctag verify} recomputes the signature and compares it with the stored
one. If the data have changed since signing, it stops with error 459 because
the tags may describe data that no longer exist. Put it at the top of an
analysis do-file to stop the analysis when the data have changed. With no
stored signature, it stops with error 198 and a message to run
{cmd:srctag sign} first.{p_end}


{marker ecosystem}{...}
{title:Related packages}

{pstd}
{cmd:srctag} needs only Stata 16. No other package is required, and {cmd:sign}
and {cmd:verify} use Stata's own {helpb datasignature}. {helpb srcfind}, which
is included in this package, reads everything that {cmd:srctag} writes. The
companion packages below are optional, and they use the tags as follows.{p_end}

{pstd}
{cmd:projectbuilder} (SSC: {cmd:ssc install projectbuilder}) creates a project
with numbered do-files. Tag your variables in the {cmd:300_labels.do} file that
it generates (the labeling stage). By that stage the raw files are identified
and the analytic file is built, and the do-file already contains a commented
{cmd:srctag} block. Every later stage then has the tags. {cmd:projectbuilder}
makes the analytic file with {cmd:convertanything} and {cmd:combineall}, so
install those two from SSC first. {cmd:projectbuilder check}
({cmd:projectbuilder} 2.1.0 or newer) reports whether {cmd:srctag},
{cmd:srcfind}, and the other companion packages are installed, with clickable
install commands. For example:{p_end}

{cmd}{...}
        . projectbuilder CountyBudgets, data("budget_drop")
        . do "CountyBudgets/_code/000_control.do"
        . use "$cleaned/CountyBudgets_analytic.dta", clear
        . srctag _all, source(county budget drop) vintage(FY2026)
        . save, replace
{txt}{...}

{pstd}
{cmd:combineall} (SSC: {cmd:ssc install combineall}) writes {cmd:char[source]}
itself. When it stacks yearly files, it tags each variable renamed through
{cmd:map()} with {cmd:"oldname (file, year)"}, so you can search those
variables with {helpb srcfind} before you run {cmd:srctag}. Use {cmd:srctag} to
add what that tag does not have (an agency, a URL). The existing tag does not
change. Add {cmd:replace} only if you mean to overwrite {cmd:combineall}'s
tag:{p_end}

{cmd}{...}
        . combineall using "panel", cmethod(append) directory("raw") map(renames.csv)
        . use "panel", clear
        . srcfind , all                        // combineall's stamps, ready to search
        . srctag wage, agency(TWC) url(https://twc.texas.gov)
{txt}{...}

{pstd}
{cmd:datadictionary} (SSC: {cmd:ssc install datadictionary}) copies
{cmd:char[source]} to a {cmd:srctag} column of its codebook workbook, beside
every other characteristic, including the structured {cmd:src_*} fields.
Someone who does not have Stata can then look up where each variable came
from:{p_end}

{cmd}{...}
        . srctag q_wage q_hours, source(TWC wage file) vintage(2026q2)
        . srctag sign
        . datadictionary, excel("codebook.xlsx") replace
{txt}{...}

{pstd}
{cmd:datadictionary}'s {cmd:dofile()} option writes the current metadata
(labels, formats, notes, and all variable characteristics, including the tags)
to a relabel do-file. You can send the data as a CSV file to a collaborator who
uses R, Python, or Excel, get it back edited, and run that do-file to restore
every tag as it was:{p_end}

{cmd}{...}
        . datadictionary, dofile("relabel.do")
        . export delimited using "share.csv", nolabel quote replace
        . * ... collaborator edits share.csv and returns it ...
        . import delimited using "share.csv", varnames(1)            ///
              case(preserve) bindquote(strict) asdouble clear
        . do relabel.do                        // labels AND srctags restored
        . srctag sign                          // re-fingerprint the returned data
{txt}{...}

{pstd}
The last line is {cmd:sign}, not {cmd:verify}: {cmd:sign} stores the signature
in dataset-level characteristics, which a CSV cannot store, so the returned
file has no signature to check. Look over the restored data, then sign it
again.{p_end}

{marker review}{...}
{pstd}
For human review of the tags themselves, export them with {helpb srcfind}'s
{opt saving()}, let the reviewer correct that file, and apply the corrections
with {cmd:srctag apply}. The exported dataset has one row per variable per
characteristic (with {cmd:all}, a variable whose only tag is {opt notes()} is
left out). Existing tags still change only with {cmd:replace}, and a receipt
reports every row. Make metadata corrections in this file, because the
{cmd:datadictionary} workbook is only for reading and edits typed into it
cannot be applied this way:{p_end}

{cmd}{...}
        . srcfind , all saving("lineage.dta", replace) noreport
        . * ... a reviewer corrects values in lineage.dta ...
        . srctag apply using "lineage.dta", replace
        . srctag sign
        . datadictionary, excel("codebook.xlsx") replace
{txt}{...}

{pstd}
Sign again so that the signing timestamp is later than the corrections, and
rebuild the codebook so that it matches what the file now contains. If a
relabel do-file exists (from {cmd:datadictionary, dofile()}), regenerate it
too, because an old one would restore the uncorrected tags the next time you
run it.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}Run the examples in order. The lines marked as errors stop a do-file, so put
{cmd:capture noisily} before them there.{p_end}

{pstd}Tag two variables with a source and vintage, then search for the
tags:{p_end}
{cmd}{...}
        . sysuse auto, clear
        . srctag price mpg, source(dealer file 2026) vintage(2026-07)
        . srcfind dealer
{txt}{...}

{pstd}Changing a tag needs {cmd:replace}. Writing the same value again does
not:{p_end}
{cmd}{...}
        . srctag price, source(EPA extract)          // error 110
        . srctag price, source(EPA extract) replace  // changed
        . srctag price, source(EPA extract)          // no-op, no error
{txt}{...}

{pstd}Record a caveat with the tag:{p_end}
{cmd}{...}
        . srctag weight, source(dealer file 2026)                    ///
              notes(self-reported; overstated for pre-1975 models)
{txt}{...}

{pstd}Add structured fields and a custom field:{p_end}
{cmd}{...}
        . srctag headroom, agency(TWC) dataset(wage ledger)          ///
              url(https://example.gov/twc) vintage(2025q3) category(labor)
        . srctag headroom, key(src_confidence) value(high)
        . srctag show headroom
{txt}{...}

{pstd}Search by agency or by dataset:{p_end}
{cmd}{...}
        . srcfind TWC, char(src_agency)       // everything from this agency
        . srcfind ledger, char(src_dataset)   // everything from this table
{txt}{...}

{pstd}The dataset-level manifest lists every source in the file:{p_end}
{cmd}{...}
        . char list _dta[sources]
{txt}{...}

{pstd}Sign the data that the tags describe, and check later whether they have
changed:{p_end}
{cmd}{...}
        . srctag sign
        . srctag verify                    // ok: data unchanged
        . replace price = price + 1 in 1
        . srctag verify                    // error 459: data changed
{txt}{...}


{marker results}{...}
{title:Stored results}

{pstd}{cmd:srctag} is {help return:rclass} and stores:{p_end}

{synoptset 20 tabbed}{...}
{p2col 5 20 24 2: Scalars}{p_end}
{synopt:{cmd:r(n)}}number of variables tagged{p_end}
{synopt:{cmd:r(match)}}({cmd:verify}) 1 when the signature matches{p_end}
{synopt:{cmd:r(n_applied)}}({cmd:apply}) tags applied{p_end}
{synopt:{cmd:r(n_same)}}({cmd:apply}) tags already current{p_end}
{synopt:{cmd:r(n_held)}}({cmd:apply}) rows held back because {cmd:replace}
was not given{p_end}
{synopt:{cmd:r(n_skipped)}}({cmd:apply}) rows skipped because the variable is
not in memory or the characteristic name is invalid{p_end}
{synopt:{cmd:r(n_mirror)}}({cmd:apply}) {cmd:src_vintage} rows skipped because
they match the {cmd:source_vintage} row{p_end}
{synopt:{cmd:r(n_mirror_diff)}}({cmd:apply}) {cmd:src_vintage} rows discarded
because they disagree with the {cmd:source_vintage} row{p_end}
{p2col 5 20 24 2: Macros}{p_end}
{synopt:{cmd:r(signature)}}({cmd:sign}) the stored data signature{p_end}
{p2colreset}{...}


{marker authors}{...}
{title:Companion book}

{pstd}
{cmd:srctag} is used in Chapter 6 of:{p_end}

{phang}
Booth, E. A., and E. Teas.  January 2027.
{it:Applied Program Evaluation Using Stata: A Practical Workflow from Data to}
{it:Deliverables}.  Austin, TX: Applied Evidence Press.
{browse "https://ericabooth.github.io/applied-evaluation-stata/"}{p_end}


{title:Authors}

{pstd}
Eric A. Booth, Sr Researcher, Texas 2036{break}
{browse "mailto:eric.a.booth@gmail.com":eric.a.booth@gmail.com}{p_end}

{pstd}
Elizabeth Teas, Sr Research Scientist, Far Harbor, LLC{break}
{browse "mailto:easohns@gmail.com":easohns@gmail.com}{p_end}

{pstd}
Support: {browse "mailto:eric.a.booth@gmail.com":eric.a.booth@gmail.com}{p_end}

{hline}
