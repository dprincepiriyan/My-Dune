#version 440
// Blowing sand over the still landscape. Runs every frame, so keep it cheap.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o sand.frag.qsb sand.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float aspect;
    float night;
};
layout(binding = 1) uniform sampler2D land;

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

void main() {
    vec4 ground = texture(land, qt_TexCoord0);
    vec3 col = ground.rgb;
    if (ground.a > 0.01) {
        vec2 p = vec2(qt_TexCoord0.x * aspect, qt_TexCoord0.y);
        // Two sheets at different speeds: the near one is faster and takes over lower down.
        float far = noise(vec2(p.x * 2.4 - time * 0.22, p.y * 34.0)) * 0.65 + noise(vec2(p.x * 6.0 - time * 0.60, p.y * 70.0)) * 0.35;
        float close = noise(vec2(p.x * 1.8 - time * 0.55, p.y * 24.0 - p.x * 2.0)) * 0.65 + noise(vec2(p.x * 5.0 - time * 1.50, p.y * 52.0)) * 0.35;
        float gust = mix(far, close, smoothstep(0.62, 0.9, p.y));
        col = mix(col, mix(vec3(0.93, 0.64, 0.37), vec3(0.42, 0.51, 0.64), night), smoothstep(0.45, 0.85, gust) * ground.a);
    }
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
