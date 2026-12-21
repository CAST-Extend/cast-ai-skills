# Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this plugin uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed

- Docs: list the server functions the skill needs, explain plugin scope, and add upgrade steps.
- Skill: use `all_applications` when `applications` is disabled, and `applications_dependencies` when `inter_applications_dependencies` is.

## [1.0.0] - 2026-12-15

### Added

- Claude Code plugin: install with `/plugin install impact-analysis-imaging`.
- Antigravity plugin: install with `agy plugin install` and the plugin's GitHub folder URL.

### Changed

- The skill is now one file, `skills/impact-analysis/SKILL.md`. To use it without the plugin, copy the `skills/impact-analysis/` folder.
- The skill finds the CAST Imaging MCP server under any server name, not only `imaging`.

### Removed

- The `.claude/`, `.cursor/`, `.gemini/`, `.kiro/` and `.github/` tool folders.
