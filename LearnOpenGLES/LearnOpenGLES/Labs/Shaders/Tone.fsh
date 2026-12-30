#version 300 es
precision highp float;
in vec2 uv;
uniform highp sampler2D scene, glow;
uniform float mode;
out vec4 frag;

void main() {
    vec3 c = texture(scene, uv).rgb;
    if (uv.x > .5 && mode > 0.0)
        c += texture(glow, uv).rgb * (mode == 1.0 ? .72 : .24);
    if (uv.x > .5 || mode > 0.0)
        c = 1.0 - exp(-c * .82);
    if (abs(uv.x - .5) < .003)
        c = vec3(.1);
    frag = vec4(pow(c, vec3(1.0 / 2.2)), 1);
}
