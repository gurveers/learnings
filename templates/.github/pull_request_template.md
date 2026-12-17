<!--
Title: `type(area): outcome`, at most 72 characters. It becomes the squash commit on main.
  type: feat · fix · perf · refactor · test · build · ci · docs · chore
  area: the feature or module, e.g. settings, core-data
  e.g. `fix(settings): dark-mode toggle survives rotation`
Body sections are adapted from `pr` (mattpocock/skills, MIT), which credits
`show-me` (humanlayer/skills).
-->

Closes #

## Changed from the plan
<!-- Anything that differs from the approved plan, and why. "Nothing" if so. -->

## Summary
<!-- The smallest picture that makes the point: a call tree, component tree,
     or file tree, as a `diff` when it shows what changed. Prose kept short. -->

## Verified
<!-- From `/verify <issue>`: each acceptance criterion, its evidence (a test
     name or a screenshot), and the result. Only what was run for this PR. -->

| Criterion | Evidence | Result |
|---|---|---|

**By hand:** <!-- criteria only you can check, from check-criteria.sh, or "none" -->
**Screens:** <!-- a screenshot of each changed screen, with its empty, loading and error states -->
**Every-change rows:** <!-- any that failed or that nothing covered -->

## Data and security
**Data model:** <!-- before and after, or "unchanged" -->
**Security:** <!-- new permissions, anything newly stored, logged or sent, or "unchanged" -->

## Not done
**Left for another ticket:** <!-- with its number -->
**Stuck:** <!-- if anything is here, the PR isn't ready -->

## Not verified
<!-- Unverifiable criteria and skipped checks, each with the reason. "None" if none. -->

## Decided without asking
<!-- Should be "Nothing". List every choice the ticket and plan didn't cover. -->

## Merge danger
**Door:** two-way <!-- or one-way: can't be undone by reverting -->
**Blast radius:** <!-- one word: what breaks if this is wrong -->

<!-- One-way doors on Android: Room migrations and DataStore schema changes,
     applicationId or signing, new manifest permissions or exported
     components, anything already released to Play. -->
