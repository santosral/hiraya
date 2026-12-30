class_name CombatantData
extends Resource
## The starting values of a fighter.

@export var id: StringName
@export var display_name: String
@export var is_hero: bool = false
## How large the sprite is drawn, and how high its head is.
@export var size: float = 1.0
@export var height: float = 1.9
@export var max_hp: int = 100
@export var max_mp: int = 0
@export var attack: int = 10
@export var magic: int = 10
@export var defense: int = 10
@export var spirit: int = 10
@export var speed: int = 10
@export var actions: Array[BattleAction] = []
