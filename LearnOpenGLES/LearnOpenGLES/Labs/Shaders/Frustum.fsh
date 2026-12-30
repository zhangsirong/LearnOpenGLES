#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform float eyeX;

void main() {
    vec2 point = (uv - .5) * vec2(6, 12);
    float depth = 5.0 + point.y;
    float edge = max(abs(point.x - eyeX) - depth * .5 * tan(3.14159265 / 6.0), abs(depth - 5.0) - 4.0);
    vec3 c = edge < 0.0 ? vec3(.065, .26, .36) : vec3(.026, .054, .1);
    if (abs(edge) < .028)
        c = vec3(.83, .92, 1);
    frag = vec4(c, 1);
}
