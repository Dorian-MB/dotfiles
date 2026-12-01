// Slowly drifting violet/blue clouds behind the text. Pairs well with space.glsl.
#define INTENSITY     0.25
#define SPEED         0.02
#define SCALE         3.0
#define COLOR_A       vec3(0.35, 0.10, 0.60)
#define COLOR_B       vec3(0.05, 0.20, 0.50)
#define COLOR_C       vec3(0.80, 0.30, 0.60)
#define BLEND_THRESH  0.5

float hash(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 19.19);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(1.7, 9.2);
        a *= 0.5;
    }
    return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 p = (uv - 0.5) * vec2(iResolution.x / iResolution.y, 1.0) * SCALE;
    float t = iTime * SPEED;

    // domain warping: fbm fed into fbm gives the swirly cloud shapes
    vec2 q = vec2(fbm(p + t), fbm(p + vec2(5.2, 1.3) - t));
    float n = fbm(p + 2.0 * q + t);

    vec3 neb = mix(COLOR_A, COLOR_B, clamp(q.x, 0.0, 1.0));
    neb = mix(neb, COLOR_C, smoothstep(0.5, 0.9, n));
    float amt = smoothstep(0.35, 0.85, n) * INTENSITY;

    vec4 term = texture(iChannel0, uv);
    float luma = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float blend = smoothstep(BLEND_THRESH * 0.4, BLEND_THRESH, 1.0 - luma);

    fragColor = vec4(term.rgb + neb * amt * blend, term.a);
}
