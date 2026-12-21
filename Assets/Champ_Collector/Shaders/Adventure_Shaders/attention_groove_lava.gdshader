shader_type canvas_item;

// Turns a ProgressBar's bright fill into flickering fire and leaves its dark background as drawn.
// The noise is anchored to canvas pixels, so the fill reveals the fire rather than dragging it.
uniform sampler2D noise_texture : filter_linear, repeat_enable;
// Canvas pixels covered by one repeat of the noise texture.
uniform float noise_pixels = 128.0;
// Squashes the noise per axis; a y below x stretches it into tall tongues.
uniform vec2 noise_stretch = vec2(1.0);
uniform vec2 flow_velocity_a = vec2(0.0);
uniform vec2 flow_velocity_b = vec2(0.0);
// Maps heat (x, 0 = cool crust, 1 = hottest) to the fire's colour.
uniform sampler2D heat_ramp : source_color, filter_linear, repeat_disable;
uniform float heat_contrast : hint_range(0.0, 4.0) = 1.0;
// Drawn brightness above which a pixel counts as fill.
uniform float fill_threshold : hint_range(0.0, 1.0) = 0.4;

varying vec2 canvas_position;

void vertex() {
	canvas_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 noise_uv = canvas_position * noise_stretch / noise_pixels;
	float layer_a = texture(noise_texture, noise_uv + flow_velocity_a * TIME).r;
	float layer_b = texture(noise_texture, noise_uv * 1.7 + flow_velocity_b * TIME).r;
	float heat = clamp(((layer_a + layer_b) * 0.5 - 0.5) * heat_contrast + 0.5, 0.0, 1.0);
	vec3 fire = texture(heat_ramp, vec2(heat, 0.0)).rgb;
	float fill = step(fill_threshold, max(COLOR.r, max(COLOR.g, COLOR.b)));
	COLOR.rgb = mix(COLOR.rgb, fire, fill);
}
