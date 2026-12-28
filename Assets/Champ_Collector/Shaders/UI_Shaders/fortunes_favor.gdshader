shader_type canvas_item;

// Lets power drift through the glowing parts of a Favor, and burns the picture away from noise.

uniform vec4 glow_color : source_color = vec4(1.0);
// Red: the painted glow. Green: the light it casts around itself.
uniform sampler2D light_map : hint_default_black;
uniform sampler2D flow_noise : repeat_enable;
uniform float power = 1.0;
uniform float weakest = 0.1;
uniform float strongest = 1.9;
uniform float cast_light = 0.5;
uniform vec2 flow_speed = vec2(0.05, -0.09);
uniform float flow_scale = 0.8;
// Extra strength while the Favor is being spent.
uniform float surge = 0.0;
uniform float brightness = 1.0;
uniform float burned : hint_range(0.0, 1.0) = 0.0;
uniform float ember_width = 0.12;
uniform sampler2D burn_noise : repeat_enable;

void fragment() {
	vec4 picture = texture(TEXTURE, UV);
	vec2 light = texture(light_map, UV).rg;
	float drift = texture(flow_noise, UV * flow_scale + TIME * flow_speed).r;
	float counter_drift = texture(flow_noise, UV * flow_scale * 1.7 - TIME * flow_speed * 0.7 + 0.37).r;
	float flow = smoothstep(0.35, 0.65, (drift + counter_drift) * 0.5);
	float strength = power * mix(weakest, strongest, flow) + surge;

	vec3 faded = picture.rgb * glow_color.rgb * 0.3;
	vec3 glowing = mix(faded, picture.rgb, min(strength, 1.0)) + glow_color.rgb * max(strength - 1.0, 0.0);
	picture.rgb = mix(picture.rgb, glowing, light.r);
	picture.rgb += glow_color.rgb * light.g * (1.0 - light.r) * strength * cast_light;
	picture.rgb *= brightness;

	float left = texture(burn_noise, UV).r - burned * (1.0 + ember_width) + ember_width;
	float ember = (1.0 - smoothstep(0.0, ember_width, left - ember_width)) * step(0.001, burned);
	picture.rgb = mix(picture.rgb, glow_color.rgb * 2.0, ember);
	picture.a *= step(ember_width, left + step(burned, 0.001));
	COLOR = picture;
}
