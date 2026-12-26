shader_type canvas_item;
render_mode unshaded;

// 1 is fully lit, less for a spool standing further back.
uniform float light : hint_range(0.0, 1.0) = 1.0;
uniform vec4 thread_color : source_color = vec4(1.0);
// How much the loose thread end sways: 0 hangs still.
uniform float sway : hint_range(0.0, 1.0) = 0.0;
uniform float sway_speed : hint_range(0.0, 10.0) = 4.0;
uniform float sway_pixels : hint_range(0.0, 10.0) = 5.0;

// Where things are in the picture, in its own pixels.
const float UPPER_DISC_BOTTOM = 24.0;
const vec2 LOOSE_END_START = vec2(58.0, 98.0);
const vec3 HIDDEN_WOOD = vec3(0.06, 0.065, 0.07);

vec3 to_display(vec3 color) {
	return pow(max(color, vec3(0.0)), vec3(1.0 / 2.2));
}

// The thread is pale gray, the wood is brown.
float thread_share(vec3 shown) {
	return clamp((0.19 - (shown.r - shown.b)) / 0.07, 0.0, 1.0);
}

bool is_pale(vec3 shown) {
	return shown.g > 0.27 && thread_share(shown) > 0.5;
}

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	vec4 spool = texture(TEXTURE, UV);
	vec3 shown = to_display(spool.rgb);

	if (sway > 0.0 && pixel.x > LOOSE_END_START.x && pixel.y > LOOSE_END_START.y) {
		float drop = (pixel.y - LOOSE_END_START.y) / (1.0 / TEXTURE_PIXEL_SIZE.y - LOOSE_END_START.y);
		float shift = sway * sway_pixels * pow(drop, 1.5) * (0.5 - 0.5 * cos(TIME * sway_speed));
		vec2 moved_uv = UV + vec2(shift * TEXTURE_PIXEL_SIZE.x, 0.0);
		vec4 moved = texture(TEXTURE, moved_uv);
		moved.a *= step(moved_uv.x, 1.0);
		vec3 moved_shown = to_display(moved.rgb);
		bool on_disc = pixel.y < 114.0 - 0.045 * pow(max(pixel.x - 66.0, 0.0), 2.0);
		if (!on_disc || (moved.a > 0.5 && is_pale(moved_shown))) {
			spool.a = moved.a;
			shown = moved_shown;
		} else if (is_pale(shown)) {
			shown = HIDDEN_WOOD;
		}
	}

	float tinted = pixel.y > UPPER_DISC_BOTTOM ? thread_share(shown) : 0.0;
	shown = mix(shown, shown / 0.8 * to_display(thread_color.rgb), tinted);
	shown *= light;
	COLOR = vec4(pow(min(shown, vec3(1.0)), vec3(2.2)), spool.a);
}
