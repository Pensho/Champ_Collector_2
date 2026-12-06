## One node type's place in the placement order, and the rules for where it may go.
class_name NodePlacementEntry extends Resource

@export var node_type: NodeData.Node_Type
@export var rules: Array[NodePlacementRule] = []
