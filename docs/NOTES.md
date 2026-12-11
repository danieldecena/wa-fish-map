# Pipeline Retro: river rules re-read for Jan 1, 2026-12-11

Run: a scheduled task re-read WDFW's rules for the nine report waters, PR 155 (draft, labelled hold). Two worker restarts mid-run. The same data landed through PR 158 ("reviewed") and went live as version 62, while PR 155 still sat as a draft; its rules, `river-rules.js` and research note were byte-identical to 158's, so 155 was cut down to this retro and a README line.

## What slowed this run down

- WDFW's emergency-rules page returned 403 to a plain fetch; it had to be read through Firecrawl. Earlier passes fetched it directly, so the note now records which way worked.
- Two tests and one page check pinned dates at which a sheet goes empty (Jan 1, Feb 1). Any data pass that extends rows breaks them. They were found by running the suites, not by reading them first.
- Two worker restarts. The edits survived on disk both times, but the turn had to be rebuilt from `git status`, and a cross-session message reporting progress was lost to an unanswered approval.

## What required a guess instead of a clear decision

- How far forward to carry rules. The task said "from Jan 1"; the pass chose rules in force on some day from Jan 1 to Mar 31, capped at the pamphlet's June 30 end, and left Apr 1 rules for the next pass. Recorded in the research note; Daniel has not ruled on it.
- What `through` means for standing rows (closed waters, endorsement): a re-read date or the rule's end. They had used Dec 31 as a re-read date; this pass made them run to the pamphlet's end.
- Twice, "merged" and "merged now" arrived while GitHub still showed PR 155 open and a draft. Publishing waited on GitHub's state, not the message.
- "Put in hold channel" named nothing in the repo; it was asked and became a session tag plus a PR label.

## What should change next time

- Decide and write down the carry-forward window for river rules (whole pamphlet, or one quarter) in the salmon-rivers README so the next pass doesn't choose again.
- Make the emptying-date tests derive their date from the data (the day after the latest `through`) instead of hard-coding one.
- Before publishing on a "merged" message, check `merged` on the PR and `origin/main` first; say what was seen if they disagree. This run did; keep it.
- A scheduled data pass should end with the PR as a draft and say plainly that publishing waits on the merge, so the merge step is not skipped.
- Two PRs carried one pass (155 and 158) and nobody noticed until 155 went into conflict. When a session or a person re-lands work in a new PR, close or retarget the old one in the same step, and a session that is watching a PR should check `origin/main` for its own files before saying "not merged".

## Bug patterns worth remembering

- A test that asserts "the sheet is empty on date X" is a data assertion in disguise. It goes red whenever the data is extended, not when the code breaks.
- The builder refuses a row whose `through` is before the water's `checked` date, so rows that ended between passes must be deleted, not just left to expire.

# Pipeline Retro: salmon rivers page, 2026-10-18

Run: plan (`docs/superpowers/plans/2026-10-18-salmon-rivers-artifact.md`), design critique, six implementation tasks with per-task review, a final whole-branch review, one fix wave, publish, PR 53.

## What slowed this run down

- The browser preview tool could not find `.claude/launch.json` from the session folder, so every implementer had to be told to start `serve.js` with Bash and drive the browser pane by URL. The plan said otherwise and was wrong.
- The plan went in before the live page had been looked at. The design critique came after it and found that pin labels never displayed, which made Task 4 as first written do nothing. The plan had to be rewritten.
- The plan's numbers were estimates (one contrast figure was 6.5:1 and measured 5.97:1; the brief's teal measured 4.3:1 on the map). Each cost a review finding or a fix round.
- Review packages built from raw git ranges included two 400+ KB generated files; the controller had to build trimmed diffs by hand twice.

## What required a guess instead of a clear decision

- "do for species we have on wa-fish-map" was ambiguous (a species-aware page from app data, or species chips on the catch-report page). The question offered no marked recommendation, and the answer was "recommended". The controller chose to finish the salmon plan first and plan species separately. The species request is still open.
- Which Guide's Forecast report dates the Columbia Chinook sentence. Left as "Date not given".
- Whether "finalize" meant the project-finalize pipeline step or just wrapping up. It was read as wrapping up this work: a page README, this retro, and the final commit.

## What should change next time

- Look at the live page (screenshots at phone and desktop width, light and dark) and run the contrast and colour-blind numbers before writing a plan, not after.
- Put measured values in plans, and name the verification tool that actually works in this environment.
- Enumerate every surface that a constraint binds. "On every river sheet" missed the new list sheet; the final review caught it.
- DOM behaviour has no automated test, and that is how the hidden-label bug shipped. If label placement changes again, pull it into a pure `placeLabels()` function in its own module and test it in Node.
- Have a standard way to build a review package that skips generated files.
- When a question to the user offers options, mark which one is recommended.

## Bug patterns worth remembering

- A collision box for a child (label) that starts inside its parent's own box hides the child everywhere. Check strict versus loose overlap at the shared edge.
- Measuring an SVG text node with `getBBox` needs it displayed; setting `display = ''` temporarily is safe only if every caller re-renders straight after.
- A colour that passes on white can fail on the map ground (`#f2f2f7`): check text colour against the surface it actually sits on.
- Tokens used for text and for fills should be separate (`--on-text` versus `--on`), because dark mode needs a lighter text value than fill value.
- Hiding information while a sheet is open (the legend, the banner) can remove the only disclaimer on screen.
- A statement added between a one-line `if (...) x;` and the `else` on the next line steals the `else` (2026-10-29, marine focus: Typical pins fell into the Spawning label branch and `render` threw). Wrap the `if` in braces before inserting, and look at a Typical season pin with another pin in view, not only the focused ones.

## Subagent memory

None of the subagents in this run had `memory: project` or `memory: user` configured, so nothing needed saving.
