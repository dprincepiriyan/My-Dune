#version 440
// The still landscape, drawn once. Alpha is not opacity: it says how much moving sand sand.frag may add.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o dunes.frag.qsb dunes.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float aspect;
    float night; // 0 day, 1 night
};

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
    return noise(p) * 0.55 + noise(p * 2.1 + 7.0) * 0.3 + noise(p * 4.3 + 19.0) * 0.15;
}
// Folding the noise gives dunes their knife-edge crests.
float crest(float x, float seed) {
    return 1.0 - abs(2.0 * noise(vec2(x, seed)) - 1.0) + 0.12 * noise(vec2(x * 3.0, seed + 5.0));
}
vec3 moon(vec3 col, vec2 p, vec2 at, float r, vec3 tint) {
    float d = length(p - at);
    col += tint * 0.22 * exp(-max(d - r, 0.0) * 7.0);
    float face = 0.85 + 0.15 * fbm(p * 14.0);
    return mix(col, tint * face, smoothstep(r + 0.0015, r - 0.0015, d));
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = vec2(uv.x * aspect, uv.y);

    vec3 haze = mix(vec3(0.72, 0.43, 0.22), vec3(0.17, 0.23, 0.33), night);
    vec3 col = mix(mix(vec3(0.09, 0.055, 0.04), vec3(0.012, 0.018, 0.040), night), haze, pow(smoothstep(0.0, 0.66, uv.y), 1.7));
    // One star in some cells of a grid, fading out towards the horizon.
    vec2 cell = floor(p * 70.0);
    vec2 spot = 0.2 + 0.6 * vec2(hash(cell + 3.0), hash(cell + 8.0));
    float star = step(0.86, hash(cell)) * smoothstep(0.09, 0.02, length(fract(p * 70.0) - spot)) * (0.35 + 0.65 * hash(cell + 21.0));
    col += vec3(0.80, 0.88, 1.0) * star * night * smoothstep(0.58, 0.15, uv.y);
    col = moon(col, p, vec2(aspect * 0.70, 0.40), 0.15, mix(vec3(0.96, 0.78, 0.56), vec3(0.80, 0.86, 0.94), night));
    col = moon(col, p, vec2(aspect * 0.53, 0.20), 0.032, mix(vec3(0.80, 0.68, 0.56), vec3(0.62, 0.70, 0.82), night));
    col = mix(col, haze, 0.35 * smoothstep(0.3, 0.62, uv.y) * fbm(vec2(p.x * 1.6, p.y * 7.0)));

    float moving = 0.0;
    for (int i = 0; i < 4; i++) {
        float n = float(i);
        float near = n / 3.0;
        float freq = mix(2.2, 0.85, near);
        float seed = 3.0 + n * 11.0;
        float amp = mix(0.05, 0.20, near);
        float base = mix(0.63, 0.98, near);
        float x = p.x * freq + n * 4.7;
        float top = base - amp * crest(x, seed);
        float below = uv.y - top;

        // Sand tears off this crest and thins out above it.
        moving = max(moving, 0.65 * exp(-max(-below, 0.0) * mix(60.0, 22.0, near)));

        // Skewing the slope test with depth sweeps the shadow edge down the face.
        float sx = x + below * 1.6 * freq + 0.10 * sin(below * 22.0);
        float slope = crest(sx + 0.03, seed) - crest(sx - 0.03, seed);
        float lit = smoothstep(-0.035, 0.035, slope);
        vec3 light = mix(vec3(0.70, 0.42, 0.22), vec3(0.60, 0.32, 0.15), near);
        vec3 dark = mix(vec3(0.46, 0.26, 0.14), vec3(0.085, 0.05, 0.035), near);
        light = mix(light, mix(vec3(0.25, 0.32, 0.43), vec3(0.20, 0.25, 0.34), near), night);
        dark = mix(dark, mix(vec3(0.12, 0.16, 0.24), vec3(0.022, 0.030, 0.052), near), night);
        vec3 sand = mix(dark, light, lit * mix(1.0, 0.75, near));
        sand *= 1.0 - 0.10 * near * sin(uv.y * 420.0 + 16.0 * noise(p * 5.0)) * lit;
        sand *= mix(1.0, 0.45, near * smoothstep(0.0, 0.35, below));
        sand = mix(sand, haze, 0.55 * (1.0 - near));
        float cover = smoothstep(-0.0008, 0.0008, below);
        col = mix(col, sand, cover);
        moving = mix(moving, 0.35 * near, cover);
    }

    col += (hash(uv * 913.0) - 0.5) / 200.0;
    fragColor = vec4(col, moving);
}
