#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform float pass, index;

void main() {
    float i = uv.x < .5 ? index : 2.0 - index;
    vec2 p = vec2(fract(uv.x * 2.0) - .5, uv.y - .5);
    float a = i * 2.094395;
    p = mat2(cos(a), -sin(a), sin(a), cos(a)) * p;
    if (length((p - vec2(0, .112)) / vec2(.29, .23)) > 1.0)
        discard;
    vec3 c = i < .5 ? vec3(.12, .9, 1) : i < 1.5 ? vec3(1, .24, .18) : vec3(1, .81, .08);
    float opacity = .66;
    float depth = .3 + .12 * i + .22 * p.x;
    float weight = clamp(pow(1.0 - depth, 3.0) * 8.0, .1, 4.0);
    frag = pass == 1.0 ? vec4(c * opacity, opacity) * weight : vec4(c, opacity);
}
