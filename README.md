# claude-commands-tools

A collection of custom slash commands for [Claude Code](https://claude.ai/code) that enforce disciplined engineering habits — adversarial code review, codebase orientation, full audits, and security scanning.

Drop these into your project's `.claude/commands/` directory (or `~/.claude/commands/` for global use) and invoke them as `/check`, `/orient`, `/scan`, and `/security-scan`.

---

## Commands

### `/check` — Adversarial post-session review

Run after a work session to audit everything you just did. This is intentionally cranky — it treats your stated intent as a hypothesis, not as evidence.

**What it does:**
- Re-reads every file you touched from disk (not from memory)
- Checks for correctness, scope creep, plan conformance, consistency, fragility, dead weight, and coupling
- Requires specific code citations for any plan divergences — hand-wavy justifications are flagged as UNSOUND
- Writes a timestamped report to `.claude/audits/check-YYYY-MM-DD-HHMMSS.md`

**Use it when:** You've finished a session and want an independent adversarial review before calling it done.

---

### `/orient` — Read the room before recommending anything

Orients Claude in an unfamiliar codebase. Prevents shallow recommendations caused by missing planning artifacts.

**What it does:**
- Enumerates every markdown file in the repo, including hidden directories
- Reads all plan-class docs (`*PLAN*`, `*ROADMAP*`, `*BACKLOG*`, `*TODO*`, `*CLEANUP*`, `*STATUS*`, etc.)
- Greps for outstanding-work markers (`TODO`, `FIXME`, `XXX`, `HACK`, `workaround`, `blocked on`, etc.)
- Reconciles what it finds against the headline README/STATUS docs — gaps are surfaced as findings
- Forces explicit reasoning about excluded recommendations (nothing dropped silently)

**Use it when:** Starting work in a repo you haven't touched in a while, or before making architectural recommendations.

---

### `/scan` — Full codebase audit

A thorough read-only sweep of the entire codebase. Produces two outputs: a findings report and a sequenced cleanup plan.

**What it audits:**
- Unfinished work (TODOs, stubs, placeholder values)
- Magic numbers and hardcoded literals that should be constants
- Dead weight (commented-out code, unused imports, unreachable functions)
- Inconsistency (similar problems solved differently, naming drift)
- Fragility and smell (functions doing too many things, silent error swallowing)
- Coupling (code reaching across wrong boundaries)

**Outputs:**
- `.claude/audits/audit-YYYY-MM-DD-HHMMSS.md` — categorized findings
- `.claude/audits/CLEANUP.md` — a sequenced, phased remediation plan written as instructions for a future Claude session

**Use it when:** Onboarding to a codebase, before a refactor sprint, or when things feel messy but you can't pinpoint why.

---

### `/security-scan` — Full security audit

A systematic security review of the codebase as it stands. No git diff — evaluates every file.

**What it audits:**
- Secrets and credentials (hardcoded API keys, tokens, logged sensitive values)
- Data handling and storage (plaintext PII, insecure storage locations, missing TLS)
- Authentication and authorization (missing checks, insecure session handling, broad permissions)
- Input validation and injection (SQL injection, path traversal, SSRF, unvalidated user input)
- Platform-specific risks (iOS/macOS Keychain usage, ATS, entitlements; web CORS, cookies, CSP)
- Third-party dependencies (excessive permissions, unverified sources)

**Severity levels:** HIGH (exploitable now) → MEDIUM (real risk, specific conditions) → LOW (best-practice gap) → NOTE

**Outputs:**
- `.claude/audits/security-audit-YYYY-MM-DD-HHMMSS.md` — findings with severity and exploit paths
- `.claude/audits/SECURITY-CLEANUP.md` — phased remediation plan for a future session

**Use it when:** Before shipping, before App Store submission, or any time you want an independent security posture check.

---

## Installation

Clone the repo anywhere, then run the install script for your platform. It copies all commands to `~/.claude/commands/` (global — available in every Claude Code session) and skips the README.

**macOS / Linux (Debian/Ubuntu)**
```bash
git clone https://github.com/phantomlimb717/claude-commands-tools
cd claude-commands-tools
./install.sh
```

**Windows 11 (PowerShell)**
```powershell
git clone https://github.com/phantomlimb717/claude-commands-tools
cd claude-commands-tools
.\install.ps1
```

> If PowerShell blocks the script, run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` first.

The scripts detect their own location so they work regardless of where you cloned the repo. Installed commands land in `~/.claude/commands/` on macOS/Linux and `%USERPROFILE%\.claude\commands\` on Windows.

**To update later**, pull and re-run the script — it overwrites in place.

```bash
git pull && ./install.sh
```

Then invoke in any Claude Code session:
```
/check
/orient
/scan
/security-scan
```

---

## Design philosophy

These commands are built around a few principles:

- **Adversarial by default.** `/check` is deliberately critical. The executor's perspective is biased toward "looks fine" — the reviewer's job is to push back.
- **No silent exclusions.** `/orient` requires naming everything that was considered and dropped, not just what got recommended.
- **Cite the code, not the intent.** Every finding in `/check` requires a file and line number. Stated intent is a hypothesis; the file on disk is ground truth.
- **Outputs are instructions, not just reports.** `/scan` and `/security-scan` write phased, sequenced CLEANUP files that a future Claude session can open and execute directly.
- **Read-only.** All four commands are read-only on source files. The only writes are to `.claude/audits/`.
