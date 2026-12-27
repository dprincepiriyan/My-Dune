#version 440
#extension GL_GOOGLE_include_directive : require
// A sandstorm that hides everything and blows off to the right.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o storm.frag.qsb storm.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float aspect;
    float night;
    float blown; // 0 all sand, 1 all clear
};

#include "worm.glsl"

void main() {
    vec2 p = vec2(qt_TexCoord0.x * aspect, qt_TexCoord0.y);
    float run = blown * 2.2;
    float dust = noise(vec2(p.x * 1.3 - run * 2.0, p.y * 3.5)) * 0.55 + noise(vec2(p.x * 3.5 - run * 4.5, p.y * 12.0 + run)) * 0.45;
    float streak = noise(vec2(p.x * 5.0 - run * 9.0, p.y * 90.0));
    float grain = noise(vec2(p.x * 260.0 - run * 300.0, p.y * 420.0));
    // The left clears first, along a ragged edge.
    float left = smoothstep(-0.25, 0.25, qt_TexCoord0.x * 0.8 + dust * 0.7 + 0.25 - blown * 2.05);
    float cover = left * mix(1.0, smoothstep(0.25, 0.75, streak * 0.5 + grain * 0.5), min(blown * 1.6, 0.85));
    vec3 light = mix(vec3(0.86, 0.58, 0.33), vec3(0.56, 0.54, 0.52), night);
    vec3 dark = mix(vec3(0.42, 0.24, 0.12), vec3(0.15, 0.16, 0.19), night);
    vec3 col = mix(dark, light, dust * 0.6 + streak * 0.25 + grain * 0.15);
    fragColor = vec4(col, 1.0) * cover * qt_Opacity;
}
