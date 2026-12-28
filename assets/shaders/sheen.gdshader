shader_type canvas_item;
uniform float power = 0.35;
uniform vec3 tint = vec3(1.0);
void fragment() {
	float d = fract((FRAGCOORD.x + FRAGCOORD.y * 0.7) / 900.0 - TIME * 0.16);
	float b = smoothstep(0.06, 0.0, abs(d - 0.5));
	COLOR.rgb += tint * floor(b * 4.0) / 4.0 * power * COLOR.a;
}
