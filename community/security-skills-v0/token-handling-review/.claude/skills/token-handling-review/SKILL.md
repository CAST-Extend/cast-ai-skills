---
name: token-handling-review
description: This skill should be used when the user wants to map where tokens (JWT, session, API key, CSRF) are created, verified and used in a CAST Imaging application, and find leads for token-tampering risk. Triggers on phrases like "token handling review", "JWT review of X", "is X vulnerable to token tampering", or any variant asking about token/session security.
---

<!-- Contributor note: this file is self-contained by design — no link out
     to a shared skills/ file — so copying just this .claude/ folder is a
     complete install with nothing else to fetch. The canonical copy of
     this content lives at ../../../skills/token-handling-review.md in this skill's
     folder; keep both in sync by hand when the workflow changes. -->

# CAST Imaging — Token Handling Review (Tampering Risk)

Objective: for a CAST Imaging application, map where tokens (JWT, session, API key, CSRF) are created, verified and used, and find leads for token tampering. Imaging shows structure, not behaviour: it cannot show whether a modified or expired token is accepted. Say this at the top of the report.

## Inputs

- `APP_NAME` — the application name in CAST Imaging (example: Shopizer-Backend). If the user's request doesn't name it, ask before proceeding.

## Workflow

### Step 0 — Find your CAST Imaging MCP connection

Before anything else, find whichever CAST Imaging MCP connection is actually
available in this session — different users register it under different
server names and different tool shapes, so do not assume one fixed set of
tool names.

Look for tools whose names suggest a CAST Imaging connection (typically
containing "imaging" in some form, case-insensitive). You'll find one of two
shapes:

- **Shape A — one named tool per operation.** Tools such as `find_objects`,
  `list_insights`, `insight_occurrences` each exist as their own callable
  tool.
- **Shape B — a single dispatcher tool**, commonly paired with a
  schema-lookup tool. If you find this shape, call the schema-lookup tool
  first to confirm exact parameter names before using it.

Every step below names an **operation** (e.g. "run `list_insights`") rather
than a fixed tool name — resolve it against whichever shape you found here.
A Text2Graph operation (`list_insights`, `insight_occurrences`,
`find_objects`) must go through the Text2Graph side of the connection, not
the structural side; if a call is rejected, use that side's syntax/schema
tool and retry once with corrected parameters.

**Failure (no matching tools found, or every operation errors as
unreachable):** stop and tell the user the CAST Imaging MCP server is not
configured for this session, and point them to CAST's MCP setup guide
(https://doc.castsoftware.com/mcp-server/windows/). Do not fall back to
guessing or to local code search as a substitute for Imaging data.

### Step 1 — Find token libraries and configuration keys

Find token-related libraries (e.g. jjwt, spring-security-jwt) and configuration property names for secrets, keys and algorithms. Report names only, never values. Libraries such as jjwt and their calls are often missing from the graph: if none is seen, say that absence is not proof, and check the dependency file if the source is open.

If the source is open, also read the token configuration properties file or class to confirm:
- The signing algorithm actually used (e.g. HS256, HS512, RS256) — state it explicitly in the report.
- Whether the configured secret/key has a committed default value, and whether that default is weak (short, placeholder, or hardcoded literal). Report the nature of the default (e.g. "short hardcoded string") without printing the value itself (at most 2 characters then ****).

### Step 2 — Map token creation, verification and reading

List the code that creates tokens, the code that verifies or parses them, and the code that reads them from a request, by name. Add key or secret fields and any algorithm, key-id or expiry names.

### Step 3 — Trace verification callers to entry points

For the 3 to 5 most important verification methods, trace their callers upward until you reach API endpoints, filters or interceptors (caller tree). Label each entry point found: "verification reachable (STRUCTURAL)" or "not seen in graph: may be in a filter, check the code". Never write "unvalidated".

### Step 4 — Compare token lifecycle per user role

**This step is mandatory.** For each distinct user role or token type (e.g. admin, customer, API client), find and compare:
- How tokens are issued (issuer, algorithm, expiry)
- How tokens are refreshed — specifically, what check gates the refresh (e.g. a grace-period or validity check method), and whether that check is the same for all roles or differs
- If the source is open, read the refresh method body for each role and state whether the check can allow a token issued before a password reset to still be refreshed

Report any role where the refresh check is weaker than for other roles. Write the comparison as a table: role | refresh method | gating check | can refresh after password reset?.

### Step 5 — Security rule violations and weak generators

Flag tokens or secrets built with a weak random generator (java.util.Random, not SecureRandom; check the full class name) and security rule violations on this code (`list_insights` with name filters token, jwt, session, crypto, random, authentication; do not use the category summary or `quality_insights`).

### Step 6 — Security configuration and filters

Find the security configuration and filters (security config classes, authentication filters, interceptors). The graph links to them but not to what they configure (csrf, permitAll, no-op password encoder): write "confirm in code", or read the source if it is open.

If the source can be read, verify: signature verified (not only decoded), "none" algorithm rejected, algorithm pinned, expiry and issuer checked.

## Output

- Signing algorithm and secret strength (from Step 1) — always present
- Token inventory
- Verification reachability per entry point
- Role-by-role refresh comparison table (from Step 4) — always present
- Filter and configuration chain
- Ranked leads
- Checks that still need a code review

## Rules

Read-only. Never print a key, secret or token value (at most 2 characters then ****). You may and should describe the nature of a default value (e.g. "short hardcoded string", "weak placeholder") without revealing it. Never write "vulnerable" from the graph alone: write "candidate, needs code confirmation". Label findings CONFIRMED, STRUCTURAL or HEURISTIC. An empty result is not proof of absence.
