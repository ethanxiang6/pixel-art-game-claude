shader_type canvas_item;
// Banded, dithered sky gradient with a sun or moon disc and its glow. Driven by main.gd.

uniform vec4 top : source_color = vec4(0.29, 0.56, 0.85, 1.0);
uniform vec4 bottom : source_color = vec4(0.75, 0.89, 0.96, 1.0);
uniform vec4 orb_color : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec2 orb = vec2(480.0, 200.0); // position in pixels
uniform float orb_radius = 15.0;
uniform float orb_power = 1.0;         // 0 hides the orb (overcast)
uniform float glow_size = 130.0;
uniform float bands = 44.0;

const vec2 VIEW = vec2(960.0, 540.0);

void fragment() {
	vec2 px = floor(UV * VIEW);
	float dither = (mod(px.x + px.y, 2.0) - 0.5) / bands;
	// The bottom colour is reached at the horizon line, a little above the bottom of the screen.
	float t = clamp(UV.y * 1.25 + dither, 0.0, 1.0);
	t = floor(t * bands) / bands;
	vec3 col = mix(top.rgb, bottom.rgb, t);
	float d = distance(px, orb);
	float halo = exp(-d / glow_size) * orb_power;
	halo = floor(halo * 14.0 + dither * 7.0 + 0.5) / 14.0;
	col += orb_color.rgb * halo * 0.5;
	if (d < orb_radius) {
		col = mix(col, orb_color.rgb + vec3(0.12), orb_power);
	}
	COLOR = vec4(col, 1.0);
}
