#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform float time;

void main() {
    vec2 p = 2.0 * uv - 1.0;
    float r = length(p);
    vec3 c = vec3(.003, .009, .023);
    c += vec3(.02, 1.7, 4.5) * exp(-75.0 * abs(r - .71));
    c += vec3(5.0, 1.6, .035) * exp(-23.0 * abs(r - .46));
    for (int i = 0; i < 8; i++) {
        float a = float(i) * .785398 + time;
        vec2 q = p - .71 * vec2(cos(a), sin(a));
        c += vec3(3.0, .16, .48) * smoothstep(.067, .07, .11 - length(q));
    }
    c += vec3(.32, 3, 2.2) * max(0.0, 1.0 - 4.0 * r);
    frag = vec4(c, 1);
}
