{smcl}
{* *! version 2.0.8 27dec2026 Eric A. Booth and Elizabeth Teas}{...}
{vieweralsosee "srctag" "help srctag"}{...}
{vieweralsosee "[P] char" "help char"}{...}
{vieweralsosee "[D] lookfor" "help lookfor"}{...}
{viewerjumpto "Syntax"         "srcfind##syntax"}{...}
{viewerjumpto "Description"    "srcfind##description"}{...}
{viewerjumpto "Options"        "srcfind##options"}{...}
{viewerjumpto "Warehouse scan" "srcfind##warehouse"}{...}
{viewerjumpto "Audits"         "srcfind##audits"}{...}
{viewerjumpto "Related packages" "srcfind##ecosystem"}{...}
{viewerjumpto "Subcommands"    "srcfind##subcommands"}{...}
{viewerjumpto "Examples"       "srcfind##examples"}{...}
{viewerjumpto "Stored results" "srcfind##results"}{...}
{viewerjumpto "Authors"        "srcfind##authors"}{...}
{hline}
{pstd}help for {hi:srcfind}{p_end}
{hline}

{title:Title}

{p 4 8 2}
{bf:srcfind} {hline 2} find variables by the source tags that {helpb srctag}
wrote, in memory or across a whole folder of
{cmd:.dta} files.{p_end}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:srcfind} [{it:pattern}] [{cmd:,} {opt so:urce(text)} {opt ch:ar(name)}
{cmd:all} {opt unt:agged} {cmd:not} {opt ex:act} {opt wild:card}
{opt case:sensitive} {opt dir(folder)} {opt loc:al(macname)}
{opt into(macname)} {opt sav:ing(filename[, replace])} {opt prof:ile}
{opt norep:ort}]

{p 8 16 2}
{cmd:srcfind} {cmd:tags} [{cmd:,} {cmd:all} {opt nol:inks}]

{p 8 16 2}
{cmd:srcfind} {cmd:values} {it:charname} [{cmd:,} {opt nol:inks}]


{marker description}{...}
{title:Description}

{pstd}
{cmd:srcfind} searches the tags that {helpb srctag} writes: the {cmd:source}
characteristic and every structured {cmd:src_*} field. The default match
ignores case and quotation marks and matches any part of the tag, so
{cmd:srcfind dealer} finds a variable tagged {cmd:dealer file 2026}. Each match
is listed with its tag value and, in parentheses, its vintage:{p_end}

{cmd}{...}
        . srcfind TWC
        q_wage          TWC wage file (2026q2)
        q_hours         TWC wage file (2026q2)
{txt}{...}

{pstd}
{cmd:srcfind} returns the matches in {cmd:r(varlist)} and, with {opt local()},
in a local macro that you name. You can then use them in the next command:
{cmd:srcfind TWC, local(v)} then {cmd:summarize `v'}.{p_end}

{pstd}
Stata's {helpb lookfor} searches names and variable labels, and
{helpb findname} (Stata Journal) selects on generic characteristics.
{cmd:srcfind} is written for the tags of {cmd:srctag}. It searches both schemas
at once, prints vintages, searches folders of {cmd:.dta} files, and lists the
variables that have no tag.{p_end}


{marker options}{...}
{title:Options}

{phang}
{opt source(text)} supplies the pattern as an option. It is equivalent to
typing {it:pattern} as the argument.{p_end}

{phang}
{opt char(name)} restricts the search to one characteristic.
{cmd:srcfind BLS, char(src_agency)} matches only agency tags, not a BLS that
appears in a URL.{p_end}

{phang}
{cmd:all} lists every variable that has any lineage tag. No pattern is
needed.{p_end}

{phang}
{opt untagged} lists the variables that have no lineage tag. See
{help srcfind##audits:Audits} below.{p_end}

{pmore}
For {cmd:all} and {opt untagged}, a lineage tag is {cmd:source} or a name that
starts with {cmd:src_}. A variable whose only tag is {cmd:notes()} counts as
untagged, because {cmd:source_notes} is searched only with
{cmd:char(source_notes)}.{p_end}

{phang}
{cmd:not} inverts the match and lists the variables that do not match the
pattern, tagged or not. A tagged variable is listed with its tag, and an
untagged one with {cmd:(no source tag)}.{p_end}

{phang}
{opt exact} requires the whole tag to equal the pattern. {opt wildcard} matches
with {cmd:*} and {cmd:?} (see {helpb strmatch()}). The default matches any part
of the tag. {opt casesensitive} makes any of these matches
case-sensitive.{p_end}

{phang}
{opt dir(folder)} searches every {cmd:.dta} file in {it:folder} instead of the
data in memory. See {help srcfind##warehouse:Warehouse scan} below.{p_end}

{phang}
{opt local(macname)} stores the matching varlist in a local macro in the
calling scope, as {helpb findname} does. {opt into(macname)} is a synonym kept
for older scripts. Both apply to in-memory searches only.{p_end}

{phang}
{opt saving(filename[, replace])} exports the results as a dataset with one row
per matched variable per lineage characteristic. Its columns are {cmd:file},
{cmd:varname}, {cmd:charname}, and {cmd:value}. An untagged variable selected
by {opt untagged} or {cmd:not} gets one row with empty {cmd:charname}. With
{opt dir()}, {it:filename} cannot be one of the scanned files. To make a
codebook for readers, see {helpb srctag}'s
{help srctag##ecosystem:datadictionary recipe}.{p_end}

{phang}
{opt profile} runs {cmd:srctag show} on each match (in-memory searches
only).{p_end}

{phang}
{opt noreport} suppresses the listing. The results are still stored.{p_end}


{marker warehouse}{...}
{title:Warehouse scan}

{pstd}
Use {cmd:srcfind {it:pattern}, dir({it:folder})} to find which {cmd:.dta} files
in a folder contain variables from a source. Only the first observation of each
file is opened, in a scratch {help frames:frame}, so the scan reads the
characteristics without loading all the data, and the data in memory are not
disturbed. Matches are listed under their file name:{p_end}

{cmd}{...}
        . srcfind TWC, dir("warehouse")
        tagged.dta:
          q_wage          TWC wage file (2026q2)
          q_hours         TWC wage file (2026q2)
{txt}{...}

{pstd}
A file that cannot be read is reported and skipped, and the scan continues.
{cmd:r(nfiles)} counts the {cmd:.dta} files in the folder, including any that
could not be read, and {cmd:r(files)} lists the ones with at least one
match.{p_end}


{marker audits}{...}
{title:Audits: finding untagged variables}

{pstd}
A search finds every variable from a source only if every variable is tagged.
{cmd:srcfind, untagged} lists the variables that have no lineage tag, and an
empty list means every variable has a tag. Put these lines at the top of a
do-file to stop it when a variable has no tag:{p_end}

{cmd}{...}
        . srcfind , untagged noreport
        . assert r(n) == 0
{txt}{...}

{pstd}
Derived variables need tags too, such as a year extracted from filenames, an
index you constructed, or a flag you generated. The assertion passes only when
each has its own source tag (for example,
{cmd:srctag year, source(derived by combineall from the filenames)}).{p_end}

{pstd}
{helpb srctag}'s {cmd:sign} and {cmd:verify} check whether the data have
changed since they were signed.{p_end}


{marker ecosystem}{...}
{title:Related packages}

{pstd}
{cmd:srcfind} needs only Stata 16. The folder scan uses Stata's own
{help frames}, and no other package is required.{p_end}

{pstd}
The tags are written by {helpb srctag} (included in this package) and by
{cmd:combineall} (SSC: {cmd:ssc install combineall}). When {cmd:combineall}
stacks yearly releases, its harmonization layer writes {cmd:char[source]} as
{cmd:"oldname (file, year)"} for each mapped variable, so you can search the
panel before you run {cmd:srctag}:{p_end}

{cmd}{...}
        . combineall using "panel", cmethod(append) directory("raw") map(renames.csv)
        . use "panel", clear
        . srcfind 2019               // which mapped variables trace to a 2019 file?
{txt}{...}

{pstd}
{cmd:r(varlist)} and {opt local()} pass the matches to the next command (see
the examples below). {helpb datadictionary} (SSC:
{cmd:ssc install datadictionary}) shows each variable's {cmd:char[source]} in a
separate column of its codebook workbook. {opt saving()} writes a dataset with
one row per variable per tag, which you can filter, merge, or give to a
reviewer.{p_end}

{pstd}
{cmd:projectbuilder} (SSC: {cmd:ssc install projectbuilder}) creates projects
that keep their analytic files in a {cmd:02_cleaned/} folder. To check a set of
projects, loop over the project folders, or type one {opt dir()} call per
project:{p_end}

{cmd}{...}
        . srcfind , untagged dir("CountyBudgets/02_cleaned") noreport
        . di r(n) " untagged variable(s) in the analytic folder"
{txt}{...}

{pstd}
The full tagging workflow is in the
{help srctag##ecosystem:Related packages} section of the {cmd:srctag} help
file. It includes {cmd:datadictionary}'s {cmd:dofile()} option, which restores every tag after
the data have been edited in R, Python, or Excel.{p_end}


{marker subcommands}{...}
{title:Subcommands}

{phang}
{cmd:srcfind tags} lists the names of the lineage characteristics in memory,
with the number of variables that have each. Each name is a clickable
{cmd:srcfind values} search. {cmd:all} lists every characteristic, not only
those of the two lineage schemas. {opt nolinks} prints plain text.{p_end}

{phang}
{cmd:srcfind values} {it:charname} lists the distinct values of that
characteristic, with counts. Each value is a clickable {cmd:srcfind} search.
Use {cmd:tags} and {cmd:values} to see the tag names and values that a file
already uses before you add to them.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}Set up some tagged data, then search it:{p_end}
{cmd}{...}
        . sysuse auto, clear
        . srctag price mpg, source(dealer file 2026) vintage(2026-07)
        . srctag headroom, agency(TWC) dataset(wage ledger)
        . srcfind dealer
        . srcfind ledger
{txt}{...}

{pstd}Use the matches in the next command:{p_end}
{cmd}{...}
        . srcfind dealer, local(v) noreport
        . summarize `v'
{txt}{...}

{pstd}Change how the text is matched:{p_end}
{cmd}{...}
        . srcfind "dealer file 2026", exact
        . srcfind "dealer*", wildcard
        . srcfind DEALER, casesensitive        // no matches
{txt}{...}

{pstd}List the untagged variables, then everything except one source:{p_end}
{cmd}{...}
        . srcfind , untagged
        . srcfind dealer, not
{txt}{...}

{pstd}Search one characteristic only:{p_end}
{cmd}{...}
        . srcfind TWC, char(src_agency)
{txt}{...}

{pstd}List the tag names, and the values of one tag:{p_end}
{cmd}{...}
        . srcfind tags
        . srcfind values source
{txt}{...}

{pstd}Export the tags as a dataset:{p_end}
{cmd}{...}
        . srcfind , all saving("lineage.dta", replace) noreport
{txt}{...}

{pstd}Show the full profile of each match:{p_end}
{cmd}{...}
        . srcfind TWC, char(src_agency) profile
{txt}{...}

{pstd}Save the tagged data in a folder, scan that folder's {cmd:.dta} files
without changing the data in memory, and display the stored results:{p_end}
{cmd}{...}
        . capture mkdir "warehouse"
        . save "warehouse/auto_tagged.dta", replace
        . srcfind TWC, dir("warehouse")
        . di r(n) " matching variable(s) across " r(nfiles) " file(s)"
        . di `"files with matches: `r(files)'"'
{txt}{...}


{marker results}{...}
{title:Stored results}

{pstd}{cmd:srcfind} is {help return:rclass} and stores:{p_end}

{synoptset 18 tabbed}{...}
{p2col 5 18 22 2: Scalars}{p_end}
{synopt:{cmd:r(n)}}number of matching variables (total across files with {opt dir()}){p_end}
{synopt:{cmd:r(nfiles)}}({opt dir()}) number of {cmd:.dta} files in the folder{p_end}
{synopt:{cmd:r(N_tags)}}({cmd:tags}) number of distinct tag names{p_end}
{synopt:{cmd:r(N_values)}}({cmd:values}) number of distinct values{p_end}
{p2col 5 18 22 2: Macros}{p_end}
{synopt:{cmd:r(varlist)}}the matching variables (in-memory searches){p_end}
{synopt:{cmd:r(files)}}({opt dir()}) files with at least one match{p_end}
{synopt:{cmd:r(tags)}}({cmd:tags}) the distinct tag names{p_end}
{p2colreset}{...}


{marker authors}{...}
{title:Companion book}

{pstd}
{cmd:srcfind} is used in Chapter 6 of:{p_end}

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
