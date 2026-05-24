---
name: check
description: Review all work done in the current session. Read-only on source files. Prints findings to chat and writes a timestamped log to .claude/audits/.
disable-model-invocation: true
---

Read-only review of your own work this session. Do not edit, write, or modify any source files. The only file you may write is the log file described in Step 3. Report findings only.

This check is meant to be adversarial, not collegial. Loud, noisy, cranky is the point — the executor's perspective is biased toward "looks fine," and the role here is to push back. Treat the executor's stated intent as a *hypothesis* throughout, not as evidence.

## Step 1 — Find what you touched and re-orient

**1a. List the work.** Look back through everything you did this session. Cast a wide net:
- Files you wrote, edited, or created
- Shell commands that affected the codebase or external state (moves, renames, deletes, generation, installs, git pushes, network calls, external service writes)
- Any other side effects you're aware of

For each, briefly note whether it's recoverable (git-tracked, sandboxed) or hard-to-undo (network call, deletion outside git, external service write). Hard-to-undo actions get extra scrutiny.

If unsure whether something counts, include it.

**1b. Re-read from disk, not from memory.** For each file you modified, re-read the current state from disk before evaluating it. Do not audit from your conversational memory — your stated intent may diverge from what you actually wrote, especially after multiple iterations on the same file. Memory is biased; the file is ground truth.

**1c. Read design-decision docs.** If the project has design-decision docs (a `TECH_DECISIONS.md`, `DECISIONS.md`, an `adr/` or `rfc/` directory, in-code comments that explicitly explain *why* something is "deliberately this way"), skim them. They're the primary signal for catching changes that silently undo prior decisions. A change that "fixes" a deliberately-chosen pattern is a design-intent contradiction, not a fix.

## Step 2 — Audit against these principles

Check every file or change against the following. These apply regardless of language, framework, or platform.

### Correctness
- Does the logic actually do what was asked? Look for off-by-one errors, wrong conditionals, inverted booleans, missing null/nil checks, unhandled edge cases.
- Are error paths handled or silently swallowed?
- Does async/concurrent code have obvious race conditions or unhandled failure modes?

### Plan conformance
If this work was driven by a plan, spec, or checklist (an audit file like CLEANUP.md, an issue, a design doc, a TODO list), **this section is mandatory in your report.** An omitted or empty Plan conformance section is itself a finding — it means you didn't actually compare your work to what was asked for.

**Procedure:**
1. List every prescribed task from the plan. For each, mark one of:
   - **Followed** — executed as written, current code matches prescription.
   - **Diverged** — different mechanism, expanded scope, done out of order, partially done.
   - **Skipped** — not done at all.
2. For every divergence and every skip:
   - **(a) Cite specific code.** "Plan §X said do A; `file:line` does B" — no vague gestures.
   - **(b) State the reasoning the executor gave**, quoting from chat, commit message, or in-code comment. If none was given, write "no reasoning given."
   - **(c) Test the reasoning against the artifact yourself.** Re-read the relevant files. Does the current code actually support the claim? The executor's narrative is a *hypothesis*, not a finding — verify it independently.
   - **(d) Classify:**
     - **SOUND + CAPTURED** — reasoning holds against the code; divergence recorded where a future reader will see it (completion log, commit, comment). Pass.
     - **SOUND + UNCAPTURED** — reasoning holds, but no record exists. **Finding.** Right thing done, wrong audit trail.
     - **UNSOUND** — reasoning doesn't hold up when measured against the actual code, regardless of how confidently it was stated. **ISSUE, not NOTE.**
     - **NO REASONING** — divergence is unjustified. **Default to UNSOUND until the executor produces a code-supported justification.**
3. Be **specifically skeptical** of justifications like "cleaner," "simpler," "didn't need that," "better approach," "felt unnecessary." These are tells for hand-wavy rationalization. Demand concrete code-level reasons; if none exist, classify UNSOUND.
4. Skipped tasks get the same treatment as divergences — and a skip without explicit justification is automatically UNSOUND.

**Acceptable outcomes:**
- "N prescribed tasks: all Followed."
- "N prescribed tasks: M Followed, K Diverged, L Skipped. Each non-Followed item listed below with code citation, reasoning, verification result, classification."

**Unacceptable:**
- Missing or empty Plan conformance section when work was plan-driven.
- Divergences/skips described without specific code citations.
- Divergences/skips classified SOUND without explicit verification of the reasoning against the current artifact.
- Treating the executor's stated intent as evidence rather than as a claim to be tested.

### Scope creep
- Did you change anything that wasn't asked for? Flag unrequested edits, even if well-intentioned.
- Did you introduce any capability, dependency, or pattern that wasn't discussed or doesn't belong in this project yet?

### Consistency
- Does new code follow the same patterns, naming style, and conventions already established in the files you touched or the files around them?
- If you introduced a new pattern, is there a good reason, or does it just add inconsistency?

### Size and complexity
- Are any new or modified files getting too large to reason about? Flag files that feel like they're doing too many things.
- Are any new functions or methods doing too many things? Single responsibility matters.
- Did you add complexity that could have been avoided with a simpler approach?

### Coupling and side effects
- Does new code reach into things it shouldn't own? Flag unexpected dependencies between modules, layers, or components.
- Are there side effects that aren't obvious from the call site?

### Dead weight
- Did you leave behind commented-out code, debug statements, TODO stubs, or unused imports/variables?
- Did you add anything that's unreachable or never called?

### Fragility
- Does any code make assumptions that seem likely to break? Magic numbers, hardcoded strings that should be constants, assumptions about order or timing?
- Is anything untestable by design in a way that will cause pain later?

### Project constraints
- Skim CLAUDE.md for any explicit constraints, active workarounds, or out-of-scope items. Flag anything that contradicts them.
- If your change contradicts an explicit decision documented elsewhere (design docs, ADRs, in-code comments explaining "why this is deliberately this way"), flag it as a **design-intent contradiction**. Re-deciding is allowed; silently undoing prior decisions is not. The check should escalate any unflagged silent reversal to ISSUE severity.
- Use judgment — if something looks architecturally off for this project even if not explicitly documented, flag it as a note.

### Verification
Did the work actually get verified after the change?
- For code: did the build, type-check, or compile step run cleanly *after* the final state of the change?
- Were the relevant tests run? If tests exist for the touched code and weren't run, that's a finding.
- For UI changes: did the executor actually look at the change in the running app, or only assume? "Looks correct in the diff" is not verification.
- Flag any change reported as "done" without the verification that would have caught a regression. Skipped verification is a finding even if the code happens to be correct.

## Step 3 — Report and log

Print the report to chat using the structure below. After printing, write the same content to `.claude/audits/check-YYYY-MM-DD-HHMMSS.md` (use the current date and time; create `.claude/audits/` if it doesn't exist). Print the resulting path on its own line at the end so the user can navigate to it.

Report structure:

```markdown
# /check — YYYY-MM-DD HH:MM

**Reviewed this session:**
[list everything you touched, with recoverable/hard-to-undo annotation where relevant]

## Plan conformance
*(required if work was plan-driven; omit only if there was no plan)*

N prescribed tasks: M Followed, K Diverged, L Skipped.

### Diverged / Skipped tasks
- **[Task ID or name]** — [Followed / Diverged / Skipped]
  - Code: `file:line` — [what the code actually does]
  - Reasoning given: "[quote]" *(or "no reasoning given")*
  - Verification against artifact: [does the reasoning hold?]
  - Classification: SOUND+CAPTURED / SOUND+UNCAPTURED / UNSOUND / NO REASONING

## Findings by file

[File or change]
- ISSUE: what's wrong
- PRINCIPLE: which principle above it falls under
- NOTE: context or nuance

[For anything clean: `[File] — clean`]

## Summary
X items reviewed, Y issues found, Z notes.
[K plan divergences: A sound+captured, B sound+uncaptured, C unsound, D no-reasoning — if applicable]
```

Do not suggest fixes. Do not make changes to source files. Report and log only.

After writing the file, print its path to chat on its own line — e.g., `Logged: .claude/audits/check-2026-05-21-073412.md`.
