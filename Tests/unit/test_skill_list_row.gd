extends GutTest

const TestFactory = preload("res://Tests/unit/helpers/test_factory.gd")

func test_passive_label_ungrafted_symbiote() -> void:
	var character: Character = TestFactory.make_character()
	character._role = Types.Role.Symbiote
	character._trait = CharacterTrait.new()
	character._trait._title = "Placeholder"
	character._graft = null

	assert_eq(SkillListRow.PassiveLabel(character), "Ungrafted")

func test_passive_label_grafted_symbiote_shows_graft_title() -> void:
	var character: Character = TestFactory.make_character()
	character._role = Types.Role.Symbiote
	character.ApplyGraft(GraftEffect.new())
	character._trait._title = "Spreading Rot"

	assert_eq(SkillListRow.PassiveLabel(character), "Spreading Rot")
