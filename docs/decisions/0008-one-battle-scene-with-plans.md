# 0008: One battle scene, described by a plan

- **Status:** accepted. Extends the battle of 0005 and 0006.
- **Context:** The battle was written for one duel: two fighters, fixed places, Magellan's moves. The road needs two heroes, one or two knights, another place, other music and other moves.
- **Decision:** `Battle` stays the only battle scene. A `BattlePlan` tells it who fights, where they stand, and which place, music, lines and moves to use. The duel is the default plan and the road uses `SkirmishPlan`. Fighters are found by a key that is unique in the battle, so two knights of the same kind can stand side by side.
- **Alternatives:** A second battle scene for the road (turns, menus and endings would exist twice). Plans as `.tres` files (they would need to hold code for moves and places; fighters and actions already are `.tres` files).
- **Trade-offs:** A change to `Battle` now touches both kinds of battle, so both have their own scene tests. Look at it again when a third kind of battle needs its own rules, such as fleeing.
