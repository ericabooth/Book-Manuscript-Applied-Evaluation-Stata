{smcl}
{* *! version 1.0.5  2026-12-27}{...}
{viewerjumpto "Syntax" "reshapehelper##syntax"}{...}
{viewerjumpto "Description" "reshapehelper##description"}{...}
{viewerjumpto "Output" "reshapehelper##output"}{...}
{viewerjumpto "Options" "reshapehelper##options"}{...}
{viewerjumpto "Examples" "reshapehelper##examples"}{...}
{viewerjumpto "Stored results" "reshapehelper##results"}{...}
{viewerjumpto "Remarks" "reshapehelper##remarks"}{...}
{viewerjumpto "Author" "reshapehelper##author"}{...}

{title:Title}

{p2colset 5 22 24 2}{...}
{p2col :{cmd:reshapehelper} {hline 2}}Diagnose the data and suggest (never run) the likely {help reshape} command{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:reshapehelper} [{cmd:long}|{cmd:wide}] [{varlist}] [{cmd:,} {it:options}]

{synoptset 20 tabbed}{...}
{synopthdr}
{synoptline}
{syntab :Hints (all optional)}
{synopt :{cmd:to(long}|{cmd:wide)}}the shape you want to end with; bare {cmd:long}/{cmd:wide} before the comma means the same thing{p_end}
{synopt :{cmd:i(}{varlist}{cmd:)}}the identifier variable(s), if you know them{p_end}
{synopt :{cmd:j(}{it:name}|{varname}{cmd:)}}going long: the name for the new j variable; going wide: the existing j variable{p_end}
{synopt :{opt stub:s(names)}}the variable stubs, with {cmd:@} allowed, when the scanner cannot find them{p_end}

{syntab :Control}
{synopt :{opt samp:le(#)}}rows used for the dry run and probes, 10 or more; default {cmd:sample(500)}{p_end}
{synopt :{opt notes:t}}skip the preserve/restore dry run{p_end}
{synopt :{cmd:smcl(}{it:filename}{cmd:)}}write the unwrapped suggestion to this .smcl file (default: a session temp file){p_end}
{synopt :{cmd:replace}}overwrite an existing {cmd:smcl()} file{p_end}
{synopt :{opt gl:obal(name)}}global macro that stores the suggestion; default {cmd:$reshapehelper_cmd}{p_end}
{synopt :{opt d:etail}}also show the pattern scan and the i/j candidate lists{p_end}
{synoptline}
{pstd}The marked stem of an option name is its minimum abbreviation, so
{cmd:stubs()} may be typed {cmd:stub()}, {cmd:sample()} {cmd:samp()},
{cmd:notest} {cmd:notes}, {cmd:global()} {cmd:gl()}, and {cmd:detail}
{cmd:d}.  The option names shown unmarked must be typed in full.{p_end}
{pstd}A bare {cmd:reshapehelper} with no arguments diagnoses the dataset in memory.
A {varlist} limits the variables that may be reshaped: the stubs come from it
when going long, and the measures to widen come from it when going wide.  The
search for i and j still uses every variable.{p_end}


{marker description}{...}
{title:Description}

{pstd}
{cmd:reshapehelper} looks at the shape of the dataset in memory and suggests the
likely {help reshape} command.  It never modifies your data, so you run the
suggested command yourself.

{pstd}
{cmd:reshape} is the Stata command analysts most often ask about on
discussion boards: is this data wide or long, which variables are i and j,
where does the {cmd:string} option go, why r(9), why
{it:no xij variables found}?
{cmd:reshapehelper} answers these questions before you reshape anything.

{pstd}
It works as follows:

{phang2}1. It scans the variable names for wide patterns: numeric suffixes
({cmd:inc80 inc81}), string suffixes after an underscore
({cmd:bp_before bp_after}), a j in the middle of a name ({cmd:inc80r}, the
{cmd:@} notation), a j in the prefix ({cmd:qld_p nsw_p vic_p}), and
doubly-wide names containing two indices ({cmd:ht_k1_t2}).  When the numeric
suffixes have leading zeros, as in {cmd:q01 q02}, the suggestion uses a string j,
because {cmd:reshape} reads a numeric 01 as 1.  When another
variable also fits a string stub ({cmd:quality} beside {cmd:q01 q02}), the
suggestion lists the j values inside {cmd:j()}, so that {cmd:reshape} leaves
that variable alone.{p_end}

{phang2}2. It looks for i and j.  It starts with declared structure: an
{help xtset} or {help tsset} panel and time variable and the {help svyset}
primary sampling unit are taken as your own statement of the design.  It then
runs uniqueness tests ({help isid}), first over variables with id-like names,
with every possible j, and then over other variables.  When those fail, it runs
bounded searches over single variables and pairs.  The pairs are how it finds a
compound i such as (household, year).{p_end}

{phang2}3. It writes the command and runs it on up to {cmd:sample()} rows
inside {cmd:preserve}/{cmd:restore}.  When this dry run fails, it uses
reshape's error code to try again: r(109)/r(498) add the {cmd:string} option,
r(110) renames a colliding j, and r(9) when going wide leads to a check for
duplicates and one attempt to extend i() with a distinguishing variable.{p_end}

{phang2}4. It prints the result, as described next.  For a doubly-wide layout it
suggests and tests the two chained reshape commands.  When the layout needs a
transpose (observations stored as columns), it tells you to use {help xpose}
({cmd:sxpose} from SSC for string data).{p_end}


{marker output}{...}
{title:Output}

{pstd}The output starts with a boxed before/after diagram in the style of the
{help reshape} help file, with your variable names and sample values.  The AFTER
box is the result of the dry run.{p_end}

{pstd}Next comes the suggested syntax.  The command line(s) are
marked {bf:dry-run PASSED} or {bf:FAILED r(#)}, with any {it:note} (for
example, that i() keeps a time variable because the rows are a wide-long
panel) and any {it:caution} (for example, mixed suffix widths that look
like the {cmd:inc2}-beside-{cmd:inc80} false match).  When no command can be
composed, you get a numbered checklist of what to fix or supply instead:
confirm the row id, unify near-miss stubs, inspect duplicates, fold
crossed factors into one j with {cmd:egen concat()}, or state {cmd:to()},
{cmd:i()}, {cmd:j()} directly.{p_end}

{pstd}The command is stored in {cmd:r(cmd)} (and {cmd:r(cmd2)} for a chained
pair) and in the global {cmd:$reshapehelper_cmd} (and
{cmd:$reshapehelper_cmd2}).  It is also written unwrapped to a SMCL file that
you can view, and the Results window has links that run the command or open that
file.  To run it as it is, type{p_end}

{phang2}{cmd:. $reshapehelper_cmd}{p_end}


{marker options}{...}
{title:Options}

{phang}{cmd:to(long|wide)} states the target shape.  Without it,
{cmd:reshapehelper} infers the direction from the data.  Wide naming
patterns are evidence for {cmd:reshape long}.  An (i, j) pair that uniquely
identifies rows is evidence that the data are long, and the widening is offered
instead.  A bare {cmd:long} or {cmd:wide} before the comma is shorthand for this
option.{p_end}

{phang}{cmd:i(}{varlist}{cmd:)} names the identifier(s) and skips the search
for i.  Supply it whenever you know it, because it helps more than any other
option.{p_end}

{phang}{cmd:j(}{it:name}|{varname}{cmd:)} depends on the direction, as
in {help reshape}.  Going long, it names the new variable to create.  Going
wide, it names the existing variable whose values become suffixes.  If a new
name you give is already a variable, the suggestion uses {cmd:_j} instead.
For a doubly-wide layout it names the new variable of the first step.{p_end}

{phang}{opt stub:s(names)} supplies the stubs when the scanner
cannot find them, above all for bare string suffixes like
{cmd:incm}/{cmd:incf}, which {cmd:reshapehelper} does not guess.  The
{help reshape} manual warns about such guesses: beside an {cmd:agenda} variable, a
greedy scan would read stub {cmd:age} with j {cmd:nda}.  With text suffixes,
{cmd:reshape} reads every variable that begins with a stub as one of its
columns, so check the j values in the AFTER box.  {cmd:@} notation is
allowed.{p_end}

{phang}{opt samp:le(#)} caps the rows used for value probes and
the dry run (default 500, minimum 10).  The suggestion is composed from the
sample.  On very tall data a larger sample makes the dry run more reliable but
slower.{p_end}

{phang}{opt notes:t} skips the dry run.  The suggestion is then composed from
name patterns and identifier tests alone and is marked {cmd:(not dry-run tested)}.{p_end}

{phang}{cmd:smcl(}{it:filename}{cmd:)} and {cmd:replace} keep the
unwrapped suggestion after the session ends.  The default is a file in the
temporary directory, and the {it:click to VIEW} link opens that file.  A filename that
does not already end in {cmd:.smcl} has that extension appended, so
{cmd:smcl(mysuggestion)} writes {cmd:mysuggestion.smcl}.  The path used
is returned in {cmd:r(smcl)}.  Without {cmd:replace}, an existing file
is left alone and the command exits with return code 602.{p_end}

{phang}{opt gl:obal(name)} renames the global that stores the
suggestion (a chained second step is stored in {it:name}{cmd:2}, so
{it:name} may have at most 31 characters).{p_end}

{phang}{opt d:etail} adds the scanner tallies and the i/j candidate lists to
the header.  Use it when the suggestion is not what you expected.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}Examples that show {cmd:input ...} abbreviate the data entry.  Complete,
runnable versions of every tier are in {cmd:example_reshapehelper.do}, which
{cmd:ssc install reshapehelper, all} copies to the current folder.{p_end}

{pstd}Tier 1: the textbook case ({help reshape} Example 1):{p_end}
{phang2}{cmd:. input id sex inc80 inc81 inc82 ...}{p_end}
{phang2}{cmd:. reshapehelper}{p_end}
{phang2}{txt:suggests and dry-runs} {cmd:reshape long inc, i(id) j(year)}{p_end}
{phang2}{cmd:. $reshapehelper_cmd}{p_end}

{pstd}Tier 2: string suffixes, for which the suggestion includes {cmd:string}:{p_end}
{phang2}{cmd:. sysuse bpwide, clear}{p_end}
{phang2}{cmd:. reshapehelper}{p_end}
{phang2}{txt:suggests} {cmd:reshape long bp_, i(patient) j(period) string}{p_end}

{pstd}Tier 3: hints for what you know, with the dry run finding the rest
(here it adds {cmd:string} after reshape's r(498)):{p_end}
{phang2}{cmd:. input id kids incm incf ...}{p_end}
{phang2}{cmd:. reshapehelper, to(long) stubs(inc) i(id) j(sex)}{p_end}

{pstd}Tier 4: duplicates that block a widening, for which you get a list of
remedies:{p_end}
{phang2}{cmd:. reshapehelper, to(wide)}{p_end}
{phang2}{txt:diagnosis counts the (i, j) collisions and offers: duplicates report / collapse / sequence with bysort ... gen seq = _n / fold a factor into j with egen concat()}{p_end}

{pstd}Tier 5: the wide-long panel, county-year rows whose sector
columns contain a second long dimension (note that i() keeps year):{p_end}
{phang2}{cmd:. xtset county year}{p_end}
{phang2}{cmd:. reshapehelper}{p_end}
{phang2}{txt:suggests} {cmd:reshape long emp_, i(county year) j(period) string}{p_end}

{pstd}Tier 5: doubly wide ({browse "https://stats.oarc.ucla.edu/stata/faq/how-can-i-reshape-doubly-or-triply-wide-data-to-long/":UCLA OARC FAQ}): two chained commands, both tested:{p_end}
{phang2}{cmd:. input famid ht_k1_t1 ht_k1_t2 ht_k2_t1 ht_k2_t2 ...}{p_end}
{phang2}{cmd:. reshapehelper}{p_end}
{phang2}{txt:step 1} {cmd:reshape long ht_k1_t ht_k2_t, i(famid) j(time)}{p_end}
{phang2}{txt:step 2} {cmd:reshape long ht_k@_t, i(famid time) j(grp)}{p_end}

{pstd}{cmd:example_reshapehelper.do} covers the textbook case, inconsistent stubs, the
{cmd:inc2} trap, prefix-j names, crossed factors, spaces in a string j,
duplicate (i, j) pairs, doubly-wide names, long-long to wide-wide, and the
transpose case.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}{cmd:reshapehelper} stores the following in {cmd:r()}:{p_end}
{synoptset 16 tabbed}{...}
{synopt :{cmd:r(status)}}{cmd:ok} (suggestion composed), {cmd:blocked} (composed but the dry run failed; see {cmd:r(diagnosis)}), or {cmd:needinfo} (checklist shown){p_end}
{synopt :{cmd:r(direction)}}{cmd:wide2long}, {cmd:long2wide}, {cmd:doubly}, or {cmd:unknown}{p_end}
{synopt :{cmd:r(cmd)}, {cmd:r(cmd2)}}the suggested command(s); {cmd:r(cmd2)} when applicable (a chained doubly-wide pair){p_end}
{synopt :{cmd:r(preclean)}}when applicable, a data-cleaning line to run first (for example, stripping spaces from a string j){p_end}
{synopt :{cmd:r(i)}, {cmd:r(j)}, {cmd:r(stubs)}}the pieces the suggestion uses{p_end}
{synopt :{cmd:r(icands)}, {cmd:r(jcands)}}the candidate lists considered{p_end}
{synopt :{cmd:r(note)}, {cmd:r(caution)}, {cmd:r(diagnosis)}}the annotations printed under the suggestion, each when applicable{p_end}
{synopt :{cmd:r(smcl)}}path of the SMCL suggestion file, returned only when that file was written, that is, when {cmd:r(status)} is {cmd:ok} or {cmd:blocked}; a {cmd:needinfo} run writes no file and returns no {cmd:r(smcl)}.  The path includes the {cmd:.smcl} extension that {cmd:smcl()} appends when the filename you supply lacks it, so it need not match what you typed{p_end}
{synopt :{cmd:r(tested)}}1 if the dry run passed, else 0{p_end}
{synopt :{cmd:r(rc)}}the final dry-run return code{p_end}
{synopt :{cmd:r(xpose)}}1 when the layout looks like a transpose job{p_end}
{synopt :{cmd:r(sparse)}}a would-be identifier that was set aside as too sparse (returned only when that is why no command was found){p_end}
{p2colreset}{...}

{pstd}A macro that does not apply to a run is not stored, so it is
absent from {cmd:return list}, and which macros
are stored varies with the run.  A {cmd:needinfo} run, for instance, has no
{cmd:r(cmd)} and no {cmd:r(smcl)}, yet may still return the piece it did
identify in {cmd:r(j)} beside its {cmd:r(diagnosis)}.  Test whether a macro is
empty before you use it.{p_end}

{pstd}The suggestion is also stored in {cmd:$reshapehelper_cmd} (and
{cmd:$reshapehelper_cmd2}), which you can rename with {cmd:global()}.  The globals
always refer to the last run.  A run with no second step clears the {cmd:2}
global, and a run that ends in the checklist clears both, so you do not run a
command suggested for an earlier dataset by mistake.{p_end}


{marker remarks}{...}
{title:Remarks}

{pstd}A dry run shows only that the command runs on a sample.  You still have to
decide whether the result means what you need.  Small numeric suffixes (none above
12) draw a caution that they may be item numbers and not repeats over time.
Mixed suffix widths (a stray {cmd:inc2} beside {cmd:inc80}{c 45}{cmd:inc82})
draw a caution to restrict j explicitly or rename the stray, because
reshape itself runs without error there and silently builds a mostly-missing j
group.{p_end}

{pstd}A program that reads only variable names cannot reliably tell a real stub
from a coincidence, so some stubs are not suggested.  With variables {cmd:incm}
{cmd:incf} {cmd:uem} {cmd:uef} {cmd:agem} {cmd:agef} plus an unrelated
{cmd:agenda}, an automatic split would decide the repeated values are {cmd:m},
{cmd:f}, and {cmd:nda} and read a stub {cmd:age} out of {cmd:agenda}, the greedy
match that the {help reshape} manual warns about.  For this reason
{cmd:reshapehelper} does not auto-detect bare letter-suffix stubs.  You name the
stub with {cmd:stubs()} and it works out the rest, including the {cmd:string}
option, from the dry run.  It also never suggests a triple-nested single
command.  Doubly-wide names get the two-step chain, and deeper nesting gets the
chain plus a rerun of {cmd:reshapehelper} on the intermediate result.{p_end}

{pstd}When it looks for the row identifier, {cmd:reshapehelper} requires that a
candidate repeat, because each unit should appear in more than one row (once per
year, wave, or condition).  The distinct groups must number at most half the rows
examined.  A candidate that splits the sample into nearly as many groups as there
are rows is set aside as an accident of the data.  On {cmd:sysuse auto} the rule
sets aside {cmd:make}.  That variable does pair with {cmd:mpg} to identify the rows
uniquely, but it names a different car in every row, so the run ends in the
checklist with {cmd:r(sparse)} reporting {cmd:make}, and you do not get a
technically valid but meaningless widening on {cmd:i(make) j(mpg)}.{p_end}

{pstd}Because of this rule, a {it:sparse} panel, in which the units have fewer than
two rows each on average, is sent to the checklist and gets no suggestion.  A
two-wave panel in which some units miss a wave is one example.  When that happens
the checklist names the variable and offers to force the identifier
({cmd:reshapehelper, i(}{it:thatvar}{cmd:) ...}).  If most rows really should
share an id, the true identifier may be missing or mistyped (for example a name
with trailing spaces), so clean it first.{p_end}

{pstd}A second limit applies to j when the data are being widened.  A variable
enters the j candidate list only if it takes at least 2 distinct values and at
most 60 or half the sampled rows (rounded up), whichever is smaller.  A variable
with more than 60 levels is therefore read as an identifier or a measurement, and
is not proposed as j even in a very tall dataset.  The fallback pass, which runs
when no candidate has a time-like name ({cmd:year}, {cmd:wave},
{cmd:visit}, and so on), is stricter and stops at 30 distinct values.
Naming the variable in {cmd:j()} bypasses both limits, so use it when you want to
widen on an index with many levels.  Each level becomes its own set of
columns.{p_end}

{pstd}You can run {cmd:reshapehelper} again on its own output.  A wide-long panel
widens one dimension per pass, and a note is printed when another dimension
remains.{p_end}

{pstd}All probes and the dry run use the first {cmd:sample()} rows.  If long data
with more rows than that are not sorted by the identifier, few units repeat in
those rows and the run can end in the checklist, so sort the data by the
identifier or raise {cmd:sample()}.  A duplicate or a rename that only
appears deep in a tall dataset can also escape the diagnosis.  The final test is to
run the suggestion yourself.  After a failure, {cmd:reshape error} lists the
offending observations.{p_end}


{marker author}{...}
{title:Author}

{pstd}Eric A. Booth{break}
Sr Researcher, Texas 2036{break}
eric.a.booth@gmail.com{p_end}

{pstd}MIT License.  Report issues at the {browse "https://github.com/ericabooth/reshapehelper-stata-public":GitHub repository}.{p_end}


{title:Also see}

{psee}Manual: {manlink D reshape}{p_end}
{psee}Help: {help reshape}, {help xpose}, {help stack}, {help sxpose} (SSC){p_end}
