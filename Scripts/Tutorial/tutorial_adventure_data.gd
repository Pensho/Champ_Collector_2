## The tutorial's adventure: a fixed, hand-authored graph instead of a generated one.
class_name TutorialAdventureData extends AdventureData

@export var authored_nodes: Array[TutorialAdventureNode] = []


@warning_ignore("unused_parameter") # The authored graph has no room for quest claims.
func BuildNodes(_p_unique_claims: Array[ContextUnique] = []) -> Array[NodeData]:
	return TutorialAdventureGenerator.BuildAuthoredAdventure(self)


## The first run stays gentle: one level, from halfway on.
func LevelRise(p_depth: int, p_boss_depth: int) -> int:
	return 1 if 0 < p_boss_depth and p_depth * 2 >= p_boss_depth else 0
