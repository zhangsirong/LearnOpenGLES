#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;

vec3 decode(vec3 c) {
    return mix(pow((c + .055) / 1.055, vec3(2.4)), c / 12.92, lessThanEqual(c, vec3(.04045)));
}

vec3 encode(vec3 c) {
    return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - .055, c * 12.92, lessThanEqual(c, vec3(.0031308)));
}

void main() {
    float y = fract(2.0 * uv.y);
    vec3 c = y < .33 ? vec3(.22, .78, 1) : y < .66 ? vec3(1, .52, .2) : vec3(1);
    float light = (floor(16.0 * uv.x) + .5) / 16.0;
    vec3 result = uv.y > .5 ? c * light : encode(decode(c) * light);
    if (y < .07 || y > .93)
        result = vec3(.032, .062, .12);
    frag = vec4(result, 1);
}
