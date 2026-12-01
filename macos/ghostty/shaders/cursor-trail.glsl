// Glowing trail behind the cursor when it jumps. Needs Ghostty >= 1.2 cursor uniforms.
#define DURATION      0.25   // seconds for the trail to catch up
#define OPACITY       0.6
#define MIN_JUMP      1.5    // in cursor widths; smaller moves (typing) draw nothing

float sdSegment(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h);
}

// cursor rect: xy = top-left corner, zw = size (y grows upward)
vec2 center(vec4 r) { return vec2(r.x + r.z * 0.5, r.y - r.w * 0.5); }

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 term = texture(iChannel0, fragCoord / iResolution.xy);

    vec2 cur = center(iCurrentCursor);
    vec2 prev = center(iPreviousCursor);
    float progress = clamp((iTime - iTimeCursorChange) / DURATION, 0.0, 1.0);
    float ease = 1.0 - pow(1.0 - progress, 3.0);
    vec2 tail = mix(prev, cur, ease);

    float w = min(iCurrentCursor.z, iCurrentCursor.w) * 0.5;
    float d = sdSegment(fragCoord, tail, cur);
    float a = (1.0 - smoothstep(w * 0.6, w, d)) * (1.0 - progress) * OPACITY;
    a *= step(MIN_JUMP * iCurrentCursor.z, length(cur - prev));

    fragColor = vec4(mix(term.rgb, iCurrentCursorColor.rgb, a), term.a);
}
