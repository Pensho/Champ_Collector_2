## One danger marker effect. Each field is what one stack of it adds to its node's battle.
class_name DangerEffect extends Resource

@export var display_name: String
@export_multiline var description: String
## How many stacks still add something to a node; 0 means every stack does.
@export var max_stacks: int = 0
@export var difficulty_increase: int = 0
## How far along the turn bar opponents start, in percent.
@export var opponent_head_start_percent: int = 0
## Each stack gives the team the next debuff here it does not already carry.
@export var team_debuffs: Array[Types.Debuff_Type] = []
@export var blocks_preparation: bool = false
@export var suppresses_adventure_buffs: bool = false
