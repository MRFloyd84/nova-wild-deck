shader_type canvas_item;
// Laufender Lichtrahmen für epische, legendäre und kosmische Karten, mit seltenen Glitches.
uniform vec3 a : source_color = vec3(1.0, 0.2, 0.6);
uniform vec3 b : source_color = vec3(0.2, 0.9, 1.0);
uniform float level = 1.0;
void fragment() {
	float m = texture(TEXTURE, UV).a; float ang = atan(UV.y - 0.5, UV.x - 0.5) / 6.28318; float w = fract(ang * 2.0 - TIME * 0.35);
	vec3 c = mix(a, b, 0.5 + 0.5 * sin(ang * 12.566 + TIME * 1.4)); if (level > 2.5) c = 0.6 + 0.4 * cos(vec3(0.0, 2.1, 4.2) + ang * 12.566 + TIME * 1.8);
	float s = smoothstep(0.35, 0.0, abs(w - 0.5)); float al = m * (0.45 + 0.55 * s); float e = floor(TIME * 8.0); float g = fract(sin(e * 12.9 + floor(UV.y * 14.0) * 78.2) * 4375.5);
	if (level > 1.5 && fract(sin(e * 3.7) * 91.0) > 0.90 && g > 0.72) { al = 0.5; c = g > 0.86 ? a : b; }
	COLOR = vec4(c * (0.8 + s * 0.6), al);
}
