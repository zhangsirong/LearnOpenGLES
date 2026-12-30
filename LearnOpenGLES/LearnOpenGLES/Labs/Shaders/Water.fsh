#version 300 es
precision highp float;
in vec2 uv;
out vec4 frag;
uniform highp sampler2D grid;

void main() {
    float h = texture(grid, uv).r;
    vec3 n = normalize(
        vec3(h - textureOffset(grid, uv, ivec2(1, 0)).r, h - textureOffset(grid, uv, ivec2(0, 1)).r, .055));
    vec2 cell = fract((uv + .045 * n.xy) * 15.0);
    float line = 1.0 - smoothstep(.0, .045, min(cell.x, cell.y));
    vec3 c = mix(vec3(.035, .17, .33), vec3(.1, .88, .81), clamp(.29 + .62 * n.y + .35 * h, 0.0, 1.0));
    c += .13 * line + .7 * pow(max(dot(n, normalize(vec3(-.3, .23, 1))), 0.0), 60.0);
    frag = vec4(c, 1);
}
