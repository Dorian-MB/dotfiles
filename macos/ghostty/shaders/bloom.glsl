// Bright text bleeds a soft neon glow. Static: no animation cost.
#define RADIUS        3       // samples each side (7x7 kernel)
#define SPREAD        2.0     // pixels between samples
#define THRESHOLD     0.55    // only pixels brighter than this glow
#define INTENSITY     0.6

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = SPREAD / iResolution.xy;
    vec4 term = texture(iChannel0, uv);

    vec3 glow = vec3(0.0);
    float total = 0.0;
    for (int x = -RADIUS; x <= RADIUS; x++) {
        for (int y = -RADIUS; y <= RADIUS; y++) {
            vec3 s = texture(iChannel0, uv + vec2(float(x), float(y)) * px).rgb;
            float l = dot(s, vec3(0.299, 0.587, 0.114));
            float w = exp(-float(x * x + y * y) / (float(RADIUS * RADIUS) * 0.5));
            glow += s * smoothstep(THRESHOLD, 1.0, l) * w;
            total += w;
        }
    }

    fragColor = vec4(term.rgb + glow / total * INTENSITY, term.a);
}
