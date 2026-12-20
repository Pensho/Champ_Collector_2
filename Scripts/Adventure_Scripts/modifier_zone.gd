## A quest's modifier over a few neighbouring nodes. The first node is its heart.
class_name ModifierZone extends RefCounted

var definition: ModifierZoneDefinition
var node_indices: Array[int] = []

func Heart() -> int:
	return node_indices[0]

func Serialize() -> Dictionary:
	return {"definition": definition.resource_path, "nodes": node_indices}

## Null when the saved definition no longer exists.
static func FromData(p_data: Dictionary) -> ModifierZone:
	var path: String = p_data.get("definition", "")
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var zone: ModifierZone = ModifierZone.new()
	zone.definition = load(path) as ModifierZoneDefinition
	for node_index: Variant in p_data.get("nodes", []):
		zone.node_indices.append(int(node_index))
	return zone if zone.definition != null and not zone.node_indices.is_empty() else null
