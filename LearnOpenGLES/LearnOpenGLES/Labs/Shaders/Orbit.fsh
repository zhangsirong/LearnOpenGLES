#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform sampler2D scene;

void main() {
    vec2 p = uv - .5;
    vec3 c = texture(scene, uv).rgb;
    float scan = .93 + .07 * cos(uv.y * 6.283185 * 110.0);
    c += vec3(.04, .06, .13) * (1.0 - abs(uv.y - .46));
    frag = vec4(c * (1.12 - dot(p, p) * 1.4) * scan, 1);
}
