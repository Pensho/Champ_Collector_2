shader_type canvas_item;

// Ink spilling out from a shape over whatever is behind the rectangle, then lying still. The art
// inside the shape brightens; the art under the ink is stained: its darks go
// near black while its lights only dim.

const int MAXIMUM_POINTS = 32;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
// The rectangle's size and the shape's corners within it, in pixels.
uniform vec2 rect_size = vec2(100.0);
uniform vec2 outline[MAXIMUM_POINTS];
uniform int outline_count = 0;
// 0 is no ink, 1 is fully spread.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// How far the ink spreads on average; its edge varies around this.
uniform float reach = 58.0;
// Pixels between the ink edge's larger bulges.
uniform float noise_size = 30.0;
// How much the ink's edge shifts shape on its way out. It always settles into the same shape.
uniform float swirl = 0.9;
// The black the darkest art sinks to.
uniform vec4 ink_color : source_color = vec4(0.03, 0.03, 0.038, 1.0);
// The share of the art's light that gets through the ink.
uniform float light_kept : hint_range(0.0, 1.0) = 0.4;
// Above 1, darks sink further than lights.
uniform float contrast : hint_range(1.0, 3.0) = 1.25;
// How unevenly the ink lies, as thicker and thinner pools.
uniform float pooling : hint_range(0.0, 1.0) = 0.5;
// How far the art under the ink loses its color.
uniform float greying : hint_range(0.0, 1.0) = 0.75;
// The line along the ink's outer edge, and the short fade leading into it from the inside.
uniform float line_width = 1.5;
uniform float line_darkness : hint_range(0.0, 1.0) = 0.75;
uniform float edge_fade_width = 10.0;
uniform float edge_fade_darkness : hint_range(0.0, 1.0) = 0.5;
// Pixels over which the ink fades in outward from ink_start, and the brightening inward from it.
uniform float softness = 5.0;
// Where the ink's fade begins, in pixels from the shape's outline. Negative is inside it.
uniform float ink_start = -7.0;
uniform float brightness : hint_range(1.0, 2.0) = 1.3;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
			mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
			mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

float layered_noise(vec2 p) {
	return value_noise(p) * 0.55 + value_noise(p * 2.1 + vec2(7.0, 0.0)) * 0.3
			+ value_noise(p * 4.3 + vec2(0.0, 3.0)) * 0.15;
}

// Distance to the shape's outline, negative inside it.
float outline_distance(vec2 p) {
	float nearest = 1e9;
	float side = 1.0;
	int previous = outline_count - 1;
	for (int i = 0; i < outline_count; i++) {
		vec2 edge = outline[previous] - outline[i];
		vec2 to_point = p - outline[i];
		vec2 offset = to_point - edge * clamp(dot(to_point, edge) / dot(edge, edge), 0.0, 1.0);
		nearest = min(nearest, dot(offset, offset));
		bvec3 crossing = bvec3(p.y >= outline[i].y, p.y < outline[previous].y,
				edge.x * to_point.y > edge.y * to_point.x);
		if (all(crossing) || !any(crossing)) {
			side = -side;
		}
		previous = i;
	}
	return side * sqrt(nearest);
}

void fragment() {
	vec2 p = UV * rect_size;
	vec3 art = texture(screen_texture, SCREEN_UV).rgb;
	float distance_out = outline_distance(p) - ink_start;

	float shift = (1.0 - progress) * swirl;
	vec2 warp = vec2(
			layered_noise(p / (noise_size * 1.5) + vec2(shift, 0.0)),
			layered_noise(p / (noise_size * 1.5) + vec2(9.0, -shift))) - 0.5;
	float noise = layered_noise(p / noise_size + warp * 2.6);
	float inside_ink = reach * progress * (0.25 + 1.3 * noise) - distance_out;
	// Dividing by its slope turns this into pixels from the ink's edge, so the line is evenly wide.
	float slope = length(vec2(dFdx(inside_ink), dFdy(inside_ink))) / max(length(dFdx(p)), 0.0001);
	float edge_distance = inside_ink / max(slope, 0.5);

	if (distance_out < 0.0) {
		float lit = progress * smoothstep(0.0, softness, -distance_out);
		COLOR = vec4(art * mix(1.0, brightness, lit), 1.0);
	} else {
		vec3 greyed = mix(art, vec3(dot(art, vec3(0.3, 0.59, 0.11))), greying);
		float pool = layered_noise(p / (noise_size * 2.3) + vec2(20.0, 5.0));
		float fade = 1.0 - clamp(edge_distance / edge_fade_width, 0.0, 1.0);
		float line = 1.0 - smoothstep(line_width - 0.5, line_width + 1.0, edge_distance);
		float light = light_kept * (1.0 + pooling * (1.0 - 2.0 * pool))
				* (1.0 - fade * fade * edge_fade_darkness) * (1.0 - line * line_darkness);
		vec3 inked = pow(greyed, vec3(contrast)) * light + ink_color.rgb;
		float covered = smoothstep(0.0, 1.2, edge_distance) * smoothstep(0.0, softness, distance_out);
		COLOR = vec4(inked, covered);
	}
}
