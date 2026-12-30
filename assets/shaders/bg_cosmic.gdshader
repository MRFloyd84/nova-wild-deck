shader_type canvas_item;
// Cosmic Drive: Flug durch Sterne, violette Nebel, Retro-Planet mit Ring.
uniform vec2 res = vec2(480.0, 216.0);
uniform float t = 0.0;
uniform float heat = 0.0;
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 px = floor(UV * res); float asp = res.x / res.y; vec2 p = vec2((px.x / res.x - 0.5) * asp, px.y / res.y - 0.5);
	float n = n2(p * 2.4 + vec2(t * 0.02, 0.0)) * 0.6 + n2(p * 5.1 - vec2(0.0, t * 0.03)) * 0.4; float bn = floor(smoothstep(0.42, 0.85, n) * 6.0 + h2(px) * 0.9) / 6.0;
	vec3 c = vec3(0.014, 0.008, 0.045) + mix(vec3(0.26, 0.06, 0.44), vec3(0.50, 0.06, 0.24), n2(p * 1.3 + 7.0)) * bn * 0.62; c = mix(c, c * vec3(1.7, 0.5, 0.5), heat);
	for (int l = 0; l < 3; l++) { float fl = float(l); float a = atan(p.y, p.x) * 24.0 / 3.14159 * (1.0 + fl * 0.5) + fl * 5.3; float id = floor(a); float r = length(p); float k = h2(vec2(id, fl)); float z = fract(k * 9.0 + t * (0.05 + 0.05 * k)); float d = abs(r - z * z * 1.3); float w = 0.004 + z * 0.045 * step(0.3, z); float x = abs(fract(a) - 0.5) * r * 0.26; c += mix(vec3(0.85, 0.85, 1.0), vec3(0.3, 0.85, 1.0), step(0.6, k)) * step(d, w) * step(x, 0.0026 + z * 0.0016) * smoothstep(0.02, 0.3, z) * 0.62; }
	vec2 q = p - vec2(0.62 * asp * 0.5 + 0.01 * sin(t * 0.1), -0.16); float r = length(q), R = 0.17; vec2 e = vec2(q.x * 0.94 + q.y * 0.34, (q.y * 0.94 - q.x * 0.34) * 3.6); float ring = length(e); bool front = e.y > 0.0;
	if (r < R) { float li = clamp(dot(normalize(vec3(q, sqrt(R * R - r * r))), normalize(vec3(-0.6, -0.5, 0.6))), 0.0, 1.0); float bnd = floor((q.y * 0.94 - q.x * 0.34) * 34.0); vec3 pc = mix(vec3(1.0, 0.45, 0.22), vec3(0.95, 0.14, 0.52), 0.5 + 0.5 * sin(bnd * 2.4)); c = pc * (floor(li * 6.0 + h2(px) * 0.8) / 6.0) * 0.72 + vec3(0.03, 0.01, 0.06); }
	if (ring > 0.225 && ring < 0.30 && (front || r > R)) c = mix(c, mix(vec3(0.2, 0.85, 1.0), vec3(0.9, 0.5, 1.0), step(0.265, ring)) * 0.62, step(0.006, abs(ring - 0.262)) * 0.85);
	COLOR = vec4(c, 1.0);
}
