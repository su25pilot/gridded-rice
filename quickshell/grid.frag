#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 cursor;
    float hover;
};

const float STEP = 28.0;
const float MARGIN = 40.0;

vec2 unwarp(vec2 p) {
    vec2 q = p;
    for (int i = 0; i < 3; i++) {
        vec2 v = q - cursor;
        q = p - v * 0.16 * hover * exp(-dot(v, v) / 22500.0);
    }
    return q;
}

vec2 axisLine(float c) {
    float i = floor((c - 0.5) / STEP + 0.5);
    float aa = fwidth(c);
    float cov = clamp((0.5 + 0.5 * aa - abs(c - 0.5 - i * STEP)) / aa, 0.0, 1.0);
    return mod(i, 5.0) < 0.5 ? vec2(0.0, cov) : vec2(cov, 0.0);
}

float tick(float t, float d, float span) {
    float s = t - 0.5;
    float n = floor(s / 10.0 + 0.5);
    float len = mod(n, 10.0) < 0.5 ? 6.0 : 3.0;
    float within = step(0.0, n) * step(n * 10.0, span);
    float across = clamp(1.0 - abs(s - n * 10.0), 0.0, 1.0);
    float reach = clamp(d - 1.5, 0.0, 1.0) * clamp(len + 2.5 - d, 0.0, 1.0);
    return within * across * reach;
}

float arrow(float along, float at, float d) {
    float h = d - 2.0;
    float edge = clamp(4.0 * h / 7.0 + 0.5 - abs(along - at), 0.0, 1.0);
    return edge * clamp(h + 0.5, 0.0, 1.0) * clamp(7.5 - h, 0.0, 1.0);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec2 q = unwarp(p);
    vec2 gx = axisLine(q.x);
    vec2 gy = axisLine(q.y);

    float t = mix(1.0, clamp(length(p - cursor) / 260.0, 0.0, 1.0), hover);
    float minor = max(gx.x, gy.x) * mix(0.16, 0.05, t);
    float major = max(gx.y, gy.y) * mix(0.3, 0.1, t);
    float grid = 1.0 - (1.0 - minor) * (1.0 - major);

    vec2 lo = vec2(MARGIN);
    vec2 hi = size - MARGIN;

    float ruler = max(
        tick(p.x - lo.x, lo.y - p.y, hi.x - lo.x + 20.0),
        tick(p.y - lo.y, lo.x - p.x, hi.y - lo.y - 10.0)
    );

    vec2 m = clamp(cursor, lo, hi);
    float pointer = max(
        arrow(p.x, m.x, lo.y - p.y),
        arrow(p.y, m.y, lo.x - p.x)
    );

    vec3 col = vec3(0.0235);
    col = mix(col, vec3(1.0), grid);
    col = mix(col, vec3(1.0), 0.25 * ruler);
    col = mix(col, vec3(0.929), 0.85 * hover * pointer);
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
