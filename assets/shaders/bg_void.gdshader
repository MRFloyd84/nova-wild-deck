shader_type canvas_item;
// Digital Void: Datenregen, rotierende Drahtkörper, pulsierende Lichter, Bildstörungen.
uniform vec2 res = vec2(480.0, 216.0);
uniform float t = 0.0;
uniform float heat = 0.0;
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; float k = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0); return length(p - a - d * k); }
float cube(vec2 p, float s, float a) {
	float m = 9.0; float ca = cos(a), sa = sin(a), cb = cos(a * 0.7), sb = sin(a * 0.7); vec2 v[8];
	for (int i = 0; i < 8; i++) { vec3 q = vec3(float(i & 1) * 2.0 - 1.0, float((i >> 1) & 1) * 2.0 - 1.0, float((i >> 2) & 1) * 2.0 - 1.0); q.xz = vec2(ca * q.x - sa * q.z, sa * q.x + ca * q.z); q.yz = vec2(cb * q.y - sb * q.z, sb * q.y + cb * q.z); v[i] = q.xy * s / (3.2 + q.z) * 2.2; }
	for (int i = 0; i < 8; i++) for (int k = 1; k < 8; k = k * 2) if ((i & k) == 0) m = min(m, seg(p, v[i], v[i | k]));
	return m;
}
void fragment() {
	vec2 px = floor(UV * res); float asp = res.x / res.y; float gl = step(0.965, h2(vec2(floor(t * 5.0), floor(px.y / 9.0)))); px.x += gl * floor((h2(vec2(px.y, floor(t * 5.0))) - 0.5) * 26.0);
	vec2 p = vec2((px.x / res.x - 0.5) * asp, px.y / res.y - 0.5); vec3 a = mix(vec3(0.16, 0.85, 1.0), vec3(1.0, 0.25, 0.3), heat), b = vec3(0.95, 0.14, 0.62);
	vec3 c = vec3(0.014, 0.010, 0.040) + vec3(0.10, 0.02, 0.16) * smoothstep(0.9, 0.1, length(p - vec2(0.55 * sin(t * 0.13), 0.3 * cos(t * 0.17)))) * (0.6 + 0.4 * sin(t * 0.7)) + vec3(0.01, 0.06, 0.14) * smoothstep(0.8, 0.1, length(p + vec2(0.6 * cos(t * 0.11), 0.2)));
	vec2 g = floor(px / vec2(6.0, 5.0)); float col = h2(vec2(g.x, 3.0)); float hd = fract(col * 7.0 + t * (0.05 + col * 0.10)); float d = fract(hd - g.y * 5.0 / res.y); vec2 f = mod(px, vec2(6.0, 5.0));
	if (col > 0.72 && f.x < 3.0 && f.y < 3.0) c += mix(a, b, step(0.88, col)) * smoothstep(0.42, 0.0, d) * step(0.4, h2(g + floor(t * 1.3 + col * 9.0))) * 0.30;
	float w = 1.3 / res.y; float k1 = cube(p - vec2(-0.62 * asp * 0.5, 0.02), 0.20, t * 0.22), k2 = cube(p - vec2(0.66 * asp * 0.5, -0.05), 0.26, -t * 0.16 + 1.0);
	c += a * (smoothstep(w * 1.4, w * 0.4, k1) * 0.55 + smoothstep(0.05, 0.0, k1) * 0.08) + b * (smoothstep(w * 1.4, w * 0.4, k2) * 0.55 + smoothstep(0.05, 0.0, k2) * 0.08);
	COLOR = vec4(c, 1.0);
}
