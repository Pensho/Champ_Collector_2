## A gauntlet's tuning: how many fights it chains and how fast their loot budget grows.
class_name GauntletSettings extends Resource

@export var fight_count: int = 0
## Each fight after the first adds this share of the base loot budget to the one before.
@export var budget_growth: float = 0.0
