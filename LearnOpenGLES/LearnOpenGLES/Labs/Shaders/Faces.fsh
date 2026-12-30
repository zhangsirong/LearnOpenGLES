#version 300 es
precision highp float;
in vec3 N, world, albedo;
uniform float center, rightSide;
out vec4 frag;

void main() {
    // 按窗口坐标拆分两个结果。正背面选择由 glCullFace 完成。
    if ((gl_FragCoord.x >= center) != (rightSide > .5))
        discard;
    float diffuse = max(dot(normalize(N), normalize(vec3(-0.45, 0.85, 0.64))), 0.0);
    vec3 lit = albedo * (0.36 + 0.64 * diffuse);
    vec3 rgb = mix(lit, N * 0.5 + 0.5, .85);
    frag = vec4(rgb, 1.0);
}
