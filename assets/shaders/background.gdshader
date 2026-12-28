shader_type canvas_item;
// Sternkarte: Höhenlinien eines langsam fließenden Feldes, grob gerastert.
uniform vec4 line_color : source_color = vec4(0.16, 0.38, 0.44, 1.0);
uniform vec4 warm : source_color = vec4(0.75, 0.42, 0.18, 1.0);
uniform vec2 res = vec2(1280.0, 720.0);
uniform float energy = 0.0;
float h(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.345); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = floor(UV * res / 3.0) * 3.0 / 720.0;
	float t = TIME * 0.018;
	float v = n(p * 2.1 + vec2(t, -t * 0.6)) * 0.66 + n(p * 4.6 - vec2(t * 1.4, t)) * 0.34;
	float b = fract(v * 9.0 + TIME * (0.01 + energy * 0.05));
	float line = smoothstep(0.055, 0.0, abs(b - 0.5));
	vec3 c = mix(vec3(0.020, 0.050, 0.064), vec3(0.045, 0.105, 0.125), v);
	c += mix(line_color.rgb, warm.rgb, smoothstep(0.58, 0.75, v)) * line * (0.20 + energy * 0.25);
	vec2 g = floor(UV * res / 3.0);
	float s = h(g + 7.0);
	c += vec3(0.75, 0.72, 0.6) * step(0.9988, s) * (0.35 + 0.35 * sin(TIME * (0.6 + s * 2.0) + s * 900.0));
	COLOR = vec4(c, 1.0);
}
