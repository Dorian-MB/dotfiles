#define LAYERS        3
#define DENSITY       20.0
#define STAR_SIZE     0.06
#define BRIGHTNESS    0.6
#define STAR_COLOR    vec3(0.9, 0.93, 1.0)
#define BLEND_THRESH  0.5

#define FLY_SPEED     0.04   // how fast you're moving forward

float hash(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 19.19);
    return fract(p.x * p.y);
}

float starCell(vec2 cellID, vec2 cellUV, float layer, float t) {
    vec2 seed = cellID + vec2(layer * 17.3, layer * 5.7);
    vec2 pos = vec2(0.2 + hash(seed) * 0.6, 0.2 + hash(seed + 0.5) * 0.6);

    float dist = length(cellUV - pos);
    float size = STAR_SIZE * (0.4 + hash(seed + 2.0) * 0.6);

    float twinkleSpeed = 0.3 + hash(seed + 5.0) * 0.5;
    float twinklePhase = hash(seed + 6.0) * 6.28318;
    float twinkle = 0.75 + 0.25 * sin(t * twinkleSpeed + twinklePhase);

    float alpha = (0.5 + hash(seed + 3.0) * 0.5) * BRIGHTNESS * twinkle;

    return alpha * (1.0 - smoothstep(size * 0.1, size * 0.5, dist));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;

    // center the UV so origin is middle of screen
    vec2 centeredUV = (uv - 0.5) * vec2(aspect, 1.0);

    float t = iTime;
    float brightness = 0.0;

    for (int i = 0; i < LAYERS; i++) {
        float fi = float(i);

        // each layer zooms at a different depth — parallax
        float depth = 0.4 + fi * 0.5;
        float scale = DENSITY * (1.0 + fi * 0.4);

        // fade out stars as they fly past the edges
        float edgeFade = 1.0 - smoothstep(0.3, 0.8, length(centeredUV));

        // two copies half a cycle apart, crossfaded: each is invisible when its
        // zoom wraps from 2 back to 1, so the reset never shows
        for (int k = 0; k < 2; k++) {
            float fk = float(k);
            float ph = fract(t * FLY_SPEED * depth + fk * 0.5);
            float zoom = exp2(ph);                  // 1 -> 2, constant apparent speed
            float w = 1.0 - abs(ph * 2.0 - 1.0);    // weights of both copies sum to 1

            // expand UV outward from center over time
            vec2 gridUV = centeredUV / zoom * scale;
            vec2 cellID = floor(gridUV) + fk * 31.0; // different stars per copy
            vec2 cellUV = fract(gridUV);

            brightness += starCell(cellID, cellUV, fi, t) * (1.0 - fi * 0.2) * edgeFade * w;
        }
    }

    vec4 term = texture(iChannel0, uv);
    float luma = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float blend = smoothstep(BLEND_THRESH * 0.4, BLEND_THRESH, 1.0 - luma);
    vec3 col = term.rgb + STAR_COLOR * brightness * blend;

    fragColor = vec4(col, term.a);
}
