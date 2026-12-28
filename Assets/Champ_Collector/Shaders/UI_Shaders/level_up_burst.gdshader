shader_type canvas_item;

// Spikes flying out once from around a portrait as progress runs from 0 to 1.

uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform vec4 spike_color : source_color = vec4(0.98, 0.81, 0.43, 1.0);
uniform float spikes = 18.0;
// The portrait's edge as a share of the way to this rect's edge.
uniform float inner_radius : hint_range(0.0, 1.0) = 0.64;

void fragment() {
	vec2 point = UV * 2.0 - 1.0;
	float travel = 1.0 - pow(1.0 - progress, 3.0);
	float start = mix(inner_radius, 0.86, travel);
	float end = mix(inner_radius, 1.0, min(1.0, travel * 1.8));
	float along = (length(point) - start) / max(0.001, end - start);
	float turn = fract(atan(point.y, point.x) / TAU * spikes) - 0.5;
	float half_width = 0.2 * (1.0 - along);
	float edge = fwidth(turn) + 0.01;
	float spike = step(0.0, along) * step(along, 1.0) * (1.0 - smoothstep(half_width - edge, half_width, abs(turn)));
	COLOR = vec4(spike_color.rgb, spike_color.a * spike * (1.0 - smoothstep(0.6, 1.0, progress)));
}
