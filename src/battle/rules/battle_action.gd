class_name BattleAction
extends Resource
## Something a combatant can do on its turn.

enum Kind { PHYSICAL, MAGIC, HEAL }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Kind = Kind.PHYSICAL
@export var power: float = 1.0
@export var mp_cost: int = 0
## MP the user gets back when the action resolves.
@export var mp_gain: int = 0
@export var hits_all: bool = false
## How often it works in one battle. Zero means as often as the MP allow.
@export var uses: int = 0
## How likely an enemy is to pick this action, compared with its other actions.
@export var weight: float = 1.0
