shader_type canvas_item;

// A hard-edged band of light slides from the stake's head to its tip once every `period` seconds.
uniform float period : hint_range(0.5, 20.0) = 4.0;
uniform float sweep_seconds : hint_range(0.05, 2.0) = 0.35;
uniform float band_width : hint_range(0.01, 0.5) = 0.12;
// How far the band leans across the stake, so it reads as a diagonal glint.
uniform float slant : hint_range(-1.0, 1.0) = 0.25;
uniform vec4 glint_color : source_color = vec4(1.0, 0.92, 0.8, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.85;
// Set per stake so the glints don't fire in sync.
uniform float phase = 0.0;

void fragment() {
	float elapsed = mod(TIME + phase, period);
	float head = elapsed / sweep_seconds * (1.0 + 2.0 * band_width) - band_width;
	float distance_to_band = abs(UV.y + (UV.x - 0.5) * slant - head);
	float band = step(distance_to_band, band_width * 0.5) * step(elapsed, sweep_seconds);
	COLOR.rgb = mix(COLOR.rgb, glint_color.rgb, band * strength);
}
