shader_type canvas_item;
// Midnight City: drei Häuserreihen mit Parallaxe, Fenster, Leuchtreklamen, nasse Straße.
uniform vec2 res = vec2(480.0, 216.0);
uniform float t = 0.0;
uniform float heat = 0.0;
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
vec3 neon(float k) { return k < 0.33 ? vec3(1.0, 0.18, 0.58) : (k < 0.66 ? vec3(0.18, 0.88, 1.0) : vec3(1.0, 0.55, 0.22)); }
vec3 city(vec2 px, float hz) {
	float y = px.y / res.y; vec3 c = mix(vec3(0.020, 0.012, 0.070), vec3(0.24, 0.05, 0.30), pow(clamp(y / hz, 0.0, 1.0), 2.6)); c = mix(c, c * vec3(1.6, 0.6, 0.6), heat);
	c += vec3(0.7) * step(0.9982, h2(px)) * (1.0 - y / hz);
	vec2 m = px - vec2(res.x * 0.78, res.y * 0.17); float mr = length(m) / res.y; if (mr < 0.075) c = vec3(0.80, 0.70, 0.86) * (0.72 + 0.12 * step(0.5, h2(floor(m / 5.0)))); c += vec3(0.35, 0.14, 0.42) * smoothstep(0.30, 0.05, mr) * 0.4;
	for (int l = 0; l < 3; l++) {
		float fl = float(l), w = 13.0 + fl * 9.0, sx = px.x + t * (0.8 + fl * 1.9) + fl * 777.0, id = floor(sx / w); vec2 k = vec2(id, fl * 13.0 + 1.0);
		float bh = (0.16 + 0.26 * h2(k)) * (1.25 - fl * 0.22) + 0.05 * step(0.7, h2(k + 3.0)), top = (hz - bh) * res.y, bx = mod(sx, w);
		if (px.y > top && bx > 0.9) {
			vec3 b = mix(vec3(0.085, 0.030, 0.150), vec3(0.018, 0.010, 0.045), fl / 2.0); vec2 g = floor(vec2(bx, px.y - top) / vec2(3.0, 4.0)), f = mod(vec2(bx, px.y - top), vec2(3.0, 4.0));
			float on = step(0.70 - fl * 0.05, h2(g + k * 7.0)) * step(0.35, h2(g + k * 3.0 + floor(t * 0.07 + h2(g) * 9.0)));
			if (f.x > 0.9 && f.y > 1.0 && f.y < 3.0) b += mix(vec3(0.95, 0.62, 0.28), vec3(0.25, 0.75, 0.95), step(0.72, h2(g + 5.0))) * on * (0.20 + fl * 0.10);
			float s = h2(k + 11.0); if (fl > 0.5 && s > 0.66) { vec2 q = vec2(bx - w * 0.5, px.y - top - 9.0); float fr = step(abs(q.x), 3.5) * step(abs(q.y), 7.0); float inn = step(abs(q.x), 2.2) * step(abs(q.y), 5.7); float fli = 0.75 + 0.25 * step(0.12, fract(sin(floor(t * 7.0) * s) * 91.0)); b = mix(b, neon(fract(s * 9.0)) * 0.72 * fli, fr - inn); b += neon(fract(s * 9.0)) * inn * step(0.5, h2(vec2(floor(q.y / 2.0), id))) * 0.4 * fli; }
			if (bx < 1.9) b += vec3(0.05, 0.02, 0.09); c = b;
		}
	}
	return c;
}
void fragment() {
	vec2 px = floor(UV * res); float hz = 0.80; vec3 c;
	if (px.y / res.y < hz) c = city(px, hz);
	else { float d = px.y / res.y - hz; float wob = sin(px.y * 1.7 + t * 1.6) * (1.0 + d * 14.0); vec2 q = vec2(floor(px.x + wob), floor((hz - d * 2.1) * res.y)); c = city(q, hz) * 0.42 * (1.0 - d * 2.6) + vec3(0.02, 0.008, 0.04); }
	COLOR = vec4(c * 0.86, 1.0);
}
