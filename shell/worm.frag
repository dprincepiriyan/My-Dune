#version 440
#extension GL_GOOGLE_include_directive : require
// Lock screen: beats ripple the still landscape, a wrong password sinks it, the right one brings the worm.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o worm.frag.qsb worm.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float aspect;
    float night;
    vec4 beats;   // seconds since each of the last four beats
    float thump;  // thumper: 0 up, 1 driven in
    float sink;   // wrong password: 0 to 1 and back
    float rise;   // right password: 0 to 1
    float hour;   // how much of the hour has passed, 0 to 1
};
layout(binding = 1) uniform sampler2D land;

#include "worm.glsl"

float box(vec2 p, vec2 half_) {
    vec2 d = abs(p) - half_;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}
// One ring running outwards from the thumper. Returns the slope of the sand.
float ring(float d, float age) {
    float x = d - age * 0.75;
    return sin(x * 55.0) * exp(-x * x * 260.0) * exp(-age * 2.2) * smoothstep(0.0, 0.08, d);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float quake = max(sink, rise * (1.0 - rise) * 2.0);
    uv.x += quake * 0.006 * sin(time * 71.0);
    uv.y += quake * 0.004 * sin(time * 93.0);
    vec2 p = vec2(uv.x * aspect, uv.y);

    // Lying flat, the ground looks squashed: count depth more than width.
    vec2 foot = vec2(aspect * 0.5, 0.80);
    vec2 flat_ = (p - foot) * vec2(1.0, 3.4);
    float d = length(flat_);
    float sand = smoothstep(0.64, 0.74, uv.y);
    float slope = (ring(d, beats.x) + ring(d, beats.y) + ring(d, beats.z) + ring(d, beats.w)) * sand;
    // Sinking drags the sand towards the thumper, turning as it goes.
    float pit = sink * exp(-d * 3.2) * sand;
    vec2 pull = -flat_ * vec2(1.0, 0.3) * pit * 0.9 + vec2(-flat_.y, flat_.x * 0.3) * pit * 0.8;
    vec2 at = clamp(uv + vec2(pull.x / aspect, slope * 0.012 + pull.y - pit * 0.10), 0.001, 0.999);

    vec4 ground = texture(land, at);
    vec3 col = ground.rgb;
    vec3 grain = mix(vec3(0.93, 0.64, 0.37), vec3(0.42, 0.51, 0.64), night);
    float drift = noise(vec2(p.x * 1.8 - time * 0.4, p.y * 26.0)) * 0.65 + noise(vec2(p.x * 5.0 - time * 1.1, p.y * 56.0)) * 0.35;
    col = mix(col, grain, smoothstep(0.45, 0.85, drift) * ground.a);
    col += grain * slope * 0.55;
    col *= 1.0 - 0.85 * pit;

    // The big moon is the hour hand: a shadow has covered it by the end of the hour.
    vec2 moon = p - vec2(aspect * 0.70, 0.40);
    float shadow = smoothstep(0.1515, 0.1485, length(moon + vec2(0.31 * (1.0 - hour), 0.0)));
    float face = smoothstep(0.1515, 0.1485, length(moon));
    col = mix(col, mix(vec3(0.10, 0.06, 0.045), vec3(0.03, 0.04, 0.07), night), 0.93 * shadow * face * step(uv.y, 0.62));

    // Thumper: a rod in the sand with a weight that drops on every beat.
    vec2 t = p - foot;
    t.y -= sink * 0.16;
    float buried = smoothstep(foot.y + 0.002, foot.y - 0.002, p.y);
    float rod = min(box(t + vec2(0.0, 0.055), vec2(0.0028, 0.060)), box(t + vec2(0.0, 0.112), vec2(0.0065, 0.004)));
    rod = min(rod, box(t + vec2(0.0, 0.088 - 0.040 * thump), vec2(0.0085, 0.014)));
    vec3 metal = mix(vec3(0.05, 0.03, 0.025), vec3(0.012, 0.016, 0.028), night);
    metal += grain * 0.5 * smoothstep(0.001, 0.006, t.x);
    col = mix(col, metal, smoothstep(0.0012, -0.0012, rod) * buried);

    if (rise > 0.0) {
        // Up out of the sand first, then over the camera until only the throat is left.
        float up = smoothstep(0.0, 0.55, rise);
        float over = smoothstep(0.45, 1.0, rise);
        float radius = mix(0.12, 0.44, up) + 9.0 * over * over * over;
        vec2 q = p - vec2(aspect * 0.5, mix(1.25, 0.52, up));
        float dust = noise(p * 5.0 + time) * 0.6 + noise(p * 13.0 - time) * 0.4;
        col = mix(col, grain * 0.55, up * smoothstep(1.9, 0.9, length(q) / radius) * dust);
        vec4 mouth = maw(q, radius);
        col = mix(col, mouth.rgb, mouth.a);
        // Sand it pushes up stands in front of it until it comes for the camera.
        float bank = 0.86 - 0.10 * up * exp(-pow((p.x - aspect * 0.5) * 2.6, 2.0)) + 0.05 * noise(vec2(p.x * 7.0, time)) + 0.6 * over;
        vec3 heap = grain * mix(0.50, 0.16, smoothstep(0.0, 0.22, p.y - bank)) * (0.75 + 0.5 * noise(vec2(p.x * 9.0, p.y * 30.0 - time * 3.0)));
        col = mix(col, heap, smoothstep(-0.05, 0.05, p.y - bank) * smoothstep(0.0, 0.15, rise));
        col *= 1.0 - smoothstep(0.85, 1.0, rise);
    }
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
