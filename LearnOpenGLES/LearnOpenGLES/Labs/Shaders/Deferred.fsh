#version 300 es
precision highp float;
in vec2 uv;
uniform mat4 view;
uniform float time;
uniform highp sampler2D colors, normals, positions;
out vec4 frag;

void main() {
    bool preview = uv.x < 1.0 / 3.0;
    vec2 p = preview ? fract(uv * 3.0) : uv - vec2(.16, 0);
    vec3 c = texture(colors, p).rgb, n = texture(normals, p).rgb, P = texture(positions, p).rgb;
    if (preview) {
        c = uv.y > .666 ? c : uv.y > .333 ? n * .5 + .5 : P * .095 + vec3(.5, .5, 1);
        if (fract(3.0 * uv.y) < .018 || uv.x > .327)
            c = vec3(.025);
    } else {
        vec3 light = vec3(.12);
        for (int i = 0; i < 14; i++) {
            float a = float(i) * 2.4 + time;
            vec2 xz = (.6 + .21 * float(i)) * vec2(cos(a), sin(a));
            vec3 L = (view * vec4(xz.x, 1.75, xz.y, 1)).xyz - P;
            vec3 tint = .58 + .52 * cos(vec3(0, 2, 4) + float(i) * 1.89);
            light += tint * max(0.0, dot(normalize(L), n)) / (.3 + dot(L, L));
        }
        c *= light;
    }
    frag = vec4(c, 1);
}
