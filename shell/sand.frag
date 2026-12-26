#version 440
#extension GL_GOOGLE_include_directive : require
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
    float stir;  // wormsign: 0 still sand, 1 a high mound
    float rise;  // 0 under the sand, 1 mouth above it
    float where; // how far across the screen the worm is, 0 to 1
};
layout(binding = 1) uniform sampler2D land;

#include "worm.glsl"

void main() {
    vec2 p = vec2(qt_TexCoord0.x * aspect, qt_TexCoord0.y);
    vec2 q = p - vec2(mix(-0.4, aspect + 0.4, where), 0.80);
    float mound = 0.0;
    // Everything about the worm is skipped away from it, and most of the time there is none.
    bool near = stir > 0.0 && abs(q.x) < 0.9 && q.y > -0.30 && q.y < 0.14;
    if (near) {
        // Steep in front, a long tail of loosened sand behind.
        float along = q.x > 0.0 ? q.x * 9.0 : q.x * 2.6;
        mound = stir * exp(-along * along) * smoothstep(-0.13, -0.02, q.y) * smoothstep(0.10, 0.0, q.y);
    }
    vec4 ground = texture(land, qt_TexCoord0 + vec2(0.0, 0.055 * mound));
    vec3 col = ground.rgb;
    if (ground.a > 0.01) {
        // Two sheets at different speeds: the near one is faster and takes over lower down.
        float far = noise(vec2(p.x * 2.4 - time * 0.22, p.y * 34.0)) * 0.65 + noise(vec2(p.x * 6.0 - time * 0.60, p.y * 70.0)) * 0.35;
        float close = noise(vec2(p.x * 1.8 - time * 0.55, p.y * 24.0 - p.x * 2.0)) * 0.65 + noise(vec2(p.x * 5.0 - time * 1.50, p.y * 52.0)) * 0.35;
        float gust = mix(far, close, smoothstep(0.62, 0.9, p.y));
        col = mix(col, mix(vec3(0.93, 0.64, 0.37), vec3(0.42, 0.51, 0.64), night), smoothstep(0.45, 0.85, gust) * ground.a);
    }
    if (near) {
        vec3 grain = mix(vec3(0.93, 0.64, 0.37), vec3(0.42, 0.51, 0.64), night);
        float churn = noise(vec2(p.x * 16.0 - time * 1.5, p.y * 60.0)) * 0.6 + noise(p * 48.0 + time) * 0.4;
        // Lit crest, dark flank, dust thrown up along the tail.
        col += grain * mound * 0.45 * smoothstep(0.02, -0.07, q.y) * churn;
        col *= 1.0 - 0.55 * mound * smoothstep(-0.03, 0.05, q.y);
        float tail = exp(-pow((q.x + 0.12) * 3.2, 2.0)) * exp(-pow((q.y + 0.055) * 11.0, 2.0));
        col = mix(col, grain * 0.8, 0.75 * stir * tail * smoothstep(0.35, 0.85, noise(vec2(p.x * 5.0 - time * 0.5, p.y * 14.0 + time * 0.4)) * 0.6 + churn * 0.4));
        if (rise > 0.0 && abs(q.x) < 0.45) {
            vec2 m = q - vec2(0.0, mix(0.20, -0.10, rise));
            vec4 mouth = length(m) < 0.19 ? maw(m, 0.17) : vec4(0.0);
            float bank = 0.02 - 0.03 * exp(-q.x * q.x * 30.0) + 0.02 * noise(vec2(p.x * 14.0, time * 0.8));
            col = mix(col, mouth.rgb, mouth.a * smoothstep(bank + 0.02, bank - 0.02, q.y));
            float spill = exp(-q.x * q.x * 22.0) * smoothstep(bank - 0.05, bank, q.y) * smoothstep(bank + 0.09, bank, q.y);
            col = mix(col, grain * (0.35 + 0.5 * churn), rise * spill);
        }
    }
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
