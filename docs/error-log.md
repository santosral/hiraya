# Error log

Failures worth learning from, newest first. Raw failures are in `artifacts/errors.jsonl`, which is local only.

**Status** is one of:

- **open:** not solved yet
- **guarded:** a check, pin or hook now prevents or catches it
- **documented:** written down, because a guard is not worth it

## 2026-12-31: A command would have run web text as code

- **Error:** a search for other projects ended in `| . /dev/stdin`, which runs the search results as shell commands
- **Cause:** a slip while joining several commands into one.
- **Fix:** Claude Code's permission check blocked it before it ran. The pages were read with the web tools instead.
- **Status:** documented. Never send downloaded text to a shell or an interpreter; save it, or read it with a web tool.

## 2026-12-30: The bot's tour of Cainta failed on slow frames

- **Error:** `test_town_tour.gd` missed the innkeeper in 2 of 6 runs while the computer was busy
- **Cause:** two at once. The bot steered once a frame, so it overshot when frames were slow. And a press at a door also counted for the place behind it, which sent her straight out again. Players who tap twice had the second problem too.
- **Fix:** the bot steers in every physics step, and a place listens only once it has faded in (`Stroll.listens()`).
- **Status:** guarded by `test_main.gd`; the tour passes at 14, 20, 30 and 60 frames a second. To repeat a flaky test, run Godot with `--max-fps 14`.

## 2026-12-30: Ticks that said more than their tests checked

- **Error:** the spec said that Kaito comes along into the houses and that nothing suggests a quest. No test looked for him there, and only the talks in the streets were read.
- **Cause:** the tick was judged by the name of the test, not by what it checks.
- **Fix:** the tests now check Kaito in both houses, every line in the town and the film, and every prompt. Then 20 behaviors were broken on purpose in a copy of the project, and a test noticed each one.
- **Status:** documented. Before ticking an item, break it and see its test fail.

## 2026-12-30: Running tests side by side made them slower

- **Error:** `verify` took 5 min 45 s instead of 2 min 55 s
- **Cause:** GUT's `-gtest` adds a file to the folders in `.gutconfig.json` instead of replacing them, so each of the 15 processes ran every test.
- **Fix:** `tools/verify.py` uses `-gselect` and `-gdir`. It takes about 55 seconds.
- **Status:** guarded, `verify` prints the time of each check

## 2026-12-30: Short test runs reported leaked sounds

- **Error:** `Leaked instance: AudioStreamPlaybackWAV` after tests that passed
- **Cause:** the audio thread needs a moment to let go of the last sounds, and a short run quits before that.
- **Fix:** `tests/after_all_tests.gd` silences the audio and waits half a second.
- **Status:** guarded, it runs after every test process

## 2026-12-30: Tests that were too hasty

- **Error:** the test of the gate failed in 2 of 3 runs, and the first test of running measured a walk
- **Cause:** at ten times the speed, dozens of physics steps pass before Godot reads an input event, and Amihan slides on after the button is released.
- **Fix:** wait two process frames after an input event, and wait until she stands still.
- **Status:** documented. Repeat a new test that uses input at least five times.

## 2026-12-30: Footsteps played twice in a turn

- **Error:** two steps at once when Amihan turned just as a foot landed
- **Cause:** a new animation that continues on the same frame sends `frame_changed` again.
- **Fix:** the same foot never sounds twice in a row. Found by `/code-review`.
- **Status:** guarded by `tests/scene/test_audio.gd`

## 2026-12-30: Nobody spoke in the exported game

- **Error:** talking to anyone, on the road or in Cainta, did nothing in the exported game. From the project it worked.
- **Cause:** `@export var lines: PackedStringArray = []`. With that default value, Godot 4.6.3 writes the array empty when it converts `.tres` files for the export. We do not know why. The bot missed it on the road because it counted its own button presses, not talks.
- **Fix:** no default value.
- **Status:** guarded by `test_exported_data.gd`. The bot counts only talks that start, and `tools/playtest.py --build` deletes `.godot/exported` first, because Godot reuses old converted files.

## 2026-12-30: Checks that did not check

- **Error:** the pre-commit hook accepted unformatted scripts, the bot was cut off before it could say where it was stuck, and one commit was pushed although `verify` had failed on its time limit
- **Cause:** `gdformat --check -` always succeeds, the time limit in `tools/playtest.py` was shorter than the bot's own, and the commit command did not depend on the result of `verify`.
- **Fix:** the hook compares the formatter's output, and the limit is longer than the bot's.
- **Status:** the first two are guarded. Try every new guard on something bad before trusting it, and join `verify` and `git commit` with `&&`.

## 2026-12-30: A commit that worked only on this PC

- **Error:** a commit used the class `Door`, but `door.gd` arrived three commits later, so a fresh clone of it would not start
- **Cause:** the checks run on the working folder, where the forgotten file exists.
- **Fix:** put the commits in the right order before the first push.
- **Status:** guarded, the pre-commit hook runs `tools/check_commit_alone.py`, which rejects such a commit and unformatted scripts

## 2026-12-30: One animation leaked into the next

- **Error:** a new render drew Amihan's attack lying on the ground
- **Cause:** the sprite renderer used one material for all animations, and `attack` came after `fall`.
- **Fix:** each animation gets a new material.
- **Status:** guarded by the renderer itself

## 2026-12-30: Bodies and tails in the wrong place

- **Error:** the ground cut off Langit's tail, fallen people lay on their backs or crouched, and two people floated in front of their boat
- **Cause:** each was built without a close look at the finished shot. A new pose also changed an older scene that used it.
- **Fix:** corrected all of them.
- **Status:** guarded by `test_langit.gd` and `test_fallen.gd`; the boat is documented only. When a sprite changes, look at every scene that uses it.

## 2026-12-30: A test that never ended

- **Error:** the test of the town plan hung
- **Cause:** it made an assertion for each of thousands of spots, and GUT keeps them all.
- **Fix:** collect what is wrong in a list and assert once that it is empty.
- **Status:** guarded, `verify` stops after three minutes

## 2026-12-30: Tests that could not fail

- **Error:** the test for returning to the same spot passed with that feature removed, and no test skipped the rescue
- **Cause:** the test compared a saved value with itself. Some tests were written together with the code, so nobody saw them fail.
- **Fix:** made both checks strict, and removed each behaviour once to see its test fail.
- **Status:** open. Nothing enforces a failing test first; removing the behaviour afterwards is the fallback.

## 2026-12-30: Every press opened another menu at the gate

- **Error:** the "Fin" screen could not be left; each press put a new copy on top
- **Cause:** the road went on listening for the talk button behind the menu.
- **Fix:** the road stops listening as soon as the party leaves it.
- **Status:** guarded by `test_main.gd`, which leaves the screen with a button press

## 2026-12-30: Kaito fell far behind

- **Error:** Kaito stopped up to 5 units behind Amihan instead of 1.3
- **Cause:** he counted her footsteps as if they were all the same length, which is wrong when a step takes longer.
- **Fix:** he measures the way along her footsteps.
- **Status:** guarded by `test_road.gd`, which also checks which way he faces

## 2026-12-30: The bot talked to one person forever

- **Error:** a playtest never reached the gate
- **Cause:** after a talk the bot stood next to the same person, and talked again.
- **Fix:** it talks to each person once.
- **Status:** guarded by the bot's time limit

## 2026-12-30: A recording that stopped halfway

- **Error:** the movie ended in the battle, followed by dozens of `Unreferenced static string` errors
- **Cause:** `--write-movie` needs about 15 minutes for the whole game, and the command had a 10 minute limit.
- **Fix:** record in the background without a time limit, and check that the bot printed PASS.
- **Status:** documented

## 2026-12-30: Skipping a scene left it half done

- **Error:** skipping the ending showed "Fin" over an unfinished fight, and skipping the summon put the damage number off screen
- **Cause:** both skips stopped the clock but left the camera and running tweens where they were.
- **Fix:** a skipped film jumps to its last act, and `CameraRig.cut` moves the camera at once.
- **Status:** guarded by `test_main.gd` and `test_battle.gd`, which skip in the middle

## 2026-12-30: Repeated attacks did not swing

- **Error:** Magellan stood still during some of his great slashes
- **Cause:** `AnimatedSprite3D.play()` does nothing while the same animation is still playing.
- **Fix:** `SpriteActor.act()` restarts animations that do not loop.
- **Status:** guarded by `test_sprite_actor.gd`

## 2026-12-30: Voice tool called a function that did not exist

- **Error:** `make_voices.py` called `save_stamps`, which was never defined
- **Cause:** nothing checked the Python tools before they ran.
- **Fix:** defined it, and added Ruff.
- **Status:** guarded, `verify` lints `tools/`

## 2026-12-30: Script errors hidden in unused files

- **Error:** `verify` passed with an untyped script in `src/`
- **Cause:** Godot compiles a script only when something loads it.
- **Fix:** a test loads every script in `src/`.
- **Status:** guarded by `tests/unit/test_scripts.gd`

## 2026-12-30: Resources still in use after quitting

- **Error:** `9 resources still in use at exit`, in some runs only
- **Cause:** the audio thread still held the music when the game quit in the middle of a song.
- **Fix:** every way out goes through `Main.quit()`, which silences the audio first and waits a moment.
- **Status:** guarded, `tools/playtest.py` fails on any error the game prints

## 2026-12-30: Freed nodes leak what a paused `await` holds

- **Error:** `16 resources still in use at exit`
- **Cause:** Godot 4.6.3 does not release the local variables of a coroutine when its node is freed first. A five-line project shows the same.
- **Fix:** the game never leaves a battle midway, and tests let each battle finish (`tests/support/battle_driver.gd`).
- **Status:** guarded, `verify` fails on any leaked object

## 2026-12-30: Gamepad could not confirm or cancel

- **Error:** A and B did nothing in menus
- **Cause:** Godot's default `ui_accept` and `ui_cancel` have keyboard keys only.
- **Fix:** added both buttons in `project.godot`.
- **Status:** guarded by `tests/scene/test_main.gd`

## 2026-12-30: Kokoro crashed on import

- **Error:** `module 'torch.jit' has no attribute 'script'`
- **Cause:** Kokoro does not limit its PyTorch version, so uv chose 2.16, which removed that function.
- **Fix:** pinned PyTorch 2.8 and Transformers 4.x.
- **Status:** guarded by `pyproject.toml` and `uv.lock`

## 2026-12-30: `unzip` not found

- **Error:** `unzip: command not found`
- **Cause:** Git Bash on this PC does not include it.
- **Fix:** use `/c/Windows/System32/tar.exe -xf`, which also opens zip files.
- **Status:** documented
