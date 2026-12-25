shader_type canvas_item;

// Redraws a picture as ink on whatever lies behind it: solid lines and blacks, two flat washes for
// the middle tones, and bare paper for the lights.

const int TAPS = 2;
const float TAP_SPACING = 1.5;

uniform vec4 ink_color : source_color = vec4(0.08, 0.07, 0.1, 1.0);
// How much darker than its surroundings a spot must be to become a line. Lower draws more lines.
uniform float line_threshold : hint_range(0.01, 0.3) = 0.08;
// Tones darker than this turn solid black.
uniform float black_level : hint_range(0.0, 1.0) = 0.17;
// Tones darker than these get the light wash, and the dark wash on top of it.
uniform float light_wash_level : hint_range(0.0, 1.0) = 0.54;
uniform float dark_wash_level : hint_range(0.0, 1.0) = 0.34;
uniform float light_wash : hint_range(0.0, 1.0) = 0.22;
uniform float dark_wash : hint_range(0.0, 1.0) = 0.25;
// The line around the figure's outer edge.
uniform float silhouette : hint_range(0.0, 1.0) = 1.0;

// Perceived brightness over white paper, and opacity.
vec2 tone_of(vec4 color) {
	float light = pow(max(dot(color.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.0), 1.0 / 2.2);
	return vec2(mix(1.0, light, color.a), color.a);
}

void fragment() {
	vec2 here = tone_of(texture(TEXTURE, UV));
	vec2 near = vec2(0.0);
	float near_weight = 0.0;
	float wide = 0.0;
	float wide_weight = 0.0;
	for (int x = -TAPS; x <= TAPS; x++) {
		for (int y = -TAPS; y <= TAPS; y++) {
			vec2 offset = vec2(float(x), float(y)) * TAP_SPACING;
			vec2 tone = tone_of(texture(TEXTURE, UV + offset * TEXTURE_PIXEL_SIZE));
			float squared = dot(offset, offset);
			float weight = exp(-squared / 3.4);
			near += tone * weight;
			near_weight += weight;
			weight = exp(-squared / 11.5);
			wide += tone.x * weight;
			wide_weight += weight;
		}
	}
	near /= near_weight;
	wide /= wide_weight;

	float line = smoothstep(line_threshold - 0.05, line_threshold + 0.05, wide - here.x);
	float black = 1.0 - smoothstep(black_level - 0.07, black_level + 0.07, here.x);
	float wash = light_wash * (1.0 - smoothstep(light_wash_level - 0.04, light_wash_level + 0.04, near.x))
			+ dark_wash * (1.0 - smoothstep(dark_wash_level - 0.04, dark_wash_level + 0.04, near.x));
	float edge = max(0.0, 1.0 - abs(near.y - 0.5) * 2.6) * silhouette;
	COLOR = vec4(ink_color.rgb, max(max(max(line, black), wash) * here.y, edge));
}
