shader_type canvas_item;
render_mode unshaded;

#include "res://Assets/Champ_Collector/Shaders/Character_Shaders/targeting_help_pulse.gdshaderinc"

const int SECTIONS = 5;

uniform vec4 ground_color : source_color = vec4(0.5, 0.5, 0.5, 1.0);
// Alpha is how strongly a zone colors its section's ground.
uniform vec4 zone_colors[5] : source_color;
uniform float highlights[5];
uniform int hovered_section = -1;

uniform vec2 path_size = vec2(1160.0, 108.0);
uniform vec2 sections_span = vec2(30.0, 1130.0);
uniform float top_edge = 16.0;
uniform float bottom_edge = 96.0;
uniform float edge_winding : hint_range(0.0, 10.0) = 4.5;
uniform float border_winding : hint_range(0.0, 30.0) = 5.5;
uniform float border_width : hint_range(0.0, 6.0) = 2.8;
uniform float end_inset : hint_range(0.0, 40.0) = 8.0;
uniform float end_raggedness : hint_range(0.0, 10.0) = 4.0;
uniform float corner_radius : hint_range(0.0, 50.0) = 26.0;
uniform float outline_width : hint_range(0.0, 6.0) = 2.5;
uniform float gouge_strength : hint_range(0.0, 1.0) = 0.22;
uniform float gouge_reach : hint_range(0.0, 40.0) = 13.0;

float random_value(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 inside = smoothstep(0.0, 1.0, fract(point));
	float top = mix(random_value(cell), random_value(cell + vec2(1.0, 0.0)), inside.x);
	float bottom = mix(random_value(cell + vec2(0.0, 1.0)), random_value(cell + vec2(1.0, 1.0)), inside.x);
	return mix(top, bottom, inside.y) * 2.0 - 1.0;
}

float winding(float along, float seed) {
	return (0.7 * noise(vec2(along * 0.018, seed)) + 0.3 * noise(vec2(along * 0.07, seed + 5.0))) * edge_winding;
}

float ragged_end(float across, float seed) {
	return end_inset + (noise(vec2(across * 0.07, seed)) + 0.5 * noise(vec2(across * 0.23, seed + 2.0))) * end_raggedness;
}

float border_offset(float across, float border) {
	return (sin(across * 0.052 + border * 2.3) + 0.3 * sin(across * 0.15 + border * 4.1)) * border_winding;
}

void fragment() {
	vec2 pixel = UV * path_size;
	float below_top = pixel.y - (top_edge + winding(pixel.x, 3.5));
	float above_bottom = bottom_edge + winding(pixel.x, 11.5) - pixel.y;
	float depth = min(below_top, above_bottom);
	float from_end = min(
			pixel.x - ragged_end(pixel.y, 31.5), path_size.x - ragged_end(pixel.y, 41.5) - pixel.x);
	if (max(depth, from_end) < corner_radius) {
		depth = corner_radius - length(corner_radius - vec2(depth, from_end));
	} else {
		depth = min(depth, from_end);
	}

	float section_width = (sections_span.y - sections_span.x) / float(SECTIONS);
	float border = clamp(round((pixel.x - sections_span.x) / section_width), 1.0, float(SECTIONS - 1));
	float past_border = pixel.x - sections_span.x - border * section_width - border_offset(pixel.y, border);
	int section = int(border) - (past_border < 0.0 ? 1 : 0);

	vec3 color = mix(ground_color.rgb, zone_colors[section].rgb, zone_colors[section].a);

	// Carved strokes stay near the edges, so the middle is calm behind characters and effects.
	float stroke = step(0.35, noise(vec2(pixel.x * 0.045, floor(pixel.y / 2.5) * 3.7)));
	color *= 1.0 - gouge_strength * stroke * step(depth, gouge_reach);
	color *= mix(0.5, 1.0, step(5.0, below_top));
	color *= mix(1.35, 1.0, step(4.5, above_bottom));

	if (section == hovered_section) {
		color *= 1.25;
	}
	color = mix(color, vec3(1.0), highlights[section] * targeting_help_pulse(TIME));

	// Measured across the line, so its slanted stretches stay as wide as the upright ones.
	float slope = border_offset(pixel.y + 0.5, border) - border_offset(pixel.y - 0.5, border);
	float from_border = abs(past_border) / sqrt(1.0 + slope * slope);
	color = mix(ground_color.rgb * 0.22, color, smoothstep(-0.5, 0.5, from_border - border_width * 0.5));

	color = mix(ground_color.rgb * 0.08, color, smoothstep(outline_width - 0.5, outline_width + 0.5, depth));
	COLOR = vec4(color, smoothstep(-0.5, 0.5, depth) * COLOR.a);
}
