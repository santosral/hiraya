# 0003: Generate voices locally with Kokoro

- **Status:** accepted, 2026-12-30
- **Context:** The cinematic needs voices from free, open source tools.
- **Decision:** Kokoro 0.9.4 generates voice files ahead of time. PyTorch is pinned to 2.8 and Transformers to 4.x.
- **Alternatives:**
  - ElevenLabs: ruled out by the project owner.
  - Chatterbox: more expressive, but no longer supported by its makers.
  - Generating speech while the game runs: unnecessary for fixed lines.
- **Trade-offs:** Strong emotion may sound flat. Use CC0 recordings for shouts, and consider Chatterbox if the dialogue does not work.
