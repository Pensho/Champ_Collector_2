shader_type canvas_item;

// Dims, drains and blurs the battle's last moment. Needs a texture with mipmaps.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 light : source_color = vec4(1.0);
uniform float saturation : hint_range(0.0, 1.0) = 1.0;
uniform float blur : hint_range(0.0, 4.0) = 2.0;

void fragment() {
	float level = blur * progress;
	vec2 spread = TEXTURE_PIXEL_SIZE * exp2(level) * 0.5 * step(0.001, level);
	vec3 picture = textureLod(TEXTURE, UV + spread, level).rgb;
	picture += textureLod(TEXTURE, UV - spread, level).rgb;
	picture += textureLod(TEXTURE, UV + vec2(spread.x, -spread.y), level).rgb;
	picture += textureLod(TEXTURE, UV + vec2(-spread.x, spread.y), level).rgb;
	picture *= 0.25;
	float gray = dot(picture, vec3(0.2126, 0.7152, 0.0722));
	picture = mix(picture, mix(vec3(gray), picture, saturation) * light.rgb, progress);
	COLOR = vec4(picture, 1.0);
}
