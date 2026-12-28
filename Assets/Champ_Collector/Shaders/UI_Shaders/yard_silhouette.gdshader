shader_type canvas_item;

// Turns a champion's picture into a dark figure with its edges lit in one color.

uniform vec4 edge_color : source_color = vec4(1.0);
uniform vec4 body_tint : source_color = vec4(0.12, 0.13, 0.18, 1.0);
uniform float edge_width = 2.5;
uniform float pulse_strength = 0.25;
uniform float pulse_speed = 1.4;

void fragment() {
	vec4 picture = texture(TEXTURE, UV);
	float covered = 1.0;
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * TAU / 8.0;
		vec2 nearby = UV + vec2(cos(angle), sin(angle)) * edge_width * TEXTURE_PIXEL_SIZE;
		float inside = step(0.0, min(nearby.x, nearby.y)) * step(max(nearby.x, nearby.y), 1.0);
		covered = min(covered, texture(TEXTURE, nearby).a * inside);
	}
	float edge = (1.0 - covered) * edge_color.a;
	edge *= 1.0 - pulse_strength * (0.5 + 0.5 * sin(TIME * pulse_speed));
	vec3 body = picture.rgb * body_tint.rgb + body_tint.rgb * 0.08;
	COLOR = vec4(mix(body, edge_color.rgb, edge), COLOR.a);
}
