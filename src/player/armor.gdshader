shader_type canvas_item;
// The knight's sheets paint armour in three magenta key tones (and darker ones for the far limbs).
// This swaps them for the ramp of whatever the chest armour is made of, so every material has its
// own colours on every silhouette.

uniform vec3 dark : source_color = vec3(0.23, 0.29, 0.39);
uniform vec3 base : source_color = vec3(0.47, 0.58, 0.64);
uniform vec3 light : source_color = vec3(0.78, 0.84, 0.90);

varying vec4 tint;


void vertex() {
	tint = COLOR;
}


void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a > 0.0 && c.g < 0.1 && abs(c.r - c.b) < 0.1 && c.r > 0.2) {
		float v = (c.r + c.b) * 0.5;
		vec3 o;
		if (v >= 0.745) {
			o = mix(base, light, (v - 0.745) / 0.255);
		} else if (v >= 0.49) {
			o = mix(dark, base, (v - 0.49) / 0.255);
		} else {
			o = mix(dark * 0.55, dark, v / 0.49);
		}
		c.rgb = o;
	}
	COLOR = c * tint;
}
