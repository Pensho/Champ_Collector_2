shader_type canvas_item;
render_mode unshaded;

// How brightly the seed glows: 0 rests dark, 1 is fully lit.
uniform float glow : hint_range(0.0, 1.0) = 0.0;
// How far the roots close around the seed.
uniform float grip : hint_range(0.0, 1.0) = 0.0;
// Scaled here because the interface rounds a scaled control to whole pixels, which jitters.
uniform float breath_growth : hint_range(0.0, 0.5) = 0.1;
uniform float breath_seconds : hint_range(0.5, 10.0) = 3.0;
uniform vec2 seed_center = vec2(0.507, 0.48);
uniform float root_reach : hint_range(0.0, 0.7) = 0.48;
uniform float heartbeat_speed : hint_range(0.0, 10.0) = 3.5;
uniform float heartbeat_strength : hint_range(0.0, 1.0) = 0.35;

void vertex() {
	vec2 center = 0.5 / TEXTURE_PIXEL_SIZE;
	float breath = 0.5 - 0.5 * cos(TIME * TAU / breath_seconds);
	VERTEX = center + (VERTEX - center) * (1.0 + breath_growth * breath);
}

void fragment() {
	vec2 from_seed = UV - seed_center;
	float distance_to_seed = length(from_seed);
	float pull = max(0.0, 1.0 - distance_to_seed / root_reach);
	vec4 roots = texture(TEXTURE, seed_center + from_seed * (1.0 + grip * 0.45 * pull));

	// The seed is the only strongly red part of the picture. Compared in display values.
	vec3 shown = pow(max(roots.rgb, vec3(0.0)), vec3(1.0 / 2.2));
	float seed = clamp((shown.r - 1.7 * max(shown.g, shown.b) - 0.06) / 0.16, 0.0, 1.0);
	float spill = pow(max(0.0, 1.0 - distance_to_seed / 0.36), 1.5) * (1.0 - seed);

	float beat = glow * (1.0 - heartbeat_strength * (0.5 + 0.5 * sin(TIME * heartbeat_speed)));
	shown *= 1.0 - 0.25 * seed * (1.0 - beat);
	shown += beat * seed * vec3(0.43, 0.15, 0.07);
	shown += beat * spill * vec3(0.54 * shown.r, 0.1 * shown.g, 0.0);
	COLOR = vec4(pow(min(shown, vec3(1.0)), vec3(2.2)), roots.a);
}
