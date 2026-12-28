shader_type canvas_item;

// Tightens a cloth tied at its two upper corners: the drape is flattened evenly, so it keeps
// one curve, and only the tails hanging below the ties have a length of their own.

#include "res://Assets/Champ_Collector/Shaders/UI_Shaders/firelight.gdshaderinc"

uniform float drape_length : hint_range(0.1, 1.0) = 1.0;
uniform float tail_length : hint_range(0.1, 1.0) = 1.0;
// Width of a tail, as a share of the texture.
uniform float tail_width : hint_range(0.0, 0.5) = 0.1;
// Where the drape has left the tail, as a share of the texture's height.
uniform float tail_start : hint_range(0.0, 1.0) = 0.15;

uniform float light_strength : hint_range(0.0, 4.0) = 0.0;
uniform vec2 light_reach = vec2(46.0, 150.0);
uniform vec2 cloth_size = vec2(1020.0, 384.0);
// The left fire, from the cloth's upper left corner. The right one mirrors it.
uniform vec2 fire_position = vec2(0.0, 105.0);
uniform vec2 flicker_phases = vec2(0.0, 2.0);

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	float height = UV.y / drape_length;
	float stretch = drape_length;
	if (min(UV.x, 1.0 - UV.x) < tail_width && height > tail_start) {
		height = tail_start + (UV.y - tail_start * drape_length) / tail_length;
		stretch = tail_length;
	}
	vec2 half_step = vec2(0.0, 0.25 * TEXTURE_PIXEL_SIZE.y / stretch);
	vec2 point = vec2(UV.x, height);
	vec4 cloth = 0.5 * (texture(TEXTURE, point - half_step) + texture(TEXTURE, point + half_step));
	vec2 from_fire = vec2(min(UV.x, 1.0 - UV.x), UV.y) * cloth_size - fire_position;
	float falloff = 1.0 - smoothstep(0.0, 1.0, length(from_fire / light_reach));
	float flicker = fire_flicker(UV.x < 0.5 ? flicker_phases.x : flicker_phases.y);
	cloth.rgb = fire_lit(cloth.rgb, falloff * light_strength * flicker);
	COLOR = cloth * step(height, 1.0) * tint;
}
