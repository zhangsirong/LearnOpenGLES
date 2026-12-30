#version 300 es
precision highp float;
in vec2 uv;
uniform mat4 projection;
uniform highp sampler2D colors, normals, positions;
out vec4 frag;

void main() {
    vec3 P = texture(positions, uv).rgb, n = texture(normals, uv).rgb;
    if (P.z >= 0.0) {
        frag = vec4(.1, .16, .22, 1);
        return;
    }
    vec3 t = normalize(cross(n, abs(n.x) < .85 ? vec3(1, 0, 0) : vec3(0, 1, 0)));
    mat3 basis = mat3(t, cross(n, t), n);
    float blocked = 0.0;
    for (int i = 0; i < 32; i++) {
        float angle = 2.4 * float(i), z = (float(i) + .5) / 32.0;
        vec3 ray = vec3(sqrt(1.0 - z * z) * vec2(cos(angle), sin(angle)), z);
        vec3 Q = P + basis * ray * (.12 + .5 * fract(float(i) * .37));
        vec4 projected = projection * vec4(Q, 1);
        vec2 uvQ = .5 + .5 * projected.xy / projected.w;
        if (any(greaterThan(abs(uvQ - .5), vec2(.5))))
            continue;
        float depth = texture(positions, uvQ).z;
        blocked += step(Q.z + .022, depth) * (1.0 - smoothstep(.54, 1.1, abs(depth - P.z)));
    }
    float ao = max(.06, 1.0 - 1.5 * blocked / 32.0);
    vec3 color = texture(colors, uv).rgb;
    frag = vec4(uv.x < .5 ? vec3(ao) : color * (.68 * ao + .36 * max(n.z, 0.0)), 1);
}
