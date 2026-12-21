---
name: impact-analysis
description: This skill should be used when the user asks about the impact, risk, regression risk, blast radius, or safety of changing, removing, or refactoring an object in a CAST Imaging application. Triggers on phrases like "What breaks if I change X?", "Blast radius of X", "What depends on X?", "Is it safe to change X?", "Who calls X?", "What would break?", "Dependencies of X", or any variant asking about downstream effects of modifying code objects.
argument-hint: "[application] [object_name]"
---

# CAST Imaging — Impact Analysis

Produce complete, risk-scored impact reports by chaining CAST Imaging MCP tools.

**Data source: CAST Imaging MCP only.** Do not search or read the local code during this analysis, not even to "verify" MCP results. The only local read allowed is a CAST Imaging tool's own definition, when your environment keeps tool definitions in files. The CAST Imaging server is the single source of truth. If MCP data shows 0 callers, 0 transactions, or 0 data graphs, that IS the answer.

## Calling CAST Imaging Functions

This skill names each CAST Imaging function by its base name, such as `applications` or `object_details`, together with an arguments object. A CAST Imaging MCP server offers these functions in one of two ways. Step 0 finds out which one your server uses; send every call that way, on the server found in Step 0, whatever the server is named and however your environment prefixes its tool names.

- **Meta-tools** (the default on current servers): the server offers `get_structural_search_function_syntax` and `run_structural_search_function`. To run a function, call `run_structural_search_function` with `function_name` set to the function's name and `arguments` set to its arguments object. For example, "run `object_details` with `application="MyApp"`, `filters="id:eq:123"`, `focus="inward"`" becomes `run_structural_search_function(function_name="object_details", arguments={"application": "MyApp", "filters": "id:eq:123", "focus": "inward"})`.
- **Direct tools** (servers on the `full` profile, and older servers): each function is its own tool. Call the tool with that name and the same arguments, for example `object_details(application="MyApp", filters="id:eq:123", focus="inward")`.

The arguments are the same either way. This skill uses only these structural functions; ignore any semantic-search or text-to-graph tools the server also offers.

**Responses.** Results are in `content`. Paging information is in `metadata`: `total_items`, `has_next`, and `current_page`.

**When a call is refused.** If a call returns an error saying its arguments are invalid or the function is not found, read that function's current syntax once, fix the arguments, and retry once. With meta-tools, get the syntax by calling `get_structural_search_function_syntax` with `function_names=["<function name>"]`. With direct tools, read the tool's own parameter schema. If the retry also fails, apply the step's failure rule. Do this at most once per function in an analysis. If the server says a function is 'not enabled', don't retry. Use the fallback this skill names; if none, apply the step's failure rule.

## Workflow

### Step 0: Verify CAST Imaging MCP Server

Before any analysis, confirm a CAST Imaging MCP server is available. The server can have any name (for example `imaging` or `CASTImaging`).

**Check:** Among your connected MCP servers, find the one that offers the CAST Imaging functions:

1. If a server offers `get_structural_search_function_syntax` and `run_structural_search_function`, use it with meta-tools, even if it also offers direct tools.
2. Otherwise, if a server offers the direct tools `applications`, `objects` and `object_details`, use it with direct tools.

Run `applications` on that server. If it is not enabled, run `all_applications` instead and use it wherever this skill says `applications`. Use that server, called the same way, for every later step.

**Success (returns application list):** The MCP server is connected. Proceed to Step 1.

**Failure (no server offers these functions, or the `applications` call still fails after the retry):** Stop and inform the user:
```
No CAST Imaging MCP server is available. To use impact analysis:

1. Add the CAST Imaging MCP server to your AI IDE settings (any server name works)
2. Ensure you have valid credentials and the server URL is correct
3. Restart your IDE and try again
4. If the server says a function is not enabled, ask your CAST admin to enable it

See https://doc.castsoftware.com for setup instructions.
```
**Do NOT proceed without a working MCP connection.**

### Step 1: Collect Parameters

Parse the user's message to extract `object_name`, `object_type`, and `application`.

**If `application` is missing:**
1. Run `applications` (or `all_applications`, per Step 0) to list available applications. While `metadata.has_next` is true, run it again with the next `page`.
2. Present the list by each application's `displayName` and ask the user to pick one. Never guess. Either the `displayName` or the internal `name` works as the `application` argument.

**If `object_name` is missing:**
Ask: "Which object do you want to analyze? Provide a name (e.g., CUSTOMERS, CustomerService, OrderProcessor)."

**If both are provided**, proceed to Step 2.

### Step 2: Find the Target Object

Run `objects` with `application` and `filters="name:contains:{object_name}"`. Append `,type:contains:{object_type}` if `object_type` was provided.

Extract: `id`, `name`, `type`, `fullName`, `filePath` for each match.

- **Zero matches** — inform the user. Suggest refining the name or checking spelling.
- **Multiple matches** — **HARD STOP.** Present a numbered list of ALL matching objects and ask the user to select one before proceeding. Never auto-select. Format the list as:
  ```
  I found multiple objects matching "{object_name}":

  1. **{name}** (ID: {id})
     - Type: {type}
     - Full Name: {fullName}
     - File: {filePath}

  2. **{name}** (ID: {id})
     - Type: {type}
     - Full Name: {fullName}
     - File: {filePath}

  ...

  Which object do you want to analyze? Reply with the number or ID.
  ```
  **Do NOT proceed to Step 3 until the user has explicitly selected an object.**
- **Single match** — proceed automatically.

Store the chosen object as `TARGET_ID`.

### Step 3: Internal Structure

**3a — Children:**
Run `object_details` with `application`, `filters="id:eq:{TARGET_ID}"`, `focus="intra"`.
The rows in `content` are the object's children (`defines`): its functions, methods and constructors, each with `id`, `name`, `type`.
Record: `child_count = metadata.total_items`

**3b — Cyclomatic complexity:**
Run `objects` with `application`, `property="Cyclomatic Complexity"`, `filters="fullname:contains:{fullName},type:contains:{type}"`, using the target's `fullName` and `type` from Step 2.
Take the row whose `id` equals `TARGET_ID`; its `propertyValue` is the complexity. If it is not on this page and `metadata.has_next` is true, fetch the next page. If no row matches, report the complexity as "N/A" (interfaces and classes usually carry no value).
Do not combine `property` with a `name:contains` filter; the server rejects that combination.
If this lookup fails, including on servers older than 3.1 that do not accept `property`, report the complexity as "N/A" and continue; it does not affect `child_count`.

The target's file path is the `filePath` from Step 2.

**On failure of 3a:** Report "Internal structure unavailable" in the Target Object section, set `child_count = 0`, and continue.

### Step 4: Direct Dependencies (parallel)

Run 4a and 4b **in parallel**.

**4a — Inward (callers):**
Run `object_details` with `application`, `focus="inward"`, `filters="id:eq:{TARGET_ID}"`.
The rows in `content` are the callers (`incoming_calls`), each with `id`, `name`, `type`, `linkType`. A caller linked in more than one way appears once per link type.
Record: `inward_count = metadata.total_items` (the number of caller rows)

**4b — Outward (callees):**
Run `object_details` with `application`, `focus="outward"`, `filters="id:eq:{TARGET_ID}"`.
The rows in `content` are the callees (`outgoing_calls`), each with `id`, `name`, `type`, `linkType`.
Record: `outward_count = metadata.total_items` (the number of callee rows)

### Step 5: Coupling Classification

```
inward_count > 20  -> coupling = "HIGH"
inward_count > 5   -> coupling = "MEDIUM"
inward_count <= 5  -> coupling = "LOW"
```

### Step 6: Transaction Impact (parallel with Step 7)

Run `transactions_using_object` with `application`, `filters="id:eq:{TARGET_ID}"`.
Each row in `content` has the transaction's `id` and its `startPoint` (`id`, `name`, `type`). Use `startPoint.name` as the transaction's name. Record: `transaction_count = metadata.total_items`.

For each transaction (up to top 5), run `transaction_details` with `application`, `transaction_id="{transaction_id}"`, `focus="complexity"`. (Servers older than 3.0.2 name this argument `id` instead of `transaction_id`.)

The `complexity` focus returns a list of complex objects in the transaction call graph. Derive the complexity score as: `complexity_score = number of complex objects returned`. If the list is empty, `complexity_score = 0`.

Classify each:
```
complexity_score >= 50 -> criticality = "HIGH"
complexity_score >= 20 -> criticality = "MEDIUM"
complexity_score < 20  -> criticality = "LOW"
```

Sort transactions by criticality descending.

**On failure:** Report "Transaction analysis unavailable" in the Critical Paths section, set `transaction_count = 0`, and continue.

### Step 7: Data Flow Impact (parallel with Step 6)

Run `data_graphs_involving_object` with `application`, `filters="id:eq:{TARGET_ID}"`.
Each row in `content` has the data graph's `id` and its `startPoint` (`id`, `name`, `type`). Use `startPoint.name` as the data graph's name. Record: `data_graph_count = metadata.total_items`.

For critical data graphs (top 3), run `data_graph_details` with `application`, `data_graph_id="{data_graph_id}"`, `focus="nodes"`. (Servers older than 3.0.2 name this argument `id` instead of `data_graph_id`.)

**On failure:** Report "Data flow analysis unavailable" in the Data Flow Impact section, set `data_graph_count = 0`, and continue.

### Step 8: Cross-Application Impact

Run `inter_applications_dependencies` with `application`. If it is not enabled, run `applications_dependencies` (argument `page` only; paged). Find the row whose `name` is this application. Use `nb_incoming_dependencies` as `cross_app_inward_count` and `nb_outgoing_dependencies` as `cross_app_outward_count`. No row means 0 for both.
Each row in `content` is one dependency with `from`, `to` and `nb_calls`, using the applications' internal names.

This function reports which external applications depend on (or are depended upon by) this application at the **application level** — it does not resolve to individual objects. Record:
- `cross_app_inward_count` — the rows whose `to` is this application (other applications that depend on it)
- `cross_app_outward_count` — the rows whose `from` is this application (applications it depends on)

Set `cross_app_impact = true` if `cross_app_inward_count > 0`. Report `cross_app_inward_count` as `{cross_app_count}` in the output.

**On failure:** Report "Cross-application analysis unavailable" in the output, set `cross_app_impact = false`, and continue.

## Risk Score Calculation

```
COUPLING_SCORE    = inward_count
TRANSACTION_SCORE = sum of criticality weights (HIGH=3, MEDIUM=2, LOW=1)
DATA_FLOW_SCORE   = data_graph_count * 2
CHILD_SCORE       = child_count
CROSS_APP_PENALTY = 10 if cross_app_impact else 0

TOTAL = COUPLING_SCORE + TRANSACTION_SCORE + DATA_FLOW_SCORE
        + CHILD_SCORE + CROSS_APP_PENALTY

Risk Level:
  TOTAL >= 50  -> CRITICAL
  TOTAL >= 25  -> HIGH
  TOTAL >= 10  -> MEDIUM
  TOTAL < 10   -> LOW
```

## Output Format

Always produce the report in this exact structure. Include ALL sections even if empty ("None detected").

```markdown
## Impact Analysis: {object_name} ({object_type}) in {application}

### Target Object
- **Name:** {name}
- **Type:** {type}
- **File:** {filePath}
- **Cyclomatic Complexity:** {complexity}
- **Children (owned functions/methods):** {child_count}

### Blast Radius Summary
- **{inward_count} objects** directly depend on this (callers)
- **{outward_count} dependencies** this object calls (callees)
- **{transaction_count} business transactions** flow through it
- **{data_graph_count} data flows** are affected
- **{cross_app_count} external applications** impacted

### Risk Level: {RISK_LEVEL}
- Coupling: {coupling} ({inward_count} direct dependents)
- Transaction criticality: {highest_criticality}
- Cross-app impact: {YES/NO}

### Critical Paths (ordered by risk)
{Numbered list: transaction name, complexity, object count, what could break}

### Affected Objects (Direct Callers)
| Object | Type | Link Type |
|--------|------|-----------|
{Each inward caller as a row}

### Outward Dependencies (Callees)
| Object | Type | Link Type |
|--------|------|-----------|
{Each outward call}

### Children Lost if Removed
| Function/Method | Type |
|-----------------|------|
{Each child define}

### Data Flow Impact
{Each data graph name and key nodes, or "None detected"}

### Recommended Test Plan (prioritized)
{Numbered checklist: regression tests for transactions first, data flow integrity, compile/unit tests for dependents}

### Recommendation
{1-3 sentence actionable recommendation: proceed/caution/stop, and what to address first}
```

## Writeback (Optional)

If the user asks to persist findings, tag all impacted objects in a single call.

Collect all object IDs from the analysis — target (Step 2), callers (Step 4a), and callees (Step 4b). If the total exceeds 50, confirm with the user before proceeding.

Call `manage_object_tags` with:
- `application`
- `add_tags=["Impact: {object_name} Change"]`
- `nodes_for_add=["{TARGET_ID}", "{caller_id_1}", ..., "{callee_id_1}", ...]`

## Important Rules

1. **ALL data comes from the CAST Imaging MCP functions** on the server found in Step 0, called as described in "Calling CAST Imaging Functions". Do not search or read the local code during this analysis.
2. **Always collect parameters first** — never assume application or object name.
3. **Always resolve the object by ID first** (Step 2) before any detail queries.
4. **Parallelize independent steps** (4a+4b, 6+7) for faster execution.
5. **Disambiguate** if multiple objects match — never assume.
6. **Paginate** — if any response's `metadata.has_next` is true, fetch subsequent pages with the `page` argument. For steps with >20 results, show the top 20 and summarize the rest.
7. **Include all output sections** even if empty ("None detected").
8. **Calculate risk score** using the formula — never eyeball it.
9. **Handle errors gracefully** — report the error in the corresponding section and continue.
