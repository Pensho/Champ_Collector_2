class_name ContextGamble extends Static_Context

var win_buff: Types.Buff_Type
var loss_debuff: Types.Debuff_Type
var buff_combats: int = GameBalance.ADVENTURE_GAMBLE_BUFF_COMBATS
var debuff_combats: int = GameBalance.ADVENTURE_GAMBLE_DEBUFF_COMBATS


func RollWin() -> bool:
	return randf() < 0.5
