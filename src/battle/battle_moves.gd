class_name BattleMoves
extends Node3D
## How each action looks and sounds, and what it does when it lands.

const CAMERA_FROM: Vector3 = Vector3(0.4, 3.9, 15.4)
const CAMERA_TARGET: Vector3 = Vector3(0.6, 1.5, 0.0)
const CAMERA_VIEW: float = 31.0
const HURT: Color = Color(3.0, 1.2, 1.2)
const VOLLEY: int = 3
## How long a great slash needs to reach Amihan.
const SLASH_ARRIVES: float = 0.36
## Where the great slashes start above Magellan, and how each one tilts.
const GREAT_SLASHES: Array[Vector3] = [
	Vector3(-0.4, 2.6, 0.35), Vector3(-0.2, 0.9, -0.3), Vector3(-0.6, 1.8, 0.0)
]

var _state: BattleState
var _hud: BattleHud
var _cast: BattleCast
var _camera: CameraRig
var _said: Array[String] = []


func _init(state: BattleState, hud: BattleHud, cast: BattleCast, camera: CameraRig) -> void:
	_state = state
	_hud = hud
	_cast = cast
	_camera = camera


func home_camera(time: float) -> void:
	_camera.glide(CAMERA_FROM, CAMERA_TARGET, CAMERA_VIEW, time)


func play(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	_hud.announce(action.display_name)
	match action.id:
		&"attack":
			await _play_white_fire(actor, action, target)
		&"summon":
			await _play_summon(actor, action, target)
		&"slash":
			await _play_slash(actor, action, target)
		&"eclipse":
			await _play_eclipse(actor, action, target)
		_:
			push_error("No animation for action %s" % action.id)
			_land_hits(_state.use(actor, action, target))


## Three balls of white fire leave Amihan's staff. The last one deals the damage.
func _play_white_fire(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	_say("battle_attack")
	_cast.amihan.act(&"cast")
	Audio.play_sfx("summon", -10.0, 1.7)
	await _wait(0.4)
	var to: Vector3 = _cast.body_of(target.data.id)
	for index: int in VOLLEY:
		_throw_ball(to, 1.2 - 0.9 * index, index == VOLLEY - 1)
		await _wait(0.17)
	await _wait(0.3)
	_camera.shake(0.4)
	_land_hits(_state.use(actor, action, target))
	await _wait(0.7)
	_cast.amihan.act(&"idle")


func _throw_ball(to: Vector3, bend: float, is_last: bool) -> void:
	var ball: GPUParticles3D = Magic.white_ball(1.3 if is_last else 0.9)
	add_child(ball)
	Audio.play_sfx("white_ball", -1.0, 1.0 if is_last else 1.25)
	var from: Vector3 = _cast.staff_tip()
	var tween: Tween = create_tween()
	tween.tween_method(_bend.bind(ball, from, to, bend), 0.0, 1.0, 0.45)
	tween.tween_callback(Magic.white_burst.bind(self, to, 0.9 if is_last else 0.45))
	tween.tween_property(ball, "emitting", false, 0.0)
	tween.tween_interval(0.5)
	tween.tween_callback(ball.queue_free)


func _play_summon(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	_say("battle_summon")
	_hud.hide()
	var scene: SummonScene = SummonScene.new(_cast, _camera)
	add_child(scene)
	await scene.finished
	scene.queue_free()
	_hud.show()
	Magic.white_burst(self, _cast.body_of(target.data.id), 1.0)
	_camera.cut(CAMERA_FROM, CAMERA_TARGET, CAMERA_VIEW)
	_cast.amihan.act(&"idle")
	_land_hits(_state.use(actor, action, target))
	await _wait(1.0)


## Magellan rushes in, cuts with the greatsword and walks back.
func _play_slash(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	var magellan: SpriteActor = _cast.magellan
	_say("battle_slash")
	magellan.act(&"walk")
	await _move(magellan, _cast.actor_for(target.data.id).position + Vector3(-2.0, 0, 0.1), 0.42)
	magellan.act(&"attack")
	await _wait(0.32)
	Audio.play_sfx("slash", 2.0, 0.8)
	_camera.shake(0.5)
	_land_hits(_state.use(actor, action, target))
	await _wait(0.55)
	magellan.act(&"walk")
	await _move(magellan, BattleCast.MAGELLAN_AT, 0.6)
	magellan.act(&"idle")


## The ultimate: great dark slashes cross the whole beach.
func _play_eclipse(actor: Combatant, action: BattleAction, target: Combatant) -> void:
	var magellan: SpriteActor = _cast.magellan
	_say("battle_ultimate")
	magellan.act(&"cast")
	Audio.play_sfx("rift")
	_camera.glide(Vector3(-3.4, 1.4, 8.4), Vector3(-2.6, 1.8, 1.5), 34.0, 0.6)
	var aura: GPUParticles3D = Effects.rift(1.2)
	aura.position = magellan.position + Vector3(0, 0.05, -1.2)
	add_child(aura)
	for pulse: int in 3:
		await _wait(0.5)
		Effects.dark_burst(
			self, _cast.body_of(&"magellan") + Vector3(0, 1.2, -1.0), 0.7 + 0.3 * pulse
		)
		_camera.shake(0.2 + 0.1 * pulse)
	home_camera(0.4)
	await _wait(0.35)
	var to: Vector3 = _cast.body_of(target.data.id)
	for shape: Vector3 in GREAT_SLASHES:
		# Fast enough to finish the cut before the next one. The slash leaves on the downswing.
		magellan.act(&"attack", 1.8)
		await _wait(0.2)
		Audio.play_sfx("dark_slash", 2.0, 0.85 + 0.1 * absf(shape.z))
		var from: Vector3 = magellan.position + Vector3(shape.x + 1.0, shape.y, 0.4)
		var past: Vector3 = to + (to - from).normalized() * 3.0
		Magic.slash(self, from, past, 1.7, 0.55, shape.z)
		_camera.shake(0.6)
		var impact: Tween = create_tween()
		impact.tween_interval(SLASH_ARRIVES)
		impact.tween_callback(Effects.dark_burst.bind(self, to, 1.0))
		impact.tween_callback(_cast.actor_for(target.data.id).flash.bind(HURT))
		await _wait(0.2)
	# The damage lands together with the last slash.
	await _wait(SLASH_ARRIVES - 0.2)
	aura.emitting = false
	_land_hits(_state.use(actor, action, target))
	_camera.shake(1.0)
	await _wait(0.9)
	aura.queue_free()
	magellan.act(&"idle")


func _land_hits(hits: Array[BattleState.Hit]) -> void:
	for hit: BattleState.Hit in hits:
		var id: StringName = hit.target.data.id
		var actor: SpriteActor = _cast.actor_for(id)
		Effects.hit_sparks(self, _cast.body_of(id))
		_hud.show_damage(_cast.body_of(id), hit.damage, hit.target.data.is_hero)
		actor.flash(HURT)
		Audio.play_sfx("hurt", -4.0)
		if hit.target.is_alive():
			actor.act_once(&"hurt")
		else:
			actor.act(&"fall" if hit.target.data.is_hero else &"kneel")
	_hud.refresh()


## Each line is spoken once per battle, and never over another line.
func _say(id: String) -> void:
	if id in _said or Audio.is_speaking():
		return
	_said.append(id)
	Audio.speak(id)


func _move(node: Node3D, to: Vector3, time: float) -> void:
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(node, "position", to, time)
	await tween.finished


func _wait(time: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(time)
	await tween.finished


static func _bend(t: float, ball: Node3D, from: Vector3, to: Vector3, bend: float) -> void:
	ball.position = from.lerp(to, t) + Vector3.UP * bend * sin(t * PI)
