## A Gamble that always wins, while the panel still presents it as a normal 50/50.
class_name TutorialGamble extends ContextGamble


static func From(p_gamble: ContextGamble) -> TutorialGamble:
	var rigged: TutorialGamble = TutorialGamble.new()
	rigged.win_buff = p_gamble.win_buff
	rigged.loss_debuff = p_gamble.loss_debuff
	rigged.buff_combats = p_gamble.buff_combats
	rigged.debuff_combats = p_gamble.debuff_combats
	return rigged


func RollWin() -> bool:
	return true
