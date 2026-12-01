// Northern-lights curtains waving across the top of the window.
#define INTENSITY     0.35
#define SPEED         0.15
#define GREEN         vec3(0.10, 0.90, 0.50)
#define PURPLE        vec3(0.50, 0.20, 0.90)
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

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float up = 1.0 - uv.y; // Ghostty: y grows downward, so flip to get 1 = top
    float t = iTime * SPEED;
    vec3 aur = vec3(0.0);

    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        float y = 0.78 - fi * 0.05
                + 0.06 * sin(uv.x * 2.5 + t + fi * 1.7)
                + 0.08 * (noise(vec2(uv.x * 3.0 + fi * 5.0, t * 0.7)) - 0.5);
        float d = up - y;
        // sharp lower edge, long fade upward, like a real curtain
        float curtain = d < 0.0 ? exp(d * 25.0) : exp(-d * 6.0);
        float rays = 0.5 + 0.5 * noise(vec2(uv.x * 60.0 + fi * 20.0, t * 2.0));
        aur += mix(GREEN, PURPLE, fi * 0.5) * curtain * rays;
    }
    aur *= smoothstep(0.4, 0.7, up) * INTENSITY;

    vec4 term = texture(iChannel0, uv);
    float luma = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float blend = smoothstep(BLEND_THRESH * 0.4, BLEND_THRESH, 1.0 - luma);

    fragColor = vec4(term.rgb + aur * blend, term.a);
}
