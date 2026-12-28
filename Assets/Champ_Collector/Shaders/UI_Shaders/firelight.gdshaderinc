// Shared by everything a fire lights, so that surfaces lit by the same fire flicker together.

const vec3 FIRE_NEAR = vec3(1.0, 0.5, 0.12);
const vec3 FIRE_FAR = vec3(1.0, 0.24, 0.05);

float fire_flicker(float phase) {
	float waves = 0.5 * sin(TIME * 5.3 + phase) + 0.3 * sin(TIME * 8.9 + phase * 1.7) + 0.2 * sin(TIME * 13.7 + phase * 2.3);
	return 0.82 + 0.18 * waves;
}

// The light is scaled by the surface's own brightness, which keeps ink lines dark.
vec3 fire_lit(vec3 surface, float light) {
	float brightness = dot(surface, vec3(0.3, 0.55, 0.15));
	float nearness = min(light, 1.0);
	vec3 fire = mix(FIRE_FAR, FIRE_NEAR, nearness) * light;
	return surface * (1.0 - 0.65 * nearness) + fire * (surface + 3.0 * brightness);
}
