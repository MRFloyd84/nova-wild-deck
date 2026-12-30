/* Kleiner subtraktiver Synthesizer mit Effekten für den Soundtrack von NOVA – Wild Deck.
   Alle Puffer sind Stereo-float (L,R verschachtelt) mit Schleifenlänge N; Ausklänge laufen am Ende
   in den Anfang zurück, dadurch sind die Stücke nahtlos wiederholbar. */
#include <math.h>
#include <stdlib.h>
#include <string.h>
#define SR 44100.0
#define TAU 6.283185307179586
typedef struct {
  float wave, nosc, detune, spread, sub, noise;          /* Oszillatoren: 0 Säge, 1 Puls, 2 Dreieck, 3 Sinus */
  float a, d, s, r;                                      /* Lautstärke-Hüllkurve */
  float cut, env, fd, fs, res, key;                      /* Filter: Grundfrequenz, Hub in Oktaven, Abfall, Halt */
  float lfo, lfod, vib, vibd, drive, pw, glide, vel, pan, drift;
  float fm, fmr, fmd;                                    /* Frequenzmodulation: Hub, Verhältnis, Abfall (0 = aus) */
} P;
static unsigned rs = 22222;
static inline float rnd(void) { rs ^= rs << 13; rs ^= rs >> 17; rs ^= rs << 5; return (float)rs / 2147483648.0f - 1.0f; }
void seed(unsigned s) { rs = s ? s : 1; }
static inline double blep(double t, double dt) {
  if (t < dt) { t /= dt; return t + t - t * t - 1.0; }
  if (t > 1.0 - dt) { t = (t - 1.0) / dt; return t * t + t + t + 1.0; }
  return 0.0;
}
void note(float *out, long N, double t0, double dur, double f, double ffrom, const P *p) {
  long start = (long)(t0 * SR), n = (long)((dur + p->r) * SR);
  int no = (int)p->nosc; if (no < 1) no = 1; if (no > 9) no = 9;
  double ph[9], det[9], gl[9], gr[9], sph = 0, dr[9];
  for (int i = 0; i < no; i++) {
    double x = no > 1 ? 2.0 * i / (no - 1) - 1.0 : 0.0;
    ph[i] = 0.5 + 0.5 * rnd(); det[i] = pow(2.0, x * p->detune / 1200.0);
    double pan = p->pan + x * p->spread; if (pan > 1) pan = 1; if (pan < -1) pan = -1;
    gl[i] = cos((pan + 1) * M_PI / 4); gr[i] = sin((pan + 1) * M_PI / 4); dr[i] = TAU * (0.5 + 0.5 * rnd());
  }
  double mph = 0;
  double g = p->vel / sqrt(no), l1 = 0, l2 = 0, l3 = 0, l4 = 0, r1 = 0, r2 = 0, r3 = 0, r4 = 0, lp = TAU * (0.5 + 0.5 * rnd());
  double k = 2.0 - 1.9 * p->res, G = 0, a1 = 0, a2 = 0, a3 = 0;
  for (long i = 0; i < n; i++) {
    double t = i / SR, e;
    if (t < p->a) e = t / p->a; else e = p->s + (1 - p->s) * exp(-(t - p->a) / p->d);
    if (t > dur) { double x = (t - dur) / p->r; double at = dur < p->a ? dur / p->a : 1; e *= at * (1 - x) * (1 - x); }
    double fr = f;
    if (p->glide > 0 && ffrom > 0 && t < p->glide) fr = ffrom * pow(f / ffrom, t / p->glide);
    if (p->vibd > 0) { double vd = t < 0.35 ? 0 : (t < 0.9 ? (t - 0.35) / 0.55 : 1); fr *= 1 + p->vibd * vd * sin(TAU * p->vib * t); }
    double L = 0, R = 0, md = 0;
    if (p->fm > 0) { mph += fr * p->fmr / SR; if (mph >= 1) mph -= 1; md = p->fm * (0.15 + 0.85 * exp(-t / p->fmd)) * sin(TAU * mph); }
    for (int o = 0; o < no; o++) {
      double ff = fr * det[o] * (1 + p->drift * 0.0012 * sin(TAU * 0.31 * t + dr[o])), dt = ff / SR, y;
      ph[o] += dt; if (ph[o] >= 1) ph[o] -= 1;
      if (p->wave < 0.5) y = 2 * ph[o] - 1 - blep(ph[o], dt);
      else if (p->wave < 1.5) { double w = p->pw + 0.08 * sin(TAU * 0.4 * t + dr[o]), q = ph[o] - w; if (q < 0) q += 1; y = (ph[o] < w ? 1 : -1) + blep(ph[o], dt) - blep(q, dt); }
      else if (p->wave < 2.5) y = 4 * fabs(ph[o] - 0.5) - 1;
      else y = sin(TAU * ph[o] + md);
      L += y * gl[o]; R += y * gr[o];
    }
    if (p->sub > 0) { sph += fr * 0.5 / SR; if (sph >= 1) sph -= 1; double y = sin(TAU * sph) * p->sub * sqrt(no); L += y * .707; R += y * .707; }
    if (p->noise > 0) { L += rnd() * p->noise; R += rnd() * p->noise; }
    if ((i & 7) == 0) {
      double fe = p->fs + (1 - p->fs) * exp(-t / p->fd); if (p->a > 0.2 && t < p->a) fe *= t / p->a;
      double c = p->cut * pow(2.0, p->env * fe + p->lfod * sin(TAU * p->lfo * t + lp)) * pow(f / 220.0, p->key);
      if (c > 17000) c = 17000; if (c < 30) c = 30;
      G = tan(M_PI * c / SR); a1 = 1 / (1 + G * (G + k)); a2 = G * a1; a3 = G * a2;
    }
#define SVF(x, s1, s2) { double v3 = x - s2, v1 = a1 * s1 + a2 * v3, v2 = s2 + a2 * s1 + a3 * v3; s1 = 2 * v1 - s1; s2 = 2 * v2 - s2; x = v2; }
    double dv = 1 + p->drive * 3;
    L = tanh(L * dv * 0.6) / (0.6 * (1 + p->drive * 1.4)); R = tanh(R * dv * 0.6) / (0.6 * (1 + p->drive * 1.4));
    SVF(L, l1, l2) SVF(R, r1, r2) SVF(L, l3, l4) SVF(R, r3, r4)
    long j = (start + i) % N; if (j < 0) j += N;
    out[2 * j] += (float)(L * e * g); out[2 * j + 1] += (float)(R * e * g);
  }
}
void add(float *out, long N, const float *in, long n, double t0, float g, float pan) {
  long s = (long)(t0 * SR); float l = g * cosf((pan + 1) * M_PI / 4), r = g * sinf((pan + 1) * M_PI / 4);
  for (long i = 0; i < n; i++) { long j = (s + i) % N; if (j < 0) j += N; out[2 * j] += in[i] * l; out[2 * j + 1] += in[i] * r; }
}
/* Alle Effekte laufen zweimal über die Schleife; erst der zweite Durchgang wird übernommen. */
#define TWICE for (int pass = 0; pass < 2; pass++) for (long i = 0; i < N; i++)
void chorus(float *b, long N, float mix, float rate, float depth) {
  int M = 4096; float *dl = calloc(M, 4), *dr = calloc(M, 4), *o = malloc(8 * N); int w = 0;
  rate = floor(rate * N / SR + 0.5) / (N / SR); /* ganze LFO-Perioden je Schleife */
  TWICE {
    float L = b[2 * i], R = b[2 * i + 1]; dl[w] = L; dr[w] = R; double t = i / SR;
    double d1 = (0.0072 + depth * 0.0028 * sin(TAU * rate * t)) * SR, d2 = (0.0085 + depth * 0.0031 * sin(TAU * rate * t + 2.1)) * SR, x[2];
    float *q[2] = {dl, dr}; double d[2] = {d1, d2};
    for (int c = 0; c < 2; c++) { double rp = w - d[c]; while (rp < 0) rp += M; int a = (int)rp; double fr = rp - a; x[c] = q[c][a % M] * (1 - fr) + q[c][(a + 1) % M] * fr; }
    if (pass) { o[2 * i] = L * (1 - mix * .4f) + (x[0] * .8 + x[1] * .25) * mix; o[2 * i + 1] = R * (1 - mix * .4f) + (x[1] * .8 + x[0] * .25) * mix; }
    w = (w + 1) % M;
  }
  memcpy(b, o, 8 * N); free(dl); free(dr); free(o);
}
void delay(float *b, long N, double time, float fb, float mix, float damp) {
  int M = (int)(time * SR); float *dl = calloc(M, 4), *dr = calloc(M, 4), *o = malloc(8 * N); int w = 0; float zl = 0, zr = 0, hl = 0, hr = 0;
  TWICE {
    float L = b[2 * i], R = b[2 * i + 1], a = dl[w], c = dr[w];
    zl += damp * (a - zl); zr += damp * (c - zr); hl += .02f * (zl - hl); hr += .02f * (zr - hr);
    dl[w] = (L + R) * .5f + (zr - hr) * fb; dr[w] = (zl - hl) * fb + (a * 0); w = (w + 1) % M;
    if (pass) { o[2 * i] = L + a * mix; o[2 * i + 1] = R + c * mix * 1.1f; }
  }
  memcpy(b, o, 8 * N); free(dl); free(dr); free(o);
}
/* Rückkopplungsnetz mit 8 Leitungen */
void reverb(float *b, long N, float sec, float mix, float bright, float pre) {
  int len[8] = {1687, 2053, 2389, 2777, 3181, 3547, 3967, 4421}; float *d[8], z[8] = {0}, g[8]; int w[8] = {0}; float *o = malloc(8 * N);
  int A[4] = {225, 341, 441, 556}; float *ap[2][4]; int aw[4] = {0}; int PM = (int)(pre * SR) + 1; float *pd = calloc(2 * PM, 4); int pw = 0; float hp[2] = {0};
  for (int k = 0; k < 8; k++) { d[k] = calloc(len[k], 4); g[k] = powf(10.f, -3.f * len[k] / (sec * SR)); }
  for (int c = 0; c < 2; c++) for (int k = 0; k < 4; k++) ap[c][k] = calloc(A[k] + c * 23, 4);
  int awc[2][4] = {{0}};
  TWICE {
    float in[2] = {pd[2 * pw], pd[2 * pw + 1]}; pd[2 * pw] = b[2 * i]; pd[2 * pw + 1] = b[2 * i + 1]; pw = (pw + 1) % PM;
    for (int c = 0; c < 2; c++) {
      hp[c] += .025f * (in[c] - hp[c]); in[c] -= hp[c];
      for (int k = 0; k < 4; k++) { int LL = A[k] + c * 23; float y = ap[c][k][awc[c][k]]; float x = in[c] + y * .6f; ap[c][k][awc[c][k]] = x; in[c] = y - x * .6f; awc[c][k] = (awc[c][k] + 1) % LL; }
    }
    float y[8], s = 0; for (int k = 0; k < 8; k++) { y[k] = d[k][w[k]]; z[k] += bright * (y[k] - z[k]); y[k] = z[k] * g[k]; s += y[k]; }
    s *= .25f; float ol = 0, orr = 0;
    for (int k = 0; k < 8; k++) { d[k][w[k]] = y[k] - s + in[k & 1] * .35f; w[k] = (w[k] + 1) % len[k]; if (k & 1) orr += y[k] * (k & 2 ? 1 : -1); else ol += y[k] * (k & 2 ? 1 : -1); }
    if (pass) { o[2 * i] = b[2 * i] + ol * mix; o[2 * i + 1] = b[2 * i + 1] + orr * mix; }
  }
  memcpy(b, o, 8 * N); for (int k = 0; k < 8; k++) free(d[k]); for (int c = 0; c < 2; c++) for (int k = 0; k < 4; k++) free(ap[c][k]); free(pd); free(o); (void)aw;
}
/* Bandsättigung: weiche Kennlinie, leichte Höhenabsenkung, Gleichlaufschwankung */
void tape(float *b, long N, float drive, float hi, float wow) {
  float *o = malloc(8 * N); float z[2] = {0}; float k = 1 + drive * 2.5f, nrm = 1.f / tanhf(k) ; double per = floor(0.55 * N / SR + .5) / (N / SR);
  for (long i = 0; i < N; i++) { double t = i / SR, d = wow * SR * 0.0012 * (1 + sin(TAU * per * t)); double p = i - d; while (p < 0) p += N; long a = (long)p; double f = p - a; long a2 = (a + 1) % N; a %= N;
    for (int c = 0; c < 2; c++) o[2 * i + c] = b[2 * a + c] * (1 - f) + b[2 * a2 + c] * f; }
  for (int pass = 0; pass < 2; pass++) for (long i = 0; i < N; i++) for (int c = 0; c < 2; c++) { float x = tanhf(o[2 * i + c] * k) * nrm / (1 + drive * .9f); z[c] += hi * (x - z[c]); if (pass) b[2 * i + c] = z[c]; }
  free(o);
}
/* Lautstärkekurve mit linearer Interpolation über n Stützpunkte, gleichmäßig über die Schleife */
void gain(float *b, long N, const float *g, long n) { for (long i = 0; i < N; i++) { double x = (double)i * n / N; long a = (long)x; double f = x - a; float v = g[a] * (1 - f) + g[(a + 1) % n] * f; b[2 * i] *= v; b[2 * i + 1] *= v; } }
/* Pumpen im Takt der Bassdrum */
void duck(float *b, long N, const double *at, long n, float depth, float rel) {
  float *e = calloc(N, 4); for (long k = 0; k < n; k++) for (long i = 0; i < (long)(rel * 4 * SR); i++) { long j = ((long)(at[k] * SR) + i) % N; float v = depth * exp(-(double)i / (rel * SR)); if (i < 200) v *= i / 200.f; if (v > e[j]) e[j] = v; }
  for (long i = 0; i < N; i++) { b[2 * i] *= 1 - e[i]; b[2 * i + 1] *= 1 - e[i]; } free(e);
}
/* Kuhschwanzfilter: Höhen/Tiefen in dB, dazu Hochpass */
void tone(float *b, long N, float hp, float lowdb, float highdb, float hf) {
  float a1 = 1 - exp(-TAU * hp / SR), a2 = 1 - exp(-TAU * 180 / SR), a3 = 1 - exp(-TAU * hf / SR), gl = powf(10, lowdb / 20), gh = powf(10, highdb / 20); float s[2][3] = {{0}};
  TWICE for (int c = 0; c < 2; c++) { float x = b[2 * i + c]; float y; s[c][0] += a1 * (x - s[c][0]); y = x - s[c][0]; s[c][1] += a2 * (y - s[c][1]); float lo = s[c][1]; s[c][2] += a3 * (y - s[c][2]); float hi = y - s[c][2]; if (pass) b[2 * i + c] = y + lo * (gl - 1) + hi * (gh - 1); }
}
/* Summenbegrenzer mit Vorausschau */
void limiter(float *b, long N, float ceil_) {
  int W = 220; float *g = malloc(4 * N), e = 1;
  for (long i = 0; i < N; i++) { float m = fmaxf(fabsf(b[2 * i]), fabsf(b[2 * i + 1])); g[i] = m > ceil_ ? ceil_ / m : 1; }
  float *h = malloc(4 * N); for (long i = 0; i < N; i++) { float m = 1; for (int k = 0; k < W; k += 4) { float v = g[(i + k) % N]; if (v < m) m = v; } h[i] = m; }
  for (int pass = 0; pass < 2; pass++) for (long i = 0; i < N; i++) { float t = h[i]; e += (t < e ? .03f : .0004f) * (t - e); if (pass) { float v = e; b[2 * i] *= v; b[2 * i + 1] *= v; for (int c = 0; c < 2; c++) { float x = b[2 * i + c]; if (x > ceil_) b[2 * i + c] = ceil_; if (x < -ceil_) b[2 * i + c] = -ceil_; } } }
  free(g); free(h);
}

/* Verzerrung mit vierfacher Überabtastung: nur oberhalb von hp, danach Tiefpass; der Bassgrund bleibt sauber */
void dist(float *b, long N, float drive, float mix, float hp, float lp) {
  float a = 1 - exp(-TAU * hp / SR), l = 1 - exp(-TAU * lp / SR), bias = .18f, off = tanhf(bias), n = 1.f / tanhf(1 + drive * .35f); float z[2] = {0}, pr[2] = {0}, y1[2] = {0}, y2[2] = {0};
  TWICE for (int c = 0; c < 2; c++) {
    float x = b[2 * i + c]; z[c] += a * (x - z[c]); float h = x - z[c], s = 0;
    for (int k = 1; k <= 4; k++) { float u = pr[c] + (h - pr[c]) * k * .25f; s += tanhf(u * drive + bias) - off; }
    pr[c] = h; s *= .25f * n / (1 + drive * .30f); y1[c] += l * (s - y1[c]); y2[c] += l * (y1[c] - y2[c]);
    if (pass) b[2 * i + c] = z[c] + h * (1 - mix) + y2[c] * mix;
  }
}
/* Resonanter Tiefpass über die ganze Schleife mit gezeichneter Grenzfrequenz (n Stützpunkte) */
void sweep(float *b, long N, const float *cut, long n, float res) {
  double k = 2.0 - 1.9 * res, s[2][2] = {{0}}, G = 0, a1 = 0, a2 = 0, a3 = 0;
  TWICE {
    if ((i & 15) == 0) { double x = (double)i * n / N; long q = (long)x; double c = cut[q] * (1 - (x - q)) + cut[(q + 1) % n] * (x - q); G = tan(M_PI * fmin(c, 18000) / SR); a1 = 1 / (1 + G * (G + k)); a2 = G * a1; a3 = G * a2; }
    for (int c = 0; c < 2; c++) { double v3 = b[2 * i + c] - s[c][1], v1 = a1 * s[c][0] + a2 * v3, v2 = s[c][1] + a2 * s[c][0] + a3 * v3; s[c][0] = 2 * v1 - s[c][0]; s[c][1] = 2 * v2 - s[c][1]; if (pass) b[2 * i + c] = v2; }
  }
}
/* Liefert den Pegelverlauf eines Begrenzers. Auf alle Ebenen angewandt bleibt deren Summe exakt die begrenzte Mischung. */
void limgain(const float *b, long N, float ceil_, float *out) {
  int W = 330; float *g = malloc(4 * N), *h = malloc(4 * N), e = 1;
  for (long i = 0; i < N; i++) { float m = fmaxf(fabsf(b[2 * i]), fabsf(b[2 * i + 1])); g[i] = m > ceil_ ? ceil_ / m : 1; }
  for (long i = 0; i < N; i++) { float m = 1; for (int k = 0; k < W; k += 2) { float v = g[(i + k) % N]; if (v < m) m = v; } h[i] = m; }
  TWICE { float t = h[i]; e += (t < e ? .025f : .00012f) * (t - e); if (pass) out[i] = e; }
  free(g); free(h);
}
void mul(float *b, long N, const float *g) { for (long i = 0; i < N; i++) { b[2 * i] *= g[i]; b[2 * i + 1] *= g[i]; } }
