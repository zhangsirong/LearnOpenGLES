#version 300 es
layout(location = 0) in vec2 point;
layout(location = 1) in vec4 placement;
uniform float time;
out vec3 color;

void main() {
    float a = time * (1. + placement.w * 2.) + placement.w * 6.28;
    vec2 q = mat2(cos(a), sin(a), -sin(a), cos(a)) * point * placement.z;
    gl_Position = vec4(placement.xy + q, 0, 1);
    color = mix(vec3(.11, .8, .91), vec3(1, .68, .26), placement.w);
}
