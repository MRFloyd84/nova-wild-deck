shader_type canvas_item;
// Arcade Room: Automatenreihe im Dunkeln, Neonröhre, spiegelnder Boden.
uniform vec2 res = vec2(480.0, 216.0);
uniform float t = 0.0;
uniform float heat = 0.0;
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
vec3 pal(float k) { return k < 0.25 ? vec3(1.0, 0.18, 0.58) : (k < 0.5 ? vec3(0.18, 0.88, 1.0) : (k < 0.75 ? vec3(1.0, 0.58, 0.22) : vec3(0.40, 1.0, 0.70))); }
vec3 room(vec2 px, float fl) {
	float y = px.y / res.y; vec3 c = mix(vec3(0.050, 0.018, 0.090), vec3(0.022, 0.010, 0.048), y); c *= 0.85 + 0.15 * step(1.0, mod(px.x, 24.0));
	float n = abs(y - 0.13 - 0.018 * sin(px.x / res.x * 9.0)); float fk = 0.86 + 0.14 * step(0.08, fract(sin(floor(t * 9.0)) * 71.0)); c += vec3(1.0, 0.16, 0.60) * (step(n, 0.007) * 0.85 + smoothstep(0.24, 0.0, n) * 0.20) * fk;
	float w = 46.0, id = floor(px.x / w), bx = mod(px.x, w); vec3 k = pal(h2(vec2(id, 2.0))); float top = 0.34 * res.y, bot = fl * res.y;
	c += k * smoothstep(34.0, 0.0, abs(bx - w * 0.5)) * smoothstep(0.30, 0.55, y) * 0.07;
	if (bx > 5.0 && bx < 41.0 && px.y > top && px.y < bot) {
		float v = (px.y - top) / (bot - top); vec3 b = vec3(0.040, 0.018, 0.080); if (bx < 7.0 || bx > 39.0) b = k * 0.30;
		if (v < 0.13) b = k * (0.34 + 0.06 * sin(t * 2.0 + id)) * (0.6 + 0.5 * step(0.45, h2(vec2(floor(bx / 3.0), id))));
		else if (v > 0.18 && v < 0.52 && bx > 10.0 && bx < 36.0) {
			vec2 s = floor(vec2(bx - 10.0, (v - 0.18) * 100.0) / 2.0); float sc = h2(vec2(id, floor(t * 0.25 + id * 0.37))); b = k * 0.10 + vec3(0.02, 0.02, 0.05);
			float r = abs(s.x - 6.5 - 4.5 * sin(t * (0.5 + sc) + id * 2.0)); float q = abs(s.y - 8.0 - 5.0 * cos(t * (0.4 + sc * 0.6) + id)); b += pal(sc) * step(r, 1.0) * step(q, 1.0) * 0.7; b += k * step(0.90, h2(s + floor(t * 0.8) + id)) * 0.35; b *= 0.85 + 0.15 * mod(px.y, 2.0);
		} else if (v > 0.55 && v < 0.63) b = vec3(0.13, 0.08, 0.20) + pal(h2(vec2(floor(bx / 4.0), id))) * step(0.62, h2(vec2(floor(bx / 4.0), id + 5.0))) * 0.45 * step(1.0, mod(bx, 4.0));
		else if (v > 0.72 && v < 0.88 && bx > 17.0 && bx < 29.0) b = vec3(0.012, 0.006, 0.02) + vec3(1.0, 0.45, 0.15) * step(abs(bx - 23.0), 1.0) * 0.45 * step(v, 0.82);
		c = b;
	}
	return c;
}
void fragment() {
	vec2 px = floor(UV * res); float fl = 0.76, y = px.y / res.y; vec3 c; px.x += floor(sin(t * 0.05) * 14.0) + 20.0;
	if (y < fl) c = room(px, fl);
	else { float d = y - fl; vec2 q = vec2(px.x + sin(px.y * 2.1 + t) * d * 9.0, (fl - d * 1.6) * res.y); c = room(floor(q), fl) * 0.36 * (1.0 - d * 2.2); float z = 0.12 / (d + 0.03); float ch = mod(floor((px.x / res.x - 0.5) * z * 9.0) + floor(z * 5.0), 2.0); c += vec3(0.045, 0.014, 0.080) * ch; }
	c = mix(c, c * vec3(1.5, 0.5, 0.5), heat); COLOR = vec4(c * 0.92, 1.0);
}
