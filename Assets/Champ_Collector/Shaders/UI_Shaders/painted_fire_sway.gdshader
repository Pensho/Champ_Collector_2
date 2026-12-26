shader_type canvas_item;

// Bends the flames already painted in the texture. Use on an unoffset, uncentered Sprite2D
// whose texture is an AtlasTexture cropped to the fire.

uniform vec2 patch_size = vec2(111.0, 125.0);
uniform float sway : hint_range(0.0, 20.0) = 9.0;
uniform float stretch : hint_range(0.0, 30.0) = 12.0;
uniform float speed : hint_range(0.0, 3.0) = 1.0;
uniform float flicker : hint_range(0.0, 0.5) = 0.1;
// Sides of the moving area at the bottom, middle and top, as a share of the width.
uniform vec3 left_edge = vec3(0.02, 0.23, 0.4);
uniform vec3 right_edge = vec3(0.93, 0.93, 0.66);

varying vec2 pixel;

void vertex() {
	pixel = VERTEX;
}

float random_value(vec2 cell) {
	return fract(sin(dot(mod(cell, 289.0), vec2(12.9898, 78.233))) * 43758.5453);
}

// Smooth noise from -1 to 1.
float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 inside = smoothstep(0.0, 1.0, fract(point));
	float top = mix(random_value(cell), random_value(cell + vec2(1.0, 0.0)), inside.x);
	float bottom = mix(random_value(cell + vec2(0.0, 1.0)), random_value(cell + vec2(1.0, 1.0)), inside.x);
	return mix(top, bottom, inside.y) * 2.0 - 1.0;
}

float moving_area(float across, float height) {
	float left = mix(mix(left_edge.x, left_edge.y, smoothstep(0.2, 0.6, height)), left_edge.z, smoothstep(0.72, 0.95, height));
	float right = mix(mix(right_edge.x, right_edge.y, smoothstep(0.2, 0.5, height)), right_edge.z, smoothstep(0.5, 0.95, height));
	float sides = smoothstep(left, left + 0.08, across) * (1.0 - smoothstep(right - 0.08, right, across));
	return sides * smoothstep(0.0, 0.25, height) * (1.0 - smoothstep(0.92, 1.0, height));
}

void fragment() {
	float time = TIME * speed;
	float height = 1.0 - pixel.y / patch_size.y;
	float area = moving_area(pixel.x / patch_size.x, height);
	float sideways = 0.7 * noise(vec2(pixel.x * 0.02, pixel.y * 0.03 + time * 2.1)) + 0.3 * noise(vec2(pixel.x * 0.05 + 40.0, pixel.y * 0.07 + time * 5.6));
	float upward = 0.65 * noise(vec2(pixel.x * 0.05 + 80.0, time * 2.3)) + 0.35 * noise(vec2(pixel.x * 0.09 + 120.0, pixel.y * 0.03 + time * 4.1));
	vec2 offset = vec2(sideways * sway, upward * stretch) * area * height;
	float brightness = 1.0 + flicker * area * noise(vec2(time * 4.0, 200.5));
	COLOR.rgb = texture(TEXTURE, UV + offset * TEXTURE_PIXEL_SIZE).rgb * brightness;
	COLOR.a *= smoothstep(0.0, 0.05, area);
}
