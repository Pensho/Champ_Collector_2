## The generated map as placement rules read it, while nodes are being replaced. The graph's
## shape is fixed by then, so route steps and fork merges are worked out once.
class_name NodePlacementMap extends RefCounted

var nodes: Array[NodeData]
var end_depth: int = 0
## The type being placed, for rules that judge a candidate as if it already held it.
var placing_type: NodeData.Node_Type

var _node_count_by_depth: Dictionary[int, int] = {}
# Node -> {reachable node -> fewest steps forward to it}.
var _steps_forward: Dictionary[NodeData, Dictionary] = {}
var _merges: Dictionary[NodeData, NodeData] = {}

func _init(p_nodes: Array[NodeData]) -> void:
	nodes = p_nodes
	for node in nodes:
		end_depth = maxi(end_depth, node.depth)
		_node_count_by_depth[node.depth] = _node_count_by_depth.get(node.depth, 0) + 1
		_steps_forward[node] = _StepsForwardFrom(node)
	for node in nodes:
		if node.next_node.size() > 1:
			_merges[node] = _FindMerge(node)

func IsForked(p_node: NodeData) -> bool:
	return _node_count_by_depth.get(p_node.depth, 0) > 1

func NodesOfType(p_type: NodeData.Node_Type) -> Array[NodeData]:
	return nodes.filter(func(p_node: NodeData) -> bool: return p_node.node_type == p_type)

## Steps from p_from forward to p_to along a walkable route, or -1 when none leads there.
func RouteSteps(p_from: NodeData, p_to: NodeData) -> int:
	return _steps_forward.get(p_from, {}).get(p_to, -1)

## Steps between two nodes on one route in either direction, or -1 when they share none.
func StepsBetween(p_first: NodeData, p_second: NodeData) -> int:
	var steps: int = RouteSteps(p_first, p_second)
	return steps if steps >= 0 else RouteSteps(p_second, p_first)

## Each fork's split node -> the first node all its branches reach again (null if none).
func Forks() -> Dictionary[NodeData, NodeData]:
	return _merges

## Whether some route from p_from reaches p_to without passing a node of p_type or p_blocked.
static func HasRouteAvoiding(
		p_from: NodeData, p_to: NodeData, p_type: NodeData.Node_Type, p_blocked: NodeData) -> bool:
	var frontier: Array[NodeData] = p_from.next_node.duplicate()
	var seen: Array[NodeData] = []
	while not frontier.is_empty():
		var node: NodeData = frontier.pop_back()
		if node == p_to:
			return true
		if seen.has(node) or node == p_blocked or node.node_type == p_type:
			continue
		seen.append(node)
		frontier.append_array(node.next_node)
	return false

static func _StepsForwardFrom(p_start: NodeData) -> Dictionary:
	var steps: Dictionary = {p_start: 0}
	var queue: Array[NodeData] = [p_start]
	var index: int = 0
	while index < queue.size():
		var node: NodeData = queue[index]
		for next: NodeData in node.next_node:
			if not steps.has(next):
				steps[next] = steps[node] + 1
				queue.append(next)
		index += 1
	return steps

func _FindMerge(p_split: NodeData) -> NodeData:
	var merge: NodeData = null
	for candidate: NodeData in _steps_forward[p_split.next_node[0]]:
		if merge != null and candidate.depth >= merge.depth:
			continue
		if p_split.next_node.all(func(p_next: NodeData) -> bool: return RouteSteps(p_next, candidate) >= 0):
			merge = candidate
	return merge
