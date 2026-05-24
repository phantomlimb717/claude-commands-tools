---
name: scan
description: Full codebase audit. Finds TODOs, magic numbers, dead code, inconsistencies, and anything that looks off. Writes a timestamped audit report and a CLEANUP.md instruction set to .claude/audits/.
disable-model-invocation: true
---

Full read-only audit of the codebase. Do not edit any source files. The only files you may write are the two output files described at the end.

This is meant to be run in a fresh session with no prior context. Take your time. Be thorough.

## Step 1 — Orient yourself

Read CLAUDE.md to understand what this project is, its constraints, active workarounds, and anything explicitly out of scope. Then read any other markdown documentation in the repo — common locations are top-level (`README.md`, `ARCHITECTURE.md`, `CONTRIBUTING.md`) and a `docs/` directory if present. These typically document existing helpers, conventions, and patterns your cleanup plan must respect. This is your project context — not your primary rule source, just orientation.

## Step 2 — Walk the codebase

Recursively read the source files. Skip build artifacts, dependencies, caches, and generated files (.build, Pods, derived data, .git, etc.). Focus on hand-written source.

Work systematically — don't sample randomly. If it's large, prioritize files that look complex, central, or recently modified.

When you flag a finding, briefly verify it against current code before writing it up:
- Dead-code candidates: grep for callers. If none, mark it for deletion, not repair.
- Filename references: grep for the literal value or signature to confirm the file.
- Occurrence counts: count exactly. Do not write "one occurrence" if you sampled.

## Step 3 — Audit for each of the following

### Unfinished work
- TODO, FIXME, HACK, XXX, TEMP, or similar comments
- Placeholder values, stub implementations, hardcoded "for now" strings
- Functions or methods that are empty or throw not-implemented errors

### Magic numbers and hardcoded values
- Numeric literals that aren't obviously self-explanatory
- Hardcoded strings that should be constants or configuration
- Duplicated literal values across multiple files that should be a shared constant
- Extraction heuristic: extract a literal only if (a) it appears in two or more files, (b) the value is non-obvious in context, or (c) it's load-bearing configuration. Leave self-explanatory single-use literals alone — `> 1` in context is often clearer than `> AppConstants.SomeNamespace.someName`.

### Dead weight
- Commented-out code blocks (not explanatory comments — disabled code)
- Unused imports, variables, unreferenced functions or types
- Debug logging or print statements left in accidentally

### Inconsistency
- Similar problems solved differently without obvious reason
- Naming that doesn't follow the pattern established elsewhere
- Mixed conventions across the codebase

### Fragility and smell
- Functions doing too many things
- Deep nesting, long parameter lists
- Timing assumptions, ordering assumptions, hardcoded counts
- Error paths silently swallowed (empty catch blocks, ignored return values, force unwraps without comment)

### Coupling
- Code reaching across wrong boundaries
- Anything tightly tangled that would make changing one piece break another
- Before prescribing a new helper or pattern in a fix, search the codebase for an existing helper that already solves the same problem. Reuse beats reinvention.

### Oddities
- Anything surprising, out of place, or overly complex for what it's doing

## Step 4 — Write the audit report

Get the current date and time. Create `.claude/audits/` if it doesn't exist.

Write findings to `.claude/audits/audit-YYYY-MM-DD-HHMMSS.md`:

```markdown
# Codebase Audit — YYYY-MM-DD HH:MM

## Files Scanned
[total count]

## Findings

### [Category]
- **FILE:LINE** — description

[repeat for each category with findings, omit empty ones]

## Overall Impressions
[3-5 sentences: general state, what's healthy, what needs attention, what to prioritize]

## Summary
X files scanned — Y findings across Z categories
```

## Step 5 — Write CLEANUP.md

This is the more important output. It is an instruction set for a future Claude Code session — not a raw dump of findings, but a sequenced, safe, engineering-minded remediation plan. A future Claude will open this file and use it as its marching orders.

Write to `.claude/audits/CLEANUP.md` (no timestamp — always overwrites so there's one current source of truth).

Structure it as follows:

```markdown
# [Project Name] Cleanup Plan
_Generated YYYY-MM-DD. Based on audit of X files, Y findings._

---

## How to use this file

Open a new Claude Code session and say:
"Read .claude/audits/CLEANUP.md and work through it."

Work is grouped into phases by safety and independence. Complete phases in order.
Within a phase, tasks can be done in any order unless noted.
Do not skip ahead — later phases may depend on earlier ones.

---

## Phase 1 — Safe, mechanical, low-risk
> These are pure refactors with no behavior change. Do them first because they
> are easy to verify correct and reduce noise for everything that follows.
> Each task should be done, built, and confirmed compiling before moving to the next.

### [Task name]
**Files:** list affected files
**Verify before fixing:** the specific check that confirms this finding still applies to current code (e.g., "grep for callers of X; if zero, switch to deletion"). The plan is frozen at scan time; current code is the source of truth.
**What to do:** clear instruction
**How to verify the fix:** how to confirm it worked without breaking anything (build clean, specific behavior to check, etc.)
**Watch out for:** any gotchas, edge cases, or things to preserve

[repeat for each task in this phase]

---

## Phase 2 — Behavioral fixes, low blast radius
> These fix real bugs or silent failures but are scoped to one system at a time.
> Build and test each one before moving to the next.

### [Task name]
**Files:** list affected files
**Verify before fixing:** ...
**What to do:** ...
**How to verify the fix:** ...
**Watch out for:** ...

---

## Phase 3 — Structural improvements, higher judgment required
> These improve architecture or eliminate coupling but require more care.
> Each one should be planned before implemented — use /plan mode.
> Do not batch these; one at a time.

### [Task name]
**Files:** list affected files
**Investigate first:** concrete commands (`grep`, `find`, file reads) the executor should run before planning. Structural changes have blast radius the scan can only estimate; the executor needs to map it themselves.
**Verify before fixing:** ...
**What to do:** ...
**How to verify the fix:** ...
**Watch out for:** ...

---

## Deferred — Do not touch yet
> These are real issues but too risky, too large, or blocked on other work.
> Noted here so they aren't forgotten.

- **[Item]** — why it's deferred

---

## Notes for Claude
- Read CLAUDE.md (and any project docs referenced from it) before starting any task — active workarounds must be preserved
- Build must compile clean after every task before proceeding
- Do not fix multiple phases at once
- Suggest one commit per phase, or per task within Phase 3. Don't interleave cleanup with other in-flight work — keep the diff reviewable.
- Code snippets and prescribed comments in remediation steps must follow the project's existing style — check surrounding code and CLAUDE.md before dictating multi-line comments or new patterns.
- "Stop and report" rule:
  - **Stop** if a file the plan references is missing, a function has been renamed, or a signature differs from what the plan describes.
  - **Proceed and note in the completion log** if only the filename, line number, or occurrence count is wrong but the underlying code is recognizable.

---

## Completion log

*(executor fills in as phases complete — turn this file into its own audit trail)*

### Phase 1 — [status]
- sub-task done / skipped / deviated, with reason

### Phase 2 — [status]

### Phase 3 — [status]
```

Populate each phase using engineering judgment:

**Phase 1** belongs: pure constant extraction, deduplication of literals, removing dead imports, renaming for consistency, adding missing comments to explain intentional workarounds. Nothing that changes runtime behavior.

**Phase 2** belongs: adding error handling where failures are silently swallowed, fixing silent try? patterns, adding logging to failure paths, fixing obvious bugs with narrow scope (a wrong assumption in one function, a hardcoded limit in one view). Dead code with a smell (e.g., a swallowed-error pattern in a function with no callers) belongs in Phase 1 as a **deletion**, not in Phase 2 as a repair — verify caller count before prescribing the fix.

**Phase 3** belongs: refactoring coupling between layers, restructuring shared utilities, consolidating divergent patterns across the codebase, anything requiring coordination across multiple files or systems.

**Deferred** belongs: anything touching active workarounds documented in CLAUDE.md (don't move these until the workaround is resolved), anything requiring new infrastructure that doesn't exist yet, anything whose fix has unclear scope.

After writing both files, print both paths to the chat.
