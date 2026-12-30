# Chapter 2: the road to Cainta

**Status:** story and scope approved by the owner on 2026-12-30. All steps are built. The owner has still to judge the points at the end.

## Intent

Turn the lost ending of `prototype.md` into the start of a journey. A stranger saves Amihan, and the player walks for the first time: one trail, a few random battles, and one town. The story stops in the town. *Octopath Traveler* is the reference for walking through an HD-2D world. Characters, art and story are original.

## Player experience

1. **Rescue, under a minute.** Continues straight from "Tondo is mine." Magellan raises his sword over Amihan. Kaito blocks it and his sword cracks. A burning house falls between them, and Kaito carries Amihan to a boat.
2. **Camp at dawn, about a minute.** Amihan wakes by the river. Langit is alive but weak, a faint light in the moonstone. Kaito gives his name and joins her. They set out for Cainta, the nearest town.
3. **Trail, three to five minutes.** The player walks through burned fields to the gate of Cainta, with random battles on the way.
4. **Cainta.** The gate opens on a calm morning. The player walks around the town, enters the guest house and the smithy, and talks to people. The town's leader has a short voiced scene, and then the demo message appears. The player can keep walking afterwards.

## Rules

### Walking
- The player moves Amihan with the keyboard or a gamepad. Kaito follows her.
- The camera follows, and stays inside the edges of the area.
- One button talks to people and opens doors. A prompt shows when it can be used.
- The menu button pauses and offers Resume and Quit to title.

### Random battles
- Only on the trail, never in the town, during dialogue or right after entering an area.
- Triggered by distance walked, with a random number generator that takes a seed. There is a minimum distance between battles.
- About three or four on one straight walk to the gate.
- One or two knights of the armada, with a sword or a musket.
- Winning returns the party to the same spot. HP and MP refill after every battle.
- Losing offers to try the same battle again or quit to the title.

### Cainta
- The time is around 1571, before Spanish rule. The main source is the 1572 account in Blair and Robertson, volume 3: about a thousand people, very tall and dense bamboo thickets, a wall, a few small culverins, and a branch of the river that divides the village in two. `docs/decisions/0009-cainta-of-1571.md` tells sources from guesses.
- It has bamboo around the wall, a bamboo bridge between the two halves, boats at a landing, small bronze cannons, bamboo and nipa houses on stilts, gardens, woven cloth and drying fish. It has no churches, Spanish buildings, modern items or tile roofs.
- Clothing follows the Boxer Codex (`docs/decisions/0011-clothing-from-the-boxer-codex.md`). The culture is treated with respect.
- The look is compared with the towns of *Final Fantasy Resonance*: lively water, dappled light, blurred plants in front, depth in layers, small props. No layout or design is copied.
- The guest house (the inn) and the smithy can be entered and left.
- At least five people can be talked to, besides the leader, who is an invented character.
- No random battle starts anywhere in the town, at its gate or indoors.

### Bodies and dragons
- Every human who is knocked out lies flat on the chest, with the face to the ground or turned aside and the weapon beside them. Magellan's kneel is not a knockout.
- All of Langit stays above the ground, in every scene.

### Party

| Fighter | Actions |
|---|---|
| Amihan | Attack: white fire, restores MP. Heal: costs MP, restores one ally's HP. Langit's Breath: a small white blast, once per battle |
| Kaito | Quick Slash: free, restores MP. Heavy Slash: costs MP, high damage |

- The full Summon is not available in this chapter. The duel with Magellan does not change.
- The player chooses a target when there is more than one.
- A fighter at 0 HP is out until the battle ends. The battle is lost when both are out.

## Build order

Each step can be played, passes `/verify` and is reviewed before the next one starts.

1. Rescue and camp
2. Walking and the trail, without battles
3. Party of two and random battles
4. Cainta and the demo message
5. Full playtest, review, judgement and a new recording

## Acceptance criteria

Everything was checked on 2026-12-30. Each proof names the test, or what was looked at.

Not every test was seen failing before its feature was written. To make up for that, 20 behaviours were removed one at a time in a copy of the game, and each removal made its test fail. One test had to be made stricter first, and one was missing.

### Story
- [x] The rescue follows the lost ending without a return to the title (`test_main.gd`)
- [x] Kaito blocks one blow and escapes; he does not defeat Magellan (`test_cinematic.gd`, screenshots)
- [x] The camp shows that Langit is weak but alive, and why they go to Cainta (screenshots)
- [x] Both scenes can be skipped, and no voice line cuts off another (`test_main.gd`, `test_cinematic.gd`)

### Walking
- [x] Amihan walks in every direction with keyboard and gamepad, and Kaito follows without getting stuck (`test_road.gd`)
- [x] Nobody can leave the area or walk through houses, trees or water (`test_road.gd`, `test_road_map.gd`)
- [x] The trail leads to the gate of Cainta (`test_road.gd`, bot)
- [x] The gate leads into the town (`test_main.gd`, bot)

### Battles
- [x] The same seed and path give the same encounters, and the minimum distance is respected (`test_encounters.gd`)
- [x] No battle starts during dialogue (`test_main.gd`)
- [x] No battle starts in the town (`test_calm.gd`: walks four times the longest encounter distance in the streets, at the gate and in both houses, and runs it in the streets)
- [x] Both heroes take turns, choose actions and targets, and can be knocked out (`test_skirmish.gd`, `test_skirmish_rules.gd`)
- [x] Heal never goes above full HP, and Langit's Breath works once per battle (`test_skirmish_rules.gd`)
- [x] Simulated battles show that sensible play wins and that careless play can lose (`test_skirmish_rules.gd`: 100 of 100 sensible; 22 to 56 of 100 careless against two knights)
- [x] After a win the party is back on the same spot with full HP and MP (`test_main.gd`)

### Town
- [x] The guest house and the smithy can be entered and left, and Kaito comes along (`test_calm.gd`, bot, screenshots)
- [x] At least five people can be talked to, besides the leader (`test_town.gd`, `test_town_tour.gd`: five in the streets and one in each house)
- [x] Nobody walks through houses or water, and the bridge joins the two halves (`test_town.gd`, `test_town_map.gd`)
- [x] The leader shows the demo message, which no longer appears after the duel; walking works afterwards (`test_main.gd`, bot)
- [x] Nothing in the town suggests an exit or quest that does not exist (`test_town.gd` checks every line of the talks, the film and the demo message for such words, and that only the two houses open)

### Whole game
- [x] Music, effects and subtitles in every part so far; voices in the rescue and the camp
- [x] The same in the town, with voices in the leader's scene (bot, recording)
- [x] Kaito uses the shared base sprite design and was compared with the references (`tools/compare_sprites.py`)
- [x] The townspeople do too (`tools/compare_sprites.py`)
- [x] A bot plays the exported build from the title to the gate with no errors, at 74 FPS or more
- [x] It does so up to the final demo message in the town (`tools/playtest.py --build`: through both houses to the message, then walks on, 74 FPS or more in every part)

### Flaws from the first three steps
- [x] No part of Langit is ever below the ground (`test_langit.gd`, before and after images)
- [x] Everyone who is knocked out lies on the chest (`test_fallen.gd`, before and after images. No Resonance or Octopath picture of a knocked-out character was found, so the pose follows the owner's description)

### For the owner to judge
- [ ] Kaito's look and voice, how walking feels, how often battles start, and how hard they are

## Out of scope

Levels, money, items, shops, saving, a world map, quests, repairing Kaito's sword, restoring Langit, mouse movement, and languages other than English.
