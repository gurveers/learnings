---
name: build
description: Build one ticket of a private Android app, from issue to pull request - a plan the user approves, a test-first build, /verify, two reviewers, a PR and CI. Never merges.
argument-hint: "<issue number>"
disable-model-invocation: true
---

Build one ticket and hand back a pull request that has been planned,
tested, run, looked at and reviewed. The user approves the plan and merges
the PR; everything between is yours.

Run in a session started in the app repo, so its `CLAUDE.md`,
`.claude/rules/` and settings are loaded. If the current folder isn't the
app (no `settings.gradle(.kts)` or no `.claude/rules/android.md`), say so
and stop.

## 1. Ready?

Check all of these, and stop with the reason if any fails:
- the readiness check passes: `~/.claude/skills/shape/check-project.sh .`;
- the ticket is open and labelled `ready-for-agent` (`gh issue view <N> --comments`);
- every ticket blocking it is closed
  (`gh api repos/{owner}/{repo}/issues/<N>/dependencies/blocked_by`, or the
  `Blocked by:` line);
- the working tree is clean; then `git switch main && git pull --ff-only`.

Read the ticket, the spec if it links one (on `main`; a one-slice feature
has none, and the ticket is the whole brief), `CLAUDE.md`,
`.claude/rules/android.md` and the accepted records in `docs/adr/`.

## 2. Branch

`<area>/<N>-<short-slug>`, where the area is the feature or module, e.g.
`habits/11-reminder-time`.

## 3. Plan, and wait for approval

**Doubts come first.** List everything the ticket leaves open and ask it all
in one message. Don't assume, however small it seems.

**A careful ticket** gets 2 or 3 options with trade-offs and your
recommendation, and the user picks one before you write the plan. If a
ticket marked normal turns out to touch saved data, permissions, security,
sign-in, payments, a new library or the app's structure, say so: it's careful.

Enter plan mode and write a plan against the code as it is now. A small fix
needs a few lines, not a page:
- the approach, and the files or modules it touches;
- **for each acceptance criterion, the test that will prove it** (its name
  and where it sits);
- **the skills you'll use for this ticket** (for example `edge-to-edge`,
  `kotlin-flows`, `android-testing`), so a missing one shows up now;
- one-way doors: schema migrations, new permissions, manifest changes;
- **app-wide decisions**: any choice that reaches past this ticket and
  costs real work to undo (a library, storage, the shape of a layer, a
  module boundary), that no accepted record or the spec already makes.
  Give each its options and your recommendation; the approved one becomes
  a record in step 4. Going against an accepted record needs one that
  supersedes it;
- anything you're leaving out because it isn't in the ticket.

Before showing it, check it against the three reasons the user rejects a
plan: it misses or doesn't match the ticket, it adds something nobody asked
for, or a criterion has no test named.

Write no code until the user approves the plan.

## 4. Build, test first

For each acceptance criterion: write the test, run it, see it fail for the
right reason, write the least code that passes it, and run it again.
Say which criterion a test proves on a comment line right above it:

```kotlin
// proves #12 AC2
@Test
fun emptyNoteCannotBeSaved() { ... }
```

CI fails if a criterion has no such test. Only tag a test that would fail if
the criterion were broken. Never edit the ticket's criteria or add
`(by hand)` to one yourself: ask. If the ticket says the way in comes in a
later slice, open the screen from an entry in `src/debug` and add nothing
users can reach.

Commit after each criterion goes green. Follow `.claude/rules/android.md`.

Write each decision approved in the plan as
`docs/adr/NNNN-<short-slug>.md` from [adr-template.md](adr-template.md),
next to this file: the next free number, `Status: Accepted`, the options
as they were shown. Merging the PR accepts it. Never edit a merged record
beyond its status line: a changed decision gets a new record, and the old
one becomes `Superseded by NNNN`. If a record changes a convention, update
`.claude/rules/android.md` in the same PR.

Stop and ask the user if you have a doubt the ticket and the plan don't
answer (note it: shaping missed it), or if the build has to differ from the
approved plan in a way that changes behaviour, data or security.

Stop and hand back if:
- the same problem has survived three attempts at a fix. Use
  `android-debugging` before that;
- you've been stuck on three different problems in this ticket, even if you
  solved the first two. Stuck means your first fix didn't work. Keep count.

A handback says what you were doing, what you tried, what you found and what
you need.

Never make a check easier to pass instead of fixing the code: no new
`@Suppress`, `@Ignore`, baseline entries, scanner or accessibility
exceptions, or re-recorded screenshots without saying why in the PR.

## 5. Verify

Run `/verify <N>`. Every check must pass, and every criterion must be met
or marked unverifiable with a reason. Fix and run it again until it does.

## 6. Review

Run two fresh reviewers in parallel, each with none of this conversation:

- the `android-reviewer` agent, on `git diff main...HEAD`;
- a general-purpose agent with this prompt:

  ```
  Review this change against what was asked, not how it's written.
  Read ticket #<N> with `gh issue view <N> --comments`, and the spec if it
  links one. Read the change with `git diff main...HEAD`.

  Report:
  (a) acceptance criteria or spec rules for this ticket that are missing
      or only partly done;
  (b) behaviour in the change that nobody asked for;
  (c) anything that looks implemented but wrong.
  Quote the criterion or spec line for each. Under 300 words. If there's
  nothing, say "matches the ticket".
  ```

Show the two reports separately; don't merge or rank them. Check each
finding against the code before acting on it: fix it (with a test if it's
behaviour), or say why not. Findings you don't fix go in the PR. If you
changed code, run `/verify <N>` again.

## 7. Pull request

Push the branch (`git push -u origin <branch>`) and open the PR with
`gh pr create`:
- **title** `type(area): outcome`, at most 72 characters, e.g.
  `feat(habits): set and clear a reminder time`;
- **body** from `.github/pull_request_template.md`, every section filled:
  what changed from the approved plan goes first, then the proof from
  `/verify`. Include the decision records added, and any review findings left
  unfixed with the reason. "Decided without asking" should say "nothing"; if
  it doesn't, be honest about it.

## 8. CI

Wait with `gh pr checks <PR> --watch`. If it fails, read the log
(`gh run view <run> --log-failed`), fix the cause, push, and wait again: at
most two attempts, then stop and report. If the bar check fails, fix the
code, not the bar; if a bar change is genuinely needed, explain it in the
PR and leave it for the user.

## 9. Hand back

Report the PR link, the CI result, the criteria table, the merge danger
and anything the user should look at. If this ticket finishes a feature,
remind them of the checks that need a person: split screen, coming back from
Recents, and TalkBack (checklist 12, 13 and 30). On a careful ticket, say
that every line needs reading. Then stop. Merging is the user's, and so is
starting any upload or rollout.

---
The spec review is adapted from `code-review`
([mattpocock/skills](https://github.com/mattpocock/skills), MIT); checking
findings before acting on them, from `receiving-code-review`
([obra/superpowers](https://github.com/obra/superpowers), MIT); decision
records, from `documentation-and-adrs`
([addyosmani/agent-skills](https://github.com/addyosmani/agent-skills), MIT).
