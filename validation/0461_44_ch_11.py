# ----------------------------------------------------------------------------
# Validation script 0461: 44_ch_11
# Book: LaTeXBookCode/src/chapters/44_ch12.tex (Chapter 12)
# The iframe snippet that embeds the dashboard in an existing web page.
#   1. The four printed lines parse as one complete iframe with the attributes
#      the text explains: title, loading="lazy", width 100%, height 720, and a
#      src that ends in state_explorer.html.
#   2. The dashboard it points at, built by code/ch12_dashboardbuilder.do with
#      dashboardbuilder installed from the authors' GitHub as the book says,
#      is one self-contained file (no external scripts or style sheets) with
#      no code that stops it from showing inside a frame.
# Run with _runall.do or run_all.sh, which start this file in a new empty
# folder and set BOOKROOT and STATA. The script passes only if it prints VALIDATION PASSED.
# ----------------------------------------------------------------------------
import os
import re
import shutil
import sys
from html.parser import HTMLParser

sys.path.insert(0, os.path.join(os.environ.get("BOOKROOT", ""), "validation"))
from bookblocks import BOOKROOT, block, check, errors, stata  # noqa: E402


class Tags(HTMLParser):
    def __init__(self):
        super().__init__()
        self.start, self.end = [], []

    def handle_starttag(self, tag, attrs):
        self.start.append((tag, dict(attrs)))

    def handle_endtag(self, tag):
        self.end.append(tag)


t = block("44_ch_11").rstrip("\n")
print(t)

# 1. The snippet as printed
p = Tags()
p.feed(t)
p.close()
a = p.start[0][1] if p.start else {}
check(len(t.split("\n")) == 4, "the snippet is four lines")
check([s[0] for s in p.start] == ["iframe"] and p.end == ["iframe"], "one iframe, opened and closed")
check(a.get("title") == "State explorer dashboard", "title names the frame for screen readers")
check(a.get("loading") == "lazy", 'loading="lazy"')
check(a.get("width") == "100%" and a.get("height") == "720", "width 100%, height 720")
check(a.get("src", "").endswith("/state_explorer.html"), "src names state_explorer.html")

# 2. The dashboard the src names, built as the chapter builds it
shutil.copy(BOOKROOT / "code" / "ch12_dashboardbuilder.do", "ch12_dashboardbuilder.do")
py = os.environ.get("VALIDATION_PYTHON", "")
code = ('sysdir set PLUS "`c(pwd)\'/ado/plus/"\n'
        + (f'if c(stata_version) < 17 capture python set exec "{py}"\n' if py else "")
        + 'local gh "https://raw.githubusercontent.com/ericabooth"\n'
          'net install dashboardbuilder, ///\n'
          '    from("`gh\'/dashboardbuilder-stata-public/main/") replace force\n'
          'do "ch12_dashboardbuilder.do"\n')
rc, log = stata(code, "build")
check(not errors(log) and "ch12_dashboardbuilder.do complete" in log,
      "ch12_dashboardbuilder.do runs without error")
f = "dashboards/state_explorer.html"
check(os.path.exists(f), f"it writes {f}")
html = open(f, encoding="utf-8", errors="replace").read()
ext = re.findall(r'<script[^>]+src="https?:|<link[^>]+href="https?:[^"]+\.css', html)
check(not ext, f"one self-contained file ({len(html):,} bytes, no external scripts or style sheets)")
bust = re.findall(r"top\.location|frame-ancestors|X-Frame-Options|top\s*!==?\s*self", html)
check(not bust, "no code that stops the page from showing inside a frame")

# The snippet pointed at the built file makes a host page that parses
host = t.replace("https://your.org/dash/state_explorer.html", os.path.abspath(f))
p2 = Tags()
p2.feed("<!DOCTYPE html><html><body>\n" + host + "\n</body></html>\n")
check([s[0] for s in p2.start] == ["html", "body", "iframe"], "a host page with the snippet parses")

print("VALIDATION PASSED: 44_ch_11")
