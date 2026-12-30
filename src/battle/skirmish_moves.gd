class_name SkirmishMoves
extends BattleMoves
## The moves of the battles on the road: Kaito's sword, Amihan's healing and the knights.

const LANGIT_AT: Vector3 = Vector3(5.6, 2.6, -1.4)
const LANGIT_SIZE: float = 0.5


func play(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	match action.id:
		&"quick_slash":
			_hud.announce(action.display_name)
			_say("skirmish_quick")
			await _rush(actor, action, target, [&"attack", 0.34, "slash", 1.25])
		&"heavy_slash":
			_hud.announce(action.display_name)
			_say("skirmish_heavy")
			await _gather_strength(actor, Color(1.6, 1.8, 2.6))
			await _rush(actor, action, target, [&"heavy", 0.42, "heavy_swing", 1.1])
		&"cut":
			_hud.announce(action.display_name)
			await _rush(actor, action, target, [&"attack", 0.4, "slash", 0.95])
		&"ember_cut":
			_hud.announce(action.display_name)
			Audio.play_sfx("flame", -2.0, 1.3)
			await _gather_strength(actor, Color(3.0, 1.7, 0.8))
			await _rush(actor, action, target, [&"attack", 0.4, "heavy_swing", 1.0])
		&"shot":
			_hud.announce(action.display_name)
			await _play_shot(actor, action, target)
		&"heal":
			_hud.announce(action.display_name)
			await _play_heal(actor, action, target)
		&"breath":
			_hud.announce(action.display_name)
			await _play_breath(actor, action)
		_:
			await super(actor, action, target)


## Runs up, strikes and jumps back. `strike` holds the animation, the time until the blade
## lands, the sound of the swing and its pitch.
func _rush(actor: Combatant, action: BattleAction, target: Combatant, strike: Array) -> void:
	var fighter: SpriteActor = _cast.actor_for(actor.key)
	var side: float = 1.0 if actor.data.is_hero else -1.0
	fighter.act(&"run")
	_step(0.11, 3)
	await _move(fighter, _cast.home_of(target.key) + Vector3(1.35 * side, 0, 0.12), 0.34)
	fighter.act(strike[0])
	await _wait(strike[1] - 0.12)
	Audio.play_sfx(strike[2], 0.0, strike[3])
	await _wait(0.12)
	Audio.play_sfx("sword_hit", 0.0, 1.15)
	_camera.shake(0.25 + 0.25 * action.power)
	_land_hits(_state.use(actor, action, target))
	await _wait(0.42)
	fighter.act(&"walk")
	_step(0.14, 2)
	await _move(fighter, _cast.home_of(actor.key), 0.34)
	fighter.act(&"idle")


func _gather_strength(actor: Combatant, glow: Color) -> void:
	_cast.actor_for(actor.key).flash(glow, 0.6)
	Effects.dust_ring(self, _cast.home_of(actor.key) + Vector3(0, 0.1, 0), 0.5)
	Audio.play_sfx("turn_ready", -8.0, 0.7)
	await _wait(0.4)


func _play_shot(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	var knight: SpriteActor = _cast.actor_for(actor.key)
	await _wait(0.25)
	knight.act_once(&"attack")
	await _wait(0.18)
	Audio.play_sfx("gunshot", 1.0)
	var muzzle: Vector3 = knight.position + Vector3(0.95, 1.05, 0.3)
	Effects.hit_sparks(self, muzzle)
	Particles.light_flash(self, muzzle, Color(1.0, 0.7, 0.35), 4.0, 4.0)
	_camera.shake(0.45)
	await _wait(0.07)
	_land_hits(_state.use(actor, action, target))
	await _wait(0.75)


func _play_heal(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	_say("skirmish_heal")
	_cast.amihan.act(&"cast")
	Audio.play_sfx("summon", -8.0, 1.4)
	await _wait(0.55)
	var light: GPUParticles3D = Magic.rising_light(0.6)
	light.position = _cast.home_of(target.key) + Vector3(0, 0.05, 0.2)
	add_child(light)
	_cast.actor_for(target.key).flash(Color(1.8, 2.4, 1.9), 0.9)
	_land_hits(_state.use(actor, action, target))
	await _wait(0.9)
	light.emitting = false
	_cast.amihan.act(&"idle")
	await _wait(0.4)
	light.queue_free()


## For one breath, Langit leaves the moonstone.
func _play_breath(actor: Combatant, action: BattleAction) -> void:
	_say("skirmish_breath")
	_cast.amihan.act(&"cast")
	Audio.play_sfx("summon", -2.0, 1.1)
	_camera.glide(Vector3(1.2, 4.2, 16.0), Vector3(1.2, 2.0, 0.0), 32.0, 0.6)
	await _wait(0.5)
	var langit: SpriteActor = SpriteActor.create("langit_hover", LANGIT_SIZE)
	langit.position = LANGIT_AT
	langit.modulate = Color(1.5, 1.6, 1.9)
	add_child(langit)
	Magic.white_burst(self, LANGIT_AT, 1.0)
	Audio.play_sfx("dragon_roar", -5.0, 1.35)
	await _wait(0.6)
	langit.act(&"breathe")
	await _wait(0.35)
	Audio.play_sfx("white_blast", 0.0, 1.15)
	var foes: Array[Combatant] = _state.targets_for(actor, action)
	for foe: Combatant in foes:
		Magic.beam(self, LANGIT_AT + Vector3(-1.1, 0.3, 0.2), _cast.body_of(foe.key), 1.0, 0.5)
	_camera.shake(0.6)
	await _wait(0.3)
	for foe: Combatant in foes:
		Magic.white_burst(self, _cast.body_of(foe.key), 1.0)
	_land_hits(_state.use(actor, action, null))
	await _wait(0.5)
	Magic.white_burst(self, LANGIT_AT, 0.8)
	langit.queue_free()
	_cast.amihan.act(&"idle")
	home_camera(0.6)
	await _wait(0.6)
