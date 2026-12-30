#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform highp sampler2D weighted, reveal;

void main() {
    vec4 sum = texture(weighted, uv);
    vec3 c = sum.rgb / max(sum.a, .0001);
    frag = vec4(mix(c, vec3(.041, .07, .14), texture(reveal, uv).r), 1);
}
