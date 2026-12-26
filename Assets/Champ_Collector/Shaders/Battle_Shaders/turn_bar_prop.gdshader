shader_type canvas_item;
render_mode unshaded;

// Pulls a battle stage prop toward the turn bar path's own color.
uniform vec4 ground_color : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform vec4 stage_tint : source_color = vec4(1.0);
// How much of the prop's color on the battle stage remains.
uniform float stage_color_share : hint_range(0.0, 1.0) = 0.4;
uniform float brightness : hint_range(0.0, 4.0) = 1.75;

const vec3 LUMINANCE = vec3(0.2126, 0.7152, 0.0722);

void fragment() {
	vec4 prop = texture(TEXTURE, UV);
	vec3 ground_hue = ground_color.rgb / max(dot(ground_color.rgb, LUMINANCE), 0.001);
	vec3 grounded = ground_hue * dot(prop.rgb, LUMINANCE) * 0.55;
	COLOR = vec4(mix(grounded, prop.rgb * stage_tint.rgb, stage_color_share) * brightness, prop.a);
}
