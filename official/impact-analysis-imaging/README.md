# Impact Analysis — CAST Imaging

## Executive Summary

Produces a complete, risk-scored blast radius report for any code object in a CAST Imaging application. Developers and architects use it to assess the scope and risk of a change before touching code — answering "What breaks if I change X?" with deterministic data from CAST Imaging rather than guesswork or manual tracing. The report ends with a prioritized test plan, and the impacted objects can optionally be tagged in CAST Imaging.

**You need:** a scanned application, and a CAST Imaging MCP server connected to your AI tool under any name ([setup guides](../README.md#setup-guides)) that offers these functions:

| Used for | Functions |
|---|---|
| Finding the object | `applications` (or `all_applications`), `objects` |
| Impact data | `object_details`, `transactions_using_object`, `transaction_details`, `data_graphs_involving_object`, `data_graph_details` |
| Cross-application impact (optional) | `inter_applications_dependencies` (or `applications_dependencies`) |
| Tagging (optional) | `manage_object_tags` |

If a function is disabled, ask your CAST admin to enable it in the MCP server profile.

## Install

Use one route only: the plugin **or** a copied `impact-analysis` folder. Using both loads the skill twice.

### Claude Code

Run each command separately inside Claude Code.

- Add the marketplace:

  ```bash
  /plugin marketplace add https://raw.githubusercontent.com/CAST-Extend/cast-ai-skills/main/official/impact-analysis-imaging/.claude-plugin/marketplace.json
  ```

- Install the plugin:

  ```bash
  /plugin install impact-analysis-imaging
  ```

Or install from a terminal in one step (Claude Code 2.1.292+):

```bash
claude plugin install impact-analysis-imaging --marketplace https://raw.githubusercontent.com/CAST-Extend/cast-ai-skills/main/official/impact-analysis-imaging/.claude-plugin/marketplace.json
```

From a terminal, plugins install for all your projects by default. For one project only, add `--scope project` to `claude plugin marketplace add` and to `claude plugin install impact-analysis-imaging@impact-analysis-imaging`. The one-step form above always adds the marketplace to your user settings.

### Antigravity

```bash
agy plugin install https://github.com/CAST-Extend/cast-ai-skills/tree/main/official/impact-analysis-imaging
```

### Other AI tools

Copy `skills/impact-analysis/` into your tool's skills folder, for example `.claude/skills/` in your project. See [Manually wire it into your project](../../README.md#option-2-manually-wire-it-into-your-project).

## Check your setup

Ask your AI tool: *"List my CAST Imaging applications."* You should get a list. If you don't, see Troubleshooting.

## Use

Ask a question:

```
What breaks if I change OrderService in MyApp?
```

Or run the skill directly: `/impact-analysis MyApp OrderService` (as a Claude Code plugin: `/impact-analysis-imaging:impact-analysis MyApp OrderService`).

## Update and uninstall

| | Claude Code | Antigravity |
|---|---|---|
| Update | `/plugin marketplace update impact-analysis-imaging` | Run the install command again |
| Uninstall | `/plugin uninstall impact-analysis-imaging`, then `/plugin marketplace remove impact-analysis-imaging` | `agy plugin uninstall impact-analysis-imaging` |

## Upgrading from an earlier version

You have an earlier version if you find `.claude/commands/impact-analysis.md`, or an `impact-analysis` skill folder with more than `SKILL.md`, in your project or in `~/.claude/`. Delete them, install one route above, restart your AI tool, then run the check above.

## Troubleshooting

- *"No CAST Imaging MCP server is available"* — no connected MCP server offers the CAST Imaging tools. Add the server (any name works) and restart your AI tool.
- Still on an old version after an update — restart your AI tool.
- *"Function 'applications' is not enabled"* — your server profile disables a function the skill needs. Ask your CAST admin to enable the functions listed under **You need**.
