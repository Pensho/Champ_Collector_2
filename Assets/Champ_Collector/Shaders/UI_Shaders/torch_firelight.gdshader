shader_type canvas_item;

// Lights the top of a torch from the fire burning in it.

#include "res://Assets/Champ_Collector/Shaders/UI_Shaders/firelight.gdshaderinc"

uniform float light_strength : hint_range(0.0, 4.0) = 0.0;
// How far down the light reaches, as a share of the texture's height.
uniform float light_reach : hint_range(0.01, 1.0) = 0.3;
// Torches in different places flicker apart.
uniform float phase_per_pixel = 0.0018;

varying flat float phase;

void vertex() {
	phase = MODEL_MATRIX[3].x * phase_per_pixel;
}

void fragment() {
	float falloff = 1.0 - smoothstep(0.0, light_reach, UV.y);
	COLOR.rgb = fire_lit(COLOR.rgb, falloff * light_strength * fire_flicker(phase));
}
