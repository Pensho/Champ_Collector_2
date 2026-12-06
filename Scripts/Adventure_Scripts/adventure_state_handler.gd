class_name AdventureStateHandler extends Node

## Unique variants the next run places; unsaved, and filled only from the debug menu for now.
var pending_unique_claims: Array[ContextUnique] = []
var _state: AdventureState = AdventureState.new()

func Serialize() -> Dictionary:
	if not _state.is_active:
		return {}
	return _state.Serialize()

## A fresh state on every load: a slot with no run must not inherit the one in memory.
func Deserialize(p_data: Dictionary) -> void:
	_state = AdventureState.new()
	if p_data.is_empty():
		return
	_state.Deserialize(p_data)

func Reset() -> void:
	_state = AdventureState.new()

## Hands the pending claims to a starting run and clears them.
func TakePendingUniqueClaims() -> Array[ContextUnique]:
	var claims: Array[ContextUnique] = pending_unique_claims
	pending_unique_claims = []
	return claims
