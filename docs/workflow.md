# How this game is made

Claude Code builds, and the owner decides. Automatic gates stand between the two, so that a mistake is caught by a check and not by a player.

## From idea to game

Yellow is the owner, blue is Claude, and red is a gate that can say no.

```mermaid
flowchart TD
    idea["Owner: idea or goal"]:::human --> spec["Write the spec and ask what is unclear"]:::ai
    spec --> approve{{"Owner: approve the story and scope?"}}:::human
    approve -- "change it" --> spec
    approve -- "yes" --> build["Build one small part, test first"]:::ai
    build --> verify{{"verify: format, lint, import, tests, leaks"}}:::gate
    verify -- "fail" --> build
    verify -- "pass" --> look["Bot plays the part, Claude looks at the screenshots"]:::ai
    look --> commit{{"Commit hooks: title, size, format, no forgotten file"}}:::gate
    commit -- "reject" --> build
    commit -- "pass" --> review["Code review of the part"]:::ai
    review -- "findings, or the next part" --> build
    review -- "all parts done" --> bot{{"Bot plays the whole exported game: no errors, 60 FPS"}}:::gate
    bot -- "fail" --> build
    bot -- "pass" --> judge["Claude judges the game against the references"]:::ai
    judge --> play{{"Owner: play it. Sound, feel, fun, respect"}}:::human
    play -- "change it" --> spec
    play -- "accept" --> next["Next chapter or release"]:::human
    classDef human fill:#ffd966,stroke:#7f6000,color:#000
    classDef ai fill:#cfe2f3,stroke:#1c4587,color:#000
    classDef gate fill:#f4b6b6,stroke:#990000,color:#000
```

## From error to guard

```mermaid
flowchart TD
    tool["A command fails"]:::ai --> raw["Hook writes it to artifacts/errors.jsonl"]:::ai
    found["A test, review, bot or the owner finds a bug"]:::ai --> triage
    raw --> triage{{"Could it happen again?"}}:::ai
    triage -- "no" --> ignore["Ignore it"]:::ai
    triage -- "yes" --> log["Write cause and fix in docs/error-log.md"]:::ai
    log --> can{{"Can a machine catch it?"}}:::ai
    can -- "yes" --> guard["Add a test, hook, lint rule or pinned version"]:::gate
    can -- "no" --> rule["Document it, or add a rule to CLAUDE.md"]:::ai
    guard --> harness["Every later change must pass it"]:::gate
    classDef ai fill:#cfe2f3,stroke:#1c4587,color:#000
    classDef gate fill:#f4b6b6,stroke:#990000,color:#000
```

## What is enforced, and what is only a rule

| Gate | When | Enforced by |
|---|---|---|
| Commit title, at most 200 hand-written lines, formatted scripts, no forgotten file | Every commit | Git hooks |
| `tools/verify.py` | When Claude stops with changed code | Stop hook. It sends Claude back once per stop |
| `tools/verify.py` | Before each commit | Rule only |
| A failing test first | Before new behavior | Rule only |
| `/code-review high` | After each part | Rule only |
| Bot plays the exported game | End of a goal | Rule only |
| Triage of raw errors | End of a session | Rule only |

The rules without a machine behind them are the ones that were missed: see the end of [the judgement of chapter 2](reviews/2026-12-30-llm-judge.md).

## What only the owner decides

- Story, scope and new characters, before they are built
- Sound, voices, feel, difficulty and fun
- Whether the culture is treated with respect
- Licences, publishing, and anything that costs money
- Exceptions to these rules
