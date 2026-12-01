// Old CRT monitor: curved glass, scanlines, color fringing, vignette.
#define CURVATURE     5.0     // higher = flatter screen
#define SCANLINE      0.12    // 0 = off
#define ABERRATION    0.0015  // RGB split
#define VIGNETTE      0.35
#define FLICKER       0.01

vec2 curve(vec2 uv) {
    uv = uv * 2.0 - 1.0;
    vec2 off = abs(uv.yx) / CURVATURE;
    uv += uv * off * off;
    return uv * 0.5 + 0.5;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = curve(fragCoord / iResolution.xy);
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
        fragColor = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    vec4 term = texture(iChannel0, uv);
    vec3 col = vec3(texture(iChannel0, uv + vec2(ABERRATION, 0.0)).r,
                    term.g,
                    texture(iChannel0, uv - vec2(ABERRATION, 0.0)).b);

    col *= 1.0 - SCANLINE * (0.5 + 0.5 * sin(uv.y * iResolution.y * 1.57));
    float vig = 16.0 * uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y);
    col *= mix(1.0 - VIGNETTE, 1.0, pow(vig, 0.3));
    col *= 1.0 - FLICKER + FLICKER * sin(iTime * 110.0);

    fragColor = vec4(col, term.a);
}
