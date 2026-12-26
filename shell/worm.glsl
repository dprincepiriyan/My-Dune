// Shared by worm.frag (lock screen) and sand.frag (wallpaper). Rebuild both after editing.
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

// The mouth: rings of needle teeth pointing at a black throat.
vec4 maw(vec2 q, float radius) {
    float r = length(q) / radius;
    float a = atan(q.y, q.x) / 6.2831853 + 0.5;
    vec2 way = q / max(length(q), 1e-4);
    float lip = 1.0 + 0.05 * noise(way * 6.0 + 9.0) + 0.03 * way.x * way.y;
    vec3 flesh = mix(vec3(0.20, 0.115, 0.07), vec3(0.075, 0.085, 0.12), night);
    vec3 bone = mix(vec3(0.86, 0.66, 0.44), vec3(0.66, 0.73, 0.84), night);
    // Folded skin around the edge, then a gullet that darkens inwards.
    float folds = 0.55 + 0.45 * sin(r * 70.0 + 5.0 * noise(way * 4.0 + r * 6.0));
    vec3 col = flesh * mix(0.25 + 0.3 * smoothstep(0.3, 0.9, r), folds, smoothstep(0.86, 0.90, r));
    col *= smoothstep(0.18, 0.62, r);
    for (int i = 0; i < 4; i++) {
        float n = float(i);
        float count = 150.0 - n * 26.0;
        float at = a * count + n * 0.37;
        float id = mod(floor(at), count);
        float root = 0.44 + n * 0.15;
        float len = (0.17 + 0.10 * hash(vec2(id, n + 2.0)));
        float along = (root - r) / len; // 0 at the gum, 1 at the tip
        float side = abs(fract(at) - 0.5 + 0.12 * (hash(vec2(id, n)) - 0.5));
        float width = 0.40 * (1.0 - along);
        float tooth = smoothstep(width, width - 0.10, side) * step(0.0, along) * step(along, 1.0);
        float shade = (0.18 + 0.82 * along) * (0.30 + 0.70 * n / 3.0) * (1.0 - 1.3 * side);
        col = mix(col, bone * shade, tooth);
    }
    return vec4(col, smoothstep(lip, lip - 0.02, r));
}
