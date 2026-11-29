## The tutorial's adventure: a fixed, hand-authored graph instead of a generated one.
class_name TutorialAdventureData extends AdventureData

@export var authored_nodes: Array[TutorialAdventureNode] = []


func BuildNodes() -> Array[NodeData]:
	return TutorialAdventureGenerator.BuildAuthoredAdventure(self)
