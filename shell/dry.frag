#version 440
// Low battery: the edges of the screen crack like dry ground. A still picture, redrawn only when dry changes.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o dry.frag.qsb dry.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float aspect;
    float dry; // 0 to 1
};

vec2 hash(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 side = min(uv, 1.0 - uv) * vec2(aspect, 1.0);
    float edge = smoothstep(0.025 + 0.055 * dry, 0.0, min(side.x, side.y));
    if (edge <= 0.0) { fragColor = vec4(0.0); return; }
    // Distance to the nearest border between plates of mud.
    vec2 p = uv * vec2(aspect, 1.0) * 26.0, cell = floor(p);
    float first = 9.0, second = 9.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 at = cell + vec2(x, y);
        float d = distance(p, at + hash(at));
        if (d < first) { second = first; first = d; } else second = min(second, d);
    }
    float crack = smoothstep(0.09, 0.02, second - first);
    float alpha = edge * mix(0.45, 0.95, crack);
    vec3 col = mix(vec3(0.55, 0.33, 0.18), vec3(0.08, 0.04, 0.02), crack);
    fragColor = vec4(col, 1.0) * alpha * qt_Opacity;
}
