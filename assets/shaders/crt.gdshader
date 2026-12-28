shader_type canvas_item;
uniform float strength = 0.5;
void fragment() {
	float s = step(0.5, fract(FRAGCOORD.y / 4.0));
	vec2 q = UV - 0.5;
	float v = smoothstep(0.35, 0.95, length(q * vec2(1.0, 1.05)) * 1.25);
	COLOR = vec4(0.0, 0.01, 0.015, (s * 0.13 + v * 0.55) * strength);
}
