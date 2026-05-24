---
description: Orient yourself in any codebase before recommending next steps. Reads all planning artifacts (not just the indexed ones), surfaces outstanding work, and forces explicit reasoning about what was excluded from recommendations.
---

# /orient — Read the room before recommending anything

Orient yourself in this codebase. **Don't trust the documented index** — there are almost always planning artifacts the README doesn't surface, and missing them produces shallow recommendations.

## Steps

### 1. Enumerate, don't assume
List every markdown file in the repo, including hidden directories (`.claude/`, `.github/`, `docs/`, `architecture/`, `planning/`, anything that smells like planning). Do not stop at the curated index in README/STATUS/CLAUDE.md.

### 2. Read every plan-class doc, not just the headline ones
Anything matching these patterns is a candidate — open it, don't just note its existence:

- `*PLAN*`, `*ROADMAP*`, `*BACKLOG*`
- `*TODO*`, `*FOLLOWUPS*`, `*FOLLOW_UPS*`
- `*CLEANUP*`, `*REFACTOR*`, `*TECHDEBT*`
- `*AUDIT*`, `*REVIEW*`, `*CHECK*`
- `*STATUS*`, `*PROGRESS*`, `*CHANGELOG*`
- `*NOTES*`, `*IDEAS*`, `*DECISIONS*`

"Noted that it exists" is **not** the same as "read it." If you reference a doc in your summary, you must have actually opened it.

### 3. Hunt for outstanding-work markers
Grep the repo (including code comments, not just docs) for:

- `TODO`, `FIXME`, `XXX`, `HACK`
- `outstanding`, `not yet started`, `pending`, `deferred`
- `Phase N — outstanding`, `Phase N — TODO`
- `blocked on`, `blocker`, `waiting on`
- `workaround`, `temporary`

Each match is a candidate next step or a known-debt marker worth surfacing.

### 4. Reconcile what you find against the index
If a planning doc lists work the headline status/README doesn't mention, **that gap is itself a finding** — surface it. Stale status docs are common and worth flagging.

### 5. State your coverage before opining
Open your summary with a one-line "I read: A, B, C, D" so the user can verify your reading set is complete enough to trust your recommendation. If you skipped anything intentionally, name it and say why.

### 6. When narrowing recommendations, be explicit about exclusions
If you considered N candidate next steps and recommend M < N, **name the dropped ones in one line each with the reason**. Silent exclusions are how good options get overlooked. Force the user to see what you chose not to surface.

Format:
```
Recommended: X, Y, Z
Considered but dropped:
  - Q (reason)
  - R (reason)
```

### 7. Don't manufacture urgency
If the codebase is in good shape with no obvious next step, say so. Don't invent work to look busy.

---

## The one rule that catches the most misses

**Step 6.** Silent exclusions are the failure mode. If you find yourself recommending 3 things, ask: "what did I consider and drop?" Naming the dropped options forces you to actually weigh them rather than skip them.
