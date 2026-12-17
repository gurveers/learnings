---
description: Build, test, lint and visually verify changed code before a commit or PR
argument-hint: "[issue number] [path]  (default: infer from the diff)"
---

Verify the current working state. Report only what you actually ran — never
claim a check passed without executing it.

## 1. Determine scope

If `$ARGUMENTS` includes an issue number, read it with
`gh issue view <number> --comments` and list its acceptance criteria. If
`$ARGUMENTS` names a path, verify that. Otherwise infer from `git status --short`
and `git diff --name-only HEAD`. If nothing changed, say so and stop.

Skip any section whose tooling isn't present yet (for example, no `gradlew`). Say it was skipped and why — don't silently pass.

## 2. Android checks

Run from the Gradle root, stopping at the first failure:

1. `./gradlew ktlintCheck` if configured, otherwise `ktlint --relative "**/*.kt"`
2. `./gradlew lintDebug`
3. `./gradlew testDebugUnitTest`
4. `./gradlew assembleDebug`
5. `.github/scripts/scan.sh`: leaked secrets, and known vulnerabilities in
   the libraries that ship. It scans commits, so commit first. Exit 2 means a
   scan couldn't run: report it as skipped, never as passed. CI runs it too.

The unit tests include the accessibility checks (contrast, touch targets,
missing labels).

## 3. Visual verification — only if UI code changed

If the diff touches `@Composable` functions, screens, themes or layouts:

1. Confirm a device is available: `android emulator list` / `adb devices`
2. `android run` to build, install and launch
3. `android screen` to capture a screenshot
4. **Read the screenshot** and describe what's actually rendered
5. If text or layout changed, repeat at 200% font size
   (`adb shell settings put system font_scale 2.0`, then back to `1.0`) and
   look for text that's cut off or pushed off screen
6. `android layout` and check the hierarchy matches the acceptance criteria
   (or, with no issue, the intent of the change)

State plainly whether the UI looks correct, wrong, or unverifiable. A build
that compiles is not evidence the UI is right — that's the whole point of
this step.

## 4. Acceptance criteria — only if an issue was given

For each criterion, one row:

| Criterion | Evidence | Result |
|---|---|---|
| <as written in the issue> | <test name, or "screenshot"> | met / not met / unverifiable |

First run `.github/scripts/check-criteria.sh --issue <number>`. It lists the
criteria with a tagged test, the ones with none, and the ones marked
`(by hand)`. Exit 1 is a failure; exit 2 means it couldn't check, so report
that as skipped. It only proves a test exists, so for each tagged test, read
it and say whether it would fail if the criterion were broken.

Evidence is something you ran in this session. Tests passing is not evidence
for a criterion unless a test checks that criterion. **Unverifiable** needs a
reason (for example, needs a real network error, or no emulator available).
It doesn't block; it goes in the PR's **Not verified** line.

## 5. Every-change rows

Read `~/.claude/skills/shape/checklist/every-change.md`. For each row that
applies to this diff, name what covers it: a check above, CI, or a reviewer.
List only the rows that failed or that nothing covered. Rows 12, 13 and 30
need a person, once, when the feature is finished: don't claim them.

## 6. Report

Lead with failures. For each check state: ran / passed / failed / skipped, and
for skipped, why. Finish with a one-line verdict on whether this is safe to
commit. If anything failed, do not offer to commit — offer to fix.
