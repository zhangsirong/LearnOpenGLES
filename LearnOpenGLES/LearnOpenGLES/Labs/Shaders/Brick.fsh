#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform sampler2D brick;
uniform float time, parallax;

vec2 intersection(vec2 p, vec3 viewTS) {
    vec2 stepUV = .075 * viewTS.xy / viewTS.z / 32.0;
    float depth = 0.0;
    for (int i = 0; i < 32; i++) {
        if (depth >= 1.0 - texture(brick, p).a)
            break;
        p -= stepUV;
        depth += 1.0 / 32.0;
    }
    return p;
}

void main() {
    vec2 q = vec2(fract(uv.x * 2.0) * .5, uv.y) - vec2(.25, .5);
    float angle = parallax * (.79 + .29 * sin(time));
    vec3 T = vec3(cos(angle), 0, -sin(angle)), B = vec3(0, 1, 0);
    mat3 worldToTangent = transpose(mat3(T, B, cross(T, B)));
    vec2 p = (q + .5) * 2.1;
    vec3 light = normalize(worldToTangent * vec3(.46 * sin(time * 2.8) - q.x, .31 - q.y, .58));
    if (parallax > .5 && uv.x > .5)
        p = intersection(p, worldToTangent * vec3(0, 0, 1));
    vec4 tex = texture(brick, p);
    vec3 n = uv.x < .5 && parallax < .5 ? vec3(0, 0, 1) : normalize(tex.rgb * 2.0 - 1.0);
    vec3 c = mix(vec3(.28, .33, .38), vec3(.96, .42, .23), smoothstep(.04, .42, tex.a));
    c *= .28 + .78 * max(dot(n, light), 0.0);
    if (abs(uv.x - .5) < .004)
        c = vec3(.04, .08, .14);
    frag = vec4(c, 1);
}
