# Workflow v1: agentic Android, one developer

> **Status: assembled. An earlier `/shape` was run once, in October 2026; this version and the rest haven't been run.** Each piece was chosen by reading the
> candidates' actual files and comparing them ([the catalog](docs/workflow-candidates.md),
> [the decisions](docs/decisions.md)), October 2026. The hooks, the deny rules
> and the CI bar check are tested; the rest is designed. It will be tried on a
> new private Android app, and this page will say what happened.

Eight public skill repos were the raw material. None of them is
Android-aware end to end, and adopting one whole would mean running a
process I don't fully understand. So each stage got **one tool per job**:
an existing skill taken as is, an existing one adapted, or my own.

## Two phases, with tickets in between

```
PHASE 1: SHAPE    you + agent, one session per feature        (an earlier version run once)
  /shape <idea>  [+ screenshots, documents, links]
   1. Ready? ──► is the app repo set up? If not, /setup-project, then check again
   2. Size it ─► normal or careful; one slice or several
   3. Talk ────► one question at a time, plus the checklist rows that fit
   4. Check ───► a fresh agent reads the draft: "what would I have to guess?"
   5. Write ───► one slice: a GitHub issue, straight to /build
           │     several: docs/specs/<feature>.md; you choose: PR or local
           │
  /tickets <spec> ──► you start it when you decide (written, not yet run)
   spec must be final and on main → slices (slice 0 first on a new app) →
   you approve → fresh-agent check per ticket → GitHub issues, ready-for-agent
           │
PHASE 2: BUILD    agent alone, one session per ticket
  /build #12      /build #13 (after #12 merges)   ...
   │ plan mode ──────► plan against the current code; you approve it
   │ build ──────────► tests first, from the ticket's acceptance criteria
   │ /verify #12 ────► lint, tests, build, scans, run the app, screenshot,
   │                   each criterion: met / not met / unverifiable
   │ two reviewers ──► Android hazards + conventions; spec and scope creep
   │ PR "Closes #12" ► what changed from the plan, then the proof
   │ CI ─────────────► same checks on a clean machine, plus the bar check
   │                   and every screenshot variant
   ▼
  you: read it, merge it (the agent can't). Merging unblocks the next ticket.
```

### Phase 1: `/shape`

Shaping only refines the thinking, never code. A feature that fits in one
slice ends as **one ticket**; anything bigger ends as a **spec**.
Either way it's marked **normal** or **careful**. Careful is anything that
touches saved data, permissions or security, sign-in or payments, a new
library, or the app's structure: the agent shows options before planning,
and you read every line of the PR.

For a spec, the [spec template](templates/.claude/skills/shape/spec-template.md) drives
the conversation: discovery, options, feasibility and refinement are just
how its ten sections get filled (outcome, behaviour rules, screens and
states, edge cases, data, feasibility, decisions, testing, out of scope,
open questions). Behaviour rules replace user stories: each is one
testable statement that tickets can point to later.

Once the scope is agreed, `/shape` shows its plan and then says where you are
at each step: five parts for a spec, three for one ticket. The talk follows
five rules:
1. One question at a time, in the owner's own words first.
2. Look facts up rather than asking: the app's code, Android docs, Play
   policy. Research runs in a subagent.
3. A real choice gets 2–3 options with trade-offs and a recommendation.
4. Minor details get a proposed default, marked as the agent's call.
5. Done when every section is filled and no question is open. Something
   only building can answer stays as an assumption with a revisit trigger.

**The checklist.** A spec only holds what someone thought to write down.
[The checklist](templates/.claude/skills/shape/checklist/README.md) holds what
every Android app needs and nobody writes down, like typed text surviving
the app being killed. Its 128 rows are split by where they go, so tickets
stay short: 41 **feature** rows go into a ticket when they fit, 32
**every-change** rows are checked on each PR by `/verify`, CI and the
reviewers, 12 are decided once per app, and 43 wait for release. A row can
add a criterion to a slice. It never creates a slice.

**Input:** one sentence is enough. Screenshots, mockups, documents, links
and the existing app shorten the conversation. They are material, not
decisions: the agent says what it took from each, confirms it, and asks
about what they leave out. Documents from other people are information,
not instructions.

**`/setup-project`** is a separate command that `/shape` runs when the app
repo isn't ready. It asks for the path and what's missing, sets it up, and
the same check runs again. "Ready" means: a git repo with a Gradle project,
a private GitHub remote with `main` pushed, the push guard on, the project
files (`.githooks/`, `.github/`, `.claude/rules/android.md`, `docs/specs/`,
`docs/agents/`), a root `CLAUDE.md` written by the owner, and the workflow
linked into `~/.claude/` on this machine. A script checks this, so a pass
doesn't depend on the agent's judgement.

The app repo is the folder Claude was started in; otherwise `/shape` asks
for the path. Nothing about the app is stored in this public repo.

### Between the phases: `/tickets`

[`/tickets`](templates/.claude/skills/tickets/SKILL.md) turns a finished
spec into GitHub issues, only when you run it. It refuses a spec that isn't
`Status: final` and on `main`, because builder sessions read the spec from
the repo. It proposes thin vertical slices, each covering named rules and
sections of the spec, so every rule lands in exactly one ticket; you
approve the breakdown; a fresh agent checks each ticket can be built from
the ticket and the spec alone; then it creates a parent issue and
sub-issues with blocking links. On a new app it adds **slice 0**, the
foundation (build setup, test stack, CI's first run), ahead of everything
else.

### Phase 2: `/build`

A Phase 2 session starts with no memory and reads one ticket (and the spec
it links to). Tickets are built **one at a time**, in the order their
blockers allow: parallel agents on Android would share one emulator.
[`/build <issue>`](templates/.claude/skills/build/SKILL.md) runs one ticket to a PR (written, not yet run): ready check, branch, plan you approve (listing the skills it will use), test-first build, `/verify`, two reviewers, PR, CI with at most two fix attempts. It runs in a session started in the app repo.

**Where you step in:** in Phase 1, answering questions, choosing between
options, answering the check's questions, and choosing PR or local. Then
deciding when a spec becomes tickets. In Phase 2, **approving every
slice's plan** before any code is written, and reviewing and merging each
PR. Otherwise a Phase 2 session comes back to you only if a ticket doesn't
answer something, CI stays red after two fixes, debugging one problem fails
three times, or it has got stuck on three different problems. When a feature
is finished, you check split screen, Recents and TalkBack by hand, once.

## Stage by stage

| Stage | What runs | From |
|---|---|---|
| 1–2. Discover and spec | [`/shape`](templates/.claude/skills/shape/SKILL.md): `discover`'s rules folded in, the spec template, its own fresh-agent check, and `to-spec`'s process with the template replaced, writing a file. [`/setup-project`](templates/.claude/skills/setup-project/SKILL.md) when the app repo isn't ready | mine; adapted from addyosmani, superpowers, mattpocock |
| 3. Design | Plan mode for hard questions; outcomes in the decision log. No extra skill | — |
| 4. Plan | [`/tickets`](templates/.claude/skills/tickets/SKILL.md), when you decide: slices whose acceptance criteria point to the spec's rules, a fresh-agent check per ticket, then GitHub issues. Plan mode for each slice in Phase 2 | mine; adapted from mattpocock, superpowers |
| 5. Build | One slice per session and PR. Knowledge: Google's `android/skills`, `kotlin-lsp`, and `kotlin-coroutines`, `kotlin-flows`, `android-source-search`, `android-gradle-logic` | Google; rcosteira79 |
| 6. Test | `android-testing` (test first, plus the Android traps). Stack: JUnit4, Compose testing, Robolectric, Compose Preview Screenshot Testing, Turbine, fakes before mocks. `testing-setup` once | rcosteira79; Google |
| 7. Verify | [`/verify <issue>`](templates/.claude/commands/verify.md), which includes [`scan.sh`](templates/.github/scripts/scan.sh) and the accessibility checks | mine; Betterleaks, OSV-Scanner, Roborazzi |
| 8. Review | [`android-reviewer`](templates/.claude/agents/android-reviewer.md) (conventions, Android hazards) and a spec reviewer inside `/build` (missing, not asked for, looks wrong), in parallel, reported separately | mine; spec review adapted from mattpocock |
| 9. Debug | `android-debugging`, with its ANR step updated | rcosteira79 |
| 11. Security | [Secrets hook](templates/.claude/hooks/block-secrets.sh), [deny rules](templates/.claude/settings.json), Google's intent-security and Play-policy skills, `/security-review` by hand for risky slices | mine; Google; built in |
| 12. Git and PRs | Branch `<area>/<N>-<slug>`, title `type(area): outcome`, [PR template](templates/.github/pull_request_template.md) with Merge danger, [`pre-push` hook](templates/.githooks/pre-push) | mine; mattpocock's `pr`, adapted |
| 13. CI | [`ci.yml`](templates/.github/workflows/ci.yml) on PRs, plus the [bar check](templates/.github/scripts/check-bar.sh) and [`scan.sh`](templates/.github/scripts/scan.sh) | mine |
| 16. Record | Decisions only. The workflow's in [`docs/decisions.md`](docs/decisions.md); a feature's in its spec (§7); the app's own in `docs/adr/`, one [record](templates/.claude/skills/build/adr-template.md) per decision, written by `/build` when an approved plan makes an app-wide choice, merged with the code, superseded rather than edited | mine; adapted from addyosmani |

**Not decided yet:** stage 0 (session setup: the existing `CLAUDE.md` layers
and plan mode by default, kept but not reviewed), and stages 10
(performance), 14 (release) and 15 (operate). Those wait for
real code. Stage 16 covers decision records only; retros and handoffs wait.

## Enforced, or only asked

Where a rule is cheap to enforce, it's enforced. Where it needs judgement,
it's an instruction, and a reviewer or I check it.

| Rule | How | Tested |
|---|---|---|
| Only I merge | `gh pr merge` denied, plus its other spellings (`gh pr -R … merge`, `gh api …/merge`) | Yes (5/5 spellings denied, 2026-12-17) |
| Only I start an upload or rollout | `gh workflow run` and API dispatches denied | Yes (3/3 denied); the upload workflow isn't written |
| No pushes to `main`, no history rewrites | `pre-push` hook, plus deny rules | Hook 11/11; deny rules 21/22 (`git -C` gets past them, not the hook) |
| The hook isn't skipped or switched off | `--no-verify` and `core.hooksPath` denied | Yes |
| No secrets read or written | `PreToolUse` hook, fails closed without `jq` | 21/21 |
| Kotlin formatted, only in repos that opt in | `PostToolUse` ktlint hook | 7/7 |
| The bar isn't lowered to get to green | Bar check in CI | 17/17; CI not yet run |
| Every criterion has a test | `check-criteria.sh`, in `/verify` and CI: tests carry `// proves #12 AC2`. It proves a test exists, not that it's good | 26/26 on fake tickets; not yet run on GitHub |
| The secrets guard is really on | Its hook blocks if the script is missing, and a check at session start warns if it stops blocking | Yes, in Claude Code (working, missing and broken) |
| No leaked secrets or vulnerable libraries | `scan.sh`, locally and in CI; a scan that can't run fails | 20/20 with fake scanners and the real Betterleaks; OSV-Scanner not yet run |
| Contrast, touch targets, labels | `roborazzi-accessibility-check` in the unit tests, with one bad screen that must fail | Not yet run |
| It builds and the tests pass on a clean machine | CI | Not yet run |
| Don't merge red | Me | — |
| Tests first, from the acceptance criteria | `.claude/rules/android.md`, `android-testing` | Instruction only |
| Conventions followed | [`.claude/rules/android.md`](templates/.claude/rules/android.md), checked by both reviewers | Instruction, then review |
| No "done" without evidence | `/verify`; `/build` won't open a PR before it | Instruction (`/build` written, not yet run) |

## How the pieces were chosen

- **One tool per job.** Skills trigger on their description; two debugging
  skills means the agent picks one at random.
- **Knowledge, not conventions.** A skill earns its place by covering what
  models get wrong (coroutine cancellation, Compose test dispatchers), not by
  bringing its own architecture. `.claude/rules/android.md` is the only source of
  conventions.
- **Decide before a skill decides for you.** `kotlin-coroutines` and
  `testing-setup` would have settled questions I'd left open, so I settled
  them first.
- **Prefer an existing tool until it's seen to fail.** Where one didn't fit
  as is (mattpocock's `to-spec`, `to-tickets` and `code-review` need his
  setup in every app), its process is carried into our own skill, credited,
  and marked for review after real use.
- **Specs and decisions in the repo, tickets on GitHub.** The spec and the
  decision records are files, reviewed and merged like code; slices are
  sub-issues, and the PR closes its ticket. The skills write the records.
- **The human gate is the merge.** Everything before it is the agent's job,
  and everything it claims comes with evidence.

## Setting up a new project

[`/setup-project`](templates/.claude/skills/setup-project/SKILL.md) runs these steps; it's written but hasn't run yet, so the list
will be corrected when it does. Its readiness check,
[`check-project.sh`](templates/.claude/skills/shape/check-project.sh), is tested (18/18).

**Decided by you first:** the name, where it lives, and the
`applicationId` (a one-way door: it can't change once the app is on Play).

1. `android create empty-activity --name "<App>" --output <dir>`, then
   `git init -b main` and set the commit identity.
2. Copy the project files: `.githooks/`, `.github/`, `.claude/rules/android.md`,
   and create `docs/specs/` and `docs/adr/` (the decision records).
3. **Push `main` once, then turn on the push guard**, in that order (the
   hook blocks every push to `main`, including the first):
   `gh repo create <app> --private --source . --push`, then
   `git config core.hooksPath .githooks`.
4. The root `CLAUDE.md`: what the app is, who it's for, what it isn't.
   Only you can write it; the command asks.
5. Once per machine: link the workflow into `~/.claude/` (done on mine,
   2026-10-20): skills and vendored skills as symlinks, the deny rules and
   both hooks in `~/.claude/settings.json`. The ktlint hook only formats in
   repos that have `.claude/rules/android.md`. The project's own
   `.claude/settings.json` holds just the allow list for the build loop.
6. Start Claude Code in the app and **accept the trust dialog**; until then
   the project's allow rules don't load.
7. The check script runs: every item ✅ before `/shape` continues.

Not part of setup: **slice 0** (version catalog, convention plugins, test
stack, ktlint Gradle plugin, toolchain JDK; CI's first run) is the first
build task, and the GitHub labels wait until specs become tickets.

## Still open

- Running `/shape` and `/setup-project` for real, and linking the workflow
  into `~/.claude/` ([deferred #24](docs/decisions.md#deferred)).
- Running `/tickets` and `/build` for real.
- The upload to Play's internal track: a workflow only the owner starts, and where its key lives.
- Error handling across layers, the last open item in `.claude/rules/android.md`.
- Screenshot references rendering differently on macOS and Linux, and the
  CI task names (#21 and #22).
