#version 300 es
precision highp float;
in vec3 N, world, albedo;
uniform float flatMix, normals, opacity;
out vec4 frag;

void main() {
    float diffuse = max(dot(normalize(N), normalize(vec3(-0.45, 0.85, 0.64))), 0.0);
    vec3 lit = albedo * (0.36 + 0.64 * diffuse);
    vec3 rgb = mix(mix(lit, albedo, flatMix), N * 0.5 + 0.5, normals);
    frag = vec4(rgb, 1.0 - opacity);
}
