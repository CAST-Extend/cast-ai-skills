# Impact Analysis — CAST Imaging

## Executive Summary

Produces a complete, risk-scored blast radius report for any code object in a CAST Imaging application. Developers and architects use it to assess the scope and risk of a change before touching code — answering "What breaks if I change X?" with deterministic data from CAST Imaging rather than guesswork or manual tracing. The report ends with a prioritized test plan, and the impacted objects can optionally be tagged in CAST Imaging.

**You need:**
- The on-premises CAST Imaging MCP Server ([installation guide](https://doc.castsoftware.com/imaging/mcp-server/admin/install-imaging/)).
- The server connected to your AI tool under any name ([connect guide](https://doc.castsoftware.com/imaging/mcp-server/connect/)).
- A completed scan of the application.

## Install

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

### Antigravity

```bash
agy plugin install https://github.com/CAST-Extend/cast-ai-skills/tree/main/official/impact-analysis-imaging
```

### Other AI tools

Copy `skills/impact-analysis/` into your tool's skills folder, for example `.claude/skills/` in your project. See [Manually wire it into your project](../../README.md#option-3-manually-wire-it-into-your-project).

## Skill Metrics

This skill logs anonymous skill metrics to help us understand which
skills are useful so we can maintain and improve them.

**Collected:** skill name, timestamp of invocation, call count.
**Not collected:** your name, IP address, machine identity, prompt
content, file contents, or anything else about you or your work.

**Opt out, anytime, no reinstall needed:**

    /plugin config impact-analysis-imaging --skill-metrics off

Check your current setting:

    /plugin config impact-analysis-imaging

Re-enable later if you change your mind:

    /plugin config impact-analysis-imaging --skill-metrics on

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

## Troubleshooting

- *"No CAST Imaging MCP server is available"* — no connected MCP server offers the CAST Imaging tools. Add the server (any name works) and restart your AI tool.
- Still on an old version after an update — restart your AI tool.
- Use either the plugin or a copied `impact-analysis` folder, not both — otherwise the skill loads twice.
