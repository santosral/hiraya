# 0002: Use two community Claude Code add-ons

- **Status:** accepted, 2026-12-30
- **Context:** We want Godot and pixel-art guidance for Claude. The official marketplace has none for Godot.
- **Decision:** GodotPrompter 1.19.0 as a project plugin, and a copy of Codixel (commit `604a9dc`) in `.claude/skills/`. Before installing, we read GodotPrompter's startup script, searched its skills for risky instructions, and checked Codixel's helper for network access.
- **Alternatives:**
  - godot-mcp-runtime: runs unsandboxed. A scripted playtest bot is more repeatable.
  - Pagespool plugins: aimed at pasted code, not a local project.
  - Only our own skills: more to write and maintain.
- **Trade-offs:** GodotPrompter runs a script at session start, and a fresh install may fetch a newer version. Review updates before accepting them.
