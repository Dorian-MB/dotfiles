// Parallax snowfall with a light wind. Same grid trick as space.glsl.
#define LAYERS        3
#define DENSITY       0.35   // fraction of grid cells holding a flake
#define BRIGHTNESS    0.35
#define SPEED         0.08
#define WIND          0.03
#define SNOW_COLOR    vec3(0.92, 0.95, 1.0)
#define BLEND_THRESH  0.5

float hash(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 19.19);
    return fract(p.x * p.y);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 p = uv * vec2(iResolution.x / iResolution.y, 1.0);
    float t = iTime;
    float snow = 0.0;

    for (int i = 0; i < LAYERS; i++) {
        float fi = float(i);
        float scale = 10.0 + fi * 8.0;          // far layers: smaller, slower, dimmer
        float speed = SPEED * (1.0 - fi * 0.25);

        vec2 q = p;
        q.y -= t * speed;                        // falling (Ghostty: y grows downward)
        q.x += t * WIND + 0.05 * sin(t * 0.5 + fi);
        q = q * scale + fi * 13.7;

        vec2 id = floor(q), f = fract(q);
        float h = hash(id);
        if (h > DENSITY) continue;

        vec2 pos = vec2(0.25 + 0.5 * hash(id + 1.3), 0.25 + 0.5 * hash(id + 7.1));
        pos.x += 0.2 * sin(t * 1.5 * (0.5 + h) + h * 6.28318);  // flutter

        float size = 0.08 + 0.06 * hash(id + 3.3);
        float d = length(f - pos);
        snow += (1.0 - smoothstep(size * 0.3, size, d)) * (1.0 - fi * 0.3);
    }

    vec4 term = texture(iChannel0, uv);
    float luma = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float blend = smoothstep(BLEND_THRESH * 0.4, BLEND_THRESH, 1.0 - luma);

    fragColor = vec4(term.rgb + SNOW_COLOR * snow * BRIGHTNESS * blend, term.a);
}
