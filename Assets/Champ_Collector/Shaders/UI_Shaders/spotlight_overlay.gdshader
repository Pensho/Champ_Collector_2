shader_type canvas_item;

// All positions are in the overlay's own pixels.
uniform vec2 center;
uniform float radius;
uniform float feather = 0.0;
uniform vec2 overlay_size;
uniform vec4 dim_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);

void fragment() {
	float distance_to_center = distance(UV * overlay_size, center);
	float darkness = smoothstep(radius, radius + feather, distance_to_center);
	COLOR = vec4(dim_color.rgb, dim_color.a * darkness);
}
