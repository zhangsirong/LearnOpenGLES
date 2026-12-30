#version 300 es
precision highp float;
in vec2 uv;
uniform sampler2D picture;
out vec4 frag;

float value(int i, int j) {
    vec2 d = vec2(i, j) / vec2(textureSize(picture, 0));
    return dot(texture(picture, uv + d).rgb, vec3(.299, .587, .114));
}

void main() {
    float x =
        value(1, -1) + 2. * value(1, 0) + value(1, 1) - value(-1, -1) - 2. * value(-1, 0) - value(-1, 1);
    float y =
        value(-1, 1) + 2. * value(0, 1) + value(1, 1) - value(-1, -1) - 2. * value(0, -1) - value(1, -1);
    vec3 edge = vec3(.04, .09, .15) + vec3(.28, .91, .8) * length(vec2(x, y));
    frag = vec4(uv.x < .5 ? texture(picture, uv).rgb : edge, 1);
}
