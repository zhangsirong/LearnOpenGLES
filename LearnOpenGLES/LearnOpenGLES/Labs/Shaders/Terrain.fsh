#version 300 es
precision highp float;
in vec3 color, bary;
uniform float wire;
out vec4 frag;

void main() {
    vec3 d = smoothstep(vec3(0), max(fwidth(bary), vec3(.0001)), bary);
    float interior = min(min(d.x, d.y), d.z);
    frag = vec4(color * mix(1.0, .32 + .68 * interior, wire), 1);
}
