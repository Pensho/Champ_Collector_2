## The tutorial's adventure: a fixed, hand-authored graph instead of a generated one.
class_name TutorialAdventureData extends AdventureData

@export var authored_nodes: Array[TutorialAdventureNode] = []


@warning_ignore("unused_parameter") # The authored graph has no room for quest claims.
func BuildNodes(_p_unique_claims: Array[ContextUnique] = []) -> Array[NodeData]:
	return TutorialAdventureGenerator.BuildAuthoredAdventure(self)
