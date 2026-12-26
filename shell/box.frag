#version 440
// Lock screen: the pain box. Each key heats it, a wrong password brings the needle, the right one opens it.
// Rebuild after editing: /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" -o box.frag.qsb box.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float aspect;
    float night;
    float heat;    // 0 cold, 1 burning
    float needle;  // wrong password: 0 away, 1 at the neck
    float opening; // right password: 0 to 1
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
float box(vec2 p, vec2 half_) {
    vec2 d = abs(p) - half_;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.54);
    vec3 cold = mix(vec3(0.62, 0.50, 0.36), vec3(0.42, 0.52, 0.68), night);
    vec3 ember = mix(vec3(0.75, 0.16, 0.03), vec3(1.0, 0.62, 0.25), heat * heat);

    // A bare room: one soft light from above, the box, and its shadow on the table.
    vec3 col = cold * 0.10 * exp(-dot(p - vec2(0.0, -0.25), p - vec2(0.0, -0.25)) * 3.5);
    float table = smoothstep(0.168, 0.176, p.y);
    col = mix(col, cold * 0.075 * exp(-p.x * p.x * 2.5) * smoothstep(0.55, 0.17, p.y), table);
    col *= 1.0 - 0.8 * table * exp(-pow(max(abs(p.x) - 0.20, 0.0) * 9.0, 2.0)) * exp(-(p.y - 0.17) * 16.0);
    // The heat spills onto the table.
    col += ember * heat * 0.30 * table * exp(-p.x * p.x * 22.0) * exp(-(p.y - 0.17) * 13.0);

    // Opening pulls the two halves apart; the camera moves into the gap.
    float zoom = 1.0 + 7.0 * opening * opening * opening;
    vec2 b = p / zoom;
    float shift = 0.10 * smoothstep(0.0, 0.7, opening);
    float seen = step(shift, abs(b.x));
    b.x -= sign(b.x) * shift;

    float body = box(b, vec2(0.20, 0.165)) - 0.006;
    // The lid, seen slightly from above.
    float lidY = (b.y + 0.171) / 0.045;
    float lid = max(max(-lidY - 1.0, lidY), abs(b.x) - 0.206 - 0.028 * lidY);
    float worn = 0.75 + 0.35 * noise(b * vec2(14.0, 90.0)) + 0.15 * noise(b * 260.0);
    float light = smoothstep(0.17, -0.17, b.y);
    vec3 metal = cold * (0.07 + 0.25 * light * light * exp(-b.x * b.x * 14.0)) * worn;
    // Engraved frame around the hole, lines at the corners.
    float hole = box(b - vec2(0.0, 0.012), vec2(0.082, 0.070)) - 0.012;
    metal *= 1.0 - 0.6 * smoothstep(0.0022, 0.0008, abs(hole - 0.022));
    metal *= 1.0 - 0.5 * smoothstep(0.0020, 0.0006, abs(abs(b.x) - 0.165)) * step(0.022, hole);
    metal += cold * 0.45 * light * light * smoothstep(0.0035, 0.0, abs(body + 0.002));
    // The hole's lower lip catches the light, its upper one is in shadow.
    metal += cold * 0.22 * smoothstep(0.006, 0.0, hole) * smoothstep(-0.01, 0.07, b.y);
    metal += ember * heat * 0.55 * exp(-max(hole, 0.0) * 26.0);
    // Inside the hole: black when cold, coals when hot.
    vec2 c = b - vec2(0.0, 0.012);
    float coals = noise(c * 20.0 + vec2(1.5 * noise(c * 16.0 - time * 0.4), time * 0.9)) * 0.7 + noise(c * 47.0 + vec2(0.0, time * 1.6)) * 0.3;
    float depth = exp(-dot(c, c) * mix(420.0, 170.0, heat));
    vec3 fire = ember * heat * depth * (0.7 + 1.3 * coals) + vec3(1.0, 0.85, 0.55) * pow(heat, 3.0) * exp(-dot(c, c) * 900.0) * 0.7;
    metal = mix(metal, fire, smoothstep(0.001, -0.001, hole));

    col = mix(col, cold * 0.26 * worn, smoothstep(0.001, -0.001, abs(b.x) - 0.206 - 0.028 * lidY) * step(lidY, 0.0) * step(-1.0, lidY) * seen);
    col = mix(col, metal, smoothstep(0.001, -0.001, body) * seen);
    col += ember * heat * 0.10 * exp(-length(p) * 4.0);
    // Between the halves: light at first, then the dark you walk into.
    float gap = zoom * 0.10 * smoothstep(0.0, 0.7, opening);
    float slot = smoothstep(gap + 0.001, gap - 0.004, abs(p.x)) * smoothstep(0.168 * zoom, 0.150 * zoom, abs(p.y)) * step(0.0001, opening);
    float mid = abs(p.x) / max(gap, 0.0001);
    vec3 blaze = mix(ember * 1.2, vec3(1.0, 0.93, 0.78), exp(-mid * mid * 3.0));
    col = mix(col, blaze * smoothstep(0.0, 1.0, mid + 1.2 - 2.6 * smoothstep(0.25, 0.8, opening)), slot);
    col += ember * 0.8 * exp(-abs(p.x) * 7.0 / zoom) * smoothstep(0.0, 0.15, opening) * smoothstep(0.7, 0.3, opening) * exp(-p.y * p.y * 5.0);
    col *= 1.0 - smoothstep(0.7, 1.0, opening);

    // The gom jabbar comes from the right and stops short.
    vec2 n = p - vec2(mix(1.3, 0.13, needle), -0.255);
    float taper = 0.0045 * smoothstep(0.0, 0.32, n.x);
    float steel = smoothstep(taper + 0.0009, taper - 0.0006, abs(n.y)) * step(0.0, n.x);
    col = mix(col, vec3(0.80, 0.86, 0.92) * (0.75 - 90.0 * n.y), steel * step(0.001, needle));
    col += vec3(0.9, 0.95, 1.0) * exp(-length(n) * 90.0) * needle;

    col += (hash(uv * 913.0) - 0.5) / 200.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
