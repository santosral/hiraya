# 0001: Pin a mature Godot stack

- **Status:** accepted, 2026-12-30
- **Context:** Claude does most of the development, partly unattended. New releases have less documentation and fewer examples to rely on.
- **Decision:** Godot 4.6.3 with typed GDScript, GUT 9.6.1 and gdtoolkit 4.5.0.
- **Alternatives:**
  - Godot 4.8: released on 2026-12-10, and GUT has no release for it yet.
  - C#: adds a build step, and most Godot examples use GDScript.
  - gdUnit4: capable, but refuses headless mode by default.
- **Trade-offs:** We miss 4.7 and 4.8 features. Revisit after the prototype.
