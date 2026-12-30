shader_type canvas_item;
// Neon Highway: Sonne, Drahtgitterberge und endlose Fahrbahn.
uniform vec2 res = vec2(480.0, 216.0);
uniform float t = 0.0;
uniform float heat = 0.0;
float h1(float n) { return fract(sin(n * 91.7) * 4375.5); }
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
float hill(float x) { float i = floor(x), f = fract(x); return mix(h1(i), h1(i + 1.0), f); }
void fragment() {
	vec2 px = floor(UV * res); float asp = res.x / res.y; vec2 p = vec2((px.x / res.x - 0.5) * asp, px.y / res.y);
	float hz = 0.54; vec3 c; float cyc = 0.5 + 0.5 * sin(t * 0.05);
	vec3 low = mix(vec3(0.62, 0.10, 0.42), vec3(0.70, 0.22, 0.20), cyc); low = mix(low, vec3(0.75, 0.05, 0.10), heat);
	if (p.y < hz) {
		float s = p.y / hz; c = mix(vec3(0.030, 0.012, 0.075), low * 0.62, pow(s, 3.2));
		float st = h2(px + vec2(floor(t * 1.2), 0.0)); c += vec3(0.75, 0.7, 0.95) * step(0.9975, st) * (1.0 - s) * (0.5 + 0.5 * sin(t * 2.0 + st * 4000.0));
		vec2 q = p - vec2(0.0, 0.40); float r = length(q);
		c += low * smoothstep(0.42, 0.18, r) * 0.28;
		if (r < 0.205) { float b = (q.y + 0.03) / 0.205; float bar = b > 0.0 ? step(0.10 + 0.42 * b, fract(b * 5.0 - t * 0.12)) : 1.0;
			vec3 sun = mix(vec3(1.0, 0.86, 0.36), vec3(1.0, 0.16, 0.52), clamp((q.y + 0.2) / 0.38, 0.0, 1.0)); sun = mix(sun, vec3(1.0, 0.25, 0.2), heat * 0.6); c = mix(c, sun * 0.80, bar); }
		float m = smoothstep(0.16, 0.75, abs(p.x)) * (0.05 + 0.15 * hill(p.x * 7.0 + 40.0)); float my = hz - m;
		if (p.y > my) { c = vec3(0.045, 0.015, 0.10); float e = step(p.y - my, 1.6 / res.y); float w = step(0.88, fract(p.x * 14.0)) + step(0.86, fract((p.y - my) * 26.0)); c += vec3(0.55, 0.14, 0.75) * (e * 0.8 + min(w, 1.0) * 0.20); }
	} else {
		float d = p.y - hz + 0.006; float z = 0.10 / d; float gx = abs(fract(p.x * z * 2.4) - 0.5), gz = abs(fract(z * 2.0 + t * 0.55) - 0.5);
		float wx = 0.018 * z * 2.4 + 0.012, l = max(step(0.5 - min(wx, 0.2), gx), step(0.5 - min(0.03 + 0.045 * z, 0.3), gz));
		float fade = smoothstep(0.0, 0.10, d); vec3 lc = mix(vec3(0.95, 0.16, 0.72), vec3(0.16, 0.75, 1.0), smoothstep(0.1, 0.46, d)); lc = mix(lc, vec3(1.0, 0.2, 0.25), heat * 0.8);
		c = mix(low * 0.35, vec3(0.028, 0.010, 0.065), smoothstep(0.0, 0.14, d)) + lc * l * fade * 0.42;
	}
	COLOR = vec4(c, 1.0);
}
