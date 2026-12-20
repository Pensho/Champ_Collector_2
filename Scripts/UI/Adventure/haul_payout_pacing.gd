## Pacing of the payout reveal: how far apart items pop in and the pitch of each item's tick.
class_name HaulPayoutPacing

## p_total_seconds split across p_item_count items, but never more than p_maximum_interval apart.
static func ItemInterval(p_item_count: int, p_total_seconds: float, p_maximum_interval: float) -> float:
	if 0 >= p_item_count:
		return 0.0
	return minf(p_total_seconds / p_item_count, p_maximum_interval)

## Rises linearly across the items, so the last item always plays at p_maximum.
static func TickPitch(p_index: int, p_item_count: int, p_minimum: float, p_maximum: float) -> float:
	if 1 >= p_item_count:
		return p_maximum
	return lerpf(p_minimum, p_maximum, float(p_index) / (p_item_count - 1))
