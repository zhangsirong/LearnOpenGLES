#version 300 es
precision highp float;
in vec3 world, N, albedo;
uniform highp sampler2D nearMap, farMap;
uniform highp samplerCube radialMap;
uniform mat4 nearVP, farVP;
uniform vec3 light, eye, forward;
uniform float mode;
out vec4 frag;

float visibility(mat4 vp, highp sampler2D depths) {
    vec4 pos = vp * vec4(world, 1);
    vec3 s = .5 + .5 * pos.xyz / pos.w;
    if (any(greaterThan(abs(s.xy - .5), vec2(.5))))
        return 1.0;
    float lit = 0.0;
    for (int x = -1; x <= 1; x++)
        for (int y = -1; y <= 1; y++) {
            float nearest = texture(depths, s.xy + vec2(x, y) / 512.0).r;
            lit += step(s.z - .002, nearest);
        }
    return lit / 9.0;
}

void main() {
    vec3 L = light, tint = albedo;
    float lit;
    if (mode == 1.0) {
        L -= world;
        lit = step(length(L) - .035, texture(radialMap, -L).r * 16.0);
        lit *= 1.4 / (1.0 + .06 * dot(L, L));
    } else {
        bool farZone = mode == 2.0 && dot(world - eye, forward) > 6.65;
        lit = farZone ? visibility(farVP, farMap) : visibility(nearVP, nearMap);
        if (mode == 2.0)
            tint *= farZone ? vec3(.65, .89, 1.2) : vec3(1.15, .94, .73);
    }
    frag = vec4(tint * (.28 + .82 * lit * max(dot(N, normalize(L)), 0.0)), 1);
}
