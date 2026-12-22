extends GutTest

func test_resource_fields_include_sub_resources_and_skip_paths() -> void:
	var text: String = (
			'[sub_resource type="Resource" id="1"]\n'
			+ 'name = "Inner Skill"\n'
			+ 'icon_path = "res://icon.png"\n\n'
			+ '[resource]\n'
			+ 'display_name = "Quoted \\"Brew\\""\n'
			+ 'description = "Two\nlines"\n'
			+ 'mode_name = "full_game"\n')
	assert_eq(TranslatableText.FromResourceText(text),
			PackedStringArray(["Inner Skill", "Quoted \"Brew\"", "Two\nlines"]))

func test_script_titles_and_bodies_join_their_literals() -> void:
	var source: String = (
			'\t_title = "Sea Legs"\n'
			+ '\t_body = "Single {value}."\n'
			+ '\t_body_values = {"value": 1}\n'
			+ '\t_steel._body = ("First line,\\n"\n'
			+ '\t\t\t+ " then more.")\n'
			+ '\t_body = "Joined" \\\n'
			+ '\t\t\t+ " across lines."\n'
			+ '\tp_resolver.EmitTraitText(p_owner_ID, "Avoided!", Color.WHITE)\n')
	assert_eq(TranslatableText.FromScriptSource(source),
			PackedStringArray(["Sea Legs", "Single {value}.", "First line,\n then more.", "Joined across lines.", "Avoided!"]))

func test_trait_extraction_matches_a_trait_initialised_in_game() -> void:
	var relic: TheClosedWoundRelic = TheClosedWoundRelic.new()
	relic.Init(Types.Rarity.Rare)
	assert_has(TranslatableText.FromScripts(), relic._body)

func test_scene_tab_titles_are_extracted() -> void:
	var text: String = (
			'[node name="TabBar" type="TabBar" parent="."]\n'
			+ 'tab_count = 2\n'
			+ 'tab_0/title = "Gear"\n'
			+ 'tab_1/title = "Skills"\n'
			+ 'text = "Not a tab"\n')
	assert_eq(TranslatableText.FromSceneText(text), PackedStringArray(["Gear", "Skills"]))
