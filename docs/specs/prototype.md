# Prototype: the fall of Tondo

**Status:** built, waiting for the owner's judgement

**Next:** `road-to-cainta.md` continues the story after the ending.

## Intent

In about five minutes, tell the story of `docs/lore.md` the way a classic HD-2D RPG opens: a storyteller, an invasion, a summoning, one duel and a painful ending. *Final Fantasy Resonance* is the reference for pacing and *Octopath Traveler* for the look. Characters, art and story are original.

## Player experience

1. **Title:** begin or quit.
2. **Opening, about three minutes:** the plan, the alarm, the landing, the summoning, white fire, and the meeting on the beach.
3. **Battle:** Amihan against Magellan, in turns. Attack throws white fire and restores MP. Summon spends MP on Langit.
4. **Ending, under a minute:** Magellan's great slashes defeat Amihan and Langit.
5. **Fin:** a message that this is a demo and a thank you to testers.

## Acceptance criteria

### Opening
- [x] A storyteller explains the planned attack over ships, knights and Magellan with his sword at his waist
- [x] Tondo panics and the raja calls warriors with blades and bows
- [x] Cannon fire hits the village; one ship lands and others stay at sea
- [x] Knights with swords and guns push through the warriors and burn houses
- [x] Amihan summons Langit, rides out, and white blasts destroy the ships
- [x] Magellan's dark slash misses them; they land, talk, and the duel starts
- [x] Plays without input, can be skipped, and no voice line cuts off another

### Battle
- [x] Turn order follows speed and is shown at the top
- [x] Attack throws white fire; Summon plays a scene that can be skipped and does high damage
- [x] Magellan has a sword attack and a rarer ultimate with great dark slashes
- [x] It can be won and lost, and the same seed gives the same battle

### Ending
- [x] Winning leads to the lost fight, then to a demo message; losing offers another try

### Whole game
- [x] Music, effects, voices and subtitles in every part
- [x] Every menu works with keyboard, gamepad and mouse
- [x] A bot plays the exported build from title to title with no errors, at 60 FPS

### For the owner to judge
- [ ] The look, the voices, the timing and the feel of the battle

## Out of scope

Exploration, saving, levels, items, random battles, and languages other than English.
