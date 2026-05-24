---
name: security-scan
description: Full codebase security audit. Evaluates authentication, secrets, data handling, input validation, and platform-specific risks. Writes a timestamped report and a SECURITY-CLEANUP.md remediation plan to .claude/audits/.
disable-model-invocation: true
---

Full read-only security audit of the codebase. Do not edit any source files. The only files you may write are the two output files described at the end.

This is meant to be run in a fresh session with no prior context. No git diff. No branch comparison. Evaluate the codebase as it stands right now — every file, not just recent changes.

## Step 1 — Orient yourself

Read CLAUDE.md to understand what this project is: its platform, its data model, its dependencies, and any documented constraints. Understanding what the app does and what data it touches is essential context for evaluating risk. A finding that matters in a healthcare app may be a non-issue in a local utility.

## Step 2 — Walk the codebase

Recursively read all hand-written source files. Skip build artifacts, dependencies, caches, and generated files (.build, Pods, derived data, .git, etc.).

Work systematically. Security issues hide in boring files — don't skip anything that looks uninteresting.

## Step 3 — Audit for each of the following

### Secrets and credentials
- Hardcoded API keys, tokens, passwords, or private keys anywhere in source
- Credentials committed alongside code (config files, plists, entitlements)
- Secrets constructed from string concatenation that might evade a naive grep
- Any place where sensitive values are logged, printed, or included in error messages

### Data handling and storage
- Sensitive data (PII, auth tokens, health data, financial data) stored in plaintext where it should be encrypted
- Sensitive data written to insecure locations (temp files, log files, caches, pasteboard) without appropriate protection
- Data persisted beyond its useful life with no expiry or cleanup
- Anything sent over the network — is it TLS-only? Is the endpoint validated?
- User data included in analytics, crash reports, or telemetry without obvious consent

### Authentication and authorization
- Missing or bypassable authentication checks
- Insecure session handling or token storage
- Overly broad permissions requested beyond what the app actually needs
- Trust decisions made on client-controlled data without server validation
- Any place where a privilege check is performed after an action rather than before

### Input validation and injection
- User input used in queries, commands, or evaluated code without sanitization
- String formatting or interpolation that constructs executable content from user data
- File paths constructed from user input without validation (path traversal)
- URLs constructed from user input without validation (open redirect, SSRF)
- Parsers handling untrusted data without error bounds (malformed input crashes)

### Platform-specific risks
Evaluate based on the platform(s) this project targets. Apply what's relevant:

**iOS / macOS / Apple platforms**
- Keychain used for sensitive values, not UserDefaults or plist
- App Transport Security not disabled or weakened without justification
- Entitlements not broader than necessary
- URL scheme handlers validate the source and payload before acting
- Pasteboard not used for sensitive data without expiry
- CloudKit / iCloud data appropriately scoped to private database unless sharing is intentional
- Background modes not enabled unnecessarily
- Any use of deprecated or insecure APIs (MD5, SHA1, ECB mode, SecRandom vs arc4random)

**Web / backend**
- CORS policy not overly permissive
- Cookies have Secure, HttpOnly, and SameSite attributes
- Content Security Policy present and not overly permissive
- Rate limiting on sensitive endpoints
- SQL queries parameterized, not concatenated

**General**
- Cryptography: standard library implementations used, not hand-rolled
- Random number generation: cryptographically secure sources for security-sensitive uses
- Dependencies: any with known CVEs or abandoned maintenance (flag for review, don't assume safe)
- Error messages: don't leak stack traces, internal paths, or system info to end users

### Logging and observability
- Sensitive values appearing in log statements (passwords, tokens, PII, health data)
- Log levels that would expose sensitive data in production builds
- Crash reporting or analytics SDKs that might capture sensitive state

### Third-party dependencies
- Any dependency that requests more permissions or access than its stated purpose requires
- Dependencies loaded from unverified sources
- Any SDK that phones home in ways not documented or consented to

### Defense in depth
- Is there any single point of failure where one bypassed check grants broad access?
- Are there any assumed preconditions that aren't actually enforced?
- Is sensitive UI obscured appropriately (no sensitive data visible in app switcher screenshots, no autofill on sensitive fields that shouldn't be cached)?

## Step 4 — Classify each finding

For every finding, assign a severity:

**HIGH** — exploitable now or exposes sensitive user data directly. Fix before shipping.
**MEDIUM** — real risk but requires specific conditions or attacker access to exploit. Fix soon.
**LOW** — best-practice gap or defense-in-depth improvement. Address when convenient.
**NOTE** — not a vulnerability but worth knowing (a design decision with security implications, a dependency to monitor, an assumption that should be documented).

Only flag something as HIGH if you can articulate the actual exploit path. Don't inflate severity — false positives erode trust in the report.

## Step 5 — Write the audit report

Get the current date and time. Create `.claude/audits/` if it doesn't exist.

Write findings to `.claude/audits/security-audit-YYYY-MM-DD-HHMMSS.md`:

```markdown
# Security Audit — YYYY-MM-DD HH:MM

## Files Scanned
[total count]

## Findings

### HIGH
- **FILE:LINE** [category] — description + exploit path

### MEDIUM
- **FILE:LINE** [category] — description + conditions required

### LOW
- **FILE:LINE** [category] — description

### NOTES
- description

[omit any severity level with zero findings]

## Overall Assessment
[3-5 sentences: overall security posture, highest-risk areas, whether this is shippable
from a security standpoint, and what to address first]

## Summary
X files scanned — Y findings (A high, B medium, C low, D notes)
```

## Step 6 — Write SECURITY-CLEANUP.md

Write to `.claude/audits/SECURITY-CLEANUP.md` (no timestamp — always overwrites, one current source of truth).

This is a remediation instruction set for a future Claude Code session. Sequenced, safe, and specific. A future Claude opens this file and uses it as its marching orders.

```markdown
# Rapporter Security Remediation Plan
_Generated YYYY-MM-DD. Based on security audit of X files, Y findings._

---

## How to use this file

Open a new Claude Code session and say:
"Read .claude/audits/SECURITY-CLEANUP.md and work through it."

Work in phase order. Do not skip ahead.
Build and verify after every task before moving to the next.
Security fixes are not the place to batch changes.

---

## Phase 1 — Fix immediately (HIGH findings)
> These represent real exposure. Address before any further feature work or distribution.
> One task at a time. Build clean after each.

### [Task name]
**Severity:** HIGH
**Files:** list affected files
**What to do:** specific remediation instruction
**How to verify:** how to confirm the fix is correct and complete
**Watch out for:** related code that might have the same issue, or that depends on the current behavior

---

## Phase 2 — Fix before shipping (MEDIUM findings)
> Real risks that should be resolved before App Store submission or wider distribution.
> Plan each one before implementing — these may have non-obvious surface area.

### [Task name]
**Severity:** MEDIUM
**Files:** list affected files
**What to do:** specific remediation instruction
**How to verify:** ...
**Watch out for:** ...

---

## Phase 3 — Harden (LOW findings)
> Best-practice improvements and defense-in-depth. Not blocking, but worth doing.

### [Task name]
**Severity:** LOW
**Files:** list affected files
**What to do:** ...
**How to verify:** ...

---

## Monitor
> Not actionable now but worth revisiting.

- **[Item]** — what to watch for and when to re-evaluate

---

## Notes for Claude
- Read CLAUDE.md before starting — active workarounds must be preserved
- Security fixes should be surgical — change only what's needed, nothing more
- Build must compile clean after every task before proceeding
- Do not refactor or improve unrelated code while fixing security issues — keep diffs minimal and reviewable
- If a finding looks different from what this file describes, stop and report before changing anything
- When in doubt about a security fix, use /plan mode before implementing
```

Populate phases using the severity classifications from Step 4. HIGH findings go to Phase 1 with no exceptions. MEDIUM findings go to Phase 2. LOW findings go to Phase 3. NOTEs go to Monitor.

After writing both files, print both paths to the chat.
