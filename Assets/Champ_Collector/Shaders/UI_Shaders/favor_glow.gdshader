shader_type canvas_item;
render_mode blend_add;

// Light hugging a rectangle: full inside it, gone at the edge of the node.

uniform vec2 size = vec2(206.0, 265.0);
uniform float reach = 28.0;
uniform sampler2D flow_noise : repeat_enable;
uniform float flow_speed = 0.06;

void fragment() {
	vec2 outside = max(abs(UV - 0.5) * size - (size * 0.5 - reach), 0.0);
	float falloff = pow(max(1.0 - length(outside) / reach, 0.0), 2.6);
	float flow = texture(flow_noise, UV * 0.7 + vec2(0.0, TIME * flow_speed)).r;
	COLOR.a *= falloff * mix(0.55, 1.25, smoothstep(0.3, 0.7, flow));
}
