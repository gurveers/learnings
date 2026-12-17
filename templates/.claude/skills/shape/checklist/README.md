# The checklist

What "done" means for an Android app, in four files so an agent loads only
the rows its stage needs. The owner owns the list: an agent can suggest a
row, but doesn't remove one or skip one quietly.

| File | Where its rows go | Read by |
|---|---|---|
| [feature.md](feature.md) | Into the ticket, when they fit | `/shape`, `/tickets` |
| [every-change.md](every-change.md) | Nowhere: the same on every PR | `/verify`, CI, the reviewers |
| [app-once.md](app-once.md) | Into the app's `CLAUDE.md` or a decision record | `/shape`, before slice 0 |
| [release.md](release.md) | Nowhere: checked when shipping | The owner |

**Levels.** *Store rule*: Google Play can reject, limit or hide the app, so
it can't be skipped when it applies. *Must*: not a store rule, but we don't
ship without it. *Should*: fine to skip with a reason.

Numbers are permanent, so a ticket can point at one. Gaps are iOS-only rows
left out of this Android version. Anything that slips through a release
becomes a new row.

**Status:** assembled from the sources in each row, December 2026. Not yet
used on a real ticket. Rows marked *judgement* have no outside source.
