shader_type canvas_item;
render_mode blend_add;

// A soft halo of the texture's silhouette. The rect must be the texture's size grown by
// `radius` pixels on every side, drawn at one texture pixel per screen pixel.
// The colour's alpha sets the glow's opacity.
uniform vec4 glow_color : source_color = vec4(1.0, 0.3, 0.15, 1.0);
uniform float intensity : hint_range(0.0, 4.0) = 1.0;
uniform int radius : hint_range(1, 12) = 6;

void fragment() {
	vec2 texture_size = vec2(textureSize(TEXTURE, 0));
	vec2 padded_size = texture_size + vec2(float(radius) * 2.0);
	vec2 texture_uv = (UV * padded_size - vec2(float(radius))) / texture_size;
	float total = 0.0;
	float weight_sum = 0.0;
	for (int x = -radius; x <= radius; x++) {
		for (int y = -radius; y <= radius; y++) {
			float weight = max(0.0, 1.0 - length(vec2(float(x), float(y))) / (float(radius) + 1.0));
			vec2 sample_uv = texture_uv + vec2(float(x), float(y)) / texture_size;
			if (sample_uv == clamp(sample_uv, vec2(0.0), vec2(1.0))) {
				total += texture(TEXTURE, sample_uv).a * weight;
			}
			weight_sum += weight;
		}
	}
	float glow = clamp(total / weight_sum * intensity, 0.0, 1.0);
	COLOR = vec4(glow_color.rgb, glow * glow_color.a);
}
