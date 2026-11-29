## One node of the tutorial's hand-authored adventure graph. Fields left at their neutral
## default fall back to what the generator would roll for that node type.
class_name TutorialAdventureNode extends Resource

@export var node_type: NodeData.Node_Type
@export var depth: int = 0
## Indices into TutorialAdventureData.authored_nodes.
@export var next_node_indices: Array[int] = []

@export var battle_variant: Context_Battle
## Null uses the adventure's combat rewards.
@export var loot_table: LootTable

## Rest Stop buff, or Gamble win buff.
@export var granted_buff: Types.Buff_Type = Types.Buff_Type.Invalid
@export var gamble_always_wins: bool = false
