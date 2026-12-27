#version 440
#extension GL_GOOGLE_include_directive : require
// A taken screenshot: a shield flares across it, then it crumbles and the wind takes it.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o shot.frag.qsb shot.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float night;
    vec2 res;  // of the screen
    vec4 area; // of the picture: x, y, width, height
};
layout(binding = 1) uniform sampler2D picture;

#include "worm.glsl"

float speck(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void main() {
    vec2 px = qt_TexCoord0 * res - area.xy;
    float shield = clamp(progress / 0.42, 0.0, 1.0);
    float wind = clamp((progress - 0.34) / 0.66, 0.0, 1.0);

    // The same sand as a closing window in niri/config.kdl.
    float drift = noise(px / vec2(140.0, 45.0) + 7.0);
    float grain = speck(floor(px / 2.0));
    float gone = clamp(wind * 2.0 - px.x / area.z * 0.55 - drift * 0.45, 0.0, 1.0);
    vec2 at = px - vec2(gone * gone * (90.0 + 160.0 * grain), gone * (drift - 0.9) * 90.0);

    // The shield: a ring running outwards that smears what is under it.
    vec2 from = (at - area.zw * 0.5) / max(area.z, area.w);
    float ring = exp(-pow((length(from) - shield * 0.85) * 9.0, 2.0)) * (1.0 - smoothstep(0.8, 1.0, shield));
    vec2 uv = at / area.zw;
    if (gone > grain || uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) { fragColor = vec4(0.0); return; }
    float smear = (noise(vec2(at.y * 0.25, shield * 20.0)) - 0.5) * ring;
    vec3 col = texture(picture, clamp(uv + vec2(smear * 0.06, 0.0), 0.0, 1.0)).rgb;

    float cells = 0.5 + 0.5 * noise(at * 0.12 + shield * 6.0);
    vec2 side = min(at, area.zw - at);
    float rim = exp(-min(side.x, side.y) * 0.12) * sin(shield * 3.14159);
    col += vec3(0.29, 0.62, 0.95) * (ring * cells * 0.7 + rim * 0.5);
    col = mix(col, vec3(0.80, 0.66, 0.47) * (0.6 + 0.4 * grain), min(gone * 1.6, 0.85));
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
