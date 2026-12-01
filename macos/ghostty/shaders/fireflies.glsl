// Warm glowing dots that drift and pulse slowly.
#define COUNT         20
#define BRIGHTNESS    0.7
#define SPEED         0.15
#define GLOW_COLOR    vec3(1.0, 0.75, 0.35)
#define BLEND_THRESH  0.5

float hash1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;
    vec2 p = uv * vec2(aspect, 1.0);
    float t = iTime;
    float glow = 0.0;

    for (int i = 0; i < COUNT; i++) {
        float fi = float(i);
        vec2 base = vec2(hash1(fi) * aspect, hash1(fi + 7.7));
        float s = SPEED * (0.5 + hash1(fi + 2.2));
        vec2 pos = base + 0.15 * vec2(sin(t * s + fi * 1.3), sin(t * s * 1.3 + fi * 2.1));

        // pow sharpens the pulse: mostly dim, briefly bright
        float pulse = pow(0.5 + 0.5 * sin(t * (0.6 + hash1(fi + 4.4)) + fi * 5.0), 3.0);
        float d = length(p - pos);
        glow += pulse * (exp(-d * d * 15000.0) + 0.25 * exp(-d * d * 600.0));
    }

    vec4 term = texture(iChannel0, uv);
    float luma = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float blend = smoothstep(BLEND_THRESH * 0.4, BLEND_THRESH, 1.0 - luma);

    fragColor = vec4(term.rgb + GLOW_COLOR * glow * BRIGHTNESS * blend, term.a);
}
