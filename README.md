# CAST AI Skills

A collection of skills and plugins built on CAST Software's AI capabilities —
official skills built by CAST, alongside skills contributed by the community.
Each skill queries live data from your CAST environment — not just the code
in front of it — to do its work.

> **New here?** Browse **[`official/`](official/)** for skills built and
> maintained by CAST, or **[`community/`](community/)** for skills shared by
> the community — pick what fits your use case. Built something of your own?
> [Contributions are welcome](.github/CONTRIBUTING.md).

Looking for something simpler — just copy-paste, no setup? See
[CAST AI Prompts](https://cast-extend.github.io/cast-prompt-library/).

## Repository structure

See [`official/`](official/) for skills built and maintained by CAST.

See [`community/`](community/) for skills contributed by the community.
Not reviewed or maintained by CAST — use at your own discretion. Have one to
share? [Contribute it](.github/CONTRIBUTING.md).

## Using a skill

**Before you start:**
- Connect the CAST Imaging MCP server to your AI tool. Any server name works. See the [setup guides](official/README.md#setup-guides).
- Make sure your application has been scanned.

### Option 1: Install as a plugin (recommended)

Official skills install as plugins on supported platforms. Claude Code is shown
below as an example.

**Other platforms:** each skill's folder under [`official/`](official/) has a
README with the command for each supported platform, for example
[Impact Analysis](official/impact-analysis-imaging/README.md#install).

**Install.** Run each command separately inside Claude Code:

```
/plugin marketplace add https://raw.githubusercontent.com/CAST-Extend/cast-ai-skills/main/official/impact-analysis-imaging/.claude-plugin/marketplace.json
```

```
/plugin install impact-analysis-imaging
```

**Use.** Start a new chat and ask:

```
What breaks if I change <object name> in <application name>?
```

### Option 2: Using an AI prompt to install

No plugin support in your tool? Let your AI tool copy the skill in for you: no
cloning, no copying folders by hand.

**Install.** Open your project and paste this into your AI tool's agent
chat:

```
Install the CAST impact-analysis skill for this tool from https://github.com/CAST-Extend/cast-ai-skills. Copy only the folder official/impact-analysis-imaging/skills/impact-analysis into this project's skills folder for this tool (for example .claude/skills, .gemini/skills, or .agents/skills for Codex), so the result is <skills folder>/impact-analysis/SKILL.md. First check for an earlier install: any other impact-analysis skill, command, prompt, rule or steering file. If you find any, list them and ask me before removing or replacing anything. Don't overwrite existing files or settings without asking.
```

Expect approval prompts: your tool needs permission to download from GitHub and to write into its skills folder (`.claude/` for Claude Code).

**Use.** Start a new chat and ask:

```
What breaks if I change <object name> in <application name>?
```

This depends on your assistant being able to browse the link live and
write files into your project — if it can't, use "Manually wire it into
your project" below instead. Each official skill is a single
`skills/<skill-name>/` folder, so there's nothing else for the assistant to
fetch.

### Option 3: Manually wire it into your project

1. Clone this repo (or download it as a ZIP) — anywhere on your machine, it
   doesn't need to sit near your own project.
2. Browse [`official/`](official/) for the skill that fits your use case,
   and check its README for prerequisites.
3. Copy the folder inside the skill's `skills/` folder into your tool's
   skills folder in your project (merge — don't replace — if it already
   exists):

   | Your tool      | Copy from the skill            | To your project                  |
   |----------------|--------------------------------|----------------------------------|
   | Claude Code    | `skills/<skill-name>/`         | `.claude/skills/<skill-name>/`   |
   | GitHub Copilot | `skills/<skill-name>/`         | `.github/skills/<skill-name>/`   |
   | Cursor         | `skills/<skill-name>/`         | `.cursor/skills/<skill-name>/`   |
   | Gemini CLI     | `skills/<skill-name>/`         | `.gemini/skills/<skill-name>/`   |
   | Kiro           | `skills/<skill-name>/`         | `.kiro/skills/<skill-name>/`     |

   For example, copying `official/impact-analysis-imaging/skills/impact-analysis/`
   into a Claude Code project that already has another skill:

   | Before (your project) | After (your project) |
   |---|---|
   | `my-project/` | `my-project/` |
   | `├── src/` | `├── src/` |
   | `├── package.json` | `├── package.json` |
   | `└── .claude/` | `└── .claude/` |
   | `    └── skills/` | `    └── skills/` |
   | `        └── some-other-skill/` | `        ├── some-other-skill/` |
   | `            └── SKILL.md` | `        │   └── SKILL.md` |
   | | `        └── impact-analysis/` |
   | | `            └── SKILL.md` |

   Only the new `impact-analysis` folder is added — everything already
   there (`some-other-skill`, and anything else in `.claude/`) stays as-is.
   To use a skill in every project with Claude Code, copy it into
   `~/.claude/skills/` instead.

   Community skills have their own layouts — follow the install steps in the
   skill's README.
4. Use it in your tool as you normally would — check the skill's own README
   if it needs a specific trigger phrase or command.

### Option 4: No IDE handy? Copy and paste directly

Open a skill's workflow file — `skills/<name>/SKILL.md` for official skills,
`skills/<name>.md` for community skills — and paste it directly into any
chat with CAST Imaging MCP access.

Working on something more experimental — hosted agents, multi-step
workflows? CAST AI Lab is our gated R&D preview. Reach out to
m.yin@castsoftware.com for early access.

## Skill layout

Official skills (`official/<skill-name>/`):

| Path | Contains |
|---|---|
| `README.md` | Standardized description (see template in `.github/CONTRIBUTING.md`) |
| `skills/<skill-name>/SKILL.md` | The skill |
| `.claude-plugin/` | Claude Code plugin files, when the skill is published as a plugin |
| `CHANGELOG.md` | Release history |
| `LICENSE` | License |

Community skills (`community/<skill-name>/`) usually follow this layout:

| Path | Contains |
|---|---|
| `README.md` | Standardized description (see template in `.github/CONTRIBUTING.md`) |
| `skills/` | Canonical copy of the workflow, for reading or pasting directly |
| `.claude/` | Claude Code adapter |
| `.github/` | GitHub Copilot adapter |
| `.cursor/` | Cursor adapter |
| `.gemini/` | Gemini Code Assist adapter |
| `.kiro/` | Kiro adapter |

Not every skill supports every provider — check the skill's README for its
available adapters. Where a skill's adapters are self-contained (check its
README's "Package Contents"), each tool folder works on its own — the
`skills/` folder is a readable reference copy, not something you also need
to copy alongside it. For where each of these folders maps to on your own
machine — project-level or global — see
[`.github/folder-structure-mapping.md`](.github/folder-structure-mapping.md).

## Contributing

See [CONTRIBUTING.md](.github/CONTRIBUTING.md).

## Questions or want a skill that doesn't exist yet?

Check [Discussions](https://github.com/CAST-Extend/cast-ai-skills/discussions) — ask a question, or post what
you're trying to do and see if someone's solved it or wants to pick it up.

## Questions

For any question, contact m.yin@castsoftware.com.

## License

[MIT](LICENSE)
