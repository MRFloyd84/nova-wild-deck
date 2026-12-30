shader_type canvas_item;
// Röhren- und Videobandeffekte in einem Durchgang. Jeder Regler auf 0 schaltet seinen Effekt ab.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float scan = 0.0;
uniform float curve = 0.0;
uniform float ca = 0.0;
uniform float phos = 0.0;
uniform float bloom = 0.0;
uniform float noise = 0.0;
uniform float vhs = 0.0;
uniform float glitch = 0.0;
uniform float shift = 0.0;
uniform float pixel = 0.0;
uniform float t = 0.0;
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
void fragment() {
	vec2 uv = SCREEN_UV; vec2 px = SCREEN_PIXEL_SIZE; float unit = px.y * (1.0 / px.y / 720.0); vec2 u = vec2(unit * px.x / px.y, unit); float edge = 1.0;
	if (curve > 0.0) { vec2 q = uv * 2.0 - 1.0; q *= 1.0 + (q.yx * q.yx) * 0.022 * curve; uv = q * 0.5 + 0.5; vec2 b = smoothstep(vec2(0.0), vec2(0.004), uv) * smoothstep(vec2(0.0), vec2(0.004), 1.0 - uv); edge = b.x * b.y; }
	if (pixel > 0.0) { vec2 g = u * (1.0 + pixel * 2.0); uv = (floor(uv / g) + 0.5) * g; }
	float ln = floor(uv.y * 720.0);
	if (vhs > 0.0) { uv.x += (sin(uv.y * 9.0 + t * 1.7) * 0.4 + (h2(vec2(ln, floor(t * 24.0))) - 0.5) * 0.7) * u.x * vhs; float b = fract(t * 0.07); float d = uv.y - b; if (d > 0.0 && d < 0.035) uv.x += (h2(vec2(ln, floor(t * 30.0))) - 0.3) * u.x * 14.0 * vhs; if (uv.y > 1.0 - 0.014 * vhs) uv.x += (h2(vec2(ln, floor(t * 20.0))) - 0.5) * 0.05; }
	if (glitch > 0.0) { float e = floor(t * 9.0); if (h2(vec2(e, 1.0)) > 1.0 - 0.05 * glitch) { float bl = floor(uv.y * 18.0); if (h2(vec2(bl, e)) > 0.74) uv.x += (h2(vec2(bl, e + 3.0)) - 0.5) * 0.05; } }
	vec3 c; float o = ca * 1.6 + vhs * 0.8;
	if (o > 0.0) { float k = o * (0.35 + 1.3 * abs(uv.x - 0.5)); c = vec3(texture(screen, uv + vec2(u.x * k, 0.0)).r, texture(screen, uv).g, texture(screen, uv - vec2(u.x * k, 0.0)).b); } else c = texture(screen, uv).rgb;
	if (bloom > 0.0 || phos > 0.0) { vec3 s = vec3(0.0); for (int i = 0; i < 12; i++) { float a = float(i) * 2.39996; float r = 1.6 + float(i) * 0.95; float w = 1.7 - float(i) * 0.127; vec3 q = texture(screen, uv + vec2(cos(a), sin(a)) * u * r).rgb; s += q * smoothstep(0.35, 0.95, max(q.r, max(q.g, q.b))) * w; } c += s * 0.083 * (bloom * 0.75 + phos * 0.25); }
	if (shift > 0.0) c = mix(c, c * mat3(vec3(1.02, 0.03, -0.01), vec3(-0.02, 0.97, 0.03), vec3(0.03, -0.02, 1.05)) + vec3(0.012, 0.0, 0.02) * (0.6 + 0.4 * sin(t * 0.4)), shift);
	if (phos > 0.0) { float m = mod(floor(uv.x / px.x), 3.0); c *= mix(vec3(1.0), vec3(m < 0.5 ? 1.12 : 0.93, m > 0.5 && m < 1.5 ? 1.12 : 0.93, m > 1.5 ? 1.12 : 0.93), phos * 0.8); }
	if (scan > 0.0) c *= 1.0 - scan * 0.22 * (0.5 + 0.5 * cos(uv.y * 720.0 / 3.0 * 6.28318));
	if (noise > 0.0 || vhs > 0.0) c += (h2(floor(uv * vec2(720.0 * px.y / px.x, 720.0) / 1.5) + fract(t * 13.7) * 91.0) - 0.5) * (0.075 * noise + 0.03 * vhs);
	if (curve > 0.0 || scan > 0.0) { vec2 q = uv - 0.5; c *= 1.0 - smoothstep(0.42, 0.95, length(q * vec2(1.0, 1.05)) * 1.25) * 0.45 * max(curve, scan); }
	COLOR = vec4(c * edge, 1.0);
}
